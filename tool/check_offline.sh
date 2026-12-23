#!/usr/bin/env bash
# Fails if app code or the release manifest could reach the network.
#
#   bash tool/check_offline.sh [merged-release-AndroidManifest.xml]
#
# Pass the merged manifest from a release build to check what really ships,
# including permissions added by dependencies.
set -euo pipefail
cd "$(dirname "$0")/.."

failed=0
report() {
  echo "NOT OFFLINE: $1"
  echo "$2"
  failed=1
}

# Dart: networking imports, clients and sockets.
dart_pattern="package:(http|dio|web_socket[a-z_]*|google_fonts|firebase[a-z_]*|sentry[a-z_]*)/|HttpClient|(Raw|Secure|Web|Server|Datagram)*Socket\b|NetworkImage|Image\.network"
if hits=$(grep -rnE "$dart_pattern" lib packages/ascend_native/lib --include='*.dart'); then
  report "networking in Dart code" "$hits"
fi

# Kotlin and Swift: sockets, HTTP and web views.
native_pattern="java\.net\.|HttpURLConnection|okhttp|\bSocket\(|WebView|URLSession|NWConnection|CFSocket"
if hits=$(grep -rnE "$native_pattern" \
  packages/ascend_native/android/src packages/ascend_native/ios \
  android/app/src/main ios/Runner ios/AscendWidget \
  --include='*.kt' --include='*.java' --include='*.swift'); then
  report "networking in native code" "$hits"
fi

# Direct dependencies.
if hits=$(grep -nE '^  (http|dio|web_socket_channel|google_fonts|firebase_[a-z_]+|sentry[a-z_]*):' \
  pubspec.yaml packages/ascend_native/pubspec.yaml); then
  report "networking dependency" "$hits"
fi

# Release manifests. A tools:node="remove" line strips the permission.
manifests=(android/app/src/main/AndroidManifest.xml
  packages/ascend_native/android/src/main/AndroidManifest.xml)
[ -f android/app/src/release/AndroidManifest.xml ] &&
  manifests+=(android/app/src/release/AndroidManifest.xml)
[ $# -gt 0 ] && manifests+=("$1")
for manifest in "${manifests[@]}"; do
  if [ ! -f "$manifest" ]; then
    report "manifest missing" "$manifest"
  elif hits=$(grep -n 'android.permission.INTERNET' "$manifest" |
    grep -v 'tools:node="remove"'); then
    report "INTERNET permission in $manifest" "$hits"
  fi
done

[ "$failed" -eq 0 ] && echo "Offline check passed (${#manifests[@]} manifests)."
exit "$failed"
