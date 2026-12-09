# Cello UI

A single-file, glass-style Roblox GUI library with an asset-free cello logo, magenta accents, sidebar navigation, two-column cards, and reusable controls.

![Cello visual concept](concept.png)

The image is the design reference. The implementation uses layered translucent Frames, gradients, UIStroke borders, and an optional BlurEffect that softens the 3D world. An independent 18% black tint darkens the game view while the menu is visible. Scene lighting and graphics quality affect the glass and blur.

## Files

| File | Purpose |
| --- | --- |
| `Cello.lua` | Dependency-free library returning the Cello table |
| `Example.client.lua` | Full four-tab example for a standard Roblox LocalScript |
| `Demo.lua` | Library and example bundled together; returns the created window |
| `Loader.lua` | Loads the bundled demo in a compatible client runtime |
| `concept.png` | Approved visual direction |
| `LICENSE` | MIT license |
| `build.ps1` | Regenerates the standalone demo after source changes |
| `verify.ps1`, `TestHarness.luau` | Reproducible Luau compiler and behavior checks |

## Quick loadstring demo

This form requires a Roblox **client runtime that already exposes both `loadstring` and `game:HttpGet`**. These are not both available in a standard Roblox LocalScript. The library itself uses ordinary PlayerGui and Roblox services; it does not require filesystem APIs or CoreGui access.

```lua
local window = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Demo.lua"
))()
```

To load only the library and build your own menu:

```lua
local Cello = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"
))()
local window = Cello:CreateWindow({ Title = "My Cello Menu" })
local tab = window:AddTab({ Name = "Home", Description = "My game settings" })
local section = tab:AddSection({ Name = "Preferences" })
section:AddToggle({
    Id = "showHints", Name = "Show hints", Default = true,
    Callback = function(enabled) print("Show hints:", enabled) end,
})
```

The URLs above follow `main` and receive future changes. For a fixed build, replace `main` with a reviewed commit SHA. `Loader.lua` adds explicit client and compiler checks around the same demo.

## Tutorial: use in a normal Roblox experience

### Materials

- Roblox Studio and an experience you can edit.
- `Cello.lua` and `Example.client.lua` from this repository.
- Explorer, Properties, and Output visible in Studio.

### Steps

1. In **ReplicatedStorage**, insert a **ModuleScript** and name it **Cello**.
2. Open it, remove its default contents, and paste the complete contents of `Cello.lua`.
3. Under **StarterPlayer > StarterPlayerScripts**, insert a **LocalScript** named **CelloDemo**.
4. Paste the complete contents of `Example.client.lua` into that LocalScript.
5. Press **Play**. The example opens on the Display tab.
6. Drag the title bar to move it. Press **RightShift** or the minus button to hide it. Press RightShift again or tap the **Cello** button to reopen it. The close button destroys it.
7. Change panel opacity, accent color, blur strength, and scale. Click the accent swatch to cycle presets, or type a six-digit hex color and leave the field.
8. On **Settings**, use **Save session settings**, change some controls, and then **Restore session settings**. To transfer settings across sessions, use the JSON export/import field.
9. Replace the demonstration callbacks with your own game behavior. The Audio and Player examples only report preference changes; they do not change sounds or character properties automatically.

This ModuleScript route needs neither HTTP requests nor `LoadStringEnabled`. Standard Roblox `loadstring` is server-only when enabled; enabling it does not add it to LocalScripts. A server cannot run this interactive client GUI for a player by evaluating the demo. Use the LocalScript setup above for published experiences.

## Build a menu

Use this in a LocalScript after installing the Cello ModuleScript:

