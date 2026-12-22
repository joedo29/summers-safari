#!/bin/bash
# Checks for the iPhone app, from fastest to slowest. Needs Xcode and an "iPhone 17e" simulator.
#
#   ./test.sh check              Every lesson: pictures, sounds, Pip's voice, games and shuffling. About a minute.
#   ./test.sh pictures 14 23     A screenshot of every game in lessons 14 to 23 (counting from 0), in build/pictures.
#   ./test.sh games              Plays one game of every kind, a whole lesson and the newest lesson, on six simulators at once. About 7 minutes.
#   ./test.sh games Tapping      Just one group (Drawing, Dragging, Tapping, Choosing, WholeLesson, NewestLesson, Home),
#   ./test.sh games Tapping/testHatch   or just one game.
#
# To play the games on an iPad: MODEL="iPad Air 11-inch (M4)" WORKERS=4 ./test.sh games
#
# Adding lessons only adds words and pictures, so `check` and `pictures` for the new lessons are
# enough, plus `games NewestLesson`. Run all of `games` after changing how a kind of game works.
set -eo pipefail
cd "$(dirname "$0")"
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
APP=com.joedo29.summerssafari
MODEL=${MODEL:-iPhone 17e}

# The simulator, by name; extra ones for pictures are made once and kept.
sim() {
  local u; u=$(xcrun simctl list devices available | grep -F "    $1 (" | head -1 | grep -oE '[0-9A-F-]{36}')
  [ -n "$u" ] || u=$(xcrun simctl create "$1" "$MODEL" 2>/dev/null)
  xcrun simctl bootstatus "$u" -b >/dev/null
  echo "$u"
}
build() {
  [ -d SummersSafari.xcodeproj ] || /opt/homebrew/bin/xcodegen generate >/dev/null
  xcodebuild -project SummersSafari.xcodeproj -scheme SummersSafari -destination "generic/platform=iOS Simulator" \
    -derivedDataPath build ARCHS=arm64 build 2>&1 | grep -E " error:|BUILD FAILED" && exit 1 || true
}
APPDIR=build/Build/Products/Debug-iphonesimulator/SummersSafari.app

case "$1" in
check)
  build; U=$(sim "$MODEL"); xcrun simctl install "$U" $APPDIR
  out=$(mktemp)
  xcrun simctl launch --console-pty --terminate-running-process "$U" $APP -check YES >"$out" 2>&1 &
  for _ in $(seq 60); do grep -q "CHECK problems" "$out" && break; sleep 1; done
  kill $! 2>/dev/null || true
  grep CHECK "$out" | sed 's/^CHECK //'
  grep -q "CHECK problems: none" "$out"
  ;;
pictures)
  build; from=${2:-0}; to=${3:-$from}; mkdir -p build/pictures
  # Four simulators take a lesson each in turn.
  for n in 1 2 3 4; do (
    U=$(sim "$MODEL pictures $n"); xcrun simctl install "$U" $APPDIR
    for l in $(seq $((from + n - 1)) 4 "$to"); do for g in 0 1 2 3 4 5 6 7; do
      xcrun simctl launch --terminate-running-process "$U" $APP -lesson "$l" -game "$g" >/dev/null; sleep 6
      xcrun simctl io "$U" screenshot "build/pictures/$(printf %02d "$l")_$g.png" >/dev/null 2>&1
    done; done
    xcrun simctl shutdown "$U"
  ) & done; wait
  echo "$(ls build/pictures | wc -l | tr -d ' ') screenshots in ios/build/pictures"
  ;;
games)
  only=(); [ -n "$2" ] && only=(-only-testing:"PlayTests/$2")
  U=$(sim "$MODEL"); log=build/games.log
  # caffeinate: a Mac that sleeps makes the games time out.
  caffeinate -is xcodebuild test -project SummersSafari.xcodeproj -scheme SummersSafari -destination "id=$U" -derivedDataPath build \
    -parallel-testing-enabled YES -parallel-testing-worker-count ${WORKERS:-6} "${only[@]}" >$log 2>&1 || true
  # Simulators write at the same time, so a result can start mid-line.
  count() { grep -oE "case '[A-Za-z]+\.test[A-Za-z]+\(\)' $1" $log | sort -u | wc -l | tr -d ' '; }
  grep -oE "case '[A-Za-z]+\.test[A-Za-z]+\(\)' failed.*| error: .*" $log | grep -v "xcrun: error" | sed -E "s/ on 'Clone.*\(/ (/" | sort -u || true
  echo "$(count passed) passed, $(count failed) failed. The full log is ios/$log"
  [ "$(count failed)" = 0 ] && ! grep -qE "BUILD FAILED|TEST FAILED" $log
  ;;
*) sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
