# shellcheck shell=bash
# Global result store: parallel arrays for HTML + terminal summary

declare -a RB_CHECK=()
declare -a RB_STATUS=()   # PASS | FAIL | WARN
declare -a RB_DETAILS=()
declare -a RB_SECTION=()

result_add() {
  local section="$1" status="$2" check="$3" details="$4"
  RB_SECTION+=("$section")
  RB_STATUS+=("$status")
  RB_CHECK+=("$check")
  RB_DETAILS+=("$details")

  case "$status" in
    PASS) print_pass "$check — $details" ;;
    FAIL) print_fail "$check — $details" ;;
    WARN) print_warn "$check — $details" ;;
  esac
  log_line "[$status] [$section] $check — $details"
}

result_counts() {
  local p=0 f=0 w=0 i
  for i in "${RB_STATUS[@]}"; do
    case "$i" in
      PASS) ((p++)) ;;
      FAIL) ((f++)) ;;
      WARN) ((w++)) ;;
    esac
  done
  echo "$p $f $w"
}
