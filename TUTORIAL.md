# Cello scripting UI tutorial

## 1. Load Cello

Start your script with this line, then add the code from steps 2–4 beneath it:

```lua
local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"))()
```

You need an accessible copy of this repository, a client runtime providing `loadstring` and `game:HttpGet`, and a text editor for your script. The cello icon needs no asset upload. To try the finished showcase directly, load `Demo.lua` with the same pattern instead.

## 2. Create the window, tab, and sections

```lua
local Window = Cello:CreateWindow({
    Title = "My Cello Menu",
    Accent = Color3.fromRGB(232, 35, 255),
    Opacity = 0.70, BackdropDim = 0.18, Blur = true, ToggleKey = Enum.KeyCode.RightShift,
})
local Main = Window:AddTab({ Name = "Main", Description = "Preferences" })
local General = Main:AddSection({ Name = "General", Column = 1 })
local Appearance = Main:AddSection({ Name = "Appearance", Column = 2 })
```

Use unique tab names. Column 1 is left; Column 2 is right. Sections stack and scroll. `Opacity` ranges from 0.15 to 1; higher is more opaque. Drag the title bar to move the panel. RightShift toggles it; minus hides it and × destroys it.

## 3. Add controls and callbacks

```lua
General:AddButton({
    Name = "Hello",
    Callback = function() Window:Notify("Cello is ready.") end,
})
local Hints = General:AddToggle({
    Id = "Hints", Name = "Show hints", Default = true,
    Callback = function(Value) print("Hints preference:", Value) end,
})
General:AddSlider({
    Id = "Volume", Name = "Volume preference", Min = 0, Max = 100,
    Step = 1, Default = 50, Suffix = "%",
    Callback = function(Value) print("Volume preference:", Value) end,
})
General:AddDropdown({
    Id = "Quality", Name = "Quality preference",
    Options = { "Low", "Medium", "High" }, Default = "High",
    Callback = function(Value) print("Quality preference:", Value) end,
})
General:AddTextbox({
    Id = "Nickname", Name = "Nickname", Default = "Player", MaxLength = 32,
    Callback = function(Value) print("Nickname preference:", Value) end,
})
Appearance:AddColorPicker({
    Id = "Accent", Name = "Accent color", Default = "E823FF",
    Callback = function(Hex) Window:SetAccent(Color3.fromHex(Hex)) end,
})
Appearance:AddSlider({
    Id = "Opacity", Name = "Panel opacity", Min = 15, Max = 100, Default = 70,
    Suffix = "%", Callback = function(Value) Window:SetOpacity(Value / 100) end,
})
Appearance:AddToggle({
    Id = "Blur", Name = "Background blur", Default = true,
    Callback = function(Value) Window:SetBlur(Value, 18) end,
})
Appearance:AddKeybind({
    Id = "NotifyKey", Name = "Notification key", Default = Enum.KeyCode.F,
    Callback = function(KeyName) print("Bound key:", KeyName) end,
    OnPressed = function() Window:Notify("Keybind pressed.") end,
})
Appearance:AddLabel("Click the accent swatch for presets, or type a hex color.")
```

Callbacks connect UI choices to your own behavior. Printing a volume preference does not change a sound automatically. Defaults initialize without firing callbacks. Keybind `Callback` receives the new key name; `OnPressed` handles pressing that key.

## 4. Update values and manage the window

```lua
print(Hints:Get())
Hints:Set(false)       -- update and invoke callback
Hints:Set(true, true)  -- update silently
Window:SetAccent(Color3.fromRGB(56, 189, 248))
Window:SetOpacity(0.75)
Window:SetBackdropDim(0.18)
Window:SetBlur(true, 24)
Window:SetScale(0.9)
Window:SelectTab("Main")
Window:Notify("Settings updated.", 3)
```

Saved controls need distinct `Id` values. Invalid values raise errors. Sliders snap to step and clamp to bounds. Color controls accept a Color3 or six-digit hex string and return uppercase hex without `#`.

### Short form for further scripts

You may also write `Cello:MakeWindow({Name = "My Script"})`, `Window:MakeTab({Name = "Main"})`, and `Tab:AddToggle(...)` directly. Direct tab controls share an automatically created left-column General card. Explicit sections remain available for the original two-column layout. IDs are generated if omitted; use stable explicit IDs for portable configurations. See [CustomMenu.lua](CustomMenu.lua) for a complete example.

## 5. Save and restore configuration

```lua
local Saved = Window:ExportConfig()
Hints:Set(false)
Window:LoadConfig(Saved)
```

`Saved` is a JSON string. Keep it in memory or store it with a persistence system you control. Cello does not write local files. `Window:LoadConfig(Saved, true)` loads silently and skips callbacks that apply external effects. Unknown IDs are ignored; invalid known values reject the import before applying values.

## Practical handling

- [Example.lua](Example.lua) is the full script example. It remotely loads the library; `Demo.lua` bundles the library and example together.
- Loader URLs follow `main`. Replace `main` with a reviewed commit SHA for a fixed version.
- If `loadstring` or `HttpGet` is unavailable, use the standard [Studio ModuleScript setup](STUDIO.md#tutorial-use-in-a-normal-roblox-experience).
- BlurEffect softens the whole 3D world. The black tint is independent and can be tuned with `SetBackdropDim`. Both clear when the window is hidden.
- Keybinds pause while typing and while the window is hidden. Escape cancels key capture.
- On narrow screens, swipe across the tab bar and scroll down to reach the stacked cards.
- Use `Window:SetVisible(false)` / `Window:SetVisible(true)` to hide/show. Use `Window:Destroy()` to remove the GUI and listeners before rebuilding it.
- Demo session-save settings live only in memory. The JSON field allows manual export/import.
