-- Put Cello.lua in a ReplicatedStorage ModuleScript named Cello.
-- Put this file in a LocalScript under StarterPlayer > StarterPlayerScripts.
local Cello = require(game:GetService("ReplicatedStorage"):WaitForChild("Cello"))
local window = Cello:CreateWindow({ Title = "Luma UI", Blur = true, Opacity = 0.75 })
local player = window:AddTab({ Name = "Player", Description = "Gameplay & character" })
local display = window:AddTab({ Name = "Display", Description = "Interface & visuals" })
local audio = window:AddTab({ Name = "Audio", Description = "Volume & sound" })
local settings = window:AddTab({ Name = "Settings", Description = "General & advanced" })

local savedConfig
local function settingsJSON()
    return window:ExportConfig()
end
local function saveSettings()
    savedConfig = settingsJSON()
    window:Notify("Saved for this session. Export JSON from Settings to keep a copy.")
end
local interface = display:AddSection({ Name = "Display", MinHeight = 454 })
interface:AddKeybind({ Id = "interfaceKey", Name = "Interface key", Default = Enum.KeyCode.RightShift, Inline = true,
    Callback = function(key) window.ToggleKey = Enum.KeyCode[key] end })
interface:AddDropdown({ Id = "theme", Name = "Theme", Default = "Glass", Options = { "Glass" }, Inline = true })
interface:AddSlider({ Id = "opacity", Name = "Panel opacity", Min = 15, Max = 100, Default = 75,
    Suffix = "%", Callback = function(value) window:SetOpacity(value/100) end })
interface:AddColorPicker({ Id = "accent", Name = "Accent color", Default = "E823FF", Inline = true,
    Callback = function(hex) window:SetAccent(Color3.fromHex(hex)) end })
interface:AddDropdown({ Id = "scale", Name = "UI scale", Default = "100%", Inline = true,
    Options = { "75%", "90%", "100%", "110%", "125%" },
    Callback = function(value) window:SetScale(tonumber(value:match("%d+"))/100) end })

local appearance = display:AddSection({ Name = "Appearance", Column = 2 })
local function updateBlur()
    window:SetBlur(window.Flags.blur.Value,window.Flags.blurSize.Value)
end
appearance:AddToggle({ Id = "blur", Name = "Background blur", Default = true, Style = "Checkbox",
    Callback = updateBlur })
appearance:AddSlider({ Id = "blurSize", Name = "Blur strength", Min = 0, Max = 56, Default = 24, Compact = true,
    Callback = updateBlur })
appearance:AddSlider({ Id = "glow", Name = "Glow intensity", Min = 0, Max = 1, Step = 0.01, Default = 0.35, Compact = true,
    Callback = function(value) window:SetGlow(value) end })
appearance:AddSlider({ Id = "cornerRadius", Name = "Corner radius", Min = 4, Max = 24, Default = 12, Compact = true,
    Callback = function(value) window:SetCornerRadius(value) end })
updateBlur()
local preferences = display:AddSection({ Name = "Preferences", Column = 2 })
preferences:AddToggle({ Id = "animations", Name = "Animations", Default = true, Style = "Checkbox",
    Callback = function(value) window.Animations = value end })
preferences:AddButton({ Name = "Save settings", Style = "Glass", Icon = "Save", Callback = saveSettings })

local profile = player:AddSection({ Name = "Profile" })
profile:AddTextbox({ Id = "nickname", Name = "Display nickname", Default = "Player", MaxLength = 32,
    Callback = function(value) window:Notify("Nickname preference: " .. value) end })
profile:AddLabel("These are local UI preferences. Connect callbacks to your own game systems.")
local sound = audio:AddSection({ Name = "Audio" })
sound:AddSlider({ Id = "volume", Name = "Music volume", Min = 0, Max = 100, Default = 50,
    Suffix = "%", Callback = function(value) window:Notify("Music preference: " .. value .. "%") end })
sound:AddToggle({ Id = "mute", Name = "Mute music", Default = false,
    Callback = function(value) window:Notify(value and "Mute preference on" or "Mute preference off") end })

local config = settings:AddSection({ Name = "Configuration" })
config:AddButton({ Name = "Save session settings", Callback = saveSettings })
config:AddButton({ Name = "Restore session settings", Callback = function()
    if savedConfig then window:LoadConfig(savedConfig); window:Notify("Session settings restored.")
    else window:Notify("Save session settings first.") end
end })
local json = config:AddTextbox({ Id = "configInput", Name = "Import / export JSON", MaxLength = 20000, Save = false })
config:AddButton({ Name = "Export JSON to field", Callback = function()
    json:Set(settingsJSON(),true)
    window:Notify("Select the JSON field and copy its contents.")
end })
config:AddButton({ Name = "Import JSON from field", Callback = function()
    local ok,err = pcall(function() window:LoadConfig(json:Get()) end)
    window:Notify(ok and "Configuration imported." or ("Import failed: " .. tostring(err)),5)
end })
local help = settings:AddSection({ Name = "Window", Column = 2 })
help:AddLabel("Drag the title bar. RightShift hides or opens Cello. The Cello button reopens it on touch.")
help:AddButton({ Name = "Hide window", Callback = function() window:SetVisible(false) end })
help:AddButton({ Name = "Destroy window", Callback = function() window:Destroy() end })
window:SelectTab("Display")
return window
