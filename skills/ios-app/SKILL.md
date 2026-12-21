---
name: ios-app
description: "How S stack builds native iOS apps in SwiftUI: Liquid Glass rules for iOS 26, design tokens, explicit loading and error states, reuse of existing components, proof on a simulator, and release limits. Use when writing, reviewing, or shipping Swift or SwiftUI code in an Xcode project or Swift package."
---

# iOS app (SwiftUI)

## Before you write code

- Read the deployment target and Swift version from the project. Use the newest API that target allows, and gate anything newer with `if #available`.
- For an API from the last two iOS releases, read Apple's current documentation first. Training data is often wrong about iOS 26.
- Load the skill for the framework you are touching if one is installed, for example `swiftui-liquid-glass`, `swiftui-animation`, `swift-concurrency`, `storekit`, or `widgetkit`. Use `write-swift` for the language itself.
- Emil Kowalski's motion rules apply to native apps too: animate for a reason, keep gestures interruptible, and exit faster than you enter. `apple-design` explains the ideas. Its code samples are for the web.
- Do not read build output or generated data: `DerivedData`, `.build`, `build/`, `Pods`, generated catalogs, or large JSON resources. They fill the context and tell you nothing a script cannot.

## Liquid Glass (iOS 26)

- A button with text or a label uses `.buttonStyle(.glass)`. An icon-only button uses `.glassEffect(.regular.interactive(), in: .circle)`.
- Glass needs content to refract. Over a solid fill it renders as a flat disc. Float it over scrolling content or imagery, and keep the layer behind it clear.
- Tint sparingly. Dark tints look muddy.
- Glass placed directly over a `Menu` or another control can swallow its taps. Put the glass in a background or overlay layer with `.allowsHitTesting(false)`.
- For headers, use the system scroll edge effect: `.scrollEdgeEffectStyle(.soft, for: .top)`. Do not build a custom variable blur.
- Glass views merge and morph only inside a `GlassEffectContainer`. Do not assume that two glass views are grouped.
- Standard bars, tab bars, and sheets adopt glass by themselves when built with the iOS 26 SDK. Do not restyle them by hand.

## Design tokens

- Keep one source of truth for spacing, radius, size, type, color, and animation, such as a `DS` enum. Use a token before a literal.
- If the project has no token for a value and you are writing its third copy, add the token.
- When a file already follows its own convention, match the file. Do not convert it to tokens inside an unrelated change.

## State and data

- New observable state uses `@Observable`. Do not add `ObservableObject` or `@Published` to new code. Match the existing pattern when you edit old code.
- Every data-backed view has loading, error, and retry states. Show "unavailable", not an estimate that looks like a fact.
- Cache `DateFormatter` and `NumberFormatter` instances. Creating one per render is slow.

## Components and gestures

- Reuse the project's existing components. Do not rebuild approved UI to match a mockup more closely.
- Keep the drag math for sheets in one place and reuse it.
- If a `DragGesture` changes the frame of the view it is attached to, read the drag in the `.global` coordinate space. In `.local` space the view chases its own movement, so it tracks at half speed and flickers.
- Two buttons that share a row are siblings. Never nest a `Button` inside a `Button`.
- Respect Reduce Motion and Dynamic Type, and keep touch targets at 44 pt or more.

## Performance traps

- A view model whose `init` starts work runs that work again each time a re-render recreates it. Start work from `.task`.
- Look for polling loops that never stop and for logging on every tick. They heat the device while the app is idle.
- A long modifier chain in one `body` hits the type checker's limit. Move closure bodies into methods.
- When something is slow or hot, measure it with Instruments, `sample`, or logs. Do not judge it by eye.

## Prove it

1. Build and launch on a simulator after every change to behavior or UI. Use XcodeBuildMCP if it is available, T3 Code's device tools in T3 Code, or `xcodebuild` with `xcrun simctl` otherwise.
2. Drive the screen you changed. Navigate to it, perform the interaction, and capture a screenshot of the result.
3. A simulator is shared state. When several agents work at once, only one builds, tests, or drives it. The others may run tests that need no simulator.
4. A simulator cannot prove real GPS movement, push delivery, camera input, haptics, or thermal behavior. Test each one the change depends on with a device, or list it as unverified.
5. If the project has a `verify-*` skill, follow it. If it has none and you will change UI more than once, make one with `create-verification-skill`.

## Shipping

- Use `full-stop` or `full-send` for the PR. Both end before any release.
- Release through the path the project already has, such as Xcode Cloud or Fastlane. Never add a second way to upload builds.
- Do not change the marketing version or the build number unless the user asked for the release.
