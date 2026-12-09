# Cello UI validation

Checked on 2026-12-10 using Roblox Studio and the official Luau command-line tools.

## Compilation

Nine runtime files compile successfully with `luau-compile --null`: `Cello.lua`, `Example.client.lua`, `Example.lua`, `CustomMenu.lua`, `Demo.lua`, `Loader.lua`, `UIOnly.client.lua`, `UIOnly.lua`, and `UIOnlyExample.lua`.

## Automated behavior checks

111 assertions passed while executing the library inside a mocked Roblox environment. Checks cover:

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
- Centering after a viewport resize, backdrop opacity and layering, visibility with blur disabled, and removal after the owning GUI is destroyed.

The harness substitutes Roblox services and Instances. JSON calls are substituted to check the library's serialization path; Roblox's JSON parser itself is not tested. These checks do not verify engine layout, rendering, device input, or real network fetching.

The bundled Luma demo passed six additional checks for its default Display tab, session saving and restoration, JSON configuration, and cleanup in the same mocked environment.

The separate UI-only showcase passed 12 integration assertions for defaults, summary updates, hold/release input, appearance updates, session save/restore, callback errors, and cleanup. The included verifier runs 123 library and showcase assertions.

## Engine verification status

The v1.2 showcase rendered off-center in Studio because the resize handler converted the initial center to fixed offsets before the viewport finished sizing. Its renderer also used stacked fields, pill toggles, and simple card titles. The example lacked the reference's glow and corner controls and the renderer used only a world BlurEffect.

Studio Play rendered the centered v1.3 Luma menu with both cello marks, four sidebar tabs, inline fields, and all three cards within the desktop viewport. Engine assertions covered the default Display tab, full-viewport coverage, 18% black opacity, layering, independence from blur, and hide/show and `ScreenGui.Enabled` transitions. Clicking Background blur, Save settings, minimize, reopen, and close also produced the expected visible result.

Physical touch devices, low graphics settings, and remote `loadstring` fetching were outside this Studio run. The world behind the menu and the amount of visible blur depend on the current experience and graphics settings.

## Rebuild

Run `./build.ps1` from PowerShell to regenerate `Demo.lua`, `Example.lua`, `UIOnly.lua`, and `UIOnlyExample.lua` after changing the library or examples. Compilation can be repeated with the official [Luau CLI](https://github.com/luau-lang/luau/releases).

To repeat compilation and the 123 included assertions on Windows, run `./verify.ps1 -LuauDirectory C:/path/to/luau`. The verifier inserts the current library source into `TestHarness.luau`. It also executes the standalone UI-only bundle with `PreviewAssertions.luau`.
