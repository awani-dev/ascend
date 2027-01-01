#!/usr/bin/env bash
# Builds a release and installs it on the one connected phone, on Windows. The
# data of the app stays. It waits while the app is open on the phone.
#
#   bash tool/phone.sh
set -euo pipefail
cd "$(dirname "$0")/.."
. tool/build_apk.sh

phones=$(adb devices | tr -d '\r' | awk '$2 == "device" {print $1}')
[ "$(echo "$phones" | grep -c .)" = 1 ] || { echo "Connect one phone: adb devices"; exit 1; }

build_apk --target-platform android-arm64

for _ in $(seq 60); do
  adb -s "$phones" shell dumpsys activity activities | grep -m1 ResumedActivity | grep -q ' app\.ascend/' || {
    adb -s "$phones" install -r "$apk"
    exit
  }
  sleep 5
done
echo "NOT INSTALLED, the app is open on the phone."
exit 1
