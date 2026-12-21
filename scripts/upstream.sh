#!/usr/bin/env bash
# Maintainer tool for the pinned upstreams in upstream.lock.
#
#   scripts/upstream.sh fetch        check out every pin under .upstream/<name>
#   scripts/upstream.sh drift        show what changed upstream since each pin
#   scripts/upstream.sh principles   rebuild skills/principles from the pstack pin
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
. "$ROOT/scripts/lib.sh"

# The upstream paths S stack takes skills from. Drift outside them is ignored.
paths_for() {
  case "$1" in
    emil)   echo "skills" ;;
    tstack) echo "skills" ;;
    pstack) echo "pstack/skills cursor-team-kit/skills/deslop" ;;
  esac
}

names() { awk '!/^#/ && NF == 3 { print $1 }' "$ROOT/upstream.lock"; }

fetch_all() {
  local name url sha
  for name in $(names); do
    read -r url sha <<<"$(read_pin "$name")"
    fetch_pinned "$url" "$sha" "$ROOT/.upstream/$name"
    echo "$name at ${sha:0:12}"
  done
}

drift() {
  local name url sha dir head
  for name in $(names); do
    read -r url sha <<<"$(read_pin "$name")"
    dir="$ROOT/.upstream/$name"
    fetch_pinned "$url" "$sha" "$dir"
    git -C "$dir" fetch -q --depth 1 "$url" HEAD
    head="$(git -C "$dir" rev-parse FETCH_HEAD)"
    if [ "$head" = "$sha" ]; then
      echo "== $name: pin is current (${sha:0:12})"
      continue
    fi
    echo "== $name: ${sha:0:12} -> ${head:0:12}"
    # shellcheck disable=SC2046
    git -C "$dir" diff --stat "$sha" "$head" -- $(paths_for "$name") || true
    echo "   full diff: git -C .upstream/$name diff $sha $head -- $(paths_for "$name")"
  done
}

case "${1:-}" in
  fetch) fetch_all ;;
  drift) drift ;;
  principles)
    read -r url sha <<<"$(read_pin pstack)"
    fetch_pinned "$url" "$sha" "$ROOT/.upstream/pstack"
    python3 "$ROOT/scripts/gen-principles.py" "$ROOT/.upstream/pstack/pstack/skills" "$ROOT/skills/principles"
    ;;
  *)
    sed -n '2,6p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 2
    ;;
esac
