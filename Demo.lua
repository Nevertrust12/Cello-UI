-- Cello UI: standalone library and showcase bundle.
local Cello = (function()
-- Cello UI v1.2.0 | MIT | https://github.com/Nevertrust12/Cello-UI
-- Single-file client library: require(ModuleScript) or loadstring(source)().
local Cello = { Version = "1.2.0", Flags = {}, _windows = {} }
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local WHITE = Color3.fromRGB(246, 240, 255)
local MUTED = Color3.fromRGB(188, 179, 207)
local PANEL = Color3.fromRGB(29, 23, 43)
local Window, Tab, Section = {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

local function new(class, props, parent)
    local object = Instance.new(class)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end
local function corner(object, radius)
    return new("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
end
local function stroke(object, color, transparency)
    return new("UIStroke", { Color = color or WHITE, Transparency = transparency or 0.8,
        Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
end
local function padding(object, amount)
    new("UIPadding", { PaddingLeft = UDim.new(0, amount), PaddingRight = UDim.new(0, amount),
        PaddingTop = UDim.new(0, amount), PaddingBottom = UDim.new(0, amount) }, object)
end
local function list(object, gap)
    return new("UIListLayout", { Padding = UDim.new(0, gap or 8),
        SortOrder = Enum.SortOrder.LayoutOrder }, object)
end
local function text(parent, value, position, size, fontSize, color)
    return new("TextLabel", { BackgroundTransparency = 1, Text = value or "",
        Position = position or UDim2.new(), Size = size or UDim2.fromScale(1, 1),
        Font = Enum.Font.Gotham, TextSize = fontSize or 13, TextColor3 = color or WHITE,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, parent)
end
local function button(parent, value, position, size)
    local b = new("TextButton", { Text = value, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextColor3 = WHITE, AutoButtonColor = false, BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.92, Position = position, Size = size }, parent)
    corner(b, 7); stroke(b)
    return b
end
local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end
local function callback(fn, value)
    if type(fn) ~= "function" then return end
    task.spawn(function()
        local ok, err = pcall(fn, value)
        if not ok then warn("[Cello callback] " .. tostring(err)) end
    end)
end
local function isPointerStart(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end
local function isPointerMove(start, input)
    return input == start or (start.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement)
end
local function isPointerEnd(start, input)
    return input == start or (start.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1)
end
function Window:_connect(signal, fn)
    local connection = signal:Connect(fn)
    table.insert(self._connections, connection)
    return connection
end
function Window:_paint(fn)
    table.insert(self._painters, fn)
    fn()
end
function Window:_tween(object, props)
    if self.Animations then
        TweenService:Create(object, TweenInfo.new(0.16, Enum.EasingStyle.Quad), props):Play()
    else
        for key, value in pairs(props) do object[key] = value end
    end
end
function Window:_glass(parent, position, size, opacity)
    local frame = new("Frame", { Position = position, Size = size, BackgroundColor3 = PANEL,
        BackgroundTransparency = 1 - (opacity or self.Opacity), BorderSizePixel = 0 }, parent)
    corner(frame, 12); stroke(frame, WHITE, 0.78)
    new("UIGradient", { Rotation = 105,
        Color = ColorSequence.new(Color3.fromRGB(112, 92, 136), Color3.fromRGB(27, 24, 40)),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(0.45, 0.42), NumberSequenceKeypoint.new(1, 0.12) }) }, frame)
    table.insert(self._glassFrames, frame)
    return frame
end

-- Asset-free cello outline; normalized segments keep the logo sharp at any UI scale.
function Window:_cello(parent, position, height)
    local icon = new("Frame", { BackgroundTransparency = 1, Position = position,
        Size = UDim2.fromOffset(height * 0.56, height) }, parent)
    local outline = { {0.46,0.05},{0.40,0.02},{0.35,0.06},{0.40,0.11},{0.46,0.10},
        {0.46,0.33},{0.30,0.35},{0.21,0.42},{0.24,0.49},{0.34,0.55},{0.30,0.61},
        {0.14,0.70},{0.12,0.79},{0.23,0.86},{0.42,0.88},{0.58,0.88},
        {0.77,0.86},{0.88,0.79},{0.86,0.70},{0.70,0.61},{0.66,0.55},
        {0.76,0.49},{0.79,0.42},{0.70,0.35},{0.54,0.33},{0.54,0.10} }
    local function segment(a, b, thickness)
        local dx, dy = (b[1]-a[1])*height*0.56, (b[2]-a[2])*height
        local line = new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5,0.5),
            Position = UDim2.fromScale((a[1]+b[1])/2,(a[2]+b[2])/2),
            Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy), thickness or 1.5),
            Rotation = math.deg(math.atan2(dy,dx)), BackgroundColor3 = self.Accent }, icon)
        corner(line, 2)
        self:_paint(function() line.BackgroundColor3 = self.Accent end)
    end
    for i = 1, #outline-1 do segment(outline[i], outline[i+1]) end
    segment({0.50,0.12},{0.50,0.94},1)
    segment({0.37,0.73},{0.63,0.73},1)
    segment({0.50,0.88},{0.50,1},1.5)
    return icon
