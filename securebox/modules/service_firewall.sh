# shellcheck shell=bash
# Service and firewall checks

module_service_firewall() {
  local section="Service & Firewall Check"
  local svc

  print_info "Running service & firewall audit..."

  for svc in $UNNECESSARY_SERVICES; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
      result_add "$section" FAIL "Unnecessary service" "$svc is active"
    fi
  done

  if command -v firewall-cmd >/dev/null 2>&1; then
    if firewall-cmd --state 2>/dev/null | grep -q running; then
      result_add "$section" PASS "firewalld" "firewalld is running"
    else
      result_add "$section" WARN "firewalld" "firewalld installed but not running"
    fi
  elif command -v ufw >/dev/null 2>&1; then
    if ufw status 2>/dev/null | grep -qi active; then
      result_add "$section" PASS "ufw" "UFW firewall is active"
    else
      result_add "$section" WARN "ufw" "UFW installed but not active"
    fi
  else
    result_add "$section" WARN "Firewall" "No firewalld/ufw detected — enable one for production"
  fi
}
