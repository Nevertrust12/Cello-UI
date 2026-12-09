-- Reusable Cello library example. The library keeps the original glassy design.
-- Remote URL becomes available after the repository is published.
local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"))()

local Window = Cello:MakeWindow({ Name = "My Cello Script" })
local Main = Window:MakeTab({ Name = "Main", Description = "My script controls" })

Main:AddButton({
    Name = "Test notification",
    Callback = function() Window:Notify("My script is connected to Cello.") end,
})

local Enabled = Main:AddToggle({
    Id = "ShowHints", Name = "Show hints", Default = true,
    Callback = function(Value) print("Show hints:", Value) end,
})

Main:AddSlider({
    Id = "Volume", Name = "Volume preference", Min = 0, Max = 100,
    Step = 1, Default = 50, Suffix = "%",
    Callback = function(Value) print("Volume preference:", Value) end,
})

Main:AddDropdown({
    Id = "Quality", Name = "Quality preference",
    Options = { "Low", "Medium", "High" }, Default = "High",
    Callback = function(Value) print("Quality preference:", Value) end,
})

-- Explicit sections preserve the original two-column card layout.
local Right = Main:AddSection({ Name = "Appearance", Column = 2 })
Right:AddColorPicker({
    Id = "Accent", Name = "Accent color", Default = "E823FF",
    Callback = function(Hex) Window:SetAccent(Color3.fromHex(Hex)) end,
})
Right:AddButton({
    Name = "Toggle hints from code",
    Callback = function() Enabled:Set(not Enabled:Get()) end,
})

return Window
