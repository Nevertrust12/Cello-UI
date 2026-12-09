# Cello UI validation

Checked on 2026-12-09 using the official Luau command-line tools.

## Compilation

Nine runtime files compile successfully with `luau-compile --null`: `Cello.lua`, `Example.client.lua`, `Example.lua`, `CustomMenu.lua`, `Demo.lua`, `Loader.lua`, `UIOnly.client.lua`, `UIOnly.lua`, and `UIOnlyExample.lua`.

## Automated behavior checks

101 assertions passed while executing the library inside a mocked Roblox environment. Checks cover:

- Client-only initialization and PlayerGui parenting.
- Tab switching, duplicate tab rejection, and second-column placement.
- Control defaults, callbacks, silent updates, and toggle activation.
- Slider quantization, bounds, invalid ranges, NaN, and infinity.
- Dropdown validation, text limits, hex colors, and Color3 conversion.
- Action keybinds, processed-input suppression, rebinding, and Escape cancellation.
- Hide/reopen behavior and owned blur activation.
- Configuration roundtrip, unknown IDs, malformed input, and atomic value validation.
- Opacity, blur, and scale bounds; notification display.
- Callback failure isolation, repeated destroy, external GUI destruction, disconnected input listeners, and expired handles.
- Reusable API shorthand: MakeWindow, MakeTab, direct tab controls, generated IDs, Flag aliases, duplicate Flag rejection, default section placement, and cleanup.
- Orion-style helpers: live Flags.Value, Save exclusions, Color3 color-picker callbacks, Increment aliases, label/paragraph updates, dropdown refresh, press/hold binds, focus-loss release, TextDisappear, MakeNotification, Init, and library-wide cleanup.
- Viewport changes, tab retention, single-touch slider ownership and scroll restoration, uneven slider endpoints, complete config state before callbacks, and dropdown listener cleanup.

The harness substitutes Roblox services and Instances. JSON calls are substituted to check the library's serialization path; Roblox's JSON parser itself is not tested. These checks do not verify engine layout, rendering, device input, or real network fetching.

The standalone bundled demo also passed creation, session save/restore with appearance callbacks, JSON-field export/import, and cleanup in the same mocked environment.

The complete UI-only showcase passed another 12 integration assertions for defaults, summary updates, hold/release input, appearance updates, session save/restore, callback errors, and cleanup. The 113 assertions use mocked services. Rendering and input hardware require a Studio or device test.

## Engine verification status

No Roblox Studio instance was connected during authoring. The included image is a generated design concept. A Studio Play session and real touch-device pass are still needed to verify the rendered result.

## Rebuild

Run `./build.ps1` from PowerShell to regenerate `Demo.lua`, `Example.lua`, `UIOnly.lua`, and `UIOnlyExample.lua` after changing the library or examples. Compilation can be repeated with the official [Luau CLI](https://github.com/luau-lang/luau/releases).

To repeat compilation and all 113 assertions on Windows, run `./verify.ps1 -LuauDirectory C:/path/to/luau`. The verifier inserts the current library source into `TestHarness.luau`. It also executes the standalone UI-only bundle with `PreviewAssertions.luau`.
