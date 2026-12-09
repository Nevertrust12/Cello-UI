-- Small engine-double harness: behavior checks, not an engine renderer.
local signalConnections = {}
local function signal()
    local s = { listeners = {} }
    function s:Connect(fn)
        local c = { Connected = true, fn = fn }
        function c:Disconnect() self.Connected = false end
        table.insert(self.listeners,c); table.insert(signalConnections,c)
        return c
    end
    function s:Fire(...)
        for _,c in ipairs(self.listeners) do if c.Connected then c.fn(...) end end
    end
    return s
end
local function enumType(name)
    local e = {}
    setmetatable(e,{ __index = function(t,k)
        local item = { Name = k,EnumType = t,_kind = "EnumItem" }
        rawset(t,k,item); return item
    end })
    return e
end
local Enum = setmetatable({},{__index = function(t,k) local v = enumType(k); rawset(t,k,v); return v end})
local function vector(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},{__sub = function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end})
end
local Vector2,Vector3 = {new=vector},{new=vector}
local UDim = {new = function(s,o) return {Scale=s,Offset=o} end}
local UDim2 = {new = function(xs,xo,ys,yo) return {X=UDim.new(xs or 0,xo or 0),Y=UDim.new(ys or 0,yo or 0)} end}
function UDim2.fromScale(x,y) return UDim2.new(x,0,y,0) end
function UDim2.fromOffset(x,y) return UDim2.new(0,x,0,y) end
local Color3 = {}
function Color3.fromRGB(r,g,b)
    return {R=r/255,G=g/255,B=b/255,_kind="Color3",ToHex=function()
        return string.format("%02X%02X%02X",r,g,b)
    end}
end
function Color3.fromHex(hex)
    return Color3.fromRGB(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16))
end
local function typeof(v) return type(v)=="table" and v._kind or type(v) end
local ColorSequence,NumberSequence,NumberSequenceKeypoint,TweenInfo = {},{},{},{}
for _,t in ipairs({ColorSequence,NumberSequence,NumberSequenceKeypoint,TweenInfo}) do t.new = function(...) return {...} end end
local task = { spawn=function(fn,...) fn(...) end,delay=function() end }
local warnings = {}
local function warn(v) table.insert(warnings,v) end
local eventNames = {Activated=true,InputBegan=true,InputChanged=true,InputEnded=true,FocusLost=true,Destroying=true}
local Instance = {}
function Instance.new(class)
    local props = {ClassName=class,Name=class,Visible=true,Position=UDim2.new(),AbsoluteSize=vector(940,580),AbsolutePosition=vector(0,0)}
    local object = { _props=props,_children={},_signals={} }
    local methods = {}
    function methods:GetPropertyChangedSignal(name)
        if not self._signals[name] then self._signals[name]=signal() end
        return self._signals[name]
    end
    function methods:FindFirstChildOfClass(name)
        for _,child in ipairs(self._children) do if child.ClassName==name then return child end end
    end
    function methods:WaitForChild(name)
        for _,child in ipairs(self._children) do if child.Name==name then return child end end
        error("Missing child: " .. name)
    end
    function methods:Destroy()
        if self._props.dead then return end
        self._props.dead=true
        self.Destroying:Fire()
        for _,child in ipairs(self._children) do child:Destroy() end
        for _,s in pairs(self._signals) do for _,c in ipairs(s.listeners) do c:Disconnect() end end
    end
    return setmetatable(object,{
        __index=function(t,k)
            if methods[k] then return methods[k] end
            if eventNames[k] then
                if not t._signals[k] then t._signals[k]=signal() end
                return t._signals[k]
            end
            return props[k]
        end,
        __newindex=function(t,k,v)
            props[k]=v
            if k=="Parent" and v then table.insert(v._children,t) end
        end,
    })
end
local playerGui=Instance.new("PlayerGui")
local player=Instance.new("Player"); playerGui.Parent=player
local UIS = {InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal(),GetFocusedTextBox=function() return nil end}
local client=true
local TweenService={Create=function(_,object,info,props)
    return {Play=function() for k,v in pairs(props) do object[k]=v end end}
end}
local encoded={}; local nextId=0
local HttpService={JSONEncode=function(_,value) nextId+=1; local key="JSON:"..nextId; encoded[key]=value; return key end,
    JSONDecode=function(_,value) assert(encoded[value],"invalid JSON"); return encoded[value] end}
