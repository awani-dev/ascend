#!/usr/bin/env bash
# Builds a release and installs it on the one connected phone, on Windows. The
# data of the app stays. It waits while the app is open on the phone.
#
#   bash tool/phone.sh
set -euo pipefail
cd "$(dirname "$0")/.."
. tool/private_words.sh
apk=build/app/outputs/flutter-apk/app-release.apk

phones=$(adb devices | tr -d '\r' | awk '$2 == "device" {print $1}')
[ "$(echo "$phones" | grep -c .)" = 1 ] || { echo "Connect one phone: adb devices"; exit 1; }

# A drive of its own keeps the folders of this computer out of the app.
export MSYS_NO_PATHCONV=1
subst R: "$(cygpath -w "$PWD/..")"
trap 'cd /; subst R: /D' EXIT
here=$PWD
cd "/r/$(basename "$here")"
flutter build apk --release --target-platform android-arm64 -P kotlin.incremental=false | tail -1
cd "$here"

bash tool/check_offline.sh build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml
# The tar of Windows reads packages, the one of Git does not.
found=$("$(cygpath "$SYSTEMROOT")/System32/tar.exe" -xOf "$apk" | private_words)
[ -z "$found" ] || { echo "NOT INSTALLED, private words:"; echo "$found"; exit 1; }

for _ in $(seq 60); do
  adb -s "$phones" shell dumpsys activity activities | grep -m1 ResumedActivity | grep -q ' app\.ascend/' || {
    adb -s "$phones" install -r "$apk"
    exit
  }
  sleep 5
done
echo "NOT INSTALLED, the app is open on the phone."
exit 1
