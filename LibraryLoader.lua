-- Returns the Cello library without creating a demo or a window.
-- Remote: local Cello = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/LibraryLoader.lua"))()
-- Studio: put this in a ModuleScript beside a ModuleScript named Cello.
local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "Cello: load the UI from a client script")

if typeof(script) == "Instance" and script:IsA("ModuleScript") then
    local module = script.Parent:FindFirstChild("Cello")
    assert(module and module:IsA("ModuleScript") and module ~= script,
        "Cello: place the Cello ModuleScript beside LibraryLoader, then require LibraryLoader from a LocalScript")
    return require(module)
end

assert(type(loadstring) == "function",
    "Cello: loadstring unavailable; use require(ReplicatedStorage.Cello) in a LocalScript (see STUDIO.md)")
if not game:IsLoaded() then game.Loaded:Wait() end
local url = "https://raw.githubusercontent.com/Nevertrust12/Cello-UI/main/Cello.lua"
local fetched, source = pcall(function() return game:HttpGet(url) end)
assert(fetched, "Cello: library download failed: " .. tostring(source))
assert(type(source) == "string" and #source > 0, "Cello: library download was empty")
local chunk, compileError = loadstring(source, "=CelloLibrary")
assert(chunk, "Cello: library compilation failed: " .. tostring(compileError))
local initialized, library = pcall(chunk)
assert(initialized, "Cello: library initialization failed: " .. tostring(library))
assert(type(library) == "table" and type(library.MakeWindow) == "function",
    "Cello: downloaded source did not return the library")
return library