end

function Cello:CreateWindow(options)
    options = options or {}
    assert(RunService:IsClient() and Players.LocalPlayer, "Cello UI must run on the client. Use a LocalScript in Studio.")
    local self = setmetatable({ Accent = options.Accent or Color3.fromRGB(232, 35, 255),
        Opacity = math.clamp(options.Opacity or 0.70, 0.15, 1), Animations = true,
        ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift, _connections = {},
        _painters = {}, _glassFrames = {}, _controls = {}, _controlOrder = {}, _tabs = {}, _destroyed = false,
        _visible = true, _blurEnabled = options.Blur ~= false, _blurSize = 18, _scale = 1,
        Flags = {}, _closeCallback = options.CloseCallback }, Window)
    self.Gui = new("ScreenGui", { Name = options.Name or "CelloUI", ResetOnSpawn = false,
        DisplayOrder = options.DisplayOrder or 30, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
        options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"))
    self._blur = new("BlurEffect", { Name = "CelloBlur", Size = self._blurSize,
        Enabled = self._blurEnabled }, Lighting)
    self._surface = new("Frame", { Name = "Viewport", BackgroundTransparency = 1,
        Size = UDim2.fromScale(1,1) }, self.Gui)
    self.Root = self:_glass(self._surface, UDim2.fromScale(0.5,0.5), UDim2.fromOffset(940,580))
    self.Root.Name = "Window"
    self.Root.AnchorPoint = Vector2.new(0.5,0.5)
    local outer = stroke(self.Root, self.Accent, 0.32)
    self:_paint(function() outer.Color = self.Accent end)
    self._uiScale = new("UIScale", {}, self.Root)
    self._header = new("Frame", { Name = "Header", BackgroundTransparency = 1,
        Size = UDim2.new(1,0,0,56), Active = true }, self.Root)
    local rule = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.87, Position = UDim2.fromOffset(0,55), Size = UDim2.new(1,0,0,1) }, self.Root)
    self._navLogo = self:_cello(self._header, UDim2.fromOffset(82,9), 36)
    self._titleLogo = self:_cello(self._header, UDim2.fromOffset(208,11), 32)
    self._title = text(self._header, options.Title or "Cello UI", UDim2.fromOffset(238,0), UDim2.fromOffset(510,56),20)
    self._title.Font = Enum.Font.GothamBold
    local hide = button(self._header, "−", UDim2.new(1,-80,0,15), UDim2.fromOffset(28,28))
    local close = button(self._header, "×", UDim2.new(1,-44,0,15), UDim2.fromOffset(28,28))
    self:_connect(hide.Activated, function() self:SetVisible(false) end)
    self:_connect(close.Activated, function() self:Destroy() end)
    self._hideButton, self._closeButton = hide,close
    self._nav = new("ScrollingFrame", { Name = "Tabs", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10,68), Size = UDim2.new(0,174,1,-112), BorderSizePixel = 0,
        ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, self.Root)
    self._navLayout = list(self._nav, 8)
    self._divider = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0,
        Position = UDim2.fromOffset(194,56), Size = UDim2.new(0,1,1,-56) }, self.Root)
    self._versionLabel = text(self.Root, "CELLO / " .. Cello.Version, UDim2.new(0,20,1,-36), UDim2.fromOffset(160,20),10,MUTED)
    self._pages = new("Frame", { Name = "Pages", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(212,74), Size = UDim2.new(1,-230,1,-92) }, self.Root)
    self._reopen = button(self._surface,"Cello",UDim2.new(0,16,1,-48),UDim2.fromOffset(90,32))
    self._reopen.Visible = false
    self:_connect(self._reopen.Activated,function() self:SetVisible(true) end)
    self._toast = self:_glass(self._surface,UDim2.new(1,-20,1,-20),UDim2.fromOffset(340,64))
    self._toast.AnchorPoint = Vector2.new(1,1)
    self._toast.Visible = false
    self._toastText = text(self._toast,"",UDim2.fromOffset(16,10),UDim2.new(1,-32,1,-20),13)
    self._toastText.TextWrapped = true
    self._toastText.TextTruncate = Enum.TextTruncate.None
    self:_connect(self._surface:GetPropertyChangedSignal("AbsoluteSize"), function() self:_fit() end)
    self:_connect(self._header.InputBegan, function(input)
        if isPointerStart(input) and not self._drag and not self._slider then
            self._drag = { input = input, start = input.Position, origin = self.Root.Position }
        end
    end)
    self:_connect(UIS.InputChanged, function(input)
        local slider,drag = self._slider,self._drag
        if slider and isPointerMove(slider.input,input) then
            slider.update(input.Position.X)
        elseif drag and isPointerMove(drag.input,input) then
            local delta,origin = input.Position-drag.start,drag.origin
            self.Root.Position = UDim2.new(origin.X.Scale,origin.X.Offset+delta.X,origin.Y.Scale,origin.Y.Offset+delta.Y)
            self:_clampPosition()
        end
    end)
    self:_connect(UIS.InputEnded,function(input)
        if self._drag and isPointerEnd(self._drag.input,input) then self._drag = nil end
        if self._slider and isPointerEnd(self._slider.input,input) then
            self:_endSlider()
        end
        for _,control in pairs(self._controls) do
            if control._heldKey == input.KeyCode and control._release then control._release() end
        end
    end)
    self:_connect(UIS.InputBegan,function(input,processed)
        if self._capture and input.UserInputType == Enum.UserInputType.Keyboard then
            local capture = self._capture; self._capture = nil
            if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Unknown then
                capture.refresh()
            else
                capture.Set(input.KeyCode)
            end
            return
        end
        if processed or UIS:GetFocusedTextBox() then return end
        if input.KeyCode == self.ToggleKey then self:SetVisible(not self._visible); return end
        if not self._visible then return end
        for _,control in pairs(self._controls) do
            if control.Kind == "Keybind" and control._read() == input.KeyCode.Name then callback(control._onPressed,input.KeyCode) end
        end
    end)
    self:_connect(UIS.WindowFocusReleased,function()
        self:_endSlider()
        self._drag = nil
        self:_cancelCapture()
        self:_releaseBinds()
    end)
    self:_connect(self.Gui.Destroying,function() self:Destroy() end)
    Cello._windows[self] = true
    Cello._currentWindow, Cello.Flags = self, self.Flags
    self:_fit()
    return self