local Lighting=Instance.new("Lighting")
local services={Players={LocalPlayer=player},UserInputService=UIS,TweenService=TweenService,
    HttpService=HttpService,Lighting=Lighting,RunService={IsClient=function() return client end}}
local game={GetService=function(_,name) assert(services[name],name); return services[name] end}
local Cello = (function()

-- CELLO_LIBRARY_INSERTION_POINT
end)()
local count=0
local function check(value,label) assert(value,label); count+=1 end
local function rejects(fn,label) check(not pcall(fn),label) end
local function findText(root,value)
    if root.Text==value then return root end
    for _,child in ipairs(root._children) do local found=findText(child,value); if found then return found end end
end
client=false
rejects(function() Cello:CreateWindow() end,"server init rejected")
client=true
local w=Cello:CreateWindow({Title="Test"})
check(w.Gui.Parent==playerGui,"playerGui mount")
local tab=w:AddTab({Name="Home"})
local other=w:AddTab({Name="Other"})
w:SelectTab("Home")
check(tab.Page.Visible and not other.Page.Visible,"tab selection")
rejects(function() w:AddTab({Name="Home"}) end,"duplicate tab rejected")
local left=tab:AddSection({Name="General"})
local right=tab:AddSection({Name="Secondary",Column=2})
check(right.Frame.Parent==tab.Columns[2],"second column")
local calls=0
local toggle=left:AddToggle({Id="toggle",Name="Toggle",Default=true,Callback=function() calls+=1 end})
check(toggle:Get()==true and calls==0,"default does not fire")
toggle:Set(false); check(toggle:Get()==false and calls==1,"toggle Set")
toggle:Set(true,true); check(calls==1,"silent Set")
rejects(function() toggle:Set(1) end,"invalid toggle rejected")
findText(left.Body,"Toggle").Parent._children[2].Activated:Fire()
check(toggle:Get()==false,"toggle click")
local slider=left:AddSlider({Id="slider",Min=0,Max=10,Step=0.5,Default=4})
slider:Set(4.3); check(slider:Get()==4.5,"slider snaps")
slider:Set(99); check(slider:Get()==10,"slider clamps")
rejects(function() slider:Set(0/0) end,"NaN rejected")
rejects(function() slider:Set(math.huge) end,"infinity rejected")
rejects(function() left:AddSlider({Id="bad",Min=1,Max=1}) end,"invalid range rejected")
local dropdown=left:AddDropdown({Id="drop",Options={"A","B"}})
dropdown:Set("B"); check(dropdown:Get()=="B","dropdown Set")
rejects(function() dropdown:Set("C") end,"invalid option rejected")
local box=left:AddTextbox({Id="box",Default="ok",MaxLength=4})
rejects(function() box:Set("too long") end,"text limit")
local color=left:AddColorPicker({Id="color",Default="#aa22ff"})
check(color:Get()=="AA22FF","hex normalization")
color:Set(Color3.fromRGB(1,2,3)); check(color:Get()=="010203","Color3 conversion")
rejects(function() color:Set("ZZZZZZ") end,"bad hex rejected")
local pressed=0
local key=right:AddKeybind({Id="key",Name="Action",Default=Enum.KeyCode.F,OnPressed=function() pressed+=1 end})
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.F},false)
check(pressed==1,"key press")
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.F},true)
check(pressed==1,"processed key ignored")
w:SetVisible(false)
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.F},false)
check(pressed==1 and w._reopen.Visible and not w._blur.Enabled,"hidden state")
w._reopen.Activated:Fire(); check(w.Root.Visible and w._blur.Enabled,"reopen button")
local keyButton=findText(right.Body,"F")
keyButton.Activated:Fire()
UIS.InputBegan:Fire({UserInputType=Enum.UserInputType.Keyboard,KeyCode=Enum.KeyCode.G},false)
check(key:Get()=="G","key capture")
keyButton.Activated:Fire()
UIS.InputBegan:Fire({UserInputType=Enum.UserInputType.Keyboard,KeyCode=Enum.KeyCode.Escape},false)
check(key:Get()=="G" and keyButton.Text=="G","key capture cancel")
local snap=w:ExportConfig()
toggle:Set(true); slider:Set(2); dropdown:Set("A")
w:LoadConfig(snap,true)
check(toggle:Get()==false and slider:Get()==10 and dropdown:Get()=="B","config roundtrip")
rejects(function() w:LoadConfig({Version=1,Values={toggle=true,drop="invalid"}}) end,"config rejects invalid values")
check(toggle:Get()==false,"invalid config is atomic")
w:LoadConfig({Version=1,Values={futureSetting="ignored"}},true); check(true,"unknown IDs ignored")
rejects(function() w:LoadConfig("bad json") end,"bad JSON rejected")
w:SetOpacity(0); check(w.Opacity==0.15,"opacity clamps")
w:SetBlur(true,999); check(w._blur.Size==56,"blur clamps")
w:SetScale(10); check(w._scale==1.5 and w._uiScale.Scale<=1,"scale fits")
w:Notify("Hello"); check(w._toast.Visible and w._toastText.Text=="Hello","toast")
local broken=right:AddToggle({Id="broken",Callback=function() error("test failure") end})
broken:Set(true); check(#warnings==1,"callback error isolated")
local external=Instance.new("BlurEffect"); external.Parent=Lighting
w:Destroy(); w:Destroy()
check(w.Gui.dead and w._blur.dead and not external.dead,"cleanup owns only its blur")
for _,c in ipairs(w._connections) do check(not c.Connected,"connection disconnected") end
local second=Cello:CreateWindow(); local links=table.clone(second._connections)
second.Gui:Destroy(); check(second._destroyed,"external GUI destroy cleans up")
for _,c in ipairs(links) do check(not c.Connected,"input listener released") end
rejects(function() toggle:Set(true) end,"old handles rejected")
print("PASS: " .. count .. " behavior assertions; mock engine only")
local short=Cello:MakeWindow({Name="Reusable script"})
check(findText(short.Root,"Reusable script")~=nil,"MakeWindow maps title")
local direct=short:MakeTab({Name="Main"})
local first=direct:AddToggle({Name="Enabled",Default=false})
local secondControl=direct:AddToggle({Name="Enabled",Default=true})
check(first:Get()==false and secondControl:Get()==true,"direct tab controls")
check(short._controls.CelloControl_1==first and short._controls.CelloControl_2==secondControl,"generated unique IDs")
check(direct._defaultSection.Frame.Parent==direct.Columns[1],"default card uses original left column")
first:Set(true); check(first:Get()==true,"short-form control handle")
local flagged=direct:AddToggle({Flag="StableFlag",Default=true})
check(short._controls.StableFlag==flagged,"Flag alias")
rejects(function() direct:AddToggle({Flag="StableFlag"}) end,"duplicate Flag rejected")
short:Destroy(); check(short._destroyed,"short-form cleanup")
print("PASS: " .. count .. " total behavior assertions including reusable API")
local closed=0
local api=Cello:MakeWindow({Name="API test",CloseCallback=function() closed+=1 end})
local apiTab=api:MakeTab({Name="Controls"})
local value=apiTab:AddToggle({Flag="enabled",Default=false})
value:Set(true,true); check(Cello.Flags.enabled.Value==true,"Flags Value updates silently")
local transient=apiTab:AddToggle({Flag="transient",Default=true,Save=false})
check(api:GetConfig().Values.transient==nil,"Save false excluded from config")
local colorValue
local picker=apiTab:AddColorpicker({Flag="color",Default=Color3.fromRGB(2,3,4),Callback=function(v) colorValue=v end})
picker:Set(Color3.fromRGB(5,6,7))
check(typeof(colorValue)=="Color3" and colorValue:ToHex()=="050607","Colorpicker callback type")
check(picker:Get():ToHex()=="050607" and picker.Value:ToHex()=="050607","Colorpicker Get and Value")
check(api:GetConfig().Values.color=="050607","Colorpicker config serializes hex")
local counter=apiTab:AddSlider({Flag="count",Min=0,Max=10,Increment=0.5,ValueName="units"})
counter:Set(1.3); check(counter:Get()==1.5,"Increment alias")
local label=apiTab:AddLabel("Old"); label:Set("New"); check(label:Get()=="New","Label Set")
local paragraph=apiTab:AddParagraph("Heading","Body"); paragraph:Set("Updated","Details")
check(findText(paragraph.Instance,"Details")~=nil,"Paragraph Set")
local choices=apiTab:AddDropdown({Flag="choice",Options={"One","Two"},Default="Two"})
choices:Refresh({"Three"},false); choices:Set("Three"); check(choices:Get()=="Three","Dropdown append")
choices:Refresh({"Four","Five"},true); check(choices:Get()=="Four","Dropdown replace fallback")
rejects(function() choices:Set("One") end,"replaced option rejected")
rejects(function() choices:Refresh({},true) end,"empty refresh rejected")
check(choices:Get()=="Four","invalid refresh preserves selection")
local pressCount=0
local press=apiTab:AddBind({Flag="press",Default=Enum.KeyCode.H,Callback=function() pressCount+=1 end})
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.H},false)
check(pressCount==1,"AddBind press callback")
check(press:Get()==Enum.KeyCode.H and press.Value==Enum.KeyCode.H,"Bind Get and Value")
press:Set(Enum.KeyCode.J); check(press.Value==Enum.KeyCode.J,"Bind Set")
local holdEvents={}
local holdControl=apiTab:AddBind({Flag="hold",Default=Enum.KeyCode.K,Hold=true,Callback=function(v) table.insert(holdEvents,v) end})
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.K},false)
UIS.InputEnded:Fire({KeyCode=Enum.KeyCode.K},false)
check(#holdEvents==2 and holdEvents[1]==true and holdEvents[2]==false,"hold press and release")
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.K},false)
api:SetVisible(false)
check(holdEvents[4]==false,"hide releases held key")
api:SetVisible(true)
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.K},false)
UIS.WindowFocusReleased:Fire()
check(holdEvents[6]==false,"focus loss releases held key")
local field=apiTab:AddTextbox({Name="Clearing field",TextDisappear=true})
local inputRow=findText(apiTab.Page,"Clearing field").Parent
local inputBox
for _,child in ipairs(inputRow._children) do if child.ClassName=="TextBox" then inputBox=child end end
inputBox.Text="Typed"; inputBox.FocusLost:Fire()
check(field:Get()=="Typed" and inputBox.Text=="","TextDisappear clears display after commit")
Cello:MakeNotification({Name="Test",Content="Notification",Time=1})
check(api._toast.Visible and api._toastText.Text=="Test — Notification","MakeNotification")
check(Cello:Init()==Cello,"Init refreshes layout and returns library")
Cello:Destroy(); check(closed==1 and api._destroyed,"library Destroy and CloseCallback")
check(next(Cello.Flags)==nil and next(Cello._windows)==nil,"library state cleared")
print("PASS: " .. count .. " total assertions including Orion-style helpers")

