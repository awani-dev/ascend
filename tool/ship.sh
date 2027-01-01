#!/usr/bin/env bash
# Commits what is staged, if it passes all checks on its own.
#
#   git add <files> && bash tool/ship.sh <file with the message>
#
# It tests a copy of what is staged, so files that were forgotten show up.
set -euo pipefail
message=$(realpath "$1")
cd "$(dirname "$0")/.."
. tool/private_words.sh

git diff --cached --quiet && { echo "Nothing is staged."; exit 1; }
found=$( (git diff --cached; cat "$message") | grep -a '^[^-]' | private_words)
[ -z "$found" ] || { echo "NOT COMMITTED, private words:"; echo "$found"; exit 1; }

tree=$(git write-tree)
copy="${TMPDIR:-/tmp}/ascend-checked"
mkdir -p "$copy"
rm -rf "${copy:?}"/{lib,test,tool,packages,assets}
git checkout-index -a -f --prefix="$copy/"
(
  cd "$copy"
  flutter pub get --offline > /dev/null
  {
    dart format --output=none --set-exit-if-changed lib test tool &&
      flutter analyze --no-pub lib test tool packages/ascend_native/lib
  } > checks.txt 2>&1 || {
    tail -12 checks.txt
    echo "NOT COMMITTED, see $copy/checks.txt"
    exit 1
  }
  flutter test --no-pub > tests.txt 2>&1 || {
    grep -aE '\[E\]' tests.txt | sort -u | head -20
    echo "NOT COMMITTED, see $copy/tests.txt"
    exit 1
  }
  tail -1 tests.txt
)
[ "$(git write-tree)" = "$tree" ] || { echo "NOT COMMITTED, other files were staged meanwhile."; exit 1; }
git -c user.name=Ascend -c user.email=ascend@localhost commit -q -F "$message"
git log --oneline -1
