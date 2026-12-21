#!/usr/bin/env bash
# S stack installer.
#
#   ./install.sh [install]    copy the skills into place; run it again to update
#   ./install.sh uninstall    take out what install put there
#   ./install.sh doctor       check the install and what it needs
#
# Options:
#   --dry-run    print what would change in the skill folders, and change nothing there
#   --no-emil    leave out Emil Kowalski's skills
#
# Skills are copied to ~/.agents/skills, which Codex and most other agents
# read, and linked into ~/.claude/skills for Claude Code. Nothing is deleted.
# Anything in the way is moved to a dated backup folder first.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$ROOT/scripts/lib.sh"

SKILLS_DIR="${SSTACK_SKILLS_DIR:-$HOME/.agents/skills}"
CLAUDE_HOME="${SSTACK_CLAUDE_HOME:-$HOME/.claude}"
DATA_DIR="${SSTACK_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/sstack}"
EMIL_DIR="$DATA_DIR/upstream/emil"
MANIFEST="$SKILLS_DIR/.sstack-manifest"
BACKUP_DIR="$DATA_DIR/backup/$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
WITH_EMIL=1
COMMAND=install

for arg in "$@"; do
  case "$arg" in
    install | uninstall | doctor) COMMAND="$arg" ;;
    --dry-run) DRY_RUN=1 ;;
    --no-emil) WITH_EMIL=0 ;;
    *)
      sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 2
      ;;
  esac
done

ADDED=0
UNCHANGED=0
LINKED=0
SET_ASIDE=0
REPLACED=""

say() { printf '%s\n' "$*"; }

run() {
  if [ "$DRY_RUN" = 1 ]; then
    say "  would: $*"
  else
    "$@"
  fi
}

# set_aside <path> <label> moves a file, folder, or link into the backup folder.
set_aside() {
  local path="$1" dest="$BACKUP_DIR/$2"
  run mkdir -p "$(dirname "$dest")"
  run mv "$path" "$dest"
  SET_ASIDE=$((SET_ASIDE + 1))
}

# relative_to <from dir> <to path> prints <to path> relative to <from dir>,
# or the absolute path when python3 is missing.
relative_to() {
  python3 -I -c 'import os, sys
print(os.path.relpath(os.path.realpath(sys.argv[2]), os.path.realpath(sys.argv[1])))' "$1" "$2" 2>/dev/null ||
    printf '%s\n' "$2"
}

# sources prints "<name><TAB><folder>" for every skill to install.
sources() {
  local dir name
  for dir in "$ROOT"/skills/*/; do
    if [ -f "${dir}SKILL.md" ]; then
      printf '%s\t%s\n' "$(basename "$dir")" "${dir%/}"
    fi
  done
  if [ "$WITH_EMIL" = 1 ]; then
    for dir in "$EMIL_DIR"/skills/*/; do
      name="$(basename "$dir")"
      # A skill of the same name in this repo wins.
      if [ -f "${dir}SKILL.md" ] && [ ! -d "$ROOT/skills/$name" ]; then
        printf '%s\t%s\n' "$name" "${dir%/}"
      fi
    done
  fi
}

fetch_emil() {
  local url sha
  if [ "$WITH_EMIL" != 1 ]; then return 0; fi
  read -r url sha <<<"$(read_pin emil)"
  if [ -z "${sha:-}" ]; then
    say "upstream.lock has no line for emil." >&2
    exit 1
  fi
  fetch_pinned "$url" "$sha" "$EMIL_DIR"
}

install_skill() {
  local name="$1" src="$2" dest="$SKILLS_DIR/$1"
  if [ -L "$dest" ] || [ -e "$dest" ]; then
    if [ ! -L "$dest" ] && diff -rq "$src" "$dest" >/dev/null 2>&1; then
      UNCHANGED=$((UNCHANGED + 1))
      return 0
    fi
    set_aside "$dest" "skills/$name"
    REPLACED="$REPLACED $name"
  else
    ADDED=$((ADDED + 1))
  fi
  run cp -Rp "$src" "$dest"
}

link_claude() {
  local name="$1" target="$SKILLS_DIR/$1" link="$CLAUDE_HOME/skills/$1"
  if [ ! -d "$CLAUDE_HOME" ]; then return 0; fi
  if [ -L "$link" ] || [ -e "$link" ]; then
    if [ "$link" -ef "$target" ]; then return 0; fi
    set_aside "$link" "claude/$name"
  fi
  run mkdir -p "$CLAUDE_HOME/skills"
  run ln -s "$(relative_to "$CLAUDE_HOME/skills" "$target")" "$link"
  LINKED=$((LINKED + 1))
}