local layoutWindow = Cello:CreateWindow()
local layoutTab = layoutWindow:AddTab({Name="Controls"})
local otherTab = layoutWindow:AddTab({Name="Other"})
local section = layoutTab:AddSection({Name="Input"})
local endpoint = section:AddSlider({Name="Endpoint",Min=0,Max=10,Step=3,Default=9})
local sliderRow = findText(section.Body,"Endpoint").Parent
local hit = findText(sliderRow,"")
local track = hit._children[1]
track.AbsoluteSize = vector(100,6)
findText(sliderRow,"+").Activated:Fire()
check(endpoint:Get()==10,"plus reaches an off-grid maximum")
findText(sliderRow,"−").Activated:Fire()
check(endpoint:Get()==9,"minus returns to the last full step")

local touch = {UserInputType=Enum.UserInputType.Touch,Position=vector(100,0),KeyCode=Enum.KeyCode.Unknown}
local otherTouch = {UserInputType=Enum.UserInputType.Touch,Position=vector(0,0),KeyCode=Enum.KeyCode.Unknown}
hit.InputBegan:Fire(touch)
check(endpoint:Get()==10 and not layoutTab.Page.ScrollingEnabled,"touch slider locks page scrolling")
UIS.InputChanged:Fire(otherTouch)
UIS.InputEnded:Fire(otherTouch)
check(endpoint:Get()==10 and not layoutTab.Page.ScrollingEnabled,"another touch cannot move or release the slider")
touch.Position = vector(0,0)
UIS.InputChanged:Fire(touch)
check(endpoint:Get()==0,"owning touch drives the slider")
layoutWindow:SelectTab("Other")
check(layoutTab.Page.ScrollingEnabled and not layoutWindow._slider,"switching tabs releases the slider")
layoutWindow:SelectTab("Controls")
hit.InputBegan:Fire(touch)
UIS.InputEnded:Fire(touch)
check(layoutTab.Page.ScrollingEnabled,"ending the touch restores page scrolling")
hit.InputBegan:Fire(touch)
UIS.WindowFocusReleased:Fire()
check(layoutTab.Page.ScrollingEnabled,"focus loss restores page scrolling")

