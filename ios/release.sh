#!/bin/bash
# Checks, tests, numbers and uploads both apps, so neither falls behind. About 15 minutes.
#
#   ./release.sh            The next version (1.1 becomes 1.2), uploaded to TestFlight for both apps.
#   ./release.sh 2.0        The same, with the version you choose. A fix for a version Apple turned down keeps its number.
#   ./release.sh practice   Everything except uploading, committing and pushing.
#   ./release.sh upload     Try again, if only the upload failed.
#   ./release.sh key        Once: save an App Store Connect key, so uploads don't depend on Xcode's sign-in.
#
# Then submit Hello Pip in App Store Connect. Never submit Summer's Safari: it has the YouTube videos.
set -eo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
OUT=build/release
APPS="SummersSafari HelloPip"
say() { printf '\n== %s\n' "$*"; }
stop() { echo "STOPPED: $*"; exit 1; }
value() { sed -nE "s/^    $1: \"(.*)\"/\1/p" project.yml; }
# The key stays in the home folder, outside the project, and is only used if it's there.
KEYS=~/.appstoreconnect
KEY=(); [ -f $KEYS/upload.txt ] && read -r id issuer <$KEYS/upload.txt && KEY=(-authenticationKeyPath "$KEYS/private_keys/AuthKey_$id.p8" -authenticationKeyID "$id" -authenticationKeyIssuerID "$issuer")
app() { echo "$OUT/$1.xcarchive/Products/Applications/$1.app"; }

upload() {
  python3 store/check-apps.py "$(app SummersSafari)" "$(app HelloPip)"
  for a in $APPS; do
    [ -f "$OUT/$a.uploaded" ] && continue
    say "Uploading $a"
    printf '%s' '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>destination</key><string>upload</string><key>signingStyle</key><string>automatic</string></dict></plist>' >$OUT/upload.plist
    xcodebuild -exportArchive -archivePath "$OUT/$a.xcarchive" -exportOptionsPlist $OUT/upload.plist -exportPath "$OUT/$a" -allowProvisioningUpdates "${KEY[@]}" >"$OUT/$a-upload.log" 2>&1 \
      || { grep -E "error:" "$OUT/$a-upload.log" | cut -c1-300; stop "$a didn't upload. When it's fixed, run ./release.sh upload"; }
    touch "$OUT/$a.uploaded"; echo "$a is uploaded."
  done
  say "Saving the version number"
  git add project.yml
  git diff --cached --quiet || git commit -qm "Release $(value MARKETING_VERSION) ($(value CURRENT_PROJECT_VERSION)) of both apps" -- project.yml
  git push -q
  say "Done: $(value MARKETING_VERSION), build $(value CURRENT_PROJECT_VERSION). Both apps are on their way to TestFlight. Submit Hello Pip in App Store Connect."
}

if [ "$1" = key ]; then
  file=$(ls -t ~/Downloads/AuthKey_*.p8 2>/dev/null | head -1); [ -n "$file" ] || stop "there's no AuthKey file in Downloads yet"
  id=$(basename "$file" .p8); id=${id#AuthKey_}
  read -rp "Paste the Issuer ID from the same page, then press Return: " issuer
  [[ "$issuer" =~ ^[0-9a-fA-F-]{36}$ ]] || stop "that doesn't look like an Issuer ID"
  mkdir -p $KEYS/private_keys; chmod 700 $KEYS $KEYS/private_keys
  mv "$file" $KEYS/private_keys/; echo "$id $issuer" >$KEYS/upload.txt; chmod 600 $KEYS/upload.txt $KEYS/private_keys/*.p8
  echo "Saved. Uploads will use this key from now on."; exit
fi
[ "$1" = upload ] && { [ -d "$(app HelloPip)" ] || stop "there's nothing to upload yet"; upload; exit; }
case "$1" in ""|practice|[0-9]*.[0-9]*) ;; *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;; esac

say "Getting ready"
[ -f Signing.local.xcconfig ] || stop "Signing.local.xcconfig is missing"
if [ "$1" != practice ]; then
  [ -z "$(git status --porcelain)" ] || stop "some changes aren't committed yet"
  git fetch -q; [ "$(git rev-parse HEAD)" = "$(git rev-parse '@{u}')" ] || stop "this copy and GitHub don't match; push or pull first"
fi
old=$(value MARKETING_VERSION); build=$(($(value CURRENT_PROJECT_VERSION) + 1))
new=$1; { [ -z "$new" ] || [ "$new" = practice ]; } && new=${old%.*}.$((${old##*.} + 1))
rm -rf $OUT; mkdir -p $OUT; cp project.yml $OUT/project.yml
# Until the upload starts, stopping puts the old number back.
trap 'cp $OUT/project.yml project.yml; /opt/homebrew/bin/xcodegen generate -q' EXIT
sed -i '' -E "s/^(    MARKETING_VERSION: ).*/\1\"$new\"/; s/^(    CURRENT_PROJECT_VERSION: ).*/\1\"$build\"/" project.yml
/opt/homebrew/bin/xcodegen generate -q
echo "Version $old is now $new, build $build."

for a in $APPS; do
  say "Building $a"
  xcodebuild archive -project SummersSafari.xcodeproj -scheme $a -configuration Release -destination 'generic/platform=iOS' -archivePath "$OUT/$a.xcarchive" -allowProvisioningUpdates "${KEY[@]}" >"$OUT/$a.log" 2>&1 \
    || { grep -E "error:" "$OUT/$a.log" | cut -c1-300; stop "$a didn't build"; }
done
say "Comparing the two apps"
python3 store/check-apps.py "$(app SummersSafari)" "$(app HelloPip)"
say "Checking every lesson in both apps"
./test.sh check
say "Playing Hello Pip"
SCHEME=HelloPip ./test.sh games Home WholeLesson NewestLesson EverySubject Stories
say "Playing every kind of game"
./test.sh games

[ "$1" = practice ] && { say "Practice finished. Everything passed, and nothing was uploaded."; exit; }
trap - EXIT
upload
