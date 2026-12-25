-- Run from the repository root with Lua 5.3+.
local output, yields = {}, 0
local function node(class, name, children)
    return {
        Name = name, ClassName = class, MeshId = "test", Enabled = true,
        Anchored = false, CastShadow = true,
        IsA = function(_, k)
            return k == class or (k == "BasePart" and class == "MeshPart")
        end,
        GetChildren = function() return children or {} end
    }
end
local world = node("Workspace", "Workspace")
local env = setmetatable({
    workspace = world,
    task = {wait = function() yields = yields + 1 end},
    print = function(line) table.insert(output, line) end
}, {__index = _G})
local function run()
    output = {}
    assert(loadfile("Analyzer.luau", "t", env))()
    return table.concat(output, "\n")
end
assert(run():find("0 instances", 1, true))
local children = {node("MeshPart","A"), node("MeshPart","B"), node("ParticleEmitter","Dust")}
for i = 1, 5000 do children[#children+1] = node("Folder","Empty") end
world = node("Workspace","Workspace",{node("Folder","Small"), node("Model","City",children)})
env.workspace = world
world.StreamingEnabled = true
world.StreamingMinRadius, world.StreamingTargetRadius = 64, 256
local report = run()
assert(report:find("5005 instances | 2 parts | 2 unanchored | 2 casting shadows | 1 enabled emitters",1,true))
assert(report:find("5004  City (2 parts)\n1  Small",1,true))
assert(report:find("2  test",1,true))
assert(report:find("min 64 | target 256",1,true))
assert(yields == 2)
print("Analyzer checks passed")
