#!/usr/bin/env bash
# Builds the platform-independent parts of the app and checks them:
# LED-for-LED parity with the simulator, pixel alignment on common displays,
# frame time, the LEDs' orbit, the call detector's decisions on a scripted
# afternoon, the status rules, the mute and leave controls the keys read and
# press (Teams, Zoom, FaceTime, WhatsApp), the camera (the tally, CAMERA ON
# and OFF) and the Camera key's presses, the wall's hours, the away keys,
# the local web server's request handling, the screen saver's reading of it,
# and the Stream Deck plugin end to end.
#
#   Checks/run.sh                 # uses swiftc, node and npm from PATH
#   SWIFTC=/path/to/swiftc Checks/run.sh
set -euo pipefail
cd "$(dirname "$0")/.."
SWIFTC="${SWIFTC:-swiftc}"
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
B=Sources/Bar

echo "== parity with the simulator"
"$SWIFTC" -O $B/BarEngine.swift $B/PixelFonts.swift $B/FontData.swift Checks/parity/main.swift -o "$OUT/parity"
"$OUT/parity" "$OUT/swift.bin" >/dev/null
node simulator/tools/parity.js "$OUT/swift.bin" | tail -1

echo; echo "== geometry (and the LEDs' orbit)"
"$SWIFTC" -O $B/BarGeometry.swift Checks/geometry/main.swift -o "$OUT/geometry"
"$OUT/geometry" | tail -1

echo; echo "== frame time, and when the panel draws"
"$SWIFTC" -O $B/BarEngine.swift $B/PixelFonts.swift $B/FontData.swift $B/LEDRaster.swift $B/BarGeometry.swift \
  $B/PanelSchedule.swift Checks/raster/main.swift -o "$OUT/raster"
"$OUT/raster"

echo; echo "== call detection (runs a scripted 52 seconds in real time)"
LINK=()
if ! printf 'import Combine\n' | "$SWIFTC" -typecheck - >/dev/null 2>&1; then
  # no Combine here (Linux): build the two-name stand-in as a module
  "$SWIFTC" -parse-as-library -emit-library -emit-module -module-name Combine \
    Checks/detector/CombineStandIn.swift -o "$OUT/libCombine.so" -emit-module-path "$OUT/Combine.swiftmodule"
  LINK=(-I "$OUT" -L "$OUT" -lCombine)
  export LD_LIBRARY_PATH="$OUT${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
# (the ${LINK[@]+...} form: macOS's bash 3.2 treats an empty array as unset)
"$SWIFTC" ${LINK[@]+"${LINK[@]}"} Sources/CallDetector.swift Sources/StatusRules.swift Checks/detector/FakeProbes.swift Checks/detector/main.swift -o "$OUT/detector"
# the timeline only when it fails, so a failure shows when each change landed
if ! "$OUT/detector" >"$OUT/detector.log"; then cat "$OUT/detector.log"; exit 1; fi
tail -1 "$OUT/detector.log"

echo; echo "== status rules (calendar, mic, controls)"
node simulator/tools/rules-check.js
node simulator/tools/rules-cases.js "$OUT/rules.json" >/dev/null
"$SWIFTC" -O Sources/StatusRules.swift Checks/rules/main.swift -o "$OUT/rules"
"$OUT/rules" "$OUT/rules.json"

echo; echo "== mute and leave controls (what MuteDetector reads in the call apps, and what ends a call)"
"$SWIFTC" Sources/MuteLabels.swift Checks/mute/main.swift -o "$OUT/mute"
"$OUT/mute" | tail -1

echo; echo "== meeting keys (Teams and Zoom, scripted: their mute and leave controls, the post-call survey)"
M=Sources/Meeting
"$SWIFTC" $M/MeetingPatterns.swift $M/MeetingTree.swift $M/CameraLabels.swift $M/MeetingEngine.swift Checks/meeting/main.swift \
  -o "$OUT/meeting"
"$OUT/meeting" Checks/meeting/teams-ui.json

echo; echo "== call keys (FaceTime and WhatsApp, scripted: the button each key presses, and what it never presses)"
"$SWIFTC" $M/MeetingPatterns.swift $M/MeetingTree.swift $M/CameraLabels.swift $M/MeetingEngine.swift Sources/MuteLabels.swift \
  $M/CallAppKeys.swift Checks/callkeys/main.swift -o "$OUT/callkeys"
"$OUT/callkeys"

echo; echo "== camera key (Teams, Zoom, FaceTime, WhatsApp, Meet, scripted: the camera control each presses, and what it never presses)"
"$SWIFTC" $M/MeetingPatterns.swift $M/MeetingTree.swift $M/CameraLabels.swift $M/MeetingEngine.swift Sources/MuteLabels.swift \
  $M/CallAppKeys.swift $M/CameraKey.swift Checks/camerakey/main.swift -o "$OUT/camerakey"
"$OUT/camerakey"

echo; echo "== the camera (the tally, and CAMERA ON and OFF announced mid-call, never as you hang up)"
"$SWIFTC" Sources/CameraFollower.swift Checks/camera/main.swift -o "$OUT/camera"
"$OUT/camera"

echo; echo "== updates (which GitHub release is newer)"
"$SWIFTC" Sources/UpdateCheck.swift Checks/update/main.swift -o "$OUT/update"
"$OUT/update"

echo; echo "== the wall's hours (dark out of hours)"
"$SWIFTC" Sources/WallHours.swift Checks/hours/main.swift -o "$OUT/hours"
"$OUT/hours"

echo; echo "== away keys (Nearby, Lunch, Back In)"
"$SWIFTC" Sources/AwayState.swift Checks/away/main.swift -o "$OUT/away"
"$OUT/away"

echo; echo "== local API (what the Stream Deck plugin and the screen saver talk to)"
"$SWIFTC" Sources/LocalAPI.swift Checks/http/main.swift -o "$OUT/http"
"$OUT/http"

echo; echo "== screen saver (how it reads the app's answers)"
"$SWIFTC" Sources/LocalAPI.swift Saver/SaverStatus.swift Checks/saver/main.swift -o "$OUT/saver"
"$OUT/saver"

echo; echo "== Stream Deck plugin (key drawing, and a fake Stream Deck and app)"
(cd streamdeck && npm ci --silent && npm test)

echo; echo "all checks passed"
