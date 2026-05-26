# shellcheck shell=bash
# Local open port scan via ss

module_port_scan() {
  local section="Open Port Scan"
  local port proto state danger_list="$DANGEROUS_PORTS"

  print_info "Running port scan..."

  if ! command -v ss >/dev/null 2>&1; then
    result_add "$section" WARN "ss command" "ss not found; install iproute2"
    return
  fi

  local listening
  listening=$(ss -tulnH 2>/dev/null | awk '{print $1, $5}' | sed 's/.*://g' | sort -nu)
  if [[ -z "$listening" ]]; then
    result_add "$section" PASS "Listening ports" "No TCP/UDP listeners detected"
    return
  fi

  local p found_danger=0
  for p in $listening; do
    if [[ " $danger_list " == *" $p "* ]]; then
      found_danger=1
      result_add "$section" FAIL "Risky port $p" "Port $p is listening (high-risk service)"
    fi
  done

  if [[ "$found_danger" -eq 0 ]]; then
    result_add "$section" PASS "Dangerous ports" "No CIS-flagged risky ports in listen state"
  fi

  # Informational: count listeners
  local count
  count=$(wc -l <<<"$listening")
  result_add "$section" WARN "Listener count" "$count unique local port(s) open — review in demo"
}