layoutWindow._surface.AbsoluteSize = vector(390,780)
layoutWindow._surface:GetPropertyChangedSignal("AbsoluteSize"):Fire()
check(layoutTab.ColumnLayout.FillDirection==Enum.FillDirection.Vertical
    and layoutWindow._nav.ScrollingDirection==Enum.ScrollingDirection.X,"portrait stacks cards under tabs")
check(layoutTab.Columns[1].Visible and not layoutTab.Columns[2].Visible,"compact layout skips empty columns")
layoutTab:AddSection({Name="Details",Column=2})
check(layoutTab.Columns[2].Visible and layoutTab.Columns[2].Size.X.Scale==1,"right card takes full width in portrait")
check(layoutWindow._uiScale.Scale==1 and layoutWindow.Root.Size.X.Offset<=366,"portrait uses readable scale")
layoutWindow._surface.AbsoluteSize = vector(1280,480)
layoutWindow._surface:GetPropertyChangedSignal("AbsoluteSize"):Fire()
check(layoutTab.ColumnLayout.FillDirection==Enum.FillDirection.Horizontal
    and layoutWindow._nav.ScrollingDirection==Enum.ScrollingDirection.Y,"wide layout restores two columns and sidebar")
check(layoutWindow._uiScale.Scale==1 and layoutWindow.Root.Size.Y.Offset==456,"short wide viewport reduces height before scale")
check(layoutTab.Page.Visible and not otherTab.Page.Visible,"resize keeps the selected tab")
layoutWindow._surface.AbsoluteSize = vector(1440,960)
layoutWindow._surface:GetPropertyChangedSignal("AbsoluteSize"):Fire()
check(layoutWindow.Root.Position.X.Scale==0.5 and layoutWindow.Root.Position.X.Offset==0,
    "an undragged window stays centered when the wide viewport grows")

