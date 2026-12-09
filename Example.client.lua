-- Put Cello.lua in a ReplicatedStorage ModuleScript named Cello.
-- Put this file in a LocalScript under StarterPlayer > StarterPlayerScripts.
local Cello = require(game:GetService("ReplicatedStorage"):WaitForChild("Cello"))
local window = Cello:CreateWindow({ Title = "Cello UI", Blur = true, Opacity = 0.70 })
local display = window:AddTab({ Name = "Display", Description = "Interface & visuals" })
local player = window:AddTab({ Name = "Player", Description = "Profile & preferences" })
local audio = window:AddTab({ Name = "Audio", Description = "Volume & sound" })
local settings = window:AddTab({ Name = "Settings", Description = "Config & controls" })

local interface = display:AddSection({ Name = "Display" })
interface:AddKeybind({ Id = "interfaceKey", Name = "Interface key", Default = Enum.KeyCode.RightShift,
    Callback = function(key) window.ToggleKey = Enum.KeyCode[key] end })
interface:AddDropdown({ Id = "theme", Name = "Theme", Default = "Glass", Options = { "Glass" } })
interface:AddSlider({ Id = "opacity", Name = "Panel opacity", Min = 15, Max = 100, Default = 70,
    Suffix = "%", Callback = function(value) window:SetOpacity(value/100) end })
interface:AddColorPicker({ Id = "accent", Name = "Accent color", Default = "E823FF",
    Callback = function(hex) window:SetAccent(Color3.fromHex(hex)) end })
interface:AddDropdown({ Id = "scale", Name = "UI scale", Default = "100%",
    Options = { "75%", "90%", "100%", "110%", "125%" },
    Callback = function(value) window:SetScale(tonumber(value:match("%d+"))/100) end })

local appearance = display:AddSection({ Name = "Appearance", Column = 2 })
local blurEnabled, blurSize = true,18
appearance:AddToggle({ Id = "blur", Name = "Background blur", Default = true,
    Callback = function(value) blurEnabled = value; window:SetBlur(blurEnabled,blurSize) end })
appearance:AddSlider({ Id = "blurSize", Name = "Blur strength", Min = 0, Max = 56, Default = 18,
    Callback = function(value) blurSize = value; window:SetBlur(blurEnabled,blurSize) end })
appearance:AddLabel("Glass uses layered transparency. Blur softens the entire 3D scene.")
local preferences = display:AddSection({ Name = "Preferences", Column = 2 })
preferences:AddToggle({ Id = "animations", Name = "Animations", Default = true,
    Callback = function(value) window.Animations = value end })
preferences:AddButton({ Name = "Test notification", Callback = function() window:Notify("Cello is ready.") end })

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
local savedConfig
config:AddButton({ Name = "Save session settings", Callback = function()
    local data = window:GetConfig(); data.Values.configInput = nil
    savedConfig = game:GetService("HttpService"):JSONEncode(data)
    window:Notify("Saved in this session. Export JSON for persistent storage.")
end })
config:AddButton({ Name = "Restore session settings", Callback = function()
    if savedConfig then window:LoadConfig(savedConfig); window:Notify("Session settings restored.")
    else window:Notify("Save session settings first.") end
end })
local json = config:AddTextbox({ Id = "configInput", Name = "Import / export JSON", MaxLength = 20000 })
config:AddButton({ Name = "Export JSON to field", Callback = function()
    local data = window:GetConfig(); data.Values.configInput = nil
    json:Set(game:GetService("HttpService"):JSONEncode(data),true)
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
