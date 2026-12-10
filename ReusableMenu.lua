-- A menu factory: loading this file creates no UI.
-- Call createMenu(Cello, options). See REUSE.md for remote and Studio examples.
return function(Cello, options)
    assert(type(Cello) == "table" and type(Cello.MakeWindow) == "function",
        "ReusableMenu: pass the loaded Cello library")
    options = options or {}
    local settings = options.Settings or {}
    assert(type(settings) == "table", "ReusableMenu: Settings must be a table")
    settings.Enabled = settings.Enabled == true
    local volume = tonumber(settings.Volume)
    if not volume or volume ~= volume or math.abs(volume) == math.huge then volume = 50 end
    settings.Volume = math.clamp(math.round(volume), 0, 100)

    local window = Cello:MakeWindow({
        Name = options.Title or "My Cello Menu",
        Parent = options.Parent,
        ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
        Blur = false,
    })
    local tab = window:MakeTab({Name = "Main", Description = "Script preferences"})
    local section = tab:AddSection({Name = "Settings", Column = 1})
    local controls = {}
    controls.Enabled = section:AddToggle({
        Id = "Enabled", Name = "Enabled", Default = settings.Enabled,
        Callback = function(value)
            settings.Enabled = value
            if options.OnEnabledChanged then options.OnEnabledChanged(value) end
        end,
    })
    controls.Volume = section:AddSlider({
        Id = "Volume", Name = "Volume", Min = 0, Max = 100,
        Increment = 1, ValueName = "%", Default = settings.Volume,
        Callback = function(value)
            settings.Volume = value
            if options.OnVolumeChanged then options.OnVolumeChanged(value) end
        end,
    })
    local info = tab:AddSection({Name = "Session", Column = 2})
    info:AddParagraph("Your script, your callbacks",
        "These controls update the supplied Settings table. RightShift hides or reopens this menu.")
    info:AddButton({Name = "Close menu", Callback = function() window:Destroy() end})
    return {
        Window = window, Controls = controls, Settings = settings,
        Destroy = function() window:Destroy() end,
    }
end
