# diff.sh — compute deltas between two artifact snapshots.
#
# The differ is intentionally dumb: it reports *what* fields changed. Deciding
# whether a change is suspicious is the detector's job (lib/detect.sh).

# Fields whose change is worth surfacing to the detector.
LH_WATCHED='["sha256","size","is_pe","authenticode_hint","final_url"]'

# lh_diff <old_json|empty> <new_json> -> diff JSON
#   {"first_seen":true,  "changes":{}}                         (no prior snapshot)
#   {"first_seen":false, "changes":{ field:{old:..,new:..} }}  (field-level deltas)
lh_diff() {
  local old="$1" new="$2"
  if [ -z "$old" ]; then
    echo '{"first_seen":true,"changes":{}}'
    return
  fi
  jq -n --argjson old "$old" --argjson new "$new" --argjson keys "$LH_WATCHED" '
    { first_seen: false,
      changes: ( reduce $keys[] as $k ({};
        if ($old[$k]) != ($new[$k])
        then . + { ($k): { old: $old[$k], new: $new[$k] } }
        else . end ) ) }'
}
