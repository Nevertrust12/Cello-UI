# Reuse Cello in your scripts

Cello works across Roblox client scripts. Load the library once in your script, then create your own controls or use the reusable menu factory below. Loading the library alone does not create a window or convert an existing GUI.

## Choose the right file

| File | What it returns or does |
| --- | --- |
| [Cello.lua](Cello.lua) | Returns the library table. No demo window. |
| [LibraryLoader.lua](LibraryLoader.lua) | Downloads and returns the library, with readable download, compile, and initialization errors. Also works as an optional Studio ModuleScript wrapper. |
| [ReusableMenu.lua](ReusableMenu.lua) | Returns a function that builds a menu from your settings and callbacks. Does not load the library or create a window until called. |
| [Loader.lua](Loader.lua) / [Demo.lua](Demo.lua) | Opens the showcase. Use these to preview Cello. |

## Remote runtime: build your own menu

Run on a Roblox client with `loadstring` and `game:HttpGet` available. These examples track main; the direct Cello.lua URL can be changed to a reviewed commit SHA when you need a fixed library version.

```lua
local Cello = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/LibraryLoader.lua"
))()

local settings = { Enabled = false }
local Window = Cello:MakeWindow({ Name = "My Script", Blur = false })
local Tab = Window:MakeTab({ Name = "Main" })
local Status = Tab:AddLabel("Disabled")

local Enabled = Tab:AddToggle({
    Id = "Enabled",
    Name = "Enabled",
    Default = settings.Enabled,
    Callback = function(value)
        settings.Enabled = value
        Status:Set(value and "Enabled" or "Disabled")
        -- Call your script's existing enable/disable function here.
    end,
})

-- Your existing script can read settings.Enabled.
-- Programmatic changes go through the control to update the UI too:
Enabled:Set(true)
-- When finished with this menu: Window:Destroy()
```

Defaults initialize without running callbacks. `Set(value)` schedules the callback asynchronously. `Set(value, true)` updates the control silently; update your settings table yourself when using silent changes.

## Remote runtime: reuse a ready-made menu

```lua
local Cello = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/LibraryLoader.lua"
))()
local createMenu = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/ReusableMenu.lua"
))()

local settings = { Enabled = false, Volume = 50 }
local menu = createMenu(Cello, {
    Title = "My Script",
    Settings = settings,
    OnEnabledChanged = function(value)
        print("Enabled:", value)
    end,
    OnVolumeChanged = function(value)
        print("Volume:", value)
    end,
})

-- menu.Settings is the same table as settings.
-- menu.Controls.Enabled:Set(true) updates the control and schedules its callback.
-- menu.Window gives access to Notify, ExportConfig, SetVisible, etc.
-- Call menu:Destroy() before replacing this menu in the same script.
```

The factory normalizes Enabled to a boolean and Volume to an integer from 0 to 100. Replace the print callbacks with your script's functions. Pass Parent or ToggleKey when you need a custom GUI parent or menu key.

## Roblox Studio: no loadstring required

1. Create a ModuleScript named `Cello` in ReplicatedStorage and paste [Cello.lua](Cello.lua) into it.
2. For the ready-made menu, create another ModuleScript named `ReusableMenu` there and paste [ReusableMenu.lua](ReusableMenu.lua) into it.
3. Put this LocalScript in StarterPlayer > StarterPlayerScripts:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cello = require(ReplicatedStorage:WaitForChild("Cello"))
local createMenu = require(ReplicatedStorage:WaitForChild("ReusableMenu"))
local settings = { Enabled = false, Volume = 50 }

local menu = createMenu(Cello, {
    Title = "My Studio Menu",
    Settings = settings,
    OnEnabledChanged = function(value)
        print("Enabled:", value)
    end,
    OnVolumeChanged = function(value)
        print("Volume:", value)
    end,
})

script.Destroying:Connect(function()
    menu:Destroy()
end)
```

For a custom menu, use the first example's window and control construction after the `require` line. The optional LibraryLoader ModuleScript can sit beside Cello and be required from a LocalScript; this route uses local require and makes no HTTP request. See [STUDIO.md](STUDIO.md) for the full installation guide.

## Replace an existing GUI

Keep your script's settings and action functions. Rebuild its buttons, toggles, sliders, and labels with Cello and connect their Callback functions to the existing actions. Once the new menu is wired, destroy the old ScreenGui and disconnect its input listeners. Loading another library cannot infer those connections automatically.

Use one Cello instance for windows that should share library-level flags and notifications. Separate remote loads create independent library instances. Keep each menu handle and destroy that menu before recreating it. Window:Destroy removes that window; Cello:Destroy removes every window created by that library instance.

Configurations remain explicit: use Window:ExportConfig and Window:LoadConfig, then store the JSON through your own persistence system. The reusable example keeps preferences in memory.

## Troubleshooting

| Result | Check |
| --- | --- |
| No window after loading Cello | This is expected. Call MakeWindow or the menu factory. |
| A showcase opens unexpectedly | Use Cello.lua or LibraryLoader.lua instead of Loader.lua or Demo.lua. |
| loadstring is unavailable | Use the Studio ModuleScript setup. A library cannot add this runtime feature. |
| Library download failed | Check access to raw.githubusercontent.com and retry loading. The loader does not silently substitute a demo. |
| A control changes but your script does not | Wire its Callback to your settings or action function; defaults do not fire callbacks. |
| A label does not update | Use label:Set("New text"), not label.Text. |
| Duplicate menus | Keep the previous handle and call menu:Destroy() or Window:Destroy() before rebuilding. |

[Full API reference](DOCUMENTATION.md) · [Existing tutorial](TUTORIAL.md)

Validation: these additions were reviewed for API compatibility and checked in the GitHub editor. They have not been executed in Roblox Studio or a live client as part of this update.
