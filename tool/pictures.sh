#!/usr/bin/env bash
# Draws pages as they look on a phone, all in build/pictures.png.
#
#   bash tool/pictures.sh [page ...]        such as: home alarms prayer/dhuhr
#   LANGS="en ar" LOOK="dark 1.6 18" bash tool/pictures.sh home
#
# LOOK is the theme, the size of the text and the hour. HEIGHT shows more of a
# page than fits on a phone. Shadows are drawn as
# black lines, as in every test.
set -euo pipefail
cd "$(dirname "$0")/.."
export PAGES="${*:-home alarms settings}" LANGS="${LANGS:-en}" LOOK="${LOOK:-light 1 13}"
export HEIGHT="${HEIGHT:-831}"
flutter test --no-pub tool/pictures.dart
echo build/pictures.png
