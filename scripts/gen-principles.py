#!/usr/bin/env python3
"""Build skills/principles from pstack's principle-* skills.

  gen-principles.py <pstack skills dir> <output dir>

pstack ships each principle as its own skill. S stack ships one skill with one
leaf file per principle, so the skill list carries one entry and an agent reads
only the leaf it needs. Each leaf is the upstream body, unchanged. The index
line for each leaf is the upstream description, unchanged.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

HEADER = """---
name: principles
description: "Engineering principles from pstack, one short file each. Use before shaping code or data, and when debugging, refactoring, sequencing a migration, writing or keeping a test, measuring a number, or deciding whether to ask the user. Read only the leaf that applies."
---

# Principles

Each line says when a principle applies. Before you apply one, read its leaf
file in this folder. In your reply, name the principle and the choice it
changed.

A leaf may refer to another principle as a `principle-<name>` skill. That is
the file `<name>.md` in this folder. A leaf may also name a pstack skill that
S stack does not ship. Skip that reference.

"""

FRONTMATTER = re.compile(r"\A---\n(.*?)\n---\n", re.S)


def parse(skill_md: Path) -> tuple[str, str, str]:
    """Return (title, description, body) for one upstream principle skill."""
    text = skill_md.read_text()
    match = FRONTMATTER.match(text)
    if not match:
        raise SystemExit(f"{skill_md}: no frontmatter")
    description = None
    for line in match.group(1).splitlines():
        if line.startswith("description:"):
            raw = line[len("description:") :].strip()
            # Upstream quotes descriptions as JSON-compatible YAML strings.
            description = json.loads(raw) if raw.startswith('"') else raw
    if not description:
        raise SystemExit(f"{skill_md}: no description")
    body = text[match.end() :].lstrip("\n")
    title = re.match(r"# (.+)\n", body)
    if not title:
        raise SystemExit(f"{skill_md}: body does not start with a title")
    return title.group(1).strip(), description, body


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    source, out = Path(sys.argv[1]), Path(sys.argv[2])
    skills = sorted(source.glob("principle-*/SKILL.md"))
    if not skills:
        raise SystemExit(f"no principle-* skills under {source}")

    out.mkdir(parents=True, exist_ok=True)
    for stale in out.glob("*.md"):
        stale.unlink()

    lines = []
    for skill_md in skills:
        leaf = skill_md.parent.name[len("principle-") :] + ".md"
        title, description, body = parse(skill_md)
        (out / leaf).write_text(body)
        lines.append(f"- **{title}** (`{leaf}`). {description}")

    (out / "SKILL.md").write_text(HEADER + "\n".join(lines) + "\n")
    print(f"wrote {len(skills)} principles to {out}")


if __name__ == "__main__":
    main()
