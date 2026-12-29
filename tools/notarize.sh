#!/usr/bin/env bash
# Has Apple notarise the app — scan it, and vouch for it — then staples Apple's
# ticket to it, so it opens on any Mac without Open Anyway, offline too.
# The app must be signed with a Developer ID first (tools/sign.sh). A build
# Apple turns down fails here, with Apple's reasons.
#
#   tools/notarize.sh "Busy Bar Sign.app" AuthKey.p8 KEY_ID ISSUER_ID
#
# The key is an App Store Connect API team key (tools/make-developer-id.sh says where).
set -euo pipefail
APP="$1"
AUTH=(--key "$2" --key-id "$3" --issuer "$4")

SIGNED=$(codesign -d --verbose=2 "$APP" 2>&1)
if [[ "$SIGNED" != *"Authority=Developer ID Application: "* ]]; then
  echo "notarize.sh: $APP isn't signed with a Developer ID Application certificate" >&2
  exit 1
fi

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
ditto -c -k --keepParent "$APP" "$DIR/app.zip"

# the status is read from the answer: notarytool can exit 0 for a build Apple turned down
xcrun notarytool submit "$DIR/app.zip" "${AUTH[@]}" --wait --timeout 30m --output-format json > "$DIR/answer.json" || true
cat "$DIR/answer.json"; echo
STATUS=$(plutil -extract status raw -o - "$DIR/answer.json" 2>/dev/null) || STATUS="no answer"
if SUBMISSION=$(plutil -extract id raw -o - "$DIR/answer.json" 2>/dev/null); then
  xcrun notarytool log "$SUBMISSION" "${AUTH[@]}" || true
fi
if [ "$STATUS" != "Accepted" ]; then
  echo "notarize.sh: Apple didn't notarise $APP ($STATUS)" >&2
  exit 1
fi

# the ticket can take a moment to be there to staple
for TRY in 1 2 3 4 5; do
  if xcrun stapler staple "$APP"; then break; fi
  if [ "$TRY" = 5 ]; then
    echo "notarize.sh: couldn't staple Apple's ticket to $APP" >&2
    exit 1
  fi
  sleep $((TRY * 10))
done
xcrun stapler validate "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"
spctl --assess --type execute --verbose=2 "$APP" || true      # what Gatekeeper says, for the log
