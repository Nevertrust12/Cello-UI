-- Client runtimes must provide loadstring and game:HttpGet.
-- Standard Roblox LocalScripts should use Example.client.lua + require instead.
assert(game:GetService("RunService"):IsClient(), "Cello demo needs a client runtime")
assert(type(loadstring) == "function", "loadstring unavailable; use the Studio ModuleScript setup")
local source = game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Demo.lua")
local chunk, compileError = loadstring(source, "=CelloDemo")
assert(chunk, compileError)
return chunk()
