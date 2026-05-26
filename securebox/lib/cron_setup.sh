# shellcheck shell=bash

cron_setup_weekly() {
  local marker="# securebox-weekly"
  local line="0 2 * * 0 root ${SECUREBOX_ROOT}/securebox.sh --quiet >> ${REPORT_DIR}/cron.log 2>&1"
  local cron_file="/etc/cron.d/securebox"

  if [[ $EUID -ne 0 ]]; then
    print_warn "Cron setup skipped (requires root)"
    return 1
  fi

  if [[ -f "$cron_file" ]] && grep -q "$marker" "$cron_file" 2>/dev/null; then
    print_info "Cron job already installed: $cron_file"
    return 0
  fi

  {
    echo "$marker"
    echo "SHELL=/bin/bash"
    echo "PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin"
    echo "$line $marker"
  } >"$cron_file"
  chmod 644 "$cron_file"
  print_info "Weekly cron installed: $cron_file (Sunday 02:00)"
  log_line "Cron installed: $cron_file"
}