```lua
local Cello = require(game:GetService("ReplicatedStorage"):WaitForChild("Cello"))
local window = Cello:CreateWindow({
    Title = "Cello UI",
    Accent = Color3.fromRGB(232, 35, 255),
    Opacity = 0.70, -- opacity, not transparency: 0.15 through 1
    BackdropDim = 0.18,
    Blur = true,
    ToggleKey = Enum.KeyCode.RightShift,
})

local tab = window:AddTab({ Name = "Display", Description = "Interface & visuals" })
local left = tab:AddSection({ Name = "Display", Column = 1 })
local right = tab:AddSection({ Name = "Appearance", Column = 2 })

local hints = left:AddToggle({
    Id = "hints", Name = "Show hints", Default = true,
    Callback = function(value) print("Hints:", value) end,
})

left:AddSlider({
    Id = "opacity", Name = "Panel opacity", Min = 15, Max = 100,
    Step = 1, Default = 70, Suffix = "%",
    Callback = function(value) window:SetOpacity(value / 100) end,
})

left:AddDropdown({
    Id = "quality", Name = "Quality preference",
    Options = { "Low", "Medium", "High" }, Default = "High",
    Callback = function(value) print("Quality preference:", value) end,
})

left:AddColorPicker({
    Id = "accent", Name = "Accent color", Default = "E823FF",
    Callback = function(hex) window:SetAccent(Color3.fromHex(hex)) end,
})

right:AddKeybind({
    Id = "notifyKey", Name = "Notification key", Default = Enum.KeyCode.F,
    Callback = function(keyName) print("Bound to:", keyName) end,
    OnPressed = function() window:Notify("Keybind pressed.") end,
})

right:AddTextbox({
    Id = "nickname", Name = "Nickname", Default = "Player", MaxLength = 32,
    Callback = function(value) print("Nickname:", value) end,
})

right:AddButton({ Name = "Toggle hints", Callback = function()
    hints:Set(not hints:Get())
end })
right:AddLabel("Click a keybind and press a keyboard key. Escape cancels binding.")
```

## API reference

### Windows

| Method | Behavior |
| --- | --- |
| `Cello:CreateWindow(options)` | Client-only; returns a window, mounts under LocalPlayer.PlayerGui by default |
| `window:AddTab({Name, Description})` | Adds a unique sidebar tab; returns tab |
| `window:SelectTab(name)` | Selects a previously added tab |
| `window:SetVisible(boolean)` | Shows/hides the panel; restores a touch-friendly reopen button |
| `window:SetAccent(Color3)` | Updates shared accents and logos |
| `window:SetOpacity(number)` | Sets all glass surface opacity, clamped to 0.15–1 |
| `window:SetBackdropDim(number)` | Sets black tint opacity from 0–1. Set to 0 to disable it |
| `window:SetBlur(boolean, strength?)` | Enables/disables this window's world blur; strength 0–56 |
| `window:SetGlow(number)` | Sets the glass rim intensity from 0–1 |
| `window:SetCornerRadius(number)` | Sets the card corner radius from 4–24 pixels at 100% scale |
| `window:SetScale(number)` | Requested scale 0.5–1.5; reduced further when needed to fit the screen |
| `window:Notify(text, seconds?)` | Shows the latest toast; defaults to 3 seconds |
| `window:GetConfig()` | Returns `{Version = 1, Values = {...}}` |
| `window:ExportConfig()` | Returns the config as a JSON string |
| `window:LoadConfig(tableOrJson, silent?)` | Validates all known values before applying; ignores unknown IDs |
| `window:Destroy()` | Disconnects library input listeners and destroys its GUI and blur |

Additional window options: `Name`, `Parent` (a PlayerGui), and `DisplayOrder`. Set `window.Animations = false` for immediate control updates. Initial controls do not fire callbacks; callbacks run asynchronously when values change. Callback failures are reported in Output without breaking input handling.

### Tabs and sections

```lua
local tab = window:AddTab({ Name = "Settings", Description = "Preferences" })
local section = tab:AddSection({ Name = "General", Column = 2 })
```

Sections stack vertically within their selected column. Each tab scrolls. Dropdown options expand inline rather than covering other controls.

### Controls

All value controls support `Name`, `Default`, and `Callback`. Supply a unique nonempty `Id` (or `Flag`) for stable saved settings; omitted IDs are generated. They return handles with `handle:Get()` and `handle:Set(value, silent?)`. `Set` validates values; silent updates skip callbacks. Defaults update the UI without invoking callbacks.

