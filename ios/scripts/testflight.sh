#!/bin/sh
# Archive Apex Mapper and upload it to TestFlight.
#
#   ASC_KEY_ID=XXXXXXXXXX ASC_ISSUER_ID=xxxxxxxx-xxxx-... ios/scripts/testflight.sh
#
# The key file is read from ~/.appstoreconnect/private_keys/AuthKey_<ASC_KEY_ID>.p8
# unless ASC_KEY_PATH says otherwise. The build number defaults to the commit
# count, so every commit on main gets a higher number than the one before it.
# Uploads are refused from commits that are not on origin/main, because a
# branch's higher commit count would block later main builds; set
# APEX_ALLOW_OFF_MAIN=1 to upload anyway.
# Set APEX_ARCHIVE_ONLY=1 to stop after the archive, with no upload and no key.
set -eu

# Xcode's export step runs /usr/bin/rsync, which starts a second rsync found
# through PATH. A Homebrew rsync there rejects Apple's --extended-attributes
# flag and the export stops with "exportArchive Copy failed", so the system
# tools go first.
PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
export PATH

cd "$(dirname "$0")/.."

BUILD_NUMBER="${BUILD_NUMBER:-$(git rev-list --count HEAD)}"
OUT="${APEX_RELEASE_DIR:-build/release}"
ARCHIVE="$OUT/ApexMapper.xcarchive"

if [ -z "${APEX_ARCHIVE_ONLY:-}" ]; then
  : "${ASC_KEY_ID:?Set ASC_KEY_ID to the App Store Connect API key ID}"
  : "${ASC_ISSUER_ID:?Set ASC_ISSUER_ID to the App Store Connect issuer ID}"
  KEY_PATH="${ASC_KEY_PATH:-$HOME/.appstoreconnect/private_keys/AuthKey_$ASC_KEY_ID.p8}"
  [ -f "$KEY_PATH" ] || { echo "No API key at $KEY_PATH" >&2; exit 1; }
  if [ -n "$(git status --porcelain -- .)" ]; then
    echo "ios/ has uncommitted changes; commit them so the build matches a commit." >&2
    exit 1
  fi
  if [ -z "${APEX_ALLOW_OFF_MAIN:-}" ]; then
    git fetch --quiet origin main || echo "Could not fetch origin/main; using the local copy." >&2
    if ! git merge-base --is-ancestor HEAD origin/main; then
      echo "HEAD is not on origin/main. Build numbers come from the commit count, so" >&2
      echo "upload from main, or set APEX_ALLOW_OFF_MAIN=1 to upload anyway." >&2
      exit 1
    fi
  fi
fi

rm -rf "$ARCHIVE" "$OUT/export"
mkdir -p "$OUT"
xcodegen generate

echo "Archiving build $BUILD_NUMBER from $(git rev-parse --short HEAD)"
xcodebuild archive \
  -project ApexMapper.xcodeproj \
  -scheme ApexMapper \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" \
  -derivedDataPath "$OUT/DerivedData" \
  -allowProvisioningUpdates \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER"

if [ -n "${APEX_ARCHIVE_ONLY:-}" ]; then
  echo "Archive is at $ARCHIVE"
  exit 0
fi

xcodebuild -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportPath "$OUT/export" \
  -exportOptionsPlist scripts/ExportOptions.plist \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEY_PATH" \
  -authenticationKeyID "$ASC_KEY_ID" \
  -authenticationKeyIssuerID "$ASC_ISSUER_ID"

echo "Uploaded build $BUILD_NUMBER. It appears in TestFlight once Apple finishes processing."