end
function Window:_clampPosition()
    local v = self._surface.AbsoluteSize
    local size = self._renderedSize or self.Root.AbsoluteSize
    if v.X <= 0 or v.Y <= 0 then return end
    local x = self.Root.Position.X.Scale*v.X+self.Root.Position.X.Offset
    local y = self.Root.Position.Y.Scale*v.Y+self.Root.Position.Y.Offset
    x = math.clamp(x,math.min(size.X/2+8,v.X/2),math.max(v.X-size.X/2-8,v.X/2))
    y = math.clamp(y,math.min(size.Y/2+8,v.Y/2),math.max(v.Y-size.Y/2-8,v.Y/2))
    self.Root.Position = UDim2.fromOffset(x,y)
end
function Window:_fit()
    if self._destroyed then return end
    local v = self._surface.AbsoluteSize
    if v.X <= 0 or v.Y <= 0 then return end
    local width,height = math.max(1,v.X-24),math.max(1,v.Y-24)
    local compact = width < 740
    local baseWidth = compact and 320 or 940
    local scale = math.min(self._scale,width/baseWidth,height/280,compact and 1 or 1.5)
    local panelWidth = compact and math.min(540,math.floor(width/scale)) or 940
    local panelHeight = math.min(compact and 680 or 580,math.floor(height/scale))
    if self._compact ~= compact then
        self._compact = compact
        self:_endSlider()
        self._drag = nil
        self.Root.Position = UDim2.fromScale(0.5,0.5)
        self._navLogo.Visible = not compact
        self._titleLogo.Position = compact and UDim2.fromOffset(16,11) or UDim2.fromOffset(208,11)
        self._title.Position = compact and UDim2.fromOffset(46,0) or UDim2.fromOffset(238,0)
        self._title.Size = compact and UDim2.new(1,-138,0,56) or UDim2.fromOffset(510,56)
        self._hideButton.Size = UDim2.fromOffset(compact and 36 or 28,compact and 36 or 28)
        self._closeButton.Size = self._hideButton.Size
        self._hideButton.Position = compact and UDim2.new(1,-86,0,10) or UDim2.new(1,-80,0,15)
        self._closeButton.Position = compact and UDim2.new(1,-44,0,10) or UDim2.new(1,-44,0,15)
        self._divider.Visible = not compact
        self._versionLabel.Visible = not compact
        self._nav.Position = UDim2.fromOffset(10,68)
        self._nav.Size = compact and UDim2.new(1,-20,0,54) or UDim2.new(0,174,1,-112)
        self._navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self._nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self._nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self._nav.CanvasPosition = Vector2.new(0,0)
        self._pages.Position = compact and UDim2.fromOffset(12,134) or UDim2.fromOffset(212,74)
        self._pages.Size = compact and UDim2.new(1,-24,1,-150) or UDim2.new(1,-230,1,-92)
        for _,tab in ipairs(self._tabs) do
            tab:_layout()
            tab.Page.CanvasPosition = Vector2.new(0,0)
        end
    end
    self.Root.Size = UDim2.fromOffset(panelWidth,panelHeight)
    self._toast.Size = UDim2.fromOffset(math.min(340,math.max(1,v.X-40)),64)
    self._uiScale.Scale = scale
    self._renderedSize = Vector2.new(panelWidth*scale,panelHeight*scale)
    self:_clampPosition()
