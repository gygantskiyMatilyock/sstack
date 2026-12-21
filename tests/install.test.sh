#!/usr/bin/env bash
# Runs install.sh against a throwaway home folder and checks what it did.
#
#   tests/install.test.sh              offline: S stack's own skills only
#   SSTACK_TEST_NETWORK=1 tests/...    also fetches Emil Kowalski's skills
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export HOME="$TMP/home"
unset XDG_DATA_HOME SSTACK_SKILLS_DIR SSTACK_CLAUDE_HOME SSTACK_DATA_DIR
SKILLS="$HOME/.agents/skills"
CLAUDE="$HOME/.claude/skills"
BACKUPS="$HOME/.local/share/sstack/backup"
mkdir -p "$SKILLS" "$CLAUDE"

FAILED=0
check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "ok    $label"
  else
    echo "FAIL  $label"
    FAILED=1
  fi
}
count() { find "$1" -mindepth 1 -maxdepth 1 "${@:2}" | wc -l | tr -d ' '; }
own_count="$(count "$ROOT/skills" -type d)"

# A skill somebody else installed, a different skill with one of our names,
# and a plain folder in Claude's skills where our link has to go.
mkdir -p "$SKILLS/someone-elses" "$SKILLS/council" "$CLAUDE/file-pr"
echo "theirs" >"$SKILLS/someone-elses/SKILL.md"
echo "old council" >"$SKILLS/council/SKILL.md"
echo "old file-pr" >"$CLAUDE/file-pr/SKILL.md"

"$ROOT/install.sh" --no-emil --dry-run >"$TMP/dry.log"
check "dry run leaves the skills folder alone" test "$(count "$SKILLS" -type d)" = 2
check "dry run writes no manifest" test ! -e "$SKILLS/.sstack-manifest"
check "dry run moves nothing to backup" test ! -e "$BACKUPS"

"$ROOT/install.sh" --no-emil >"$TMP/install.log"
check "every own skill is installed" test "$(count "$SKILLS" -type d)" = "$((own_count + 1))"
check "installed copy matches the repo" diff -rq "$ROOT/skills/sstack" "$SKILLS/sstack"
check "pr-wait stays executable" test -x "$SKILLS/babysit-pr/scripts/pr-wait"
check "the other skill is untouched" grep -qx theirs "$SKILLS/someone-elses/SKILL.md"
check "the old council went to backup" grep -rqx "old council" "$BACKUPS"
check "the old Claude folder went to backup" grep -rqx "old file-pr" "$BACKUPS"
check "Claude links resolve" test -f "$CLAUDE/full-send/SKILL.md"
check "Claude links are relative" test "$(readlink "$CLAUDE/full-send")" = "../../.agents/skills/full-send"
check "Claude gets one link per skill" test "$(count "$CLAUDE" -type l)" = "$own_count"
check "doctor finds every skill" sh -c "'$ROOT/install.sh' doctor | grep -q '^ok    $own_count skills installed'"

backups_before="$(count "$BACKUPS")"
"$ROOT/install.sh" --no-emil >"$TMP/again.log"
check "a second run changes nothing" grep -q "added 0, unchanged $own_count, replaced 0" "$TMP/again.log"
check "a second run makes no backup" test "$(count "$BACKUPS")" = "$backups_before"

echo "edited by the user" >>"$SKILLS/unslop/SKILL.md"
sleep 1
"$ROOT/install.sh" --no-emil >"$TMP/edited.log"
check "an edited skill is replaced" diff -rq "$ROOT/skills/unslop" "$SKILLS/unslop"
check "the edit is kept in backup" grep -rq "edited by the user" "$BACKUPS"

# A skill that an earlier version shipped and this one does not.
mkdir -p "$SKILLS/retired-skill"
echo "retired" >"$SKILLS/retired-skill/SKILL.md"
ln -s ../../.agents/skills/retired-skill "$CLAUDE/retired-skill"
echo "retired-skill" >>"$SKILLS/.sstack-manifest"
sleep 1
"$ROOT/install.sh" --no-emil >"$TMP/retire.log"
check "a retired skill is taken out" test ! -e "$SKILLS/retired-skill"
check "its Claude link is taken out" test ! -L "$CLAUDE/retired-skill"

sleep 1
"$ROOT/install.sh" uninstall >"$TMP/uninstall.log"
check "uninstall takes out every own skill" test "$(count "$SKILLS" -type d)" = 1
check "uninstall keeps the other skill" grep -qx theirs "$SKILLS/someone-elses/SKILL.md"
check "uninstall takes out the Claude links" test "$(count "$CLAUDE" -type l)" = 0
check "uninstall removes the manifest" test ! -e "$SKILLS/.sstack-manifest"

if [ "${SSTACK_TEST_NETWORK:-0}" = 1 ]; then
  "$ROOT/install.sh" >"$TMP/emil.log"
  check "Emil's skills are installed" test -f "$SKILLS/emil-design-eng/SKILL.md"
  check "Emil's new skills are installed" test -f "$SKILLS/gestures/SKILL.md"
  check "Emil's skills are linked for Claude" test -f "$CLAUDE/choreograph/SKILL.md"
  check "doctor passes with Emil" sh -c "'$ROOT/install.sh' doctor | grep -q 'skills installed'"
fi

if [ "$FAILED" = 0 ]; then
  echo "All checks passed."
else
  echo "Some checks failed. Logs:"
  tail -n 20 "$TMP"/*.log
fi
exit "$FAILED"
