# shellcheck shell=bash
# Disk and world-writable directory checks

module_filesystem_audit() {
  local section="Filesystem Audit"
  local use_pct

  print_info "Running filesystem audit..."

  use_pct=$(df / --output=pcent 2>/dev/null | tail -1 | tr -dc '0-9')
  if [[ -n "$use_pct" && "$use_pct" -ge "$DISK_WARN_PERCENT" ]]; then
    result_add "$section" WARN "Root disk usage" "Root filesystem at ${use_pct}% (threshold ${DISK_WARN_PERCENT}%)"
  else
    result_add "$section" PASS "Root disk usage" "Root filesystem below ${DISK_WARN_PERCENT}%"
  fi

  local ww
  ww=$(find /tmp /var/tmp -maxdepth 1 -type d -perm -0002 2>/dev/null | head -5)
  if [[ -n "$ww" ]]; then
    result_add "$section" WARN "World-writable dirs" "Sticky-bit review recommended on temp paths"
  else
    result_add "$section" PASS "Temp permissions" "No obvious world-writable temp dirs at depth 1"
  fi
}
