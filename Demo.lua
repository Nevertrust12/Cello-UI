-- Cello UI: standalone library and showcase bundle.
local Cello = (function()
-- Cello UI v1.3.0 | MIT | https://github.com/Nevertrust12/Cello-UI
-- Single-file client library: require(ModuleScript) or loadstring(source)().
local Cello = { Version = "1.3.0", Flags = {}, _windows = {} }
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local WHITE = Color3.fromRGB(246, 240, 255)
local MUTED = Color3.fromRGB(188, 179, 207)
local PANEL = Color3.fromRGB(47, 37, 61)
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
local function padding(object, amount, vertical)
    vertical = vertical or amount
    new("UIPadding", { PaddingLeft = UDim.new(0, amount), PaddingRight = UDim.new(0, amount),
        PaddingTop = UDim.new(0, vertical), PaddingBottom = UDim.new(0, vertical) }, object)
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
    corner(frame, 12)
    local edge = stroke(frame, WHITE, 0.08)
    edge.Thickness = 1.5
    local rim = new("UIGradient", { Rotation = 90 },edge)
    self:_paint(function()
        local glow = self.Glow
        rim.Color = ColorSequence.new(WHITE,self.Accent)
        rim.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0,0.42), NumberSequenceKeypoint.new(0.88,0.74),
            NumberSequenceKeypoint.new(1,0.47*(1-glow)) })
    end)
    new("UIGradient", { Rotation = 105,
        Color = ColorSequence.new(Color3.fromRGB(245, 224, 255), Color3.fromRGB(179, 160, 203)),
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(0.52, 0.26), NumberSequenceKeypoint.new(1, 0.12) }) }, frame)
    table.insert(self._glassFrames, frame)
    return frame
end
local function line(parent, x1, y1, x2, y2, size, thickness)
    local dx,dy = (x2-x1)*size,(y2-y1)*size
    local part = new("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.fromScale((x1+x2)/2,(y1+y2)/2),
        Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+0.5,thickness),
        Rotation = math.deg(math.atan2(dy,dx)), BackgroundColor3 = WHITE },parent)
    corner(part,2)
    return part
end
local function path(parent, points, size, thickness)
    local parts = {}
    for i = 1,#points-2,2 do
        table.insert(parts,line(parent,points[i],points[i+1],points[i+2],points[i+3],size,thickness))
    end
    return parts
end
local icons = {
    Display = {{.13,.18,.87,.18,.87,.68,.13,.68,.13,.18},{.5,.68,.5,.88},{.31,.88,.69,.88}},
    Player = {{.5,.12,.36,.18,.32,.32,.38,.45,.5,.5,.62,.45,.68,.32,.64,.18,.5,.12},
        {.12,.88,.15,.73,.3,.61,.7,.61,.85,.73,.88,.88,.12,.88}},
    Audio = {{.13,.38,.31,.38,.55,.18,.55,.82,.31,.62,.13,.62,.13,.38},
        {.65,.33,.73,.42,.73,.58,.65,.67},{.76,.22,.87,.34,.91,.5,.87,.66,.76,.78}},
    Settings = {{.41,.12,.59,.12,.62,.24,.71,.29,.83,.25,.91,.4,.82,.5,.91,.6,.83,.75,.71,.71,
        .62,.76,.59,.88,.41,.88,.38,.76,.29,.71,.17,.75,.09,.6,.18,.5,.09,.4,.17,.25,.29,.29,.38,.24,.41,.12},
        {.5,.34,.61,.39,.66,.5,.61,.61,.5,.66,.39,.61,.34,.5,.39,.39,.5,.34}},
    Save = {{.15,.1,.73,.1,.86,.23,.86,.9,.15,.9,.15,.1},{.31,.1,.31,.39,.67,.39,.67,.1},
        {.31,.9,.31,.58,.7,.58,.7,.9}},
}
local function drawIcon(parent, kind, position, size)
    local frame = new("Frame",{Name = kind .. "Icon", BackgroundTransparency = 1,
        Position = position, Size = UDim2.fromOffset(size,size)},parent)
    local parts = {}
    for _,points in ipairs(icons[kind]) do
        for _,part in ipairs(path(frame,points,size,2.1)) do table.insert(parts,part) end
    end
    return frame,parts
