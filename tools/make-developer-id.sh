#!/usr/bin/env bash
# shellcheck disable=SC1111     # the curly quotes are meant
# Sets up signing with an Apple Developer ID, so Busy Bar Sign opens on any Mac
# without Open Anyway. Run it on your Mac, twice. Needs an Apple Developer
# Program membership, and its Account Holder to sign in.
#
# 1. Make the certificate request:
#      tools/make-developer-id.sh
#    It opens Apple's page. Choose "Developer ID Application", then "G2 Sub-CA"
#    if it asks, upload the .certSigningRequest file, and download the certificate.
# 2. Turn the certificate into the secrets GitHub signs with:
#      tools/make-developer-id.sh ~/Downloads/developerID_application.cer
#
# The private key is made here and only leaves this Mac as the secret you paste.
# The certificate runs out (Apple says after a year): do both again before it
# does, and replace the two DEVELOPER_ID_ secrets. Updates carry on, as macOS
# goes by the developer team, not the certificate.
set -euo pipefail
OPENSSL=/usr/bin/openssl                 # macOS's own (LibreSSL): a .p12 the keychain imports
DIR="$HOME/Busy Bar Sign Developer ID"
KEY="$DIR/key.pem"
CSR="$DIR/BusyBarSign.certSigningRequest"
umask 077

if [ $# -eq 0 ]; then
  mkdir -p "$DIR"
  if [ -e "$KEY" ]; then
    echo "Using the key already in “${DIR}”. To start again, delete that folder first."
  else
    "$OPENSSL" genrsa -out "$KEY" 2048 2>/dev/null
  fi
  "$OPENSSL" req -new -sha256 -key "$KEY" -subj "/CN=Busy Bar Sign Developer ID" -out "$CSR"
  open "$DIR"
  open "https://developer.apple.com/account/resources/certificates/add"
  cat <<DONE

On the page that's opened: Developer ID Application ▸ Continue ▸ G2 Sub-CA (if it
asks) ▸ Choose File ▸ BusyBarSign.certSigningRequest, in the folder that's opened
▸ Continue ▸ Download. Then run this again with what it downloaded:

  tools/make-developer-id.sh ~/Downloads/developerID_application.cer
DONE
  exit 0
fi

fail() { echo "make-developer-id.sh: $1" >&2; exit 1; }
CER="$1"
[ -f "$CER" ] || fail "there's no $CER"
[ -f "$KEY" ] || fail "there's no key in “${DIR}”: run this without a certificate first"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

"$OPENSSL" x509 -inform DER -in "$CER" -out "$WORK/cert.pem" 2>/dev/null || fail "$CER isn't a certificate as Apple gives them"
SUBJECT=$("$OPENSSL" x509 -in "$WORK/cert.pem" -noout -subject)
ISSUER=$("$OPENSSL" x509 -in "$WORK/cert.pem" -noout -issuer)
[[ "$SUBJECT" == *"Developer ID Application: "* ]] || fail "that isn't a Developer ID Application certificate: $SUBJECT"
grep -Eq 'OU ?= ?G2' <<< "$ISSUER" || fail "that's from Apple's old authority, which ends on 1 February 2027: make another, choosing G2 Sub-CA"
[ "$("$OPENSSL" x509 -in "$WORK/cert.pem" -noout -pubkey)" = "$("$OPENSSL" rsa -in "$KEY" -pubout 2>/dev/null)" ] \
  || fail "that certificate wasn't made from the request in “${DIR}”"

# Apple's own certificate above it goes in too, for a Mac that hasn't got it
curl -fsSL https://www.apple.com/certificateauthority/DeveloperIDG2CA.cer -o "$WORK/g2.cer"
"$OPENSSL" x509 -inform DER -in "$WORK/g2.cer" -out "$WORK/g2.pem"

PASS=$("$OPENSSL" rand -hex 16)
"$OPENSSL" pkcs12 -export -inkey "$KEY" -in "$WORK/cert.pem" -certfile "$WORK/g2.pem" -name "Busy Bar Sign Developer ID" \
  -out "$WORK/cert.p12" -passout "pass:$PASS"
base64 < "$WORK/cert.p12" | tr -d '\n' | pbcopy

cat <<DONE

$SUBJECT
$("$OPENSSL" x509 -in "$WORK/cert.pem" -noout -enddate | sed 's/notAfter=/Runs out: /')

The certificate is on the clipboard. On GitHub, woody438/busy-bar-sign ▸ Settings ▸
Secrets and variables ▸ Actions ▸ New repository secret:

  DEVELOPER_ID_P12         paste (⌘V)
  DEVELOPER_ID_PASSWORD    $PASS

Then a key for Apple's notary: appstoreconnect.apple.com ▸ Users and Access ▸
Integrations ▸ App Store Connect API ▸ Team Keys (not an individual key: Apple's
notary doesn't take those) ▸ Generate, with Developer access. It downloads once.

  NOTARY_KEY_P8            the file's text:  pbcopy < ~/Downloads/AuthKey_XXXXXXXXXX.p8
  NOTARY_KEY_ID            the key's ID, the XXXXXXXXXX in its name
  NOTARY_ISSUER_ID         the Issuer ID, above the list of keys

Once all five are there, the next build on main is signed with it and notarised:
Actions ▸ Build Mac app ▸ Run workflow. Then delete “${DIR}”: it has the private key.
DONE
