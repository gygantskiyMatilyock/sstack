---
name: expo-app
description: "How S stack builds Expo and React Native apps: read the docs for the installed SDK, install with expo install, Expo Router, generated native folders, development builds, motion on the UI thread, proof on a simulator and a device, and EAS release limits. Use when writing, reviewing, or shipping code in a project with expo in package.json."
---

# Expo app (React Native)

## Read the docs for the installed SDK

Expo ships breaking changes in every SDK release. Before you write code that touches an Expo, EAS, or React Native API:

1. Read the major version of `expo` in `package.json`.
2. Read the matching docs at `https://docs.expo.dev/versions/v<major>.0.0/`.
3. For anything else, start from `https://docs.expo.dev/llms.txt`. It indexes the Expo docs for agents. Follow its links to the page you need.

Do not answer from memory.

## Commands

Use `bunx` in place of `npx` when the project has a `bun.lock`.

| To | Run |
| --- | --- |
| Add a package | `npx expo install <package>`. It picks the version that matches the SDK. Do not use `npm install`, `yarn add`, or `bun add`. |
| Fix mismatched versions | `npx expo install --fix` |
| Diagnose config and dependencies | `npx expo-doctor` |
| Lint | `npx expo lint` |
| Typecheck | `npx tsc --noEmit` |
| Start the dev server | `npx expo start` |

Run lint and typecheck before you call a task done.

## Project rules

- Navigation uses Expo Router. Every file under the app directory (`src/app/` or `app/`) is a route, and each `_layout.tsx` defines a navigator. Keep components, hooks, and utilities outside it.
- If the repo has no `ios/` and `android/` folders, the build generates them. Do not create or edit them by hand. Configure native behavior in `app.json` or `app.config.*` and in config plugins.
- Expo Go contains only its bundled native modules. After you add a library with native code, the app needs a development build: `npx expo run:ios`, `npx expo run:android`, or an EAS development build.
- Prefer an Expo module over a third-party library when both exist.

## UI and motion

- Keep spacing, color, type, and motion values in one theme module, and use them before a literal.
- Every screen that loads data has loading, error, and retry states.
- Use `animate-expo` for every animation and gesture. Motion runs on the UI thread with Reanimated and Gesture Handler. An animation driven from the JS thread stutters when JS is busy.
- Respect reduced motion. Keep touch targets at 44 pt or more on iOS and 48 dp or more on Android.
- Check both platforms when you change layout, safe areas, fonts, or keyboard handling.

## Prove it

1. Run the app in a simulator, an emulator, or a development build, and drive the screen you changed. Capture a screenshot or a recording.
2. Gestures, haptics, scroll performance, and keyboard behavior need a real device. A simulator runs on desktop hardware and hides dropped frames. If you could not test on a device, list them as unverified.
3. A simulator is shared state. When several agents work at once, only one drives it.
4. If the project has a `verify-*` skill, follow it. If it has none and you will change UI more than once, make one with `create-verification-skill`.

## Shipping

- Use `full-stop` or `full-send` for the PR. Both end before any release.
- `eas build`, `eas submit`, and `eas update` are releases. Run one only when the user asked for that release. `eas update` changes the app on users' devices at once, so treat it as a production deploy.
- Run the EAS CLI as `npx eas-cli@latest <command>`, or as `bunx eas-cli <command>` in a Bun project.