| Method | Additional options / values |
| --- | --- |
| `section:AddToggle(options)` | Boolean |
| `section:AddSlider(options)` | `Min`, `Max`, `Step`, `Suffix`; finite numbers, snapped to step and clamped |
| `section:AddDropdown(options)` | Nonempty `Options` array of unique strings; value must match an option |
| `section:AddKeybind(options)` | Keyboard KeyCode or key name; `Callback` gets key name, `OnPressed` gets KeyCode |
| `section:AddTextbox(options)` | `Placeholder`, `MaxLength` in bytes (default 120); commits on focus loss |
| `section:AddColorPicker(options)` | Color3 or six-digit hex; `Get` / `Callback` use uppercase hex without `#`; swatch cycles presets |
| `section:AddButton({Name, Callback})` | Returns TextButton; no saved value or ID |
| `section:AddLabel(text)` | Returns a handle with Set, Get, and Instance; intended for short notes |

Keybinds do not fire while typing, when Roblox has processed the input, or while the window is hidden. A window toggle key takes priority over a matching action keybind. The capture control accepts keyboard keys; Escape cancels.

## Configuration handling

```lua
local json = window:ExportConfig()
-- Store this string using your own persistence system.
window:LoadConfig(json)       -- updates values and invokes changed callbacks
window:LoadConfig(json, true) -- updates values without invoking callbacks
```

The demo saves settings only in memory for the current session. Cello does not write local files or automatically create DataStores. For persistent settings in your own experience, send the preference values to a server script through your own RemoteEvent, validate them there, and store them with DataStoreService. Do not send executable code through a remote. A silent config load does not apply external game-side effects because callbacks are skipped.

## Practical notes and troubleshooting

| Symptom | Handling |
| --- | --- |
| `loadstring unavailable` / `HttpGet` error | Use the ModuleScript + LocalScript tutorial for normal Studio gameplay. |
| `Cello UI must run on the client` | Move initialization to a LocalScript under StarterPlayerScripts. |
| Waiting forever for `Cello` | Check the ModuleScript is named exactly `Cello` in ReplicatedStorage. |
| No visible blur | Enable Blur and increase strength; device graphics quality can affect rendering. Another larger BlurEffect takes priority. |
| Everything behind the menu is blurred | BlurEffect affects the 3D world globally. Disable it for transparency without world blur. |
| Need to reach more tabs or cards on a phone | Swipe across the tab bar and scroll down through the stacked cards. |
| Panel hidden | Press the current toggle key or tap the bottom-left Cello button. |
| Panel closed using × | It was destroyed. Run the initialization again to create a new window. |
| Callback fails | Check Output for `[Cello callback]`; callbacks must implement your game's own behavior. |
| Config import rejected | Use Version 1, valid control IDs and values; invalid known values reject the load before any values change. |
| Duplicate windows after rerunning | Keep the returned window and call `window:Destroy()` before rebuilding. |

The asset-free logo uses small line segments. The controls use standard Roblox Instances and need no image upload. The UI survives character respawns until destroyed. Each window owns its own BlurEffect and removes only that effect on cleanup.

## Validation

The source is designed for client use. The desktop Studio Play session verified the complete Display layout and the dim while opening, hiding, and closing the UI. See [validation](VALIDATION.md) for compilation, automated behavior checks, and device test coverage.

## Roblox references

- [ServerScriptService.LoadStringEnabled](https://create.roblox.com/docs/reference/engine/classes/ServerScriptService#LoadStringEnabled)
- [Script capabilities: loadstring is server-only](https://create.roblox.com/docs/scripting/capabilities)
- [BlurEffect behavior](https://create.roblox.com/docs/reference/engine/classes/BlurEffect)
- [UI size modifiers](https://create.roblox.com/docs/ui/size-modifiers)

## License

MIT. See [LICENSE](LICENSE).
