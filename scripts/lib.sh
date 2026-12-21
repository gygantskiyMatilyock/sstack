# shellcheck shell=bash
# Shared by install.sh and scripts/upstream.sh. Source it; do not run it.
# Expects ROOT to be the repository root.

# read_pin <name> prints "<url> <sha>" for one line of upstream.lock.
read_pin() {
  awk -v name="$1" '$1 == name { print $2, $3 }' "$ROOT/upstream.lock"
}

# fetch_pinned <url> <sha> <dir> leaves <dir> checked out at exactly <sha>.
# It does nothing when <dir> is already there.
fetch_pinned() {
  local url="$1" sha="$2" dir="$3"
  if [ "$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)" = "$sha" ]; then
    return 0
  fi
  mkdir -p "$dir"
  git -C "$dir" init -q
  git -C "$dir" fetch -q --depth 1 "$url" "$sha"
  git -C "$dir" checkout -q -f --detach FETCH_HEAD
}
