# shellcheck shell=bash
# SSH configuration checks (CIS-style)

module_ssh_hardening() {
  local section="SSH Configuration"
  local cfg="/etc/ssh/sshd_config"

  print_info "Running SSH checks..."

  if [[ ! -f "$cfg" ]]; then
    result_add "$section" WARN "sshd_config" "OpenSSH server config not found"
    return
  fi

  if grep -qE '^[[:space:]]*PasswordAuthentication[[:space:]]+yes' "$cfg" 2>/dev/null; then
    result_add "$section" WARN "Password authentication" "PasswordAuthentication yes — prefer keys in production"
  else
    result_add "$section" PASS "Password authentication" "Password login restricted or not explicitly enabled"
  fi

  if grep -qE '^[[:space:]]*PermitEmptyPasswords[[:space:]]+yes' "$cfg" 2>/dev/null; then
    result_add "$section" FAIL "Empty passwords" "PermitEmptyPasswords is yes"
  else
    result_add "$section" PASS "Empty passwords" "PermitEmptyPasswords not enabled"
  fi
}