end
local function addChevron(parent)
    local icon = new("Frame",{ BackgroundTransparency = 1, Position = UDim2.new(1,-22,.5,-5),
        Size = UDim2.fromOffset(10,10) },parent)
    path(icon,{.12,.32,.5,.7,.88,.32},10,1.3)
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
            Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy)+0.55, thickness or 1.7),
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
        Glow = 0.35, _cardCorners = {}, _dimOpacity = math.clamp(options.BackdropDim or 0.18,0,1),
        ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift, _connections = {},
        _painters = {}, _glassFrames = {}, _controls = {}, _controlOrder = {}, _tabs = {}, _destroyed = false,
        _visible = true, _blurEnabled = options.Blur ~= false, _blurSize = 18, _scale = 1,
        Flags = {}, _closeCallback = options.CloseCallback }, Window)
    local host = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
    self.Gui = new("ScreenGui", { Name = options.Name or "CelloUI", Enabled = true, ResetOnSpawn = false,
        DisplayOrder = options.DisplayOrder or 30, ZIndexBehavior = Enum.ZIndexBehavior.Sibling },
        host)
    self._dimGui = new("ScreenGui",{Name = self.Gui.Name .. "Backdrop", ResetOnSpawn = false,
        ScreenInsets = Enum.ScreenInsets.None, ClipToDeviceSafeArea = false, DisplayOrder = self.Gui.DisplayOrder-1},host)
    self._dimFrame = new("Frame",{Name = "BlackDim", BackgroundColor3 = Color3.fromRGB(0,0,0),
        BorderSizePixel = 0, Active = false, Size = UDim2.fromScale(1,1)},self._dimGui)
    self._blur = new("BlurEffect", { Name = "CelloBlur", Size = self._blurSize,
        Enabled = self._blurEnabled }, Lighting)
    self._surface = new("Frame", { Name = "Viewport", BackgroundTransparency = 1,
        Size = UDim2.fromScale(1,1) }, self.Gui)
    self.Root = self:_glass(self._surface, UDim2.fromScale(0.5,0.48), UDim2.fromOffset(940,562))
    self.Root.Name = "Window"
    self.Root.AnchorPoint = Vector2.new(0.5,0.5)
    self.Root:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0,18)
    self._uiScale = new("UIScale", {}, self.Root)
    self._header = new("Frame", { Name = "Header", BackgroundColor3 = Color3.fromRGB(150,120,174),
        BackgroundTransparency = 0.86, BorderSizePixel = 0,
        Size = UDim2.new(1,0,0,52), Active = true }, self.Root)
    corner(self._header,16)
    local rule = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.67, Position = UDim2.fromOffset(0,51), Size = UDim2.new(1,0,0,1) }, self.Root)
    self._navLogo = self:_cello(self._header, UDim2.fromOffset(109,6), 40)
    self._titleLogo = self:_cello(self._header, UDim2.fromOffset(263,6), 40)
    self._title = text(self._header, options.Title or "Cello UI", UDim2.fromOffset(300,0), UDim2.fromOffset(510,52),22)
    self._title.Font = Enum.Font.GothamBold
    local hide = button(self._header, "−", UDim2.new(1,-80,0,15), UDim2.fromOffset(28,28))
    local close = button(self._header, "×", UDim2.new(1,-44,0,15), UDim2.fromOffset(28,28))
    self:_connect(hide.Activated, function() self:SetVisible(false) end)
    self:_connect(close.Activated, function() self:Destroy() end)
    self._hideButton, self._closeButton = hide,close
    self._nav = new("ScrollingFrame", { Name = "Tabs", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10,62), Size = UDim2.new(0,229,1,-74), BorderSizePixel = 0,
        ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, self.Root)
    self._navLayout = list(self._nav, 8)
    self._divider = new("Frame", { BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0,
        Position = UDim2.fromOffset(238,0), Size = UDim2.new(0,1,1,0) }, self.Root)
    self._pages = new("Frame", { Name = "Pages", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(262,76), Size = UDim2.new(1,-286,1,-104) }, self.Root)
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
    self:_connect(self.Gui:GetPropertyChangedSignal("Enabled"),function() self:_syncBackdrop() end)
    self:_connect(self.Gui:GetPropertyChangedSignal("DisplayOrder"),function()
        self._dimGui.DisplayOrder = self.Gui.DisplayOrder-1
    end)
    self:_syncBackdrop()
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
            self._hasDragged = true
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
    local naturalScale = compact and 1 or math.max(1,math.min(v.X*0.84/940,v.Y*0.76/562))
    local scale = math.min(self._scale*naturalScale,width/baseWidth,height/280,compact and 1 or 1.5)
    local panelWidth = compact and math.min(540,math.floor(width/scale)) or 940
    local panelHeight = math.min(compact and 680 or 562,math.floor(height/scale))
    if self._compact ~= compact then
        self._compact = compact
        self:_endSlider()
        self._drag = nil
        self._hasDragged = false
        self._navLogo.Visible = not compact
        self._titleLogo.Position = compact and UDim2.fromOffset(16,6) or UDim2.fromOffset(263,6)
        self._title.Position = compact and UDim2.fromOffset(46,0) or UDim2.fromOffset(300,0)
        self._title.Size = compact and UDim2.new(1,-138,0,52) or UDim2.fromOffset(510,52)
        self._hideButton.Size = UDim2.fromOffset(compact and 36 or 28,compact and 36 or 28)
        self._closeButton.Size = self._hideButton.Size
        self._hideButton.Position = compact and UDim2.new(1,-86,0,10) or UDim2.new(1,-80,0,15)
        self._closeButton.Position = compact and UDim2.new(1,-44,0,10) or UDim2.new(1,-44,0,15)
        self._divider.Visible = not compact
        self._nav.Position = UDim2.fromOffset(10,62)
        self._nav.Size = compact and UDim2.new(1,-20,0,54) or UDim2.new(0,229,1,-74)
        self._navLayout.FillDirection = compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        self._nav.ScrollingDirection = compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        self._nav.AutomaticCanvasSize = compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        self._nav.CanvasPosition = Vector2.new(0,0)
        self._pages.Position = compact and UDim2.fromOffset(12,128) or UDim2.fromOffset(262,76)
        self._pages.Size = compact and UDim2.new(1,-24,1,-144) or UDim2.new(1,-286,1,-104)
        for _,tab in ipairs(self._tabs) do
            tab:_layout()
            tab.Page.CanvasPosition = Vector2.new(0,0)
        end
    end
    self.Root.Size = UDim2.fromOffset(panelWidth,panelHeight)
    self._toast.Size = UDim2.fromOffset(math.min(340,math.max(1,v.X-40)),64)
    self._uiScale.Scale = scale
    self._renderedSize = Vector2.new(panelWidth*scale,panelHeight*scale)
    if self._hasDragged then self:_clampPosition()
    else self.Root.Position = UDim2.fromScale(0.5,compact and 0.5 or 0.48) end
