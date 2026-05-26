#!/usr/bin/env bash
# SecureBox — Local Linux Hardening & Audit Tool (Phase 1)
# Bahria University OS Lab | Team: Muhammad Hussain, Humayun Masood
set -euo pipefail

SECUREBOX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export SECUREBOX_ROOT

# --- Load config ---
# shellcheck source=config/defaults.conf
source "${SECUREBOX_ROOT}/config/defaults.conf"
[[ -f /etc/securebox/securebox.conf ]] && source /etc/securebox/securebox.conf

# --- Load libraries ---
# shellcheck source=lib/colors.sh
source "${SECUREBOX_ROOT}/lib/colors.sh"
# shellcheck source=lib/logging.sh
source "${SECUREBOX_ROOT}/lib/logging.sh"
# shellcheck source=lib/results.sh
source "${SECUREBOX_ROOT}/lib/results.sh"
# shellcheck source=lib/report.sh
source "${SECUREBOX_ROOT}/lib/report.sh"
# shellcheck source=lib/cron_setup.sh
source "${SECUREBOX_ROOT}/lib/cron_setup.sh"

# --- Load modules ---
# shellcheck source=modules/user_audit.sh
source "${SECUREBOX_ROOT}/modules/user_audit.sh"
# shellcheck source=modules/port_scan.sh
source "${SECUREBOX_ROOT}/modules/port_scan.sh"
# shellcheck source=modules/service_firewall.sh
source "${SECUREBOX_ROOT}/modules/service_firewall.sh"
# shellcheck source=modules/ssh_hardening.sh
source "${SECUREBOX_ROOT}/modules/ssh_hardening.sh"
# shellcheck source=modules/filesystem_audit.sh
source "${SECUREBOX_ROOT}/modules/filesystem_audit.sh"
# shellcheck source=harden/auto_fix.sh
source "${SECUREBOX_ROOT}/harden/auto_fix.sh"

QUIET=false
INSTALL_CRON=false
for arg in "$@"; do
  case "$arg" in
    --quiet) QUIET=true ;;
    --install-cron) INSTALL_CRON=true ;;
    -h|--help)
      echo "Usage: sudo $0 [--install-cron] [--quiet]"
      exit 0
      ;;
  esac
done

require_root() {
  if [[ $EUID -ne 0 ]]; then
    echo "SecureBox must run as root (sudo) to read /etc/shadow and manage services." >&2
    exit 1
  fi
}

print_banner() {
  $QUIET && return
  printf '%b\n' "${C_BOLD}╔══════════════════════════════════════╗${C_RESET}"
  printf '%b\n' "${C_BOLD}║  SecureBox v${SECUREBOX_VERSION} — Local Audit      ║${C_RESET}"
  printf '%b\n' "${C_BOLD}╚══════════════════════════════════════╝${C_RESET}"
}

main() {
  require_root
  print_banner
  log_init

  # Phase 1 audit pipeline
  module_user_audit
  module_port_scan
  module_service_firewall
  module_ssh_hardening
  module_filesystem_audit

  read -r pass fail warn < <(result_counts)

  if [[ "$fail" -gt 0 && "$ENABLE_AUTO_HARDEN" == true ]]; then
    harden_run
    print_info "Re-scan after hardening (summary only) — run script again for full PASS demo"
  fi

  report_generate_html

  if ! $QUIET; then
    printf '\n%b=== Summary ===%b\n' "$C_BOLD" "$C_RESET"
    printf 'PASS: %s  FAIL: %s  WARN: %s\n' "$pass" "$fail" "$warn"
    printf 'Text log: %s\n' "$TEXT_LOG"
    printf 'HTML report: %s\n' "$HTML_REPORT"
  fi

  $INSTALL_CRON && cron_setup_weekly

  [[ "$fail" -eq 0 ]]
}

main "$@"
