# Sourced by the other scripts. Prints what must never be published and is in
# the standard input. The words are in .git/private-words, one on each line,
# which stays on this computer.
private_words() {
  local words
  words="$(git rev-parse --git-dir)/private-words"
  if [ ! -s "$words" ]; then
    echo "no .git/private-words, so nothing was looked for" >&2
    return 0
  fi
  LC_ALL=C grep -aoiFf "$words" | sort | uniq -c || true
}
