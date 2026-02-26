#!/usr/bin/env bash
# Minimal, dependency-free tests for the light-harvest pipeline stages.
set -euo pipefail
LH_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$LH_HOME/lib/fingerprint.sh"
. "$LH_HOME/lib/diff.sh"
. "$LH_HOME/lib/detect.sh"

fail=0
check() { # check <name> <actual> <expected>
  if [ "$2" = "$3" ]; then echo "ok   - $1"
  else echo "FAIL - $1: expected '$3', got '$2'"; fail=1; fi
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# --- fingerprint: PE detection -------------------------------------------------
printf 'MZ\x90\x00' > "$tmp/pe.bin"
check "is_pe detects MZ magic"   "$(lh_is_pe "$tmp/pe.bin")"  "true"
printf 'not-a-pe'    > "$tmp/npe.bin"
check "is_pe rejects non-PE"     "$(lh_is_pe "$tmp/npe.bin")" "false"

# --- diff ----------------------------------------------------------------------
check "diff first_seen on no prior" \
  "$(lh_diff "" '{"sha256":"a"}' | jq -r '.first_seen')" "true"

old='{"sha256":"a","size":1}'; new='{"sha256":"b","size":1}'
check "diff detects sha256 change" \
  "$(lh_diff "$old" "$new" | jq -c '.changes | has("sha256")')" "true"
check "diff ignores unchanged size" \
  "$(lh_diff "$old" "$new" | jq -c '.changes | has("size")')" "false"

# --- detect --------------------------------------------------------------------
d="$(lh_diff "" '{"sha256":"a"}')"
check "detect emits baseline on first seen" \
  "$(lh_detect '{"sha256":"a"}' "$d" | jq -r '.[0].rule')" "baseline"

signed_old='{"sha256":"a","authenticode_hint":true}'
signed_new='{"sha256":"b","authenticode_hint":false}'
d2="$(lh_diff "$signed_old" "$signed_new")"
check "detect flags dropped signature" \
  "$(lh_detect "$signed_new" "$d2" | jq -r 'any(.[]; .rule=="signature-dropped")')" "true"

exit $fail
