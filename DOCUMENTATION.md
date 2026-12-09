# Cello Library

Version 1.3.0. A glassy Luau UI library with a cello logo, magenta accents, and a construction API inspired by [Orion](https://github.com/jensonhirst/Orion/blob/main/Documentation.md).

This page describes implemented Cello methods, not complete Orion compatibility. The remote examples load this repository's main branch; replace main with a reviewed commit SHA to pin a fixed version.

## Loading the library

```lua
local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"))()
```

This requires a client runtime providing `loadstring` and `game:HttpGet`. Ordinary Roblox LocalScripts use a ModuleScript and `require`; see [Studio setup](STUDIO.md#tutorial-use-in-a-normal-roblox-experience).

## Creating a window

```lua
local Window = Cello:MakeWindow({
    Name = "My Cello Panel", Accent = Color3.fromRGB(232, 35, 255),
    Opacity = 0.70, BackdropDim = 0.90, Blur = true, ToggleKey = Enum.KeyCode.RightShift,
    CloseCallback = function() print("Panel closed") end,
})
```

`Name` supplies the title. `Opacity` is clamped to 0.15–1. `BackdropDim` defaults to 0.18 and sets the opacity of the black layer behind the visible menu. `Blur` enables world blur independently. RightShift toggles visibility by default. Closing invokes `CloseCallback` once. `CreateWindow({Title = ...})` is also supported.

Call `Window:SetBackdropDim(opacity)` to change the tint while the window is in use. The range is 0–1, and 0 disables it. `Window:SetGlow(intensity)` adjusts the rim intensity from 0 to 1. `Window:SetCornerRadius(radius)` sets card corners from 4 to 24 pixels at 100% UI scale.

## Creating tabs and sections

```lua
local Tab = Window:MakeTab({ Name = "Main", Description = "My preferences" })
local Left = Tab:AddSection({ Name = "Controls", Column = 1 })
local Right = Tab:AddSection({ Name = "Display", Column = 2 })
```

Tab names must be unique. Columns 1 and 2 are left and right. Add controls to a section using the methods below. Those methods also work directly on Tab, where a General card is created automatically on the left.

Use `Window:SelectTab("Display")` to choose the opening tab after building its controls. Sections can take a `MinHeight` in unscaled pixels. On narrow viewports, tabs move to a horizontal scrolling bar and column 2 appears below column 1. The selection is preserved as the layout switches.

For the layouts used in the Luma showcase, pass `Inline = true` to `AddDropdown`, `AddKeybind`, or `AddColorPicker`, `Style = "Checkbox"` to `AddToggle`, or `Compact = true` to `AddSlider`. Buttons accept `Style = "Glass"` and an optional `Icon = "Save"`.

## Buttons

```lua
Left:AddButton({ Name = "Show message", Callback = function()
    Cello:MakeNotification({ Name = "Cello", Content = "Button pressed", Time = 3 })
end })
```

Button callbacks receive no argument. Control callbacks run asynchronously; errors appear in Output without breaking UI input.

## Toggles

```lua
local Enabled = Left:AddToggle({
    Name = "Preview enabled", Default = true, Flag = "previewEnabled",
    Callback = function(Value) print("Preview:", Value) end,
})
Enabled:Set(false)
print(Enabled:Get())
```

Toggle callbacks receive a boolean. Defaults initialize without firing callbacks. `Set(Value, true)` updates silently.

## Sliders

```lua
local Radius = Left:AddSlider({
    Name = "Preview radius", Min = 20, Max = 500, Default = 180,
    Increment = 5, ValueName = "px", Flag = "previewRadius",
    Callback = function(Value) print("Preview radius:", Value) end,
})
Radius:Set(200)
```

Values snap to Increment and clamp to the range. Both endpoints are reachable even if the range is uneven. Step is an alternative to Increment. ValueName adds a unit. Suffix specifies exact suffix text. Optional Color supplies a Color3 for that slider.

## Color pickers

```lua
local Accent = Right:AddColorpicker({
    Name = "Accent", Default = Color3.fromRGB(232, 35, 255), Flag = "accent",
    Callback = function(Value) Window:SetAccent(Value) end,
})
Accent:Set(Color3.fromRGB(56, 189, 248))
```

AddColorpicker uses Color3 for Callback, Get, and Value. Click the swatch to cycle presets or type a six-digit hex color. Set accepts Color3 or hex. The original AddColorPicker spelling returns uppercase hex strings instead. Both variants serialize colors as hex in configs.

## Text fields

```lua
local Profile = Left:AddTextbox({
    Name = "Profile", Default = "My profile", MaxLength = 40,
    TextDisappear = false, Flag = "profile",
    Callback = function(Value) print("Profile:", Value) end,
})
Profile:Set("Second profile")
```

Fields commit on focus loss. MaxLength counts bytes. TextDisappear clears the displayed field after a successful user commit, retaining the committed Get and Value.

## Keyboard bindings

```lua
local Action = Right:AddBind({
    Name = "Preview action", Default = Enum.KeyCode.F, Hold = false, Flag = "actionKey",
    Callback = function() Window:Notify("Preview action pressed") end,
})
Action:Set(Enum.KeyCode.G)
Right:AddBind({
    Name = "Hold preview", Default = Enum.KeyCode.Q, Hold = true, Flag = "holdKey",
    Callback = function(IsHeld) print("Preview key held:", IsHeld) end,
})
```

Press bindings invoke Callback without an argument. Hold bindings send true on press and false on release. Get and Value return a keyboard KeyCode. Click the control to rebind; Escape cancels. Bindings pause while typing or hidden. Hiding or losing focus releases held binds. Mouse-button binds are not included.

AddKeybind remains available with `Callback(keyName)` for rebinding and `OnPressed(KeyCode)` for pressing; its Get and Value return the key name string.

## Dropdowns

```lua
local Mode = Left:AddDropdown({
    Name = "Preview mode", Options = { "Circle", "Square" }, Default = "Circle", Flag = "mode",
    Callback = function(Value) print("Preview mode:", Value) end,
})
Mode:Set("Square")
Mode:Refresh({ "Minimal", "Expanded" }, true)
Mode:Refresh({ "Compact" }, false)
```

Refresh with true replaces options; false appends new unique strings. A valid selection is preserved. Otherwise the first option is selected and its callback runs. Empty replacement lists are rejected. Menus expand inline.

## Labels and paragraphs

```lua
local Status = Right:AddLabel("Ready")
Status:Set("Updated")
local Details = Right:AddParagraph("Preview state", "Preferences are local")
Details:Set("Preview state", "The local preferences changed")
```

Labels return Set, Get, and Instance. Paragraphs return Set and Instance and grow for wrapped text.

## Notifications

```lua
Cello:MakeNotification({ Name = "Saved", Content = "Settings saved in this session", Time = 3 })
Window:Notify("Short message", 3)
```

Library notifications use the most recently created active window. Only the newest toast is displayed. Notification images are not implemented.

## Flags and configurations

```lua
print(Window.Flags.previewEnabled.Value)
print(Cello.Flags.previewRadius.Value)
local Saved = Window:ExportConfig()
Window:LoadConfig(Saved)
```

Flag and Id identify controls. Omitted identifiers are generated; stable explicit IDs make settings portable across script edits. Window.Flags belongs to that window; Cello.Flags points to the most recently created window. Value updates even when Set is silent.

ExportConfig returns JSON. GetConfig returns a Lua table. Set `Save = false` to exclude a value control. Other value controls are included by default. LoadConfig accepts either format and reads existing version 1 configs. It validates and applies all known values before scheduling changed callbacks in control creation order. Unknown IDs are ignored. Pass true as the second argument to skip callbacks.

Persistence is explicit: store the JSON yourself. The preview saves only in session memory. Cello does not implement executor file saving, ConfigFolder, premium gates, or Orion intro screens.

## Initialization and cleanup

```lua
Cello:Init()
Window:SetVisible(false)
Window:SetVisible(true)
Window:SelectTab("Main")
```

Controls are created immediately. Init is optional; it checks that a window exists and refreshes sizing. Use `Window:Destroy()` to remove one window and its input listeners and owned blur. Use `Cello:Destroy()` to remove all windows created by this library instance. Destroy old windows before rebuilding.

## Complete UI-only example

- [UIOnlyExample.lua](UIOnlyExample.lua): reusable-library version.
- [UIOnly.lua](UIOnly.lua): standalone bundle.
- [UIOnly.client.lua](UIOnly.client.lua): Studio LocalScript version.

This showcase demonstrates preferences, appearance controls, hold-key state, and session configuration. [Demo.lua](Demo.lua) is the separate Luma layout showcase exercised in Studio. See [validation](VALIDATION.md).