# remove_installed <name> takes one skill out: the Claude link, then the copy.
remove_installed() {
  local name="$1" target="$SKILLS_DIR/$1" link="$CLAUDE_HOME/skills/$1"
  if [ -L "$link" ] && [ "$link" -ef "$target" ]; then
    run rm "$link"
  fi
  if [ -L "$target" ] || [ -e "$target" ]; then
    set_aside "$target" "skills/$name"
  fi
}

manifest_names() {
  if [ -f "$MANIFEST" ]; then
    grep -v -e '^#' -e '^$' "$MANIFEST" || true
  fi
}

cmd_install() {
  local names name src version
  fetch_emil
  names="$(sources | cut -f1)"
  if [ -z "$names" ]; then
    say "No skills found under $ROOT/skills." >&2
    exit 1
  fi

  run mkdir -p "$SKILLS_DIR"

  # Skills an earlier version installed that this one no longer ships.
  for name in $(manifest_names); do
    if ! printf '%s\n' "$names" | grep -qx -- "$name"; then
      remove_installed "$name"
    fi
  done

  while IFS="$(printf '\t')" read -r name src; do
    install_skill "$name" "$src"
    link_claude "$name"
  done <<EOF
$(sources)
EOF

  version="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo unversioned)"
  if [ "$DRY_RUN" != 1 ]; then
    {
      printf '# S stack %s, installed %s from %s\n' "$version" "$(date +%Y-%m-%d)" "$ROOT"
      printf '%s\n' "$names"
    } >"$MANIFEST"
  fi

  say "S stack $version: $(printf '%s\n' "$names" | wc -l | tr -d ' ') skills in $SKILLS_DIR"
  say "  added $ADDED, unchanged $UNCHANGED, replaced $(printf '%s' "$REPLACED" | wc -w | tr -d ' ')"
  if [ -d "$CLAUDE_HOME" ]; then
    say "  linked $LINKED into $CLAUDE_HOME/skills"
  fi
  if [ "$SET_ASIDE" -gt 0 ]; then
    say "  $SET_ASIDE older copies moved to $BACKUP_DIR"
    if [ -n "$REPLACED" ]; then say "  replaced:$REPLACED"; fi
  fi
  if [ "$DRY_RUN" = 1 ]; then
    say "Dry run. Nothing in the skill folders changed."
  else
    say "Next: add templates/AGENTS.md to your global AGENTS.md or CLAUDE.md, then start a new session."
  fi
}

cmd_uninstall() {
  local name count=0
  if [ ! -f "$MANIFEST" ]; then
    say "S stack is not installed in $SKILLS_DIR."
    return 0
  fi
  for name in $(manifest_names); do
    remove_installed "$name"
    count=$((count + 1))
  done
  run rm "$MANIFEST"
  say "Took out $count skills. They are in $BACKUP_DIR."
  say "Copies that S stack replaced when it was installed are in the older folders under $DATA_DIR/backup."
}

cmd_doctor() {
  local bad=0 tool name total=0 missing=0
  for tool in git gh python3; do
    if command -v "$tool" >/dev/null 2>&1; then
      say "ok    $tool"
    else
      say "FAIL  $tool is not on PATH"
      bad=1
    fi
  done
  if command -v gh >/dev/null 2>&1; then
    if gh auth status >/dev/null 2>&1; then
      say "ok    gh is signed in"
    else
      say "FAIL  gh is not signed in (run: gh auth login)"
      bad=1
    fi
  fi
  if [ ! -f "$MANIFEST" ]; then
    say "FAIL  S stack is not installed in $SKILLS_DIR (run: ./install.sh)"
    return 1
  fi
  for name in $(manifest_names); do
    total=$((total + 1))
    if [ ! -f "$SKILLS_DIR/$name/SKILL.md" ]; then
      say "FAIL  $name is missing from $SKILLS_DIR"
      missing=$((missing + 1))
    elif [ -d "$CLAUDE_HOME" ] && [ ! -f "$CLAUDE_HOME/skills/$name/SKILL.md" ]; then
      say "FAIL  $name is not linked into $CLAUDE_HOME/skills"
      missing=$((missing + 1))
    fi
  done
  if [ "$missing" -eq 0 ]; then
    say "ok    $total skills installed"
  else
    bad=1
  fi
  if [ -x "$SKILLS_DIR/babysit-pr/scripts/pr-wait" ]; then
    say "ok    pr-wait is executable"
  else
    say "FAIL  $SKILLS_DIR/babysit-pr/scripts/pr-wait is not executable"
    bad=1
  fi
  return "$bad"
}

"cmd_$COMMAND"
