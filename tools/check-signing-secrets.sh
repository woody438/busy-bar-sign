#!/usr/bin/env bash
# Checks the Developer ID's five secrets (tools/make-developer-id.sh) before a
# build waits for a Mac: all there or none, and each one what it should be. It
# says which is wrong, never what's in it. With only some of them the build
# would be signed with the project's own certificate instead, and every copy
# signed with the Developer ID would refuse it, so that stops here.
#
# Reads DEVELOPER_ID_P12, DEVELOPER_ID_PASSWORD, NOTARY_KEY_P8, NOTARY_KEY_ID
# and NOTARY_ISSUER_ID from the environment.
set -euo pipefail
WRONG=0
wrong() { echo "::error::$1"; WRONG=1; }

NAMES="DEVELOPER_ID_P12 DEVELOPER_ID_PASSWORD NOTARY_KEY_P8 NOTARY_KEY_ID NOTARY_ISSUER_ID"
MISSING=""
FOUND=0
for NAME in $NAMES; do
  if [ -n "${!NAME:-}" ]; then FOUND=$((FOUND + 1)); else MISSING="$MISSING $NAME"; fi
done
if [ "$FOUND" = 0 ]; then
  echo "No Developer ID secrets: signing with the project's certificate, if there is one"
  exit 0
fi
[ -z "$MISSING" ] || wrong "Missing or empty, or named differently:$MISSING"

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
if [ -n "${DEVELOPER_ID_P12:-}" ]; then
  if ! base64 --decode <<< "$DEVELOPER_ID_P12" > "$DIR/cert.p12" 2>/dev/null; then
    wrong "DEVELOPER_ID_P12 isn't what make-developer-id.sh put on the clipboard (it isn't base64)"
  elif [ -n "${DEVELOPER_ID_PASSWORD:-}" ]; then
    # -legacy: macOS's openssl writes the older kind
    if CERTS=$(openssl pkcs12 -in "$DIR/cert.p12" -passin env:DEVELOPER_ID_PASSWORD -nokeys 2>/dev/null) \
      || CERTS=$(openssl pkcs12 -legacy -in "$DIR/cert.p12" -passin env:DEVELOPER_ID_PASSWORD -nokeys 2>/dev/null); then
      [[ "$CERTS" == *"Developer ID Application: "* ]] || wrong "DEVELOPER_ID_P12 isn't a Developer ID Application certificate"
    else
      wrong "DEVELOPER_ID_PASSWORD doesn't open DEVELOPER_ID_P12: each run of make-developer-id.sh makes a new pair, so replace both"
    fi
  fi
fi
if [ -n "${NOTARY_KEY_P8:-}" ] && ! openssl pkey -noout <<< "$NOTARY_KEY_P8" 2>/dev/null; then
  wrong "NOTARY_KEY_P8 isn't the text of an AuthKey_….p8 file, from its BEGIN line to its END line"
fi
if [ -n "${NOTARY_KEY_ID:-}" ] && ! [[ "$NOTARY_KEY_ID" =~ ^[A-Z0-9]{10}$ ]]; then
  wrong "NOTARY_KEY_ID isn't a key's ID: ten capital letters and digits, as in AuthKey_XXXXXXXXXX.p8"
fi
if [ -n "${NOTARY_ISSUER_ID:-}" ] && ! [[ "$NOTARY_ISSUER_ID" =~ ^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$ ]]; then
  wrong "NOTARY_ISSUER_ID isn't an Issuer ID: letters and digits in five groups, 8-4-4-4-12"
fi
[ "$WRONG" = 0 ] || exit 1
echo "The Developer ID's five secrets are all there, and look right"
