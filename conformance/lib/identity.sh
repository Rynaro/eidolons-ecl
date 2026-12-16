#!/usr/bin/env bash
# Pinned wire aliases. CLI synonyms and capability classes are not actor IDs.
ecl_identity() {
  case "${2:-canonical}:$1" in
    canonical:atlas) echo locke ;;
    canonical:idg) echo orran ;;
    canonical:forge) echo ignis ;;
    canonical:vigil) echo nashu ;;
    legacy:locke) echo atlas ;;
    legacy:orran) echo idg ;;
    legacy:ignis) echo forge ;;
    legacy:nashu) echo vigil ;;
    *) printf '%s\n' "$1" ;;
  esac
}

# Look up old or mixed basenames against a single contract graph. Never
# retry an unreadable file, a parse error or a rejected edge.
ecl_contract_path() {
  local path="$1" file from to mode candidate
  file="${path##*/}"
  if [ ! -e "$path" ] && [ ! -L "$path" ] && [[ "$file" == *-to-*.yaml ]]; then
    from="${file%%-to-*}"
    to="${file#*-to-}"
    for mode in canonical legacy; do
      candidate="${path%"$file"}$(ecl_identity "$from" "$mode")-to-$(ecl_identity "${to%.yaml}" "$mode").yaml"
      if [ -e "$candidate" ]; then
        printf '%s\n' "$candidate"
        return
      fi
    done
  fi
  printf '%s\n' "$path"
}
