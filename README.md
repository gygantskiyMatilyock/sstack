# S stack

The agent skills I use to build mobile apps and public-facing products. They
work in Claude Code, Codex, and T3 Code.

S stack combines three sets of skills that are each good at one thing, and adds
what they lack for apps:

- [tstack](https://github.com/t3dotgg/tstack) by Theo Browne takes a change to
  a merged pull request.
- [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan
  makes an agent think before it codes and prove its work. S stack takes the
  core of it, not all of it.
- [Emil Kowalski's skills](https://github.com/emilkowalski/skills) give an
  agent taste in interface design and motion.
- S stack's own skills cover SwiftUI, Expo, and Next.js. They say where the
  current docs are, how to prove a change on a simulator or in a browser, and
  where a pull request ends and a release begins.

## Skills

### Start here

| Skill | Say | What it does |
|---|---|---|
| `sstack` | "s mode" | The working rules and the router. Picks the platform skill, the workflow, and the models. |

### Platform

| Skill | Say | What it does |
|---|---|---|
| `ios-app` | (automatic) | SwiftUI: Liquid Glass rules for iOS 26, design tokens, real loading and error states, proof on a simulator. |
| `expo-app` | (automatic) | Expo and React Native: docs for the installed SDK, `expo install`, Expo Router, motion on the UI thread, EAS limits. |
| `next-app` | (automatic) | Next.js: the docs that ship with the installed version, a polish pass for public pages, proof in a browser. |

### Shipping, from tstack

| Skill | Say | What it does |
|---|---|---|
| `full-send` | "full send" | Takes a change to a merged PR with nobody watching: proves it, reviews it, files it, babysits it, merges it. |
| `full-stop` | "full stop" | The same, but stops when the PR is ready for you to merge. |
| `review-loop` | "review loop" | A second model reviews the diff in a loop until both agree. tstack calls it `sol-loop`. |
| `council` | "council" | Three models from different providers score the change, in rounds, until they are satisfied. |
| `file-pr` | "file a PR" | Files a short PR that leads with the problem, not an inventory of changes. |
| `babysit-pr` | "babysit" | Watches a PR through CI and review bots, and fixes the real findings. |
| `takeover` | "take over" | Finishes someone else's PR, branch, or agent thread, and keeps their credit. |
| `modernize` | "modernize" | Rebases an old PR and decides if it should still exist. |
| `catch-up` | "catch up" | Gets you back into an old thread, or closes it out when the work is obsolete. |
| `leaving-pr-comments` | (automatic) | Formats comments that an agent posts on your behalf. |

### Rigor, from pstack

| Skill | Say | What it does |
|---|---|---|
| `principles` | (automatic) | 24 engineering principles in one skill, one short file each. |
| `architect` | "architect this" | Sketches types, signatures, and module boundaries before code. |
| `blast-radius` | "blast radius" | Finds what a change breaks elsewhere and proves the one fact that makes it safe. |
| `interrogate` | "interrogate" | Adversaries on different models try to break a change. Only findings proven by a run survive. |
| `arena` | "arena this" | Runs several candidates at one task, picks a base, and grafts in the best of the rest. |
| `swarm` | "swarm this" | Fans out parallel workers and returns one report. |
| `create-verification-skill` | "make a verify skill" | Generates a project skill that drives your app the way a user does. |
| `maintain-verification-skill` | "audit the verify skill" | Keeps that skill and its feature map true as the app changes. |
| `unslop` | "unslop" | Cuts AI tells from prose. |
| `deslop` | "deslop" | Cuts AI habits from a branch's code. |

### Craft, by Emil Kowalski

`install.sh` downloads these 23 skills from
[emilkowalski/skills](https://github.com/emilkowalski/skills) at the commit in
`upstream.lock` and installs them unchanged. This repository does not copy
them. [aiforui.dev/skills](https://aiforui.dev/skills) explains each one.

`animate`, `animate-expo`, `animation-performance`, `animation-vocabulary`,
`apple-design`, `ask-emil`, `ask-sonner`, `break-ui`, `choreograph`,
`emil-design-eng`, `find-animation-opportunities`, `fix-layout-shift`,
`gestures`, `improve-animations`, `interrupt-ui`, `learn-taste`,
`mobile-native`, `pick-ui-library`, `prototype`, `remove-animations`,
`review-animations`, `ui-research`, `write-swift`.

## Install

```bash
git clone https://github.com/gygantskiyMatilyock/sstack
cd sstack
./install.sh --dry-run   # see what would change
./install.sh
```

The installer copies every skill to `~/.agents/skills`, which Codex and most
other agents read, and links each one into `~/.claude/skills` for Claude Code.

It deletes nothing. If a skill of the same name is already there and differs,
the installer moves the old one to a dated folder under
`~/.local/share/sstack/backup` first.

| Command | What it does |
|---|---|
| `./install.sh` | Installs. Run it again after `git pull` to update. |
| `./install.sh --no-emil` | Installs without Emil Kowalski's skills. |
| `./install.sh doctor` | Checks the install and the tools it needs. |
| `./install.sh uninstall` | Moves S stack's skills to the backup folder and removes the links. |

## Requirements

- `git`.
- An authenticated [GitHub CLI](https://cli.github.com) (`gh`) for the
  shipping skills.
- `python3` for `babysit-pr`'s `pr-wait` script.
- `review-loop`, `council`, `interrogate`, and `arena` need models from other
  providers. T3 Code runs them with `delegate_task`. Otherwise you need a
  harness that can run those models.
- Xcode for `ios-app`. XcodeBuildMCP helps but is optional.
- `ios-app` uses skills for single Apple frameworks, such as
  `swiftui-liquid-glass`, when you have them installed. S stack does not ship
  them.

## Models

One file, `skills/sstack/models.md`, names the model for every role: the
reviewer, the council, the arena runners and judge, and the swarm workers.

To change a line, add a `## S stack models` section to your global `AGENTS.md`
or `CLAUDE.md`. That section wins, and an update does not touch it.

The sheet bans GPT-6 Sol for every role. That is my preference. Remove the line
if it is not yours.

## Make it yours

- `templates/AGENTS.md` holds the working rules as text for your global
  `AGENTS.md` or `CLAUDE.md`. It also tells an agent to load `sstack` at the
  start of a task.
- `templates/AGENTS.project.md` is a short outline for one project: how to run
  it, where the tokens and components are, and how a build reaches users.

Edit the skills. If you edit an installed copy, the next `./install.sh` moves
your version to the backup folder and installs the repository's version. To
keep a change, make it in your clone.

## What changed from upstream

[NOTICE.md](NOTICE.md) lists every skill with its source and what changed. In
short:

- No skill names a model. Each one reads its role from the model sheet.
- `full-send` and `full-stop` run `review-loop` before they open the PR, point
  at the platform skill for proof, and never start a release.
- pstack's 24 principle skills are one `principles` skill with 24 files, so
  the skill list carries one entry.
- `interrogate`, `arena`, and `swarm` no longer depend on Cursor's subagent
  tool or on the rest of pstack. Only one of their agents may drive a
  simulator.

## Keeping up with upstream

`upstream.lock` pins one commit of each source.

```bash
scripts/upstream.sh drift        # what changed upstream since each pin
scripts/upstream.sh principles   # rebuild skills/principles from the pstack pin
tests/install.test.sh            # check the installer in a throwaway home folder
```

To move a pin, read the drift, port what applies to the adapted skills, and
replace the SHA in `upstream.lock`.

## License

[MIT](LICENSE). The upstream licenses are in `licenses/`.
