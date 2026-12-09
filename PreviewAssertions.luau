-- Appended by verify.ps1 to the bundled preview inside the engine-double harness.
local checks=0
local function check(condition,message) assert(condition,message); checks+=1 end
local function findText(root,value)
    if root.Text==value then return root end
    for _,child in ipairs(root._children) do local found=findText(child,value); if found then return found end end
end
local function contains(root,value)
    if type(root.Text)=="string" and root.Text:find(value,1,true) then return true end
    for _,child in ipairs(root._children) do if contains(child,value) then return true end end
    return false
end
check(PreviewWindow.Flags.previewEnabled.Value==true,"preview enabled default")
check(PreviewWindow.Flags.previewRadius.Value==180,"preview radius default")
check(#PreviewWindow._tabs==3,"three preview tabs")
PreviewWindow.Flags.previewRadius:Set(200)
check(contains(PreviewWindow.Root,"Radius: 200 px"),"summary reflects control changes")
UIS.InputBegan:Fire({KeyCode=Enum.KeyCode.Q},false)
check(contains(PreviewWindow.Root,"Input held: true"),"preview hold state")
UIS.InputEnded:Fire({KeyCode=Enum.KeyCode.Q},false)
check(contains(PreviewWindow.Root,"Input held: false"),"preview release state")
PreviewWindow.Flags.accentColor:Set(Color3.fromRGB(4,5,6))
check(PreviewWindow.Accent:ToHex()=="040506","preview accent callback")
findText(PreviewWindow.Root,"Save in this session").Activated:Fire()
PreviewWindow.Flags.panelOpacity:Set(40)
check(PreviewWindow.Opacity==0.4,"preview opacity callback")
findText(PreviewWindow.Root,"Restore session settings").Activated:Fire()
check(PreviewWindow.Opacity==0.7,"preview restore applies appearance")
check(#warnings==0,"preview callbacks complete without errors")
PreviewWindow:Destroy()
check(PreviewWindow._destroyed and PreviewWindow.Gui.dead,"preview cleanup")
check(PreviewWindow._blur.dead,"preview blur cleanup")
print("PASS: " .. checks .. " UI-only showcase integration assertions; mock engine only")
