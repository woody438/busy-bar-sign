#!/usr/bin/env bash
# Signs the built app with a certificate in place of Xcode's ad-hoc signature:
# Apple's Developer ID (tools/make-developer-id.sh), or the project's own
# self-signed one (tools/make-signing-cert.sh). macOS then knows every build as
# the same app — its designated requirement names the certificate, or the Apple
# developer team, not the build — so Accessibility and the other permissions
# carry over between updates.
#
#   tools/sign.sh "Busy Bar Sign.app" cert.p12 PASSWORD
#
# Either way it's signed as Apple needs to notarise it: with the hardened
# runtime, and only the entitlements in tools/BusyBarSign.entitlements. The
# hardened runtime refuses the calendar without its entitlement, and doesn't
# ask; and Xcode's own get-task-allow, which Apple refuses, is left out. Only
# the secure timestamp is Developer ID's alone.
#
# The certificate goes into a keychain of its own, made for this and deleted
# after; the login keychain is never touched.
set -euo pipefail
APP="$1"
P12="$2"
PASS="$3"
ENTITLEMENTS="$(cd "$(dirname "$0")" && pwd)/BusyBarSign.entitlements"

KC="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/busybarsign-signing.keychain-db"
KCPASS=$(/usr/bin/openssl rand -hex 16)
SEARCH=$(security list-keychains -d user | tr -d '"')
cleanup() {
  # shellcheck disable=SC2086
  security list-keychains -d user -s $SEARCH
  security delete-keychain "$KC" 2>/dev/null || true
}
trap cleanup EXIT

security delete-keychain "$KC" 2>/dev/null || true
security create-keychain -p "$KCPASS" "$KC"
security set-keychain-settings -lut 3600 "$KC"
security unlock-keychain -p "$KCPASS" "$KC"
security import "$P12" -k "$KC" -P "$PASS" -T /usr/bin/codesign >/dev/null
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KCPASS" "$KC" >/dev/null
# shellcheck disable=SC2086
security list-keychains -d user -s "$KC" $SEARCH

# the certificate's SHA-1: a self-signed one isn't "valid" (trusted), but codesign signs with it
IDENTITY=$(security find-identity -p codesigning "$KC" | awk '/^ *[0-9]+\)/ && !found { print; found = 1 }')
ID=$(echo "$IDENTITY" | awk '{ print $2 }')
if [ -z "$ID" ]; then
  echo "sign.sh: no code-signing identity in $P12" >&2
  exit 1
fi
case "$IDENTITY" in
  *'"Developer ID Application: '*) TIMESTAMP=--timestamp ;;          # Apple's server says when: notarising needs it
  *) TIMESTAMP=--timestamp=none ;;
esac

# nested code first: the screen saver the app carries, which it installs as it is
for NESTED in "$APP"/Contents/PlugIns/*.saver; do
  [ -e "$NESTED" ] || continue
  codesign --force --sign "$ID" --keychain "$KC" "$TIMESTAMP" --options runtime "$NESTED"
done
codesign --force --sign "$ID" --keychain "$KC" "$TIMESTAMP" --options runtime --entitlements "$ENTITLEMENTS" "$APP"
codesign --verify --strict --verbose=2 "$APP"

REQ=$(codesign -d -r- "$APP" 2>&1)
echo "$REQ" | grep "designated"
if [[ "$REQ" != *certificate* ]]; then
  echo "sign.sh: $APP isn't signed with the certificate" >&2
  exit 1
fi
INFO=$(codesign -d --verbose=2 "$APP" 2>&1)
if ! grep -Eq 'flags=0x[0-9a-f]+\([a-z,-]*runtime' <<< "$INFO"; then
  echo "sign.sh: $APP doesn't have the hardened runtime" >&2
  exit 1
fi
HAS=$(codesign -d --entitlements - --xml "$APP" 2>/dev/null)
if [[ "$HAS" != *personal-information.calendars* || "$HAS" == *get-task-allow* ]]; then
  echo "sign.sh: $APP hasn't the entitlements expected: $HAS" >&2
  exit 1
fi