end
function Window:SetVisible(visible)
    if self._destroyed then return end
    self._visible = visible == true
    self.Root.Visible, self._reopen.Visible = self._visible, not self._visible
    self._blur.Enabled = self._visible and self._blurEnabled
    self:_endSlider()
    self._drag = nil
    if not self._visible then self:_releaseBinds() end
    self:_cancelCapture()
end
function Window:_endSlider()
    local slider = self._slider
    if not slider then return end
    self._slider = nil
    slider.page.ScrollingEnabled = slider.wasScrolling
end
function Window:_cancelCapture()
    if not self._capture then return end
    local capture = self._capture
    self._capture = nil
    capture.refresh()
end
function Window:_releaseBinds()
    for _,control in pairs(self._controls) do
        if control._release then control._release() end
    end
end
function Window:SetAccent(color)
    assert(typeof(color) == "Color3", "Accent must be Color3")
    self.Accent = color
    for _,paint in ipairs(self._painters) do paint() end
end
function Window:SetOpacity(value)
    assert(finite(value), "Opacity must be a finite number")
    self.Opacity = math.clamp(value,0.15,1)
    for _,frame in ipairs(self._glassFrames) do frame.BackgroundTransparency = 1-self.Opacity end
end
function Window:SetBlur(enabled, strength)
    self._blurEnabled = enabled == true
    if strength ~= nil then assert(finite(strength),"Blur strength must be finite"); self._blurSize = math.clamp(strength,0,56) end
    self._blur.Size = self._blurSize
    self._blur.Enabled = self._visible and self._blurEnabled
end
function Window:SetScale(value)
    assert(finite(value),"Scale must be finite")
    self._scale = math.clamp(value,0.5,1.5); self:_fit()
end
function Window:Notify(message, seconds)
    if self._destroyed then return end
    local token = {}; self._toastToken = token
    self._toastText.Text, self._toast.Visible = tostring(message), true
    task.delay(seconds or 3,function()
        if not self._destroyed and self._toastToken == token then self._toast.Visible = false end
    end)
end
function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    self:_endSlider()
    self:_releaseBinds()
    for _,connection in ipairs(self._connections) do connection:Disconnect() end
    self._blur:Destroy(); self.Gui:Destroy()
    self._slider, self._capture = nil, nil
    table.clear(self._connections); table.clear(self._painters); table.clear(self._controls)
    table.clear(self._controlOrder)
    table.clear(self._glassFrames); table.clear(self._tabs)
    table.clear(self.Flags)
    Cello._windows[self] = nil
    if Cello._currentWindow == self then Cello._currentWindow = nil; Cello.Flags = {} end
    callback(self._closeCallback)
end
function Window:SelectTab(name)
    local found
    for _,tab in ipairs(self._tabs) do if tab.Name == name then found = tab end end
    assert(found,"Unknown tab: " .. tostring(name))
    if self._selectedTab ~= found then
        self:_endSlider()
        self:_cancelCapture()
        self._selectedTab = found
    end
    for _,tab in ipairs(self._tabs) do
        tab.Page.Visible = tab == found
        tab.Button.BackgroundTransparency = tab == found and 0.78 or 1
        tab.Border.Transparency = tab == found and 0.35 or 1
        tab.Label.TextColor3 = tab == found and WHITE or MUTED
    end
