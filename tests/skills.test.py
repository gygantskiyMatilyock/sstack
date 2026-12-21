#!/usr/bin/env python3
"""Checks that the skills agree with each other and with the README.

  tests/skills.test.py

Run scripts/upstream.sh fetch first to include the checks on Emil Kowalski's
skills. Without it those checks are skipped.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "skills"
EMIL = ROOT / ".upstream" / "emil" / "skills"

failures: list[str] = []


def check(ok: bool, message: str) -> None:
    if not ok:
        failures.append(message)


def frontmatter(path: Path) -> dict[str, str]:
    match = re.match(r"\A---\n(.*?)\n---\n", path.read_text(), re.S)
    if not match:
        return {}
    fields: dict[str, str] = {}
    key = ""
    for line in match.group(1).splitlines():
        if line.startswith(" ") and key:
            # A continuation line of a folded or literal YAML scalar.
            fields[key] = (fields[key].lstrip(">|-") + " " + line.strip()).strip()
            continue
        key, sep, value = line.partition(":")
        key = key.strip()
        if sep:
            fields[key] = value.strip()
    return fields


own = sorted(p.name for p in SKILLS.iterdir() if p.is_dir())
emil = sorted(p.name for p in EMIL.iterdir() if p.is_dir()) if EMIL.is_dir() else []
known = set(own) | set(emil)

# 1. Every skill has a name that matches its folder, and a description.
for name in own:
    fields = frontmatter(SKILLS / name / "SKILL.md")
    check(fields.get("name") == name, f"{name}: frontmatter name is {fields.get('name')!r}")
    check(len(fields.get("description", "")) > 20, f"{name}: description is missing or short")
    check("disable-model-invocation" not in fields, f"{name}: still has disable-model-invocation")

# 2. Text that belongs to another harness or to skills S stack does not ship.
LEFTOVERS = [
    "pstack-models", "poteto", "generalPurpose", "Task tool", "cloud_base_branch",
    "subagent_type", "in-your-own-words", "GPT Sol", "Gemini Pro", "sol-loop` ",
    "principle skill",
]
for path in SKILLS.rglob("*.md"):
    if path.parent.name == "principles" and path.name != "SKILL.md":
        continue  # upstream bodies, kept as written
    text = path.read_text()
    for word in LEFTOVERS:
        check(word not in text, f"{path.relative_to(ROOT)}: mentions {word!r}")

# 3. Relative paths between skills resolve.
for path in SKILLS.rglob("SKILL.md"):
    for target in re.findall(r"`(\.\./[^`]+)`", path.read_text()):
        if "<" in target:
            continue
        check((path.parent / target).exists(), f"{path.relative_to(ROOT)}: {target} does not exist")

# 4. Every role a skill reads is a row of the model sheet.
sheet = (SKILLS / "sstack" / "models.md").read_text()
roles = set(re.findall(r"^\| ([a-z ]+) \|", sheet, re.M))
for path in SKILLS.rglob("SKILL.md"):
    for role in re.findall(r"the `([a-z ]+)` line of the (?:S stack )?model sheet", path.read_text()):
        check(role in roles, f"{path.relative_to(ROOT)}: role {role!r} is not in models.md")
check("gpt-6-sol" in sheet.split("| banned |")[1].splitlines()[0], "models.md: the banned line changed")
for line in sheet.splitlines():
    if line.startswith("|") and not line.startswith("| banned"):
        check("`gpt-6-sol`" not in line, f"models.md: a banned model is seated: {line[:40]}")

# 5. Every skill that the router and the Next.js polish table name is installed.
def last_cells(text: str) -> list[str]:
    """Backticked words in the last cell of each table row."""
    words = []
    for line in text.splitlines():
        if line.startswith("|") and not line.startswith("| ---"):
            words += re.findall(r"`([a-z][a-z0-9-]*)`", line.rstrip("| ").split("|")[-1])
    return words


if emil:
    router = (SKILLS / "sstack" / "SKILL.md").read_text()
    lanes = "\n".join(line for line in router.splitlines() if line.startswith("- **"))
    named = re.findall(r"`([a-z][a-z0-9-]*)`", lanes) + last_cells(router)
    named += last_cells((SKILLS / "next-app" / "SKILL.md").read_text())
    for word in sorted(set(named)):
        check(word in known, f"a skill table names {word!r}, which is not installed")
    unrouted = set(own) - set(named) - {"sstack"}
    check(not unrouted, f"the router does not mention: {sorted(unrouted)}")
else:
    print("skipped: Emil Kowalski's skills are not fetched (scripts/upstream.sh fetch)")

# 6. The README lists exactly the skills that get installed.
readme = (ROOT / "README.md").read_text()
listed_own = set(re.findall(r"^\| `([a-z-]+)` \|", readme, re.M))
check(listed_own == set(own), f"README tables differ from skills/: {sorted(listed_own ^ set(own))}")
if emil:
    craft = readme.split("### Craft, by Emil Kowalski")[1].split("## Install")[0]
    listed_emil = set(re.findall(r"`([a-z-]+)`", craft)) - {"install.sh", "upstream.lock"}
    check(listed_emil == set(emil), f"README Emil list differs from the pin: {sorted(listed_emil ^ set(emil))}")
    check(f"these {len(emil)} skills" in readme, "README: the count of Emil's skills is wrong")
    check(not (set(own) & set(emil)), f"names collide with Emil's: {sorted(set(own) & set(emil))}")

# 7. Prose written for S stack follows unslop rule 13: no dashes as punctuation.
AUTHORED = ["README.md", "NOTICE.md", "templates/AGENTS.md", "templates/AGENTS.project.md",
            "skills/sstack/SKILL.md", "skills/sstack/models.md", "skills/ios-app/SKILL.md",
            "skills/expo-app/SKILL.md", "skills/next-app/SKILL.md"]
for rel in AUTHORED:
    text = (ROOT / rel).read_text()
    check("—" not in text and "–" not in text, f"{rel}: contains an em or en dash")

if failures:
    print("\n".join(f"FAIL  {f}" for f in failures))
    sys.exit(1)
print(f"ok    {len(own)} skills in this repo, {len(emil)} from Emil Kowalski, all checks passed")
