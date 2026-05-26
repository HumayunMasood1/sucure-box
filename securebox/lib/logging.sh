# shellcheck shell=bash

log_init() {
  mkdir -p "$REPORT_DIR" 2>/dev/null || REPORT_DIR="${SECUREBOX_ROOT}/reports"
  mkdir -p "$REPORT_DIR"
  TEXT_LOG="${REPORT_DIR}/${REPORT_PREFIX}-$(date +%Y%m%d-%H%M%S).log"
  : >"$TEXT_LOG"
}

log_line() {
  local msg="[$(date '+%Y-%m-%d %H:%M:%S')] $*"
  echo "$msg" >>"$TEXT_LOG"
}
