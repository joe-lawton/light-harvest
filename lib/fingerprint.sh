# fingerprint.sh — compute content fingerprints for harvested artifacts.
#
# A fingerprint is the stable, comparable identity of a downloaded file: its hash,
# size, and a couple of cheap structural signals used by the detector.

# lh_sha256 <file> -> hex digest
lh_sha256() { sha256sum "$1" | cut -d' ' -f1; }

# lh_is_pe <file> -> "true" | "false"
# Windows installers are PE binaries, which begin with the "MZ" magic.
lh_is_pe() {
  if [ "$(head -c2 "$1" 2>/dev/null)" = "MZ" ]; then echo true; else echo false; fi
}

# lh_authenticode_hint <file> -> "true" | "false"
# Cheap heuristic for code signing: look for the PKCS#7 signedData OID
# (1.2.840.113549.1.7.2 == 06 09 2a 86 48 86 f7 0d 01 07 02) anywhere in the file.
# Not a signature *verification* — just a fast "is it plausibly signed at all".
lh_authenticode_hint() {
  if od -An -v -tx1 "$1" | tr -d ' \n' | grep -q '06092a864886f70d010702'; then
    echo true
  else
    echo false
  fi
}

# lh_fingerprint <file> -> JSON fingerprint object
lh_fingerprint() {
  local f="$1"
  jq -n \
    --arg   sha    "$(lh_sha256 "$f")" \
    --argjson size "$(wc -c < "$f")" \
    --argjson pe   "$(lh_is_pe "$f")" \
    --argjson sig  "$(lh_authenticode_hint "$f")" \
    '{sha256:$sha, size:$size, is_pe:$pe, authenticode_hint:$sig}'
}
