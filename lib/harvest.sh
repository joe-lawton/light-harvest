# harvest.sh — fetch installer artifacts and capture transport metadata.
#
# Pure functions over curl; no global state beyond the user-agent string so the
# stage is easy to test and reuse from the main pipeline.

LH_UA="light-harvest/0.1 (+https://github.com/joe-lawton/light-harvest)"

# lh_harvest <url> <dest_file> <meta_file>
#
# Downloads <url> into <dest_file> and writes a JSON transport-metadata record to
# <meta_file>. Network failures are captured as {"ok":false,...} rather than
# aborting, so a single dead mirror never kills a whole harvest run.
lh_harvest() {
  local url="$1" dest="$2" meta="$3"
  local wfile; wfile="$(mktemp)"
  local code final

  if curl -sSL --max-time 120 -A "$LH_UA" \
        -o "$dest" -w '%{http_code} %{url_effective}' "$url" \
        > "$wfile" 2> "$meta.err"; then
    code="$(cut -d' ' -f1 "$wfile")"
    final="$(cut -d' ' -f2- "$wfile")"
    jq -n \
      --arg url "$url" \
      --arg final "$final" \
      --argjson code "${code:-0}" \
      --argjson bytes "$(wc -c < "$dest")" \
      --argjson ts "$(date -u +%s)" \
      '{ok:true, url:$url, final_url:$final, status:$code,
        bytes:$bytes, fetched_at:$ts}' > "$meta"
  else
    jq -n \
      --arg url "$url" \
      --arg err "$(tr -d '\n' < "$meta.err" | head -c 500)" \
      --argjson ts "$(date -u +%s)" \
      '{ok:false, url:$url, error:$err, fetched_at:$ts}' > "$meta"
  fi

  rm -f "$wfile" "$meta.err"
}
