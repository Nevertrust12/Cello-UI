# Cello UI Library

**New to reusing Cello?** Start with [the loading and reuse guide](REUSE.md): a library-only loader, a reusable menu factory, and complete remote and Studio examples. [LibraryLoader.lua](LibraryLoader.lua) returns the library; Loader.lua still opens the demo.

Cello v1.3.0 is a glassy Roblox UI library. Load Cello, create a window, then add your own tabs and controls through its API.

![Cello UI visual concept](concept.png)

Smoked glass panels · magenta accents · cello logo · two-column sections · draggable window · mouse and touch input

The Luma showcase opens to the Display tab. The visible window adds an 18% black tint behind the menu, independently of optional world blur. On narrow screens, swipe across the tabs and scroll down through the stacked cards. On wider screens, use the sidebar and two-column layout.

## Load the showcase

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Demo.lua"))()
```

**RightShift** hides/reopens the menu. The bottom-left **Cello** button also reopens it. Drag the title bar to move it.

## Use the library in your script

```lua
local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"))()
local Window = Cello:CreateWindow({ Title = "My Cello Menu" })
local Tab = Window:AddTab({ Name = "Main", Description = "My controls" })
local Section = Tab:AddSection({ Name = "General", Column = 1 })

Section:AddButton({
    Name = "Say hello",
    Callback = function() Window:Notify("Hello from Cello!") end,
})
Section:AddToggle({
    Id = "ShowHints", Name = "Show hints", Default = true,
    Callback = function(Value) print("Hints:", Value) end,
})
Section:AddSlider({
    Id = "Volume", Name = "Volume preference", Min = 0, Max = 100,
    Default = 50, Step = 1, Suffix = "%",
    Callback = function(Value) print("Volume preference:", Value) end,
})
```

## Examples and tutorial

- [Tutorial](TUTORIAL.md): load Cello, build a menu, wire callbacks, update values, and save configurations.
- [Example.lua](Example.lua): complete four-tab example using the remote library loader.
- [CustomMenu.lua](CustomMenu.lua): compact example using `MakeWindow`, `MakeTab`, and controls added directly to a tab.
- [Demo.lua](Demo.lua): standalone showcase containing both library and example.
- [Cello-Studio-Preview.rbxlx](Cello-Studio-Preview.rbxlx): downloadable Studio place. Open the file in Roblox Studio and press **Play** to see the Luma menu in a sample scene.
- [Cello.lua](Cello.lua): the library source returning the Cello table.
- [API documentation](DOCUMENTATION.md): Orion-style per-control examples, flags, notifications, binds, and configs.
- [UI-only showcase](UIOnlyExample.lua): complete reusable-library example preserving the Cello design.
- [Studio setup](STUDIO.md): optional ModuleScript installation for standard Roblox gameplay.

## Controls

`AddButton` · `AddToggle` · `AddSlider` · `AddDropdown` · `AddKeybind` / `AddBind` · `AddTextbox` · `AddColorPicker` / `AddColorpicker` · `AddLabel` · `AddParagraph`

Value controls support `Control:Get()` and `Control:Set(Value, Silent)`. Every saved control has a unique `Id`. Windows support notifications, appearance changes, configuration export/import, and explicit destruction. Use `Window:SetBackdropDim(0.18)` to adjust the black tint. `0` disables it.

## Familiar scripting API, original Cello design

```lua
local Window = Cello:MakeWindow({ Name = "My Script" })
local Tab = Window:MakeTab({ Name = "Main" })
Tab:AddToggle({ Name = "Enabled", Default = false,
    Callback = function(Value) print(Value) end,
})
```

`MakeWindow` and `MakeTab` are shorthand for `CreateWindow` and `AddTab`. Direct tab controls go into a General card on the left. Use `Tab:AddSection({Name = "Appearance", Column = 2})` for a card on the right. The existing glassy window, cello logo, sidebar, and controls keep the same design.

`Id` is optional: Cello generates one when omitted. Supply a stable `Id` (or `Flag`) when saving settings across script edits. This is a familiar construction pattern, not a claim of complete Orion API compatibility.

## Runtime and rendering

The remote snippets require a Roblox client runtime that provides `loadstring` and `game:HttpGet`. Ordinary Roblox LocalScripts use the ModuleScript route in the documentation. The library mounts to PlayerGui and does not use CoreGui, filesystem APIs, or game-specific features.

The image is the design reference. The live UI uses translucent Frames, gradients, strokes, and optional world blur, so the glass reflects the colors and lighting in the current scene. The Luma showcase was tested in Roblox Studio on desktop. See [validation](VALIDATION.md).

## Development

Run `./build.ps1` after editing the library or either showcase to regenerate the standalone and remote-loading examples. On Windows, run `./verify.ps1 -LuauDirectory C:/path/to/luau` with the official Luau CLI tools.

The loading pattern is comparable to collections such as [Roblox-Scripting-UI](https://github.com/ro0ti/Roblox-Scripting-UI). Cello's implementation is original; no third-party UI library code is included.

MIT license. See [LICENSE](LICENSE).
