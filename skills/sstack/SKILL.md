---
name: sstack
description: "S stack's working rules and router. Use at the start of any task that builds, fixes, designs, reviews, or ships an iOS (SwiftUI), Expo or React Native, or Next.js app, and when the user says 'sstack' or 's mode'. Picks the platform skill, the workflow skills, and the models."
---

# S stack

S stack builds mobile apps and public-facing products. It has four lanes:

- **Platform.** `ios-app`, `expo-app`, `next-app`.
- **Craft.** Emil Kowalski's design and motion skills. `ask-emil` routes among them.
- **Rigor.** `principles`, `architect`, `blast-radius`, `interrogate`, `arena`, `swarm`, `create-verification-skill`, `maintain-verification-skill`, `unslop`, `deslop`.
- **Shipping.** `file-pr`, `full-stop`, `full-send`, `babysit-pr`, `review-loop`, `council`, `takeover`, `modernize`, `catch-up`, `leaving-pr-comments`.

Every skill sits next to this one, at `../<name>/SKILL.md` from this file. Read it from there when your harness does not list it. Some of Emil's skills are listed only to the user.

## Rules

These hold for every task. A project's own AGENTS.md or CLAUDE.md wins where it is more specific.

1. **Keep going.** Make routine decisions yourself. Ask only when the answer changes scope, risks losing data, cannot be undone, or needs authority you were not given.
2. **Prove it before you call it done.** Run the real thing: the screen on a simulator or device, the page in a browser, the command in a shell. A green build proves that the code compiles. It does not prove a tap, a gesture, a push notification, location movement, or performance. Say what you tested and what stays unverified.
3. **Make the smallest change that solves the goal.** Follow the patterns already in the file. Leave unrelated code alone.
4. **Read current docs for fast-moving frameworks.** Expo, Next.js, and new Apple APIs change faster than training data. The platform skill says where the docs for the installed version are.
5. **Build UI from the project's tokens and components.** Use a design token before a literal number or color. Reuse an existing component before writing a new one.
6. **Show real state.** Every screen that loads data has explicit loading, error, and retry states. Show "unavailable" when a value is missing. Never show a guess as a fact, and never fabricate data to fill a layout.
7. **Commit small.** Make one focused commit per verified logical change, with a Conventional Commits message such as `fix(auth): refresh the token before it expires`. Stage only this task's files. Keep other uncommitted work intact. Do not rewrite published history unless asked.
8. **Use allowed models only.** Delegates and reviewers come from `models.md` in this folder. Never use a model on its banned line, even as a fallback.
9. **Report briefly.** Say what changed, how you verified it, and what blocks you.

## Pick the platform skill

| The repo has | Load |
| --- | --- |
| `*.xcodeproj`, `*.xcworkspace`, or a `Package.swift` with SwiftUI code | `ios-app` |
| `expo` in `package.json`, with `app.json` or `app.config.*` | `expo-app` |
| `next` in `package.json`, with `next.config.*` | `next-app` |

A repo can match more than one row, for example an app next to its marketing site. Load the skill for the part you are changing.

## Pick the workflow

| Task | Use |
| --- | --- |
| Shape a change that crosses a function boundary | `architect`, then the leaf of `principles` that applies |
| Build or tune UI, motion, or gestures | `ask-emil` to find the right Emil skill, with the platform skill |
| Learn how the best apps solve a UI problem | `ui-research` |
| Compare several designs of one piece of UI | `prototype` |
| Feed a screen worst-case data before it ships | `break-ui` |
| Find what a change could break elsewhere | `blast-radius` |
| Have other models try to break a change | `interrogate` |
| Get a second model to review a diff | `review-loop` |
| Get three models to score a diff | `council` |
| Give the repo a scripted way to prove behavior | `create-verification-skill` |
| Try several whole solutions and merge the best | `arena` |
| Split independent work across parallel workers | `swarm` |
| Clean a branch of AI code habits before review | `deslop` |
| Clean prose that users or reviewers will read | `unslop` |
| Open a pull request | `file-pr` |
| Take a change to a PR that is ready to merge | `full-stop` |
| Take a change to a merged PR with nobody watching | `full-send` |
| Watch a PR through CI and review bots | `babysit-pr` |
| Return to an old thread or an old PR | `catch-up`, `modernize` |
| Finish someone else's PR or branch | `takeover` |

`arena`, `swarm`, `interrogate`, `council`, `full-send`, and `full-stop` start other agents or act without supervision. Run them only when the user asks for one by name.

## Releases are a separate ask

`full-send` ends at a merged PR. Do not start a TestFlight build, an App Store submission, an EAS build, submit, or update, or a production deploy unless the user asked for that release. If merging triggers a deploy by itself, say so in the report.
