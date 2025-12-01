#!/bin/bash

WATCH_DIR="${1:-.}"
INTERVAL=3  # Seconds between scans

RED='\033[1;31m'
GREEN='\033[1;32m'
BLUE='\033[1;34m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
RESET='\033[0m'

declare -A FILE_HASHES
declare -A FILE_OWNERS

header() {
  clear
  echo -e "${BLUE}Time     | Event   | User      | Perms     | Size   | Type               | SHA256 (12)     | Path${RESET}"
  echo -e "${BLUE}--------------------------------------------------------------------------------------------------------------${RESET}"
}

get_file_info() {
  local path="$1"
  [ ! -f "$path" ] && return

  local user perms size type hash
  user=$(stat -c "%U" "$path" 2>/dev/null)
  perms=$(stat -c "%A" "$path" 2>/dev/null)
  size=$(stat -c "%s" "$path" 2>/dev/null)
  type=$(file -b "$path" 2>/dev/null)
  hash=$(sha256sum "$path" 2>/dev/null | cut -c1-12)

  echo "$user|$perms|$size|$type|$hash"
}

print_change() {
  local event="$1"
  local path="$2"
  local meta="$3"

  local color
  case "$event" in
    CREATE) color=$GREEN ;;
    MODIFY) color=$YELLOW ;;
    DELETE) color=$RED ;;
    *) color=$CYAN ;;
  esac

  local ts=$(date +%H:%M:%S)

  if [ "$event" == "DELETE" ]; then
    local user=${FILE_OWNERS["$path"]:-"unknown"}
    echo -e "$ts | ${color}$event${RESET} | $user     | --------- | -----  | [DELETED]         | ------------     | $path"
  else
    IFS='|' read -r user perms size type hash <<< "$meta"
    printf "%s | %b%-7s%b | %-9s | %-9s | %-6s | %-18s | %-15s | %s\n" \
      "$ts" "$color" "$event" "$RESET" "$user" "$perms" "$size" "$type" "$hash" "$path"
  fi
}

header

while true; do
  declare -A CURRENT_HASHES
  declare -A CURRENT_OWNERS

  while IFS= read -r -d '' file; do
    [[ -f "$file" ]] || continue
    hash=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')
    owner=$(stat -c "%U" "$file" 2>/dev/null)

    CURRENT_HASHES["$file"]=$hash
    CURRENT_OWNERS["$file"]=$owner

    if [ -z "${FILE_HASHES[$file]}" ]; then
      FILE_OWNERS["$file"]=$owner
      meta=$(get_file_info "$file")
      print_change "CREATE" "$file" "$meta"
    elif [ "${FILE_HASHES[$file]}" != "$hash" ]; then
      meta=$(get_file_info "$file")
      FILE_OWNERS["$file"]=$owner
      print_change "MODIFY" "$file" "$meta"
    fi
  done < <(find "$WATCH_DIR" -xdev -type f -print0 2>/dev/null)

  for oldfile in "${!FILE_HASHES[@]}"; do
    if [ ! -f "$oldfile" ]; then
      print_change "DELETE" "$oldfile"
      unset FILE_OWNERS["$oldfile"]
    fi
  done

  FILE_HASHES=()
  FILE_OWNERS=()
  for f in "${!CURRENT_HASHES[@]}"; do
    FILE_HASHES["$f"]=${CURRENT_HASHES["$f"]}
    FILE_OWNERS["$f"]=${CURRENT_OWNERS["$f"]}
  done

  sleep "$INTERVAL"
done
