#!/usr/bin/env bash
# ECL conformance — handoff-graph checks (gate prefix C-).
# Sourced by check.sh. Bash 3.2 compatible.
#
# Validates that the envelope's (from, to) edge has a contract,
# that the envelope's performative is allowed, and that the artifact
# kind matches a contract artifact entry.

# shellcheck source=identity.sh
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/identity.sh"

# yq invocation that works with both mikefarah-go and python-yq variants.
ecl_yaml_to_json() {
  local file="$1"
  if command -v yq >/dev/null 2>&1; then
    # Try mikefarah Go yq first (-o=json), then python yq (auto-JSON on
    # stdout), then fall back to a direct python invocation if available.
    if yq eval '.' "$file" -o=json >/dev/null 2>&1; then
      yq eval '.' "$file" -o=json
      return 0
    fi
    if yq -o=json '.' "$file" >/dev/null 2>&1; then
      yq -o=json '.' "$file"
      return 0
    fi
    # python-yq treats yq as a shim for jq + yaml; this is the bare
    # filter form.
    if yq '.' "$file" >/dev/null 2>&1; then
      yq '.' "$file"
      return 0
    fi
  fi
  if command -v python3 >/dev/null 2>&1; then
    python3 -c '
import sys, json
try:
  import yaml
except Exception:
  sys.exit(2)
with open(sys.argv[1]) as f:
  print(json.dumps(yaml.safe_load(f)))
' "$file" 2>/dev/null
    return $?
  fi
  return 1
}

# Both C and D use the same normalized view. Read the graph once per check,
# including files with nonstandard names, to catch conflicting alias policies.
ecl_index_contracts() {
  local f cf ct pair
  ECL_INDEX_DIR="$1"
  ECL_PATHS=()
  ECL_FROM=()
  ECL_TO=()
  for f in "$1"/*.yaml; do
    [ -f "$f" ] || continue
    pair="$(ecl_yaml_to_json "$f" | jq -r '[.from // "", .to // ""] | @tsv')" || continue
    IFS=$'\t' read -r cf ct <<< "$pair"
    ECL_PATHS+=("$f")
    ECL_FROM+=("$(ecl_identity "$cf")")
    ECL_TO+=("$(ecl_identity "$ct")")
  done
}

ecl_find_contract() {
  # Args: $1 contracts_dir, $2 from, $3 to
  # Echo: contract path or empty.
  local from to i found="" policy other
  [ "${ECL_INDEX_DIR:-}" = "$1" ] || ecl_index_contracts "$1"
  from="$(ecl_identity "$2")"
  to="$(ecl_identity "$3")"
  for ((i=0; i<${#ECL_PATHS[@]}; i++)); do
    if [ "${ECL_FROM[$i]}" = "$from" ] && [ "${ECL_TO[$i]}" = "$to" ]; then
      if [ -n "$found" ]; then
        policy="$(ecl_yaml_to_json "$found" | jq -cS 'del(.from, .to, .notes)')" || return 1
        other="$(ecl_yaml_to_json "${ECL_PATHS[$i]}" | jq -cS 'del(.from, .to, .notes)')" || return 1
        [ "$policy" = "$other" ] || return 1
      else
        found="${ECL_PATHS[$i]}"
      fi
    fi
  done
  [ -n "$found" ] || return 1
  printf '%s\n' "$found"
}

ecl_check_handoff_graph() {
  local env_path="$1"
  local contracts_dir="$2"

  local from to perf kind
  from="$(jq -r '.from.eidolon  // ""' "$env_path")"
  to="$(jq   -r '.to.eidolon    // ""' "$env_path")"
  perf="$(jq -r '.performative  // ""' "$env_path")"
  kind="$(jq -r '.artifact.kind // ""' "$env_path")"

  # C-1: contract exists for this edge.
  local contract
  contract="$(ecl_find_contract "$contracts_dir" "$from" "$to")"
  if [ -z "$contract" ]; then
    ecl_record "C-1" "MUST" "fail" "contract_for_edge_exists" "no contract for ${from} -> ${to}" "$env_path"
    return 0
  fi
  ecl_record "C-1" "MUST" "ok" "contract_for_edge_exists" "" "$env_path"

  local contract_json
  contract_json="$(ecl_yaml_to_json "$contract")"

  # C-2: performative ∈ contract.performatives_allowed.
  if printf '%s' "$contract_json" \
     | jq -e --arg perf "$perf" '.performatives_allowed | index($perf) != null' \
     >/dev/null 2>&1; then
    ecl_record "C-2" "MUST" "ok" "performative_allowed_on_edge" "" "$env_path"
  else
    ecl_record "C-2" "MUST" "fail" "performative_allowed_on_edge" "performative=$perf not in contract" "$env_path"
  fi

  # C-3: artifact.kind matches some contract.artifacts[*].kind.
  if printf '%s' "$contract_json" \
     | jq -e --arg kind "$kind" '[.artifacts[].kind] | index($kind) != null' \
     >/dev/null 2>&1; then
    ecl_record "C-3" "MUST" "ok" "artifact_kind_allowed_on_edge" "" "$env_path"
  else
    ecl_record "C-3" "MUST" "fail" "artifact_kind_allowed_on_edge" "kind=$kind not in contract" "$env_path"
  fi

  # C-4: edge_origin in envelope matches contract.edge_origin (when set).
  local env_eo contract_eo
  env_eo="$(jq -r '.edge_origin // ""' "$env_path")"
  contract_eo="$(printf '%s' "$contract_json" | jq -r '.edge_origin // ""')"
  if [ -n "$env_eo" ] && [ "$env_eo" != "$contract_eo" ]; then
    ecl_record "C-4" "SHOULD" "warn" "edge_origin_consistent" "envelope=$env_eo contract=$contract_eo" "$env_path"
  else
    ecl_record "C-4" "SHOULD" "ok" "edge_origin_consistent" "" "$env_path"
  fi
}
