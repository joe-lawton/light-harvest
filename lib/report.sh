# report.sh — render harvest results into a human-readable report.
#
# Consumes the results array assembled by the main pipeline and prints a compact,
# severity-tagged summary. JSON output is handled by the caller (`--json`).

# lh_report <results_json_array>
lh_report() {
  jq -r '
    "light-harvest report",
    "====================",
    ( .[] |
      "",
      "[\(.package_id)] \(.name)",
      ( if (.fetch.ok | not) then
          "  ! fetch failed: \(.fetch.error)"
        else
          "  sha256: \(.fingerprint.sha256)",
          "  size:   \(.fingerprint.size) bytes",
          ( if (.findings | length) == 0 then
              "  no changes detected"
            else
              ( .findings[] | "  [\(.severity | ascii_upcase)] \(.rule): \(.message)" )
            end )
        end )
    )' <<<"$1"
}
