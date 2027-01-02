# Sourced by the other scripts. Builds a release in $apk, with the options given
# to it, and stops if that could go online or holds private words. With
# --split-per-abi the files are app-<processor>-release.apk beside it.
. tool/private_words.sh
apk=build/app/outputs/flutter-apk/app-release.apk

build_apk() {
  # A drive of its own keeps the folders of this computer out of the app.
  export MSYS_NO_PATHCONV=1
  subst R: "$(cygpath -w "$PWD/..")"
  trap 'cd /; subst R: /D' EXIT
  local here=$PWD found file manifests
  # What is left of an earlier build must not pass for this one.
  rm -f build/app/outputs/flutter-apk/app*-release.apk
  cd "/r/$(basename "$here")"
  flutter build apk --release -P kotlin.incremental=false "$@" | tail -1
  cd "$here"

  manifests=$(find build/app/intermediates/merged_manifests/release/processReleaseManifest -name AndroidManifest.xml)
  [ -n "$manifests" ] || { echo "STOPPED, no manifest to check."; exit 1; }
  # shellcheck disable=SC2086
  bash tool/check_offline.sh $manifests
  # The tar of Windows reads packages, the one of Git does not.
  for file in build/app/outputs/flutter-apk/app*-release.apk; do
    found=$("$(cygpath "$SYSTEMROOT")/System32/tar.exe" -xOf "$file" | private_words)
    [ -z "$found" ] || { echo "STOPPED, private words in $file:"; echo "$found"; exit 1; }
  done
}
