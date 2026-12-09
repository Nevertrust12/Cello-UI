# Cello UI validation

Checked on 2026-12-09 using the official Luau command-line tools.

## Compilation

`Cello.lua`, `Example.client.lua`, `Example.lua`, `CustomMenu.lua`, `Demo.lua`, and `Loader.lua` compile successfully with `luau-compile --null`.

## Automated behavior checks

57 assertions passed while executing the actual library source inside a Luau engine-double harness. Checks cover:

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

The harness substitutes Roblox services and Instances. JSON calls are substituted to check the library's serialization path; Roblox's JSON parser itself is not tested. These checks do not verify engine layout, rendering, device input, or real network fetching.

The standalone bundled demo also passed creation, session save/restore with appearance callbacks, JSON-field export/import, and cleanup in the same mocked environment.

## Engine verification status

No Roblox Studio instance was connected during authoring. The included image is a generated design concept. A Studio Play session and real touch-device pass are still needed to verify the rendered result.

## Rebuild

Run `./build.ps1` from PowerShell to regenerate `Demo.lua` and the remote-loading `Example.lua` after changing the library or example. Compilation can be repeated with the official [Luau CLI](https://github.com/luau-lang/luau/releases).

To repeat the compiler and 57 behavior checks on Windows, run `./verify.ps1 -LuauDirectory C:/path/to/luau`. `TestHarness.luau` is a template; the verifier inserts the current library source before executing it.
