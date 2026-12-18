local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local isEnabled = false

local speedRawConnections = {}
local activeGhostRaw, activeWeldRaw
local currentOffsetRaw = CFrame.new(0, 0, 0)

local function deployGhostGlitchRaw()
    if not isEnabled then return end
    local char = player.Character
    if not char then return end

    local cachedRoot = char:FindFirstChild("HumanoidRootPart")
    local cachedTorso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    if not cachedTorso or not cachedRoot then return end

    local rawCF = cachedRoot.CFrame:ToObjectSpace(cachedTorso.CFrame)
    currentOffsetRaw = CFrame.new(rawCF.Position * 2.0) * rawCF.Rotation

    local oldGhost = char:FindFirstChild("Skibidi_Ghost_Active")
    if oldGhost then oldGhost:Destroy() end

    local newGhost = Instance.new("Part")
    newGhost.Name = "Skibidi_Ghost_Active"
    newGhost.Size = Vector3.new(1, 1, 1)

    local targetMass = 14
    local volume = newGhost.Size.X * newGhost.Size.Y * newGhost.Size.Z
    local requiredDensity = targetMass / volume

    newGhost.CustomPhysicalProperties = PhysicalProperties.new(requiredDensity, 0.7, 0.3, 1, 1)
    newGhost.CFrame = cachedTorso.CFrame 
    newGhost.Transparency = 1 
    newGhost.CanCollide = false
    newGhost.Parent = char

    activeWeldRaw = Instance.new("Weld")
    activeWeldRaw.Part0 = cachedTorso
    activeWeldRaw.Part1 = newGhost
    activeWeldRaw.C0 = currentOffsetRaw
    activeWeldRaw.Parent = newGhost

    activeGhostRaw = newGhost
end

local function speedRawOn()
    isEnabled = true

    local function setupListeners(char)
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            table.insert(speedRawConnections, humanoid.Died:Connect(function()
                activeGhostRaw = nil
                activeWeldRaw = nil
            end))
        end

        task.defer(deployGhostGlitchRaw)

        table.insert(speedRawConnections, char.ChildAdded:Connect(function(child)
            if not isEnabled then return end
            if child:IsA("Tool") or string.find(string.lower(child.Name), "radio") then 
                for _, part in ipairs(child:GetDescendants()) do
                    if part:IsA("BasePart") then part.Massless = true end
                end
                deployGhostGlitchRaw() 
            end
        end))

        table.insert(speedRawConnections, char.ChildRemoved:Connect(function(child)
            if not isEnabled then return end
            if child:IsA("Tool") or string.find(string.lower(child.Name), "radio") then 
                deployGhostGlitchRaw() 
            end
        end))
    end

    if player.Character then setupListeners(player.Character) end
    table.insert(speedRawConnections, player.CharacterAdded:Connect(setupListeners))

    table.insert(speedRawConnections, RunService.Heartbeat:Connect(function()
        if not isEnabled then return end
        if activeWeldRaw then
            activeWeldRaw.C0 = currentOffsetRaw
        else
            if player.Character and (not activeGhostRaw or activeGhostRaw.Parent ~= player.Character) then
                deployGhostGlitchRaw()
            end
        end
    end))

local function speedRawOff()
    isEnabled = false

    for _, conn in ipairs(speedRawConnections) do
        pcall(function() conn:Disconnect() end)
    end
    speedRawConnections = {}

    if activeGhostRaw then pcall(function() activeGhostRaw:Destroy() end) end
    activeGhostRaw = nil
    activeWeldRaw = nil
       end
    end
end))