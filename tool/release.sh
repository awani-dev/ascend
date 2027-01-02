#!/usr/bin/env bash
# Builds the app, for all phones and a smaller one for each type of processor,
# and makes a draft of its release on GitHub, on Windows. Nobody
# sees the draft until you publish it there, which also sets the tag.
#
#   bash tool/release.sh <file with the release notes>
#
# Before it: raise the version in pubspec.yaml, and push main.
set -euo pipefail
# As Windows writes it, for gh.
notes=$(cygpath -am "$1")
cd "$(dirname "$0")/.."
. tool/build_apk.sh
stop() { echo "NOT RELEASED: $1"; exit 1; }

[ -s "$notes" ] || stop "the notes are empty."
[ -z "$(private_words < "$notes")" ] || stop "private words in the notes."
command -v gh > /dev/null || stop "install GitHub's gh first."
gh auth status > /dev/null 2>&1 || stop "sign in first: gh auth login"
git diff --quiet HEAD || stop "there are changes that are not committed."
git fetch -q --tags origin
commit=$(git rev-parse HEAD)
[ "$commit" = "$(git rev-parse origin/main)" ] || stop "this is not the main that is on GitHub."

read -r version build < <(sed -n 's/^version: *\([0-9.]*\)+\([0-9]*\).*/\1 \2/p' pubspec.yaml)
git rev-parse -q --verify "refs/tags/v$version" > /dev/null && stop "$version is released already."
gh release view "v$version" > /dev/null 2>&1 && stop "there is a draft of $version already."
# Android installs an update only if its build number is higher.
last=$(git tag -l 'v*' --sort=-v:refname | head -1)
if [ -n "$last" ]; then
  before=$(git show "$last:pubspec.yaml" | sed -n 's/^version: *[0-9.]*+\([0-9]*\).*/\1/p')
  [ "$build" -gt "$before" ] || stop "raise the build number above $before, which $last has."
fi

mkdir -p build/release
files=("build/release/ascend-$version.apk")
(build_apk -P publish=true)
cp "$apk" "${files[0]}"
# With the same build number, so that any of the files can replace another.
(build_apk -P publish=true --split-per-abi -P force-version-code-ignoring-abi=true)
for abi in arm64-v8a armeabi-v7a x86_64; do
  files+=("build/release/ascend-$version-$abi.apk")
  cp "build/app/outputs/flutter-apk/app-$abi-release.apk" "${files[-1]}"
done
gh release create "v$version" "${files[@]}" \
  --draft --target "$commit" --title "Ascend: Prayer Times $version" --notes-file "$notes"
