# detect.sh — risk-scoring rules over snapshot diffs.
#
# Each rule maps an observed delta to a finding with a severity. Rules are
# deliberately small and independent so new signals can be added without
# touching the others.

# lh_detect <old_json|empty> <new_json> <diff_json> -> JSON array of findings
lh_detect() {
  local new="$1" diff="$2"
  jq -n --argjson new "${new:-null}" --argjson diff "$diff" '
    [
      # First time we have ever seen this artifact: record a baseline, no alarm.
      if $diff.first_seen then
        { rule:"baseline", severity:"info",
          message:"First harvest of this artifact; baseline recorded." }
      else empty end,

      # Bytes changed. On its own this is just "a new build shipped", but it is
      # the precondition for every tampering case, so always surface it.
      if ($diff.changes.sha256) then
        { rule:"content-changed", severity:"medium",
          message:"Artifact bytes changed since the last harvest." }
      else empty end,

      # A previously-signed installer that is now unsigned is a strong tampering
      # signal (stripped/invalid Authenticode).
      if ($diff.changes.authenticode_hint) and ($new.authenticode_hint == false) then
        { rule:"signature-dropped", severity:"high",
          message:"Code-signing signature appears to have been removed." }
      else empty end,

      # The download resolved somewhere new — possible CDN move or hijack.
      if ($diff.changes.final_url) then
        { rule:"download-host-changed", severity:"low",
          message:"Download resolved to a different final URL/host." }
      else empty end
    ]'
}
