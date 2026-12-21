---
name: next-app
description: "How S stack builds Next.js sites and web apps: read the docs that ship with the installed version, design tokens, real loading and error states, Emil Kowalski's polish and motion checks for public pages, proof in a browser at phone and desktop widths, and deploy limits. Use when writing, reviewing, or shipping code in a project with next in package.json."
---

# Next.js app

## Read the docs for the installed version

Next.js changes its APIs, conventions, and file layout between major versions. Before you write code:

1. Read the guide for what you are touching in `node_modules/next/dist/docs/`. In a monorepo, resolve `next` from the app's own folder.
2. If that folder does not exist, read the `next` version in `package.json` and use the docs for that version on nextjs.org.
3. Heed deprecation notices.

Use the package manager whose lockfile is in the repo.

## UI rules

- Colors, spacing, radii, and motion values come from the project's tokens, as CSS variables or theme values. Do not hand-pick a hex value.
- Every view that loads data has loading, error, and empty states. Do not render placeholder numbers that look real.
- Reuse the project's components before adding one. Before adding a dependency for a UI problem, read `pick-ui-library`.

## Public pages get the full pass

Strangers judge a public page in its first seconds. Before it ships, run the Emil Kowalski skills that apply:

| Check | Skill |
| --- | --- |
| Polish and small details | `emil-design-eng` |
| A new animation | `animate`, and `choreograph` when several elements move together |
| An existing animation | `review-animations`, `interrupt-ui`, `animation-performance` |
| Too much motion | `remove-animations` |
| A site that feels like a website on a phone | `mobile-native` |
| Content that jumps while it loads | `fix-layout-shift` |
| Long names, empty lists, huge numbers | `break-ui` |

Then run `unslop` on the copy.

## Prove it

1. Run the dev server and open the page you changed in a real browser. In T3 Code use the preview tools. Elsewhere use the browser tool your harness has, or Playwright.
2. Check the page at a phone width and at a desktop width, and in light and dark themes if the site has both.
3. Use the feature the way a visitor would, and capture a screenshot of the result.
4. Run the repo's typecheck, lint, and tests.
5. A dev server does not prove production behavior such as caching, image optimization, or runtime limits. For a change that touches them, run a production build or list them as unverified.

## Shipping

- Use `full-stop` or `full-send` for the PR.
- When the host creates a preview deployment for the PR, open it and repeat the proof there.
- If merging to the default branch deploys to production, a `full-send` is a production deploy. Say so in the report.
- Do not change the host's environment variables, domains, or billing settings unless asked.