end
function Window:SetVisible(visible)
    if self._destroyed then return end
    self._visible = visible == true
    self.Root.Visible, self._reopen.Visible = self._visible, not self._visible
    self:_syncBackdrop()
    self:_endSlider()
    self._drag = nil
    if not self._visible then self:_releaseBinds() end
    self:_cancelCapture()
end
function Window:_syncBackdrop()
    local showing = self._visible and self.Gui.Enabled
    self._dimGui.Enabled = showing and self._dimOpacity > 0
    self._dimFrame.BackgroundTransparency = 1-self._dimOpacity
    self._blur.Enabled = showing and self._blurEnabled
end
function Window:SetBackdropDim(opacity)
    assert(finite(opacity),"Backdrop opacity must be a finite number")
    self._dimOpacity = math.clamp(opacity,0,1)
    self:_syncBackdrop()
end
function Window:SetGlow(value)
    assert(finite(value),"Glow must be a finite number")
    self.Glow = math.clamp(value,0,1)
    for _,paint in ipairs(self._painters) do paint() end
end
function Window:SetCornerRadius(radius)
    assert(finite(radius),"Corner radius must be a finite number")
    self._cardRadius = math.clamp(radius,4,24)
    for _,rounding in ipairs(self._cardCorners) do rounding.CornerRadius = UDim.new(0,self._cardRadius) end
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
    self:_syncBackdrop()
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
    self._blur:Destroy(); self._dimGui:Destroy(); self.Gui:Destroy()
    self._slider, self._capture = nil, nil
    table.clear(self._connections); table.clear(self._painters); table.clear(self._controls)
    table.clear(self._controlOrder)
    table.clear(self._glassFrames); table.clear(self._tabs)
    table.clear(self._cardCorners)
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
        tab:PaintSelection(tab == found)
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
    tab.Label.Font = Enum.Font.GothamBold
    tab.Description = text(tab.Button,options.Description or "",UDim2.fromOffset(16,33),UDim2.new(1,-30,0,22),10,MUTED)
    tab.Divider = new("Frame",{BackgroundColor3 = WHITE,BackgroundTransparency = 0.87,BorderSizePixel = 0,
        Position = UDim2.new(0,0,1,-1),Size = UDim2.new(1,0,0,1)},tab.Button)
    new("UIGradient",{Rotation = 12,Color = ColorSequence.new(WHITE,Color3.fromRGB(154,120,181))},tab.Button)
    if icons[name] and name ~= "Save" then
        tab.Icon,tab.IconParts = drawIcon(tab.Button,name,UDim2.fromOffset(15,19),28)
    end
    self:_paint(function() tab:PaintSelection(self._selectedTab == tab) end)
    tab.Page = new("ScrollingFrame",{ Name = name, Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = MUTED, ScrollBarImageTransparency = 0.45,
        ScrollingEnabled = true, ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false },self._pages)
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
    local inset = self.Icon and not compact and 62 or 16
    self.Label.Position = UDim2.fromOffset(inset,compact and 14 or 10)
    self.Label.Size = UDim2.new(1,-inset-10,0,22)
    self.Label.TextSize = compact and 14 or 17
    self.Description.Position = UDim2.fromOffset(inset,33)
    self.Description.Size = UDim2.new(1,-inset-10,0,22)
    self.Description.TextSize = 14
    self.Description.Visible = not compact
    self.Divider.Visible = not compact
    if self.Icon then self.Icon.Visible = not compact end
    self.ColumnLayout.FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
    for i,column in ipairs(self.Columns) do
        column.Size = compact and UDim2.new(1,-6,0,0) or UDim2.new(0.5,-10,0,0)
        column.Visible = not compact or self.SectionCounts[i] > 0
    end
