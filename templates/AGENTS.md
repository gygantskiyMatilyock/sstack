# S stack

Paste this file into your global `AGENTS.md` (Codex and most agents) or
`CLAUDE.md` (Claude Code). Delete this paragraph and anything that is not your
preference.

At the start of a task that builds, fixes, designs, reviews, or ships an app,
load the `sstack` skill.

## Workflow

- Complete implementation requests and verify the result.
- Make routine decisions yourself. Ask only when the answer changes scope,
  risks losing data, cannot be undone, or needs authority you were not given.
- Follow existing patterns and avoid unrelated changes.
- Keep reviews read-only unless asked to make changes.

## Git

- Make small, focused commits after each verified logical change.
- Write Conventional Commits messages: `feat(scope): ...`, `fix(scope): ...`.
- Review the diff and stage only task-related changes.
- Preserve unrelated uncommitted work.
- Do not rewrite published history unless asked.

## Verification

- Run the relevant checks. Add a regression test when it is useful.
- Inspect the running UI for visual changes: a simulator or device for an app,
  a browser for a site.
- State what was tested and what remains unverified.

## Communication

- Be concise.
- Report changes, verification, and blockers.

## S stack models

Lines here replace the same lines in the `sstack` skill's `models.md`. Delete
this section to keep the defaults.

- banned: GPT-6 Sol (`gpt-6-sol`) and any alias that resolves to it. If a
  preferred model is unavailable, say so and choose another allowed model.
  Never fall back to a banned one.
