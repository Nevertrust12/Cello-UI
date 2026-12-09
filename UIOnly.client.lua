-- Cello UI-only preview. Controls update UI state, appearance, and session config.
-- Install Cello.lua as ReplicatedStorage.Cello to run this LocalScript in Studio.
local Cello = require(game:GetService("ReplicatedStorage"):WaitForChild("Cello"))
local Window = Cello:MakeWindow({ Name = "Laufey — Cello Preview", Blur = true, Opacity = 0.70 })
local Preview = Window:MakeTab({ Name = "Preview", Description = "Controls & values" })
local Display = Window:MakeTab({ Name = "Display", Description = "Glass & appearance" })
local Settings = Window:MakeTab({ Name = "Settings", Description = "Session preferences" })
local Input = Preview:AddSection({ Name = "Controls", Column = 1 })
local Values = Preview:AddSection({ Name = "Preview values", Column = 2 })
local held = false
local Summary = Values:AddParagraph("Preview state", "Ready")
local function refresh()
    local flags = Window.Flags
    if not flags.previewEnabled or not flags.previewRadius or not flags.previewDistance then return end
    Summary:Set("Preview state", string.format("Enabled: %s\nInput held: %s\nRadius: %d px\nDistance: %d studs",
        tostring(flags.previewEnabled.Value),tostring(held),flags.previewRadius.Value,flags.previewDistance.Value))
end
Input:AddToggle({ Name = "Preview enabled", Default = true, Flag = "previewEnabled", Callback = refresh })
Input:AddBind({ Name = "Hold preview key", Default = Enum.KeyCode.Q, Hold = true, Flag = "previewKey",
    Callback = function(Value) held = Value; refresh() end })
Input:AddToggle({ Name = "Show preview outline", Default = true, Flag = "previewOutline",
    Callback = function(Value) Window:Notify(Value and "Outline preference on" or "Outline preference off") end })
Input:AddDropdown({ Name = "Preview mode", Options = { "Circle", "Square", "Minimal" },
    Default = "Circle", Flag = "previewMode", Callback = function(Value) Window:Notify("Preview preference: " .. Value) end })
Input:AddTextbox({ Name = "Profile name", Default = "My preview", Flag = "profileName", MaxLength = 40 })
Values:AddSlider({ Name = "Preview radius", Min = 20, Max = 500, Default = 180,
    Increment = 5, ValueName = "px", Flag = "previewRadius", Callback = refresh })
Values:AddSlider({ Name = "Preview distance", Min = 10, Max = 3000, Default = 1500,
    Increment = 10, ValueName = "studs", Flag = "previewDistance", Callback = refresh })
Values:AddSlider({ Name = "Transition preference", Min = 0, Max = 30, Default = 0,
    Increment = 0.5, Flag = "previewTransition" })
Values:AddLabel("Values are displayed locally. This preview does not select players or change gameplay.")

local Glass = Display:AddSection({ Name = "Display", Column = 1 })
Glass:AddColorpicker({ Name = "Accent color", Default = Color3.fromRGB(232,35,255), Flag = "accentColor",
    Callback = function(Value) Window:SetAccent(Value) end })
Glass:AddSlider({ Name = "Panel opacity", Min = 15, Max = 100, Default = 70, Increment = 1,
    ValueName = "%", Flag = "panelOpacity", Callback = function(Value) Window:SetOpacity(Value/100) end })
local Appearance = Display:AddSection({ Name = "Appearance", Column = 2 })
Appearance:AddToggle({ Name = "Background blur", Default = true, Flag = "backgroundBlur",
    Callback = function(Value) Window:SetBlur(Value) end })
Appearance:AddSlider({ Name = "Blur strength", Min = 0, Max = 56, Default = 18, Flag = "blurStrength",
    Callback = function(Value) Window:SetBlur(Window.Flags.backgroundBlur.Value,Value) end })
Appearance:AddToggle({ Name = "Animations", Default = true, Flag = "animations",
    Callback = function(Value) Window.Animations = Value end })

local Session = Settings:AddSection({ Name = "Session settings", Column = 1 })
local saved
Session:AddButton({ Name = "Save in this session", Callback = function()
    saved = Window:ExportConfig()
    Cello:MakeNotification({ Name = "Cello", Content = "Preview settings saved in memory.", Time = 3 })
end })
Session:AddButton({ Name = "Restore session settings", Callback = function()
    if saved then Window:LoadConfig(saved); refresh()
    else Window:Notify("Save preview settings first.") end
end })
Session:AddButton({ Name = "Print settings JSON", Callback = function()
    print(Window:ExportConfig()); Window:Notify("Settings JSON printed to Output.")
end })
local WindowControls = Settings:AddSection({ Name = "Window", Column = 2 })
WindowControls:AddLabel("RightShift toggles the window. Click the Cello button to reopen it on touch.")
WindowControls:AddButton({ Name = "Hide", Callback = function() Window:SetVisible(false) end })
WindowControls:AddButton({ Name = "Close preview", Callback = function() Window:Destroy() end })
refresh()
Cello:Init()
return Window