end
function Tab:PaintSelection(selected)
    local accent = self.Window.Accent
    self.Button.BackgroundColor3 = accent
    self.Button.BackgroundTransparency = selected and 0.73 or 1
    self.Border.Color = accent
    self.Border.Transparency = selected and 0.23 or 1
    self.Label.TextColor3 = WHITE
    for _,part in ipairs(self.IconParts or {}) do part.BackgroundColor3 = selected and accent or MUTED end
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
    section.Frame.Size = UDim2.new(1,0,0,options.MinHeight or 0)
    local rounding = section.Frame:FindFirstChildOfClass("UICorner")
    rounding.CornerRadius = UDim.new(0,window._cardRadius or 12)
    table.insert(window._cardCorners,rounding)
    local band = new("Frame",{Name = "Card heading",BackgroundColor3 = Color3.fromRGB(149,123,173),
        BackgroundTransparency = 0.83,BorderSizePixel = 0,Size = UDim2.new(1,0,0,42)},section.Frame)
    local bandCorner = corner(band,window._cardRadius or 12)
    table.insert(window._cardCorners,bandCorner)
    local title = text(band,options.Name or "Section",UDim2.fromOffset(13,0),UDim2.new(1,-26,0,42),19)
    title.Font = Enum.Font.GothamBold
    new("Frame",{ BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 0.77,
        Position = UDim2.fromOffset(0,41),Size = UDim2.new(1,0,0,1) },section.Frame)
    section.Body = new("Frame",{ BackgroundTransparency = 1, Position = UDim2.fromOffset(0,42),
        Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y },section.Frame)
    padding(section.Body,17,14); list(section.Body,8)
    return section
