# shellcheck shell=bash
# Terminal colors (disabled when not a TTY)

if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_GREEN=$'\033[0;32m'
  C_RED=$'\033[0;31m'
  C_YELLOW=$'\033[0;33m'
  C_CYAN=$'\033[0;36m'
  C_DIM=$'\033[0;2m'
else
  C_RESET= C_BOLD= C_GREEN= C_RED= C_YELLOW= C_CYAN= C_DIM=
fi

print_pass() { printf '%b[PASS]%b %s\n' "$C_GREEN" "$C_RESET" "$*"; }
print_fail() { printf '%b[FAIL]%b %s\n' "$C_RED" "$C_RESET" "$*"; }
print_warn() { printf '%b[WARN]%b %s\n' "$C_YELLOW" "$C_RESET" "$*"; }
print_info() { printf '%b[INFO]%b %s\n' "$C_CYAN" "$C_RESET" "$*"; }
