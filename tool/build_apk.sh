# Sourced by the other scripts. Builds a release in $apk, with the options given
# to it, and stops if that could go online or holds private words.
. tool/private_words.sh
apk=build/app/outputs/flutter-apk/app-release.apk

build_apk() {
  # A drive of its own keeps the folders of this computer out of the app.
  export MSYS_NO_PATHCONV=1
  subst R: "$(cygpath -w "$PWD/..")"
  trap 'cd /; subst R: /D' EXIT
  local here=$PWD found
  cd "/r/$(basename "$here")"
  flutter build apk --release -P kotlin.incremental=false "$@" | tail -1
  cd "$here"

  bash tool/check_offline.sh build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml
  # The tar of Windows reads packages, the one of Git does not.
  found=$("$(cygpath "$SYSTEMROOT")/System32/tar.exe" -xOf "$apk" | private_words)
  [ -z "$found" ] || { echo "STOPPED, private words in the app:"; echo "$found"; exit 1; }
}
