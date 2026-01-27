# store.sh — append-only snapshot store, one JSONL log per package.
#
# Append-only is deliberate: the full harvest history is the forensic record. To
# answer "when did this artifact change and to what", you read the log, never a
# mutated current-state file.

LH_STORE="${LH_STORE:-.lh/snapshots}"

# lh_store_record <package_id> <snapshot_json>
# Stamps the snapshot with a recorded_at time and appends it to the package log.
lh_store_record() {
  local id="$1" snap="$2"
  mkdir -p "$LH_STORE"
  jq -c --argjson ts "$(date -u +%s)" '. + {recorded_at:$ts}' <<<"$snap" \
    >> "$LH_STORE/$id.jsonl"
}

# lh_store_latest <package_id> -> latest snapshot JSON, or empty string if none.
lh_store_latest() {
  local f="$LH_STORE/$1.jsonl"
  [ -f "$f" ] && tail -n1 "$f" || echo ""
}

# lh_store_count <package_id> -> number of snapshots recorded so far.
lh_store_count() {
  local f="$LH_STORE/$1.jsonl"
  [ -f "$f" ] && wc -l < "$f" | tr -d ' ' || echo 0
}
