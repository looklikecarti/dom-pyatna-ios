#!/usr/bin/env sh
set -eu

OUTPUT=""
SOURCE="$(pwd)"
APP_GROUP="group.com.looklikecarti.kruglykrug"
APP_NAME="KruglyKrug"
EXT_NAME="KruglyKrugWidget"

while [ $# -gt 0 ]; do
  case "$1" in
    --output)
      OUTPUT="$2"
      shift 2
      ;;
    --source)
      SOURCE="$2"
      shift 2
      ;;
    *)
      echo "usage: $0 --output <dir> [--source <dir>]" >&2
      exit 1
      ;;
  esac
done

if [ -z "$OUTPUT" ]; then
  echo "error: --output is required" >&2
  exit 1
fi

ROOT=$(cd "$SOURCE" && pwd)
mkdir -p "$OUTPUT"
OUTPUT=$(cd "$OUTPUT" && pwd)

PROJECT="$ROOT/$APP_NAME.xcodeproj"
if [ ! -d "$PROJECT" ]; then
  if ! command -v xcodegen >/dev/null 2>&1; then
    echo "error: xcodegen is required to generate $PROJECT" >&2
    exit 1
  fi
  (cd "$ROOT" && xcodegen generate)
fi

[ -d "$PROJECT" ] || { echo "error: missing $PROJECT" >&2; exit 1; }

WORK=$(mktemp -d "${TMPDIR:-/tmp}/kruglykrug-ipa.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

echo "Archiving $APP_NAME (unsigned Release, generic/platform=iOS)..."
xcodebuild archive \
  -project "$PROJECT" \
  -scheme "$APP_NAME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$WORK/$APP_NAME.xcarchive" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY= \
  DEVELOPMENT_TEAM=

APP="$WORK/$APP_NAME.xcarchive/Products/Applications/$APP_NAME.app"
[ -d "$APP" ] || { echo "error: archive has no $APP_NAME.app" >&2; exit 1; }
[ -d "$APP/PlugIns/$EXT_NAME.appex" ] || { echo "error: app is missing PlugIns/$EXT_NAME.appex" >&2; exit 1; }

if find "$APP" -name embedded.mobileprovision | grep -q .; then
  echo "error: archive contains an embedded provisioning profile" >&2
  exit 1
fi

# Ad-hoc sign extension(s) first, then the host app, recording the shared App Group.
# Sideloadly / AltStore / SideStore replace this signature with the user's Apple ID profile.
printf '%s\n' \
  '<?xml version="1.0" encoding="UTF-8"?>' \
  '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
  '<plist version="1.0"><dict>' \
  '<key>com.apple.security.application-groups</key>' \
  "<array><string>$APP_GROUP</string></array>" \
  '</dict></plist>' > "$WORK/entitlements.plist"

for bundle in "$APP"/PlugIns/*.appex "$APP"; do
  codesign --force --sign - --timestamp=none --generate-entitlement-der \
    --entitlements "$WORK/entitlements.plist" "$bundle"
  codesign -d --entitlements - --xml "$bundle" 2>/dev/null | grep -q "$APP_GROUP" || {
    echo "error: $bundle does not record App Group $APP_GROUP" >&2
    exit 1
  }
  codesign -dv "$bundle" 2>&1 | grep -q 'Signature=adhoc' || {
    echo "error: $bundle signature is not ad-hoc" >&2
    exit 1
  }
done

mkdir -p "$WORK/ipa/Payload"
cp -R "$APP" "$WORK/ipa/Payload/"
IPA_NAME="$APP_NAME-unsigned.ipa"
rm -f "$OUTPUT/$IPA_NAME" "$OUTPUT/$IPA_NAME.sha256"
(cd "$WORK/ipa" && ditto -c -k --sequesterRsrc --keepParent Payload "$OUTPUT/$IPA_NAME")
(cd "$OUTPUT" && shasum -a 256 "$IPA_NAME" > "$IPA_NAME.sha256")

echo "Built $OUTPUT/$IPA_NAME"
ls -la "$APP/PlugIns"
cat "$OUTPUT/$IPA_NAME.sha256"
