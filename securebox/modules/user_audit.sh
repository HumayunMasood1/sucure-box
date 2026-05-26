# shellcheck shell=bash
# User & password audit — reads /etc/passwd and /etc/shadow (root required)

module_user_audit() {
  local section="User & Password Audit"

  print_info "Running user audit..."

  # Root may SSH?
  if grep -qE '^[[:space:]]*PermitRootLogin[[:space:]]+yes' /etc/ssh/sshd_config 2>/dev/null; then
    result_add "$section" FAIL "SSH root login" "PermitRootLogin is yes in sshd_config"
  else
    result_add "$section" PASS "SSH root login" "Root SSH login not permitted (or sshd not configured)"
  fi

  # Empty password fields (locked/empty hash patterns)
  local empty_users
  empty_users=$(awk -F: '($2 == "" || $2 == "!" || $2 == "*") && $1 != "root" {print $1}' /etc/shadow 2>/dev/null)
  if [[ -n "$empty_users" ]]; then
    while IFS= read -r u; do
      [[ -z "$u" ]] && continue
      result_add "$section" FAIL "Empty or locked password" "User '$u' has weak or empty password hash"
    done <<<"$empty_users"
  else
    result_add "$section" PASS "Password hashes" "No non-root accounts with empty password field"
  fi

  # UID 0 besides root
  local uid0
  uid0=$(awk -F: '($3 == 0 && $1 != "root") {print $1}' /etc/passwd)
  if [[ -n "$uid0" ]]; then
    result_add "$section" FAIL "UID 0 accounts" "Extra root-equivalent users: $uid0"
  else
    result_add "$section" PASS "UID 0 accounts" "Only root has UID 0"
  fi
}
