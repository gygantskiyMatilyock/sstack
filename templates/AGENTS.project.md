# <App name>: notes for coding agents

<One sentence: what the app is and who uses it.>

Keep this file short. Write down only what an agent would get wrong without it.
The `sstack` skill and its platform skill carry the general rules.

## Run and check

- Build and launch: `<command>` on `<simulator, device, or URL>`
- Tests: `<command>`
- Lint and typecheck: `<command>`

## Where things are

- Design tokens: `<path>`
- Components to reuse before writing a new one: `<path>`, especially
  `<the three or four that matter most>`
- Generated files and folders that an agent must not read or edit: `<paths>`

## Rules for this app

- <A rule, and the reason for it.>

## Release

- How a build reaches users: `<Xcode Cloud workflow, EAS profile, or host>`
- Who starts it: `<person or command>`. An agent does not start a release
  unless asked.
