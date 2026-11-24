die() {
  echo "$*" >&2
  exit 1
}

resolve_iso() {
  local usage="$1"
  shift

  if (( $# > 1 )); then
    die "Usage: $usage"
  fi

  local target="${1:-result}"
  shopt -s nullglob

  if [[ -f "$target" ]]; then
    printf '%s\n' "$target"
  elif [[ -d "$target" ]]; then
    local isos=("$target"/iso/*.iso)
    case ${#isos[@]} in
      0) die "No ISO found in $target/iso. Build the ISO first." ;;
      1) printf '%s\n' "${isos[0]}" ;;
      *) die "Multiple ISOs found in $target/iso. Pass a specific ISO path." ;;
    esac
  else
    die "Not found: $target. Build the ISO first or pass an ISO path."
  fi
}
