-- Roblox Performance Analyzer | MIT | Run in the Studio Command Bar in Edit mode.
local roots = workspace:GetChildren()
local total, parts, moving, shadows, emitters = 0, 0, 0, 0, 0
local classes, meshes, groups = {}, {}, {}
local function count(t, key)
    t[key] = (t[key] or 0) + 1
end

-- Traverse incrementally to avoid allocating a full descendants array.
for _, root in ipairs(roots) do
    local stack = {root}
    local before, beforeParts = total, parts
    while #stack > 0 do
        local obj = table.remove(stack)
        total = total + 1
        count(classes, obj.ClassName)
        if obj:IsA("BasePart") then
            parts = parts + 1
            if not obj.Anchored then moving = moving + 1 end
            if obj.CastShadow then shadows = shadows + 1 end
        end
        if obj:IsA("MeshPart") or obj:IsA("SpecialMesh") then
            local id = obj.MeshId
            if id ~= "" then count(meshes, id) end
        elseif obj:IsA("ParticleEmitter") and obj.Enabled then
            emitters = emitters + 1
        end
        for _, child in ipairs(obj:GetChildren()) do
            stack[#stack + 1] = child
        end
        if total % 2500 == 0 then task.wait() end
    end
    groups[#groups + 1] = {label = root.Name, n = total - before, parts = parts - beforeParts}
end

local function rank(title, rows)
    table.sort(rows, function(a, b)
        if a.n == b.n then return a.label < b.label end
        return a.n > b.n
    end)
    print(title)
    for i = 1, math.min(10, #rows) do
        local row = rows[i]
        local suffix = row.parts and (" (" .. row.parts .. " parts)") or ""
        print(string.format("%d  %s%s", row.n, row.label, suffix))
    end
    if #rows == 0 then print("None") end
end

local function rowsFor(counts, minimum)
    local rows = {}
    for label, n in pairs(counts) do
        if n >= minimum then rows[#rows + 1] = {label = label, n = n} end
    end
    return rows
end

print("Workspace overview")
print(string.format("%d instances | %d parts | %d unanchored | %d casting shadows | %d enabled emitters",
    total, parts, moving, shadows, emitters))
rank("Largest top-level groups by instance count", groups)
rank("Most common classes", rowsFor(classes, 1))
rank("Repeated mesh references (reuse can be beneficial)", rowsFor(meshes, 2))

if workspace.StreamingEnabled then
    print(string.format("Streaming on | min %d | target %d studs",
        workspace.StreamingMinRadius, workspace.StreamingTargetRadius))
    print("Check client join time and frame spikes while entering dense groups.")
else
    print("Streaming off. For large worlds, test streaming in a separate copy.")
end
if moving > 0 then print("Check unanchored scenery for unintended physics work.") end
if shadows > 0 then print("Profile shadows on small decorative parts before changing them.") end
if emitters > 0 then print("Review particle rates and lifetimes in dense areas.") end