local observations = {}
section:AddToggle({Id="earlier",Default=true,Callback=function(value)
    table.insert(observations,{"earlier",value,layoutWindow.Flags.later.Value})
end})
section:AddToggle({Id="later",Default=true,Callback=function(value)
    table.insert(observations,{"later",value,layoutWindow.Flags.earlier.Value})
end})
layoutWindow:LoadConfig({Version=1,Values={later=false,earlier=false}})
check(#observations==2 and observations[1][1]=="earlier" and observations[2][1]=="later",
    "config queues changed callbacks in creation order")
check(observations[1][2]==false and observations[1][3]==false and observations[2][3]==false,
    "config preserves false and callbacks see all restored values")
layoutWindow:LoadConfig({Version=1,Values={later=true,earlier=true}},true)
check(#observations==2 and layoutWindow.Flags.later.Value==true,"silent restore updates flags without callbacks")

local dynamic = section:AddDropdown({Name="Dynamic",Options={"A","B"}})
local option = findText(section.Body,"B")
local optionLink = option.Activated.listeners[1]
local windowLinkCount = #layoutWindow._connections
for i = 1,3 do dynamic:Refresh({"Option "..i},true) end
check(not optionLink.Connected and #layoutWindow._connections==windowLinkCount,
    "refresh disconnects obsolete dropdown handlers without accumulating window connections")
layoutWindow:Destroy()

local independentGui = Instance.new("ScreenGui")
independentGui.Parent = playerGui
local dimWindow = Cello:CreateWindow({BackdropDim=0.25,Blur=false,DisplayOrder=60})
local dimGui,dimFrame = dimWindow._dimGui,dimWindow._dimFrame
check(dimGui.Enabled and dimFrame.BackgroundTransparency==0.75 and not dimFrame.Active,
    "visible window uses a noninteractive dim even without blur")
check(dimGui.DisplayOrder==59 and dimGui.ScreenInsets==Enum.ScreenInsets.None,
    "the dim fills the viewport behind the window")
dimWindow.Gui.DisplayOrder=10
dimWindow.Gui:GetPropertyChangedSignal("DisplayOrder"):Fire()
check(dimGui.DisplayOrder==9,"dim tracks the window display order")
dimWindow:SetBackdropDim(0)
check(not dimGui.Enabled,"zero opacity disables the dim")
dimWindow:SetVisible(false)
dimWindow:SetBackdropDim(2)
check(not dimGui.Enabled and dimFrame.BackgroundTransparency==0,"dim opacity clamps without showing while hidden")
dimWindow:SetVisible(true)
check(dimGui.Enabled and not dimWindow._blur.Enabled,"show restores only enabled background effects")
dimWindow.Gui:Destroy()
check(dimGui.dead and not independentGui.dead,"external window destruction removes only its own dim")
print("PASS: " .. count .. " total assertions including layout, touch, config, and backdrop regressions")