end
function Window:AddTab(options)
    assert(not self._destroyed,"Window destroyed")
    options = options or {}
    local name = options.Name or ("Tab " .. (#self._tabs+1))
    for _,existing in ipairs(self._tabs) do assert(existing.Name ~= name,"Duplicate tab: " .. name) end
    local tab = setmetatable({ Window = self, Name = name, SectionCounts = {0,0} },Tab)
    tab.Button = button(self._nav,"",UDim2.new(),UDim2.new(1,-4,0,68))
    tab.Button.LayoutOrder = #self._tabs+1
    tab.Button.BackgroundTransparency = 1
    tab.Border = tab.Button:FindFirstChildOfClass("UIStroke")
    tab.Label = text(tab.Button,name,UDim2.fromOffset(16,10),UDim2.new(1,-30,0,22),14)
    tab.Label.Font = Enum.Font.GothamMedium
    tab.Description = text(tab.Button,options.Description or "",UDim2.fromOffset(16,33),UDim2.new(1,-30,0,22),10,MUTED)
    self:_paint(function() tab.Button.BackgroundColor3 = self.Accent; tab.Border.Color = self.Accent end)
    tab.Page = new("ScrollingFrame",{ Name = name, Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollingEnabled = true, ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false },self._pages)
    self:_paint(function() tab.Page.ScrollBarImageColor3 = self.Accent end)
    tab.Columns = {}
    local columns = new("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1,0,0,0) },tab.Page)
    tab.ColumnLayout = list(columns,20)
    for i = 1,2 do
        local column = new("Frame",{ BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = i, Size = UDim2.new(0.5,-12,0,0) },columns)
        list(column,16); tab.Columns[i] = column
    end
    self:_connect(tab.Button.Activated,function() self:SelectTab(name) end)
    table.insert(self._tabs,tab)
    tab:_layout()
    if #self._tabs == 1 then self:SelectTab(name) end
    return tab
end
function Tab:_layout()
    local compact = self.Window._compact == true
    self.Button.Size = compact and UDim2.fromOffset(124,50) or UDim2.new(1,-4,0,68)
    self.Label.Position = UDim2.fromOffset(16,compact and 14 or 10)
    self.Description.Visible = not compact
    self.ColumnLayout.FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
    for i,column in ipairs(self.Columns) do
        column.Size = compact and UDim2.new(1,-6,0,0) or UDim2.new(0.5,-12,0,0)
        column.Visible = not compact or self.SectionCounts[i] > 0
    end
end
function Tab:AddSection(options)
    options = options or {}
    local window = self.Window
    local section = setmetatable({ Window = window, Page = self.Page },Section)
    local index = options.Column == 2 and 2 or 1
    section.Frame = window:_glass(self.Columns[index],UDim2.new(),UDim2.new(1,0,0,0))
    self.SectionCounts[index] += 1
    section.Frame.LayoutOrder = self.SectionCounts[index]
    self.Columns[index].Visible = true
    section.Frame.AutomaticSize = Enum.AutomaticSize.Y
    local title = text(section.Frame,options.Name or "Section",UDim2.fromOffset(16,0),UDim2.new(1,-32,0,46),16)
    title.Font = Enum.Font.GothamBold
    new("Frame",{ BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
        Position = UDim2.fromOffset(0,45),Size = UDim2.new(1,0,0,1) },section.Frame)
    section.Body = new("Frame",{ BackgroundTransparency = 1, Position = UDim2.fromOffset(0,46),
        Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y },section.Frame)
    padding(section.Body,14); list(section.Body,12)
    return section
end
function Section:_row(name, height)
    local row = new("Frame",{ Name = name, BackgroundTransparency = 1, Size = UDim2.new(1,0,0,height or 36) },self.Body)
    return row
end
function Section:_control(options, kind, initial, validate, render)
    local window = self.Window
    local id = options.Id or options.Flag
    if id == nil then
        repeat
            window._nextControlId = (window._nextControlId or 0) + 1
            id = "CelloControl_" .. window._nextControlId
        until not window._controls[id]
    end
    assert(type(id) == "string" and #id > 0,"Control Id must be a nonempty string")
    assert(not window._controls[id],"Duplicate control Id: " .. id)
    local value = validate(initial)
    local control = { Kind = kind, Value = value, _save = options.Save ~= false }
    control.Get = function() return value end
    control._read = control.Get
    control._apply = function(nextValue)
        local changed = value ~= nextValue
        value = nextValue
        control.Value = control._valueTransform and control._valueTransform(value) or value
        render(value)
        return changed
    end
    control._notifyChanged = function(nextValue)
        if control._release then control._release() end
        callback(options.Callback,nextValue)
    end
    control.Set = function(first, second, third)
        assert(not window._destroyed,"Window destroyed")
        local input, silent = first,second
        if first == control then input,silent = second,third end
        local nextValue = validate(input)
        if control._apply(nextValue) and not silent then control._notifyChanged(nextValue) end
    end
    control._validate, control._render = validate, function() render(value) end
    window._controls[id] = control
    table.insert(window._controlOrder,id)
    window.Flags[id] = control
    render(value)
    return control
end
function Section:AddLabel(value)
    local row = self:_row("Label",48)
    local label = text(row,tostring(value),UDim2.new(),UDim2.fromScale(1,1),12,MUTED)
    label.TextWrapped, label.TextTruncate = true,Enum.TextTruncate.None
    local handle = { Instance = label }
    handle.Get = function() return label.Text end
    handle.Set = function(first,second)
        assert(not self.Window._destroyed,"Window destroyed")
        label.Text = tostring(first == handle and second or first)
    end
    return handle
end
function Section:AddParagraph(title, content)
    local row = self:_row("Paragraph",0)
    row.AutomaticSize = Enum.AutomaticSize.Y
    local heading = text(row,tostring(title),UDim2.new(),UDim2.new(1,0,0,22),13)
    heading.Font = Enum.Font.GothamMedium
    local body = text(row,tostring(content),UDim2.fromOffset(0,26),UDim2.new(1,0,0,0),12,MUTED)
    body.AutomaticSize,body.TextWrapped,body.TextTruncate = Enum.AutomaticSize.Y,true,Enum.TextTruncate.None
    local handle = { Instance = row }
    handle.Set = function(first,second,third)
        assert(not self.Window._destroyed,"Window destroyed")
        local name,description = first,second
        if first == handle then name,description = second,third end
        heading.Text,body.Text = tostring(name),tostring(description or "")
    end
    return handle
end
function Section:AddButton(options)
    local row = self:_row("Button",36)
    local b = button(row,options.Name or "Button",UDim2.new(),UDim2.fromScale(1,1))
    self.Window:_paint(function() b.BackgroundColor3 = self.Window.Accent end)
    b.BackgroundTransparency = 0.28
    self.Window:_connect(b.Activated,function() callback(options.Callback) end)
    return b
end
function Section:AddToggle(options)
    local row = self:_row("Toggle",36)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(1,-58,1,0))
    local b = button(row,"",UDim2.new(1,-48,0,6),UDim2.fromOffset(48,24)); corner(b,12)
    local knob = new("Frame",{ BackgroundColor3 = WHITE,BorderSizePixel = 0,
        Position = UDim2.fromOffset(3,3),Size = UDim2.fromOffset(18,18) },b); corner(knob,9)
    local function validate(v) assert(type(v) == "boolean","Toggle expects boolean"); return v end
    local control = self:_control(options,"Toggle",options.Default == true,validate,function(v)
        self.Window:_tween(knob,{ Position = UDim2.fromOffset(v and 27 or 3,3) })
        b.BackgroundColor3 = v and self.Window.Accent or MUTED
        b.BackgroundTransparency = v and 0.1 or 0.8
    end)
    self.Window:_paint(control._render)
    self.Window:_connect(b.Activated,function() control.Set(not control.Get()) end)
    return control
end
function Section:AddSlider(options)
    local min,max,step = options.Min or 0,options.Max or 100,options.Step or options.Increment or 1
    local suffix = options.Suffix or (options.ValueName and (" " .. tostring(options.ValueName))) or ""
    assert(finite(min) and finite(max) and max > min and finite(step) and step > 0
        and finite((max-min)/step),"Invalid slider range")
    local row = self:_row("Slider",62)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(1,-72,0,24))
    local valueLabel = text(row,"",UDim2.new(1,-70,0,0),UDim2.fromOffset(70,24),12)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    local minus = button(row,"−",UDim2.fromOffset(0,32),UDim2.fromOffset(26,26))
    local plus = button(row,"+",UDim2.new(1,-26,0,32),UDim2.fromOffset(26,26))
    local hit = new("TextButton",{ Text = "",AutoButtonColor = false,BackgroundTransparency = 1,
        Position = UDim2.fromOffset(36,27),Size = UDim2.new(1,-72,0,36) },row)
    local track = new("Frame",{ BackgroundColor3 = MUTED,BackgroundTransparency = 0.77,BorderSizePixel = 0,
        Position = UDim2.new(0,0,0.5,-3),Size = UDim2.new(1,0,0,6) },hit); corner(track,3)
    local fill = new("Frame",{ BorderSizePixel = 0,Size = UDim2.fromScale(0,1) },track); corner(fill,3)
    local knob = new("Frame",{ BorderSizePixel = 0,AnchorPoint = Vector2.new(0.5,0.5),
        Size = UDim2.fromOffset(16,16),Position = UDim2.fromScale(0,0.5) },track); corner(knob,8)
    local function validate(v)
        assert(finite(v),"Slider expects a finite number")
        if v <= min then return min end
        if v >= max then return max end
        local snapped = math.clamp(min+math.floor((v-min)/step+0.5)*step,min,max)
        if max-v < math.abs(snapped-v) then return max end
        return snapped
    end
    local control = self:_control(options,"Slider",options.Default or min,validate,function(v)
        local alpha = (v-min)/(max-min)
        fill.Size,knob.Position = UDim2.fromScale(alpha,1),UDim2.fromScale(alpha,0.5)
        valueLabel.Text = string.format("%.10g",v) .. suffix
    end)
    self.Window:_paint(function()
        fill.BackgroundColor3 = options.Color or self.Window.Accent
        knob.BackgroundColor3 = options.Color or self.Window.Accent
    end)
    self.Window:_connect(minus.Activated,function()
        local value = control.Get()
        if value == max then
            local steps = (max-min)/step
            local nearest = math.round(steps)
            if math.abs(steps-nearest) < 1e-10 then steps = nearest end
            control.Set(min+math.max(0,math.ceil(steps)-1)*step)
        else
            control.Set(value-step)
        end
    end)
    self.Window:_connect(plus.Activated,function() control.Set(control.Get()+step) end)
    self.Window:_connect(hit.InputBegan,function(input)
        local window,page = self.Window,self.Page
        if not isPointerStart(input) or window._slider or window._drag then return end
        local function update(x)
            if track.AbsoluteSize.X > 0 then control.Set(min+math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)*(max-min)) end
        end
        window._slider = { input = input, update = update, page = page, wasScrolling = page.ScrollingEnabled }
        page.ScrollingEnabled = false
        update(input.Position.X)
    end)
    return control
end
function Section:AddDropdown(options)
    assert(type(options.Options) == "table" and #options.Options > 0,"Dropdown needs Options")
    local values = table.clone(options.Options)
    local seen = {}
    for _,v in ipairs(values) do assert(type(v) == "string" and not seen[v],"Dropdown options must be unique strings"); seen[v] = true end
    local row = self:_row("Dropdown",60)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(1,0,0,22))
    local b = button(row,"",UDim2.fromOffset(0,28),UDim2.new(1,0,0,30))
    local menu = new("ScrollingFrame",{ Visible = false,BackgroundTransparency = 1,BorderSizePixel = 0,
        Position = UDim2.fromOffset(0,66),Size = UDim2.new(1,0,0,math.min(#values*34,170)),
        CanvasSize = UDim2.fromOffset(0,#values*34),ScrollBarThickness = 2 },row)
    list(menu,4)
    local function collapse() menu.Visible = false; row.Size = UDim2.new(1,0,0,60) end
    local function validate(v) assert(seen[v],"Invalid dropdown option: " .. tostring(v)); return v end
    local control = self:_control(options,"Dropdown",options.Default or values[1],validate,function(v) b.Text = v .. "  ▾"; collapse() end)
    self.Window:_connect(b.Activated,function()
        menu.Visible = not menu.Visible
        row.Size = UDim2.new(1,0,0,menu.Visible and (70+math.min(#values*34,170)) or 60)
    end)
    local buttons = {}
    local function rebuild()
        for _,item in ipairs(buttons) do item:Destroy() end
        table.clear(buttons)
        menu.Size = UDim2.new(1,0,0,math.min(#values*34,170))
        menu.CanvasSize = UDim2.fromOffset(0,#values*34)
        for _,v in ipairs(values) do
            local item = button(menu,v,UDim2.new(),UDim2.new(1,-4,0,30))
            table.insert(buttons,item)
            -- Destroying the option also disconnects its Activated listener.
            item.Activated:Connect(function() control.Set(v) end)
        end
    end
    control.Refresh = function(first,second,third)
        assert(not self.Window._destroyed,"Window destroyed")
        local incoming,replace = first,second
        if first == control then incoming,replace = second,third end
        assert(type(incoming) == "table","Refresh expects an options array")
        local nextValues = replace and {} or table.clone(values)
        local nextSeen = {}
        for _,v in ipairs(nextValues) do nextSeen[v] = true end
        for _,v in ipairs(incoming) do
            assert(type(v) == "string","Dropdown options must be strings")
            if not nextSeen[v] then table.insert(nextValues,v); nextSeen[v] = true end
        end
        assert(#nextValues > 0,"Dropdown needs at least one option")
        values,seen = nextValues,nextSeen
        rebuild(); collapse()
        control.Set(seen[control.Get()] and control.Get() or values[1])
    end
    rebuild()
    return control
end
function Section:AddKeybind(options)
    local row = self:_row("Keybind",36)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(0.55,0,1,0))
    local b = button(row,"",UDim2.fromScale(0.56,0),UDim2.new(0.44,0,0,34))
    local function validate(v)
        if typeof(v) == "EnumItem" then assert(v.EnumType == Enum.KeyCode,"Use a keyboard KeyCode"); v = v.Name end
        assert(type(v) == "string" and Enum.KeyCode[v] and v ~= "Unknown","Invalid keyboard key")
        return v
    end
    local control = self:_control(options,"Keybind",options.Default or Enum.KeyCode.F,validate,function(v) b.Text = v end)
    control._onPressed = options.OnPressed
    self.Window:_connect(b.Activated,function()
        if self.Window._capture then self.Window._capture.refresh() end
        b.Text = "Press key…"
        self.Window._capture = { Set = control.Set,refresh = control._render }
    end)
    return control
end
function Section:AddTextbox(options)
    local row = self:_row("Textbox",62)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(1,0,0,22))
    local box = new("TextBox",{ Text = "",PlaceholderText = options.Placeholder or "Type here…",
        ClearTextOnFocus = false,Font = Enum.Font.Gotham,TextSize = 13,TextColor3 = WHITE,
        PlaceholderColor3 = MUTED,BackgroundColor3 = WHITE,BackgroundTransparency = 0.94,
        Position = UDim2.fromOffset(0,28),Size = UDim2.new(1,0,0,32) },row)
    corner(box,7); stroke(box)
    local function validate(v)
        assert(type(v) == "string" and #v <= (options.MaxLength or 120),"Text too long or not a string")
        return v
    end
    local control = self:_control(options,"Textbox",options.Default or "",validate,function(v) box.Text = v end)
    self.Window:_connect(box.FocusLost,function()
        local ok = pcall(control.Set,box.Text)
        if not ok then control._render(); self.Window:Notify("Text exceeds the field limit.") end
        if ok and options.TextDisappear then box.Text = "" end
    end)
    return control
end
function Section:AddColorPicker(options)
    local row = self:_row("ColorPicker",62)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(1,0,0,22))
    local swatch = button(row,"",UDim2.fromOffset(0,28),UDim2.fromOffset(34,30))
    local box = new("TextBox",{ Text = "",ClearTextOnFocus = false,Font = Enum.Font.Gotham,
        TextSize = 13,TextColor3 = WHITE,BackgroundColor3 = WHITE,BackgroundTransparency = 0.94,
        Position = UDim2.fromOffset(44,28),Size = UDim2.new(1,-44,0,30) },row)
    corner(box,7); stroke(box)
    local function validate(v)
        if typeof(v) == "Color3" then v = v:ToHex() end
        assert(type(v) == "string","Color expects Color3 or a hex string")
        v = v:gsub("^#",""):upper()
        assert(#v == 6 and v:match("^%x+$"),"Use a six-digit hex color")
        return v
    end
    local control = self:_control(options,"ColorPicker",options.Default or self.Window.Accent,validate,function(v)
        swatch.BackgroundColor3,swatch.BackgroundTransparency = Color3.fromHex(v),0
        box.Text = "#" .. v
    end)
    self.Window:_connect(box.FocusLost,function()
        if not pcall(control.Set,box.Text) then control._render(); self.Window:Notify("Use a hex color such as #E823FF.") end
    end)
    local palette = {"E823FF","8B5CF6","38BDF8","34D399","FBBF24","FB7185"}
    local index = 0
    self.Window:_connect(swatch.Activated,function() index = index % #palette + 1; control.Set(palette[index]) end)
    return control
end
function Section:AddColorpicker(options)
    local settings = table.clone(options)
    settings.Callback = options.Callback and function(hex) options.Callback(Color3.fromHex(hex)) end or nil
    local control = self:AddColorPicker(settings)
    control._valueTransform = Color3.fromHex
    control.Get = function() return Color3.fromHex(control._read()) end
    control.Value = control.Get()
    return control
end
function Section:AddBind(options)
    local settings = table.clone(options)
    settings.Callback,settings.OnPressed = nil,nil
    local control = self:AddKeybind(settings)
    control._valueTransform = function(name) return Enum.KeyCode[name] end
    control.Get = function() return Enum.KeyCode[control._read()] end
    control.Value = control.Get()
    control._release = function()
        if control._heldKey then
            control._heldKey = nil
            callback(options.Callback,false)
        end
    end
    control._onPressed = function(key)
        if options.Hold then
            if not control._heldKey then control._heldKey = key; callback(options.Callback,true) end
        else
            callback(options.Callback)
        end
    end
    return control
end
function Window:GetConfig()
    local values = {}
    for id,control in pairs(self._controls) do if control._save then values[id] = control._read() end end
    return { Version = 1, Values = values }
end
function Window:ExportConfig()
    return HttpService:JSONEncode(self:GetConfig())
end
function Window:LoadConfig(config, silent)
    assert(not self._destroyed,"Window destroyed")
    if type(config) == "string" then config = HttpService:JSONDecode(config) end
    assert(type(config) == "table" and config.Version == 1 and type(config.Values) == "table","Invalid Cello config")
    local pending = {}
    for _,id in ipairs(self._controlOrder) do
        local value = config.Values[id]
        if value ~= nil then
            local control = self._controls[id]
            table.insert(pending,{ control = control, value = control._validate(value) })
        end
    end
    local changed = {}
    for _,entry in ipairs(pending) do
        if entry.control._apply(entry.value) then table.insert(changed,entry) end
    end
    if silent then return end
    for _,entry in ipairs(changed) do
        if self._destroyed then break end
        entry.control._notifyChanged(entry.value)
    end
end

-- Familiar library-building shorthand. These delegate to the same Cello renderer.
-- No window, card, logo, color, spacing, or glass styling is changed here.
function Cello:MakeWindow(options)
    local settings = table.clone(options or {})
    settings.Title = settings.Title or settings.Name
    return self:CreateWindow(settings)
end
Window.MakeTab = Window.AddTab
for _,methodName in ipairs({ "AddButton", "AddToggle", "AddSlider", "AddDropdown",
    "AddKeybind", "AddBind", "AddTextbox", "AddColorPicker", "AddColorpicker", "AddLabel", "AddParagraph" }) do
    local method = methodName
    Tab[method] = function(self, ...)
        assert(not self.Window._destroyed,"Window destroyed")
        if not self._defaultSection then
            self._defaultSection = self:AddSection({ Name = "General", Column = 1 })
        end
        return Section[method](self._defaultSection, ...)
    end
end
function Cello:MakeNotification(options)
    local window = self._currentWindow
    assert(window and not window._destroyed,"Create a Cello window before showing notifications")
    options = options or {}
    local message = tostring(options.Content or "")
    if options.Name then message = tostring(options.Name) .. " — " .. message end
    window:Notify(message,options.Time)
end
function Cello:Init()
    assert(self._currentWindow and not self._currentWindow._destroyed,"Create a Cello window before Init")
    for window in pairs(self._windows) do window:_fit() end
    return self
end
function Cello:Destroy()
    for window in pairs(table.clone(self._windows)) do window:Destroy() end
end
return Cello

end)()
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