end
function Section:_row(name, height)
    local row = new("Frame",{ Name = name, BackgroundTransparency = 1, Size = UDim2.new(1,0,0,height or 36) },self.Body)
    self._rowCount = (self._rowCount or 0)+1
    row.LayoutOrder = self._rowCount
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
    local row = self:_row("Button",options.Style == "Glass" and 41 or 36)
    local b = button(row,options.Name or "Button",UDim2.new(),UDim2.fromScale(1,1))
    if options.Style == "Glass" then
        b.BackgroundTransparency = 0.89
        b.TextSize = 16
    else
        self.Window:_paint(function() b.BackgroundColor3 = self.Window.Accent end)
        b.BackgroundTransparency = 0.28
    end
    if options.Icon == "Save" then drawIcon(b,"Save",UDim2.new(0.22,0,.5,-9),18) end
    self.Window:_connect(b.Activated,function() callback(options.Callback) end)
    return b
end
function Section:AddToggle(options)
    local row = self:_row("Toggle",36)
    if options.Style == "Checkbox" then
        local b = button(row,"",UDim2.fromOffset(0,7),UDim2.fromOffset(23,23))
        local mark = new("Frame",{ BackgroundTransparency = 1, Position = UDim2.fromOffset(3,3),
            Size = UDim2.fromOffset(17,17) },b)
        path(mark,{.18,.52,.41,.74,.82,.27},17,1.9)
        local caption = new("TextButton",{ Text = options.Name or options.Id or "", BackgroundTransparency = 1,
            TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1,-36,1,0),
            Position = UDim2.fromOffset(36,0) },row)
        local function validate(v) assert(type(v)=="boolean","Toggle expects boolean"); return v end
        local control = self:_control(options,"Toggle",options.Default == true,validate,function(v)
            mark.Visible = v
            b.BackgroundColor3 = v and self.Window.Accent or WHITE
            b.BackgroundTransparency = v and 0.04 or 0.91
        end)
        self.Window:_paint(control._render)
        local function toggle() control.Set(not control.Get()) end
        self.Window:_connect(b.Activated,toggle)
        self.Window:_connect(caption.Activated,toggle)
        return control
    end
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
    local compact = options.Compact == true
    local row = self:_row("Slider",compact and 51 or 62)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(1,-72,0,24),16,MUTED).Font = Enum.Font.GothamMedium
    local valueLabel = text(row,"",UDim2.new(1,-70,0,0),UDim2.fromOffset(70,24),15)
    valueLabel.Font = Enum.Font.GothamMedium
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    local buttonY = compact and 26 or 32
    local minus = button(row,"−",UDim2.fromOffset(0,buttonY),UDim2.fromOffset(23,23))
    local plus = button(row,"+",UDim2.new(1,-23,0,buttonY),UDim2.fromOffset(23,23))
    local hit = new("TextButton",{ Text = "",AutoButtonColor = false,BackgroundTransparency = 1,
        Position = UDim2.fromOffset(35,buttonY-5),Size = UDim2.new(1,-70,0,33) },row)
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
    local inline = options.Inline == true
    local rowHeight = inline and 44 or 60
    local fieldStart = inline and 0.56 or 0
    local row = self:_row("Dropdown",rowHeight)
    local caption = text(row,options.Name or options.Id,UDim2.new(),
        UDim2.new(inline and 0.55 or 1,0,0,inline and rowHeight or 22),16,MUTED)
    caption.Font = Enum.Font.GothamMedium
    local b = button(row,"",UDim2.new(fieldStart,0,0,inline and 5 or 28),UDim2.new(1-fieldStart,0,0,33))
    b.TextSize = 16
    addChevron(b)
    local menu = new("ScrollingFrame",{ Visible = false,BackgroundTransparency = 1,BorderSizePixel = 0,
        Position = UDim2.new(fieldStart,0,0,rowHeight+4),Size = UDim2.new(1-fieldStart,0,0,math.min(#values*34,170)),
        CanvasSize = UDim2.fromOffset(0,#values*34),ScrollBarThickness = 2 },row)
    list(menu,4)
    local function collapse() menu.Visible = false; row.Size = UDim2.new(1,0,0,rowHeight) end
    local function validate(v) assert(seen[v],"Invalid dropdown option: " .. tostring(v)); return v end
    local control = self:_control(options,"Dropdown",options.Default or values[1],validate,function(v) b.Text = v; collapse() end)
    self.Window:_connect(b.Activated,function()
        menu.Visible = not menu.Visible
        row.Size = UDim2.new(1,0,0,menu.Visible and (rowHeight+8+math.min(#values*34,170)) or rowHeight)
    end)
    local buttons = {}
    local function rebuild()
        for _,item in ipairs(buttons) do item:Destroy() end
        table.clear(buttons)
        menu.Size = UDim2.new(1-fieldStart,0,0,math.min(#values*34,170))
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
    local row = self:_row("Keybind",options.Inline and 44 or 36)
    text(row,options.Name or options.Id,UDim2.new(),UDim2.new(0.55,0,1,0),16,MUTED).Font = Enum.Font.GothamMedium
    local b = button(row,"",UDim2.new(0.56,0,0,options.Inline and 5 or 0),UDim2.new(0.44,0,0,33))
    b.TextSize = 16
    if options.Inline then addChevron(b) end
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
    local inline = options.Inline == true
    local row = self:_row("ColorPicker",inline and 44 or 62)
    local caption = text(row,options.Name or options.Id,UDim2.new(),
        UDim2.new(inline and 0.56 or 1,0,0,inline and 44 or 22),16,MUTED)
    caption.Font = Enum.Font.GothamMedium
    local swatch = button(row,"",inline and UDim2.new(1,-32,0,6) or UDim2.fromOffset(0,28),UDim2.fromOffset(32,32))
    swatch:FindFirstChildOfClass("UIStroke").Transparency = 0.12
    local box = new("TextBox",{ Text = "",ClearTextOnFocus = false,Font = Enum.Font.Gotham,
        TextSize = 13,TextColor3 = WHITE,BackgroundColor3 = WHITE,BackgroundTransparency = 0.94,
        Visible = not inline, Position = UDim2.fromOffset(44,28),Size = UDim2.new(1,-44,0,30) },row)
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
    self.Window:_connect(swatch.Activated,function()
        if inline then
            box.Visible = not box.Visible
            box.Position,box.Size = UDim2.new(.56,-28,0,6),UDim2.new(.44,-12,0,32)
        else
            index = index % #palette + 1
            control.Set(palette[index])
        end
    end)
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

