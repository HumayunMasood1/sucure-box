# shellcheck shell=bash
# Auto-hardening — only safe, reversible fixes for lab demo

harden_run() {
  print_info "Auto-hardening enabled — applying safe fixes..."
  log_line "AUTO-HARDEN started"

  # Lock accounts flagged with empty password field (except root)
  awk -F: '($2 == "" || $2 == "!") && $1 != "root" {print $1}' /etc/shadow 2>/dev/null | while read -r u; do
    [[ -z "$u" ]] && continue
    if passwd -l "$u" 2>/dev/null; then
      log_line "Locked account: $u"
      print_info "Locked weak account: $u"
    fi
  done

  # Stop risky services from config list
  local svc
  for svc in $UNNECESSARY_SERVICES; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
      systemctl stop "$svc" 2>/dev/null && systemctl disable "$svc" 2>/dev/null
      log_line "Stopped/disabled service: $svc"
      print_info "Stopped service: $svc"
    fi
  done

  # SSH: disable root login if sshd present
  if [[ -f /etc/ssh/sshd_config ]] && grep -qE '^[[:space:]]*#?[[:space:]]*PermitRootLogin' /etc/ssh/sshd_config; then
    if grep -qE '^[[:space:]]*PermitRootLogin[[:space:]]+yes' /etc/ssh/sshd_config; then
      sed -i.bak -E 's/^[[:space:]]*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config 2>/dev/null && \
        systemctl reload sshd 2>/dev/null || systemctl reload ssh 2>/dev/null
      log_line "Set PermitRootLogin no"
    fi
  fi

  log_line "AUTO-HARDEN finished"
}
