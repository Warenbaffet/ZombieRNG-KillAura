-- Zombie RNG: Simple Kill Aura (ScreenGui Version)
-- Works in any executor — no external libraries!

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- Create GUI
local gui = Instance.new("ScreenGui")
gui.Name = "KillAuraUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = game:GetService("CoreGui")

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 240, 0, 30)
title.Position = UDim2.new(0.5, -120, 0.1, 0)
title.AnchorPoint = Vector2.new(0.5, 0)
title.BackgroundTransparency = 1
title.Text = "💀 Kill Aura (Zombie RNG)"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 16
title.Font = Enum.Font.SourceSansBold
title.Parent = gui

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 200, 0, 30)
toggleBtn.Position = UDim2.new(0.5, -100, 0.1, 40)
toggleBtn.AnchorPoint = Vector2.new(0.5, 0)
toggleBtn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
toggleBtn.Text = "Toggle: OFF"
toggleBtn.TextColor3 = Color3.new(1, 0.3, 0.3)
toggleBtn.Font = Enum.Font.SourceSans
toggleBtn.TextSize = 14
toggleBtn.Parent = gui

-- Auto Equip Toggle
local autoEquipBtn = Instance.new("TextButton")
autoEquipBtn.Size = UDim2.new(0, 200, 0, 30)
autoEquipBtn.Position = UDim2.new(0.5, -100, 0.1, 80)
autoEquipBtn.AnchorPoint = Vector2.new(0.5, 0)
autoEquipBtn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
autoEquipBtn.Text = "Auto Equip: ON"
autoEquipBtn.TextColor3 = Color3.new(0.3, 1, 0.3)
autoEquipBtn.Font = Enum.Font.SourceSans
autoEquipBtn.TextSize = 14
autoEquipBtn.Parent = gui

-- Range Slider Label
local rangeLabel = Instance.new("TextLabel")
rangeLabel.Size = UDim2.new(0, 200, 0, 20)
rangeLabel.Position = UDim2.new(0.5, -100, 0.1, 120)
rangeLabel.AnchorPoint = Vector2.new(0.5, 0)
rangeLabel.BackgroundTransparency = 1
rangeLabel.Text = "Range: 18"
rangeLabel.TextColor3 = Color3.new(1, 1, 1)
rangeLabel.TextSize = 14
rangeLabel.Parent = gui

-- Range Slider
local rangeSlider = Instance.new("Slider")
rangeSlider.Size = UDim2.new(0, 200, 0, 20)
rangeSlider.Position = UDim2.new(0.5, -100, 0.1, 145)
rangeSlider.AnchorPoint = Vector2.new(0.5, 0)
rangeSlider.Min = 5
rangeSlider.Max = 50
rangeSlider.Value = 18
rangeSlider.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
rangeSlider.ThumbSize = 16
rangeSlider.Parent = gui

-- Cooldown Slider Label
local cdLabel = Instance.new("TextLabel")
cdLabel.Size = UDim2.new(0, 200, 0, 20)
cdLabel.Position = UDim2.new(0.5, -100, 0.1, 175)
cdLabel.AnchorPoint = Vector2.new(0.5, 0)
cdLabel.BackgroundTransparency = 1
cdLabel.Text = "Delay: 0.42s"
cdLabel.TextColor3 = Color3.new(1, 1, 1)
cdLabel.TextSize = 14
cdLabel.Parent = gui

-- Cooldown Slider
local cdSlider = Instance.new("Slider")
cdSlider.Size = UDim2.new(0, 200, 0, 20)
cdSlider.Position = UDim2.new(0.5, -100, 0.1, 200)
cdSlider.AnchorPoint = Vector2.new(0.5, 0)
cdSlider.Min = 0.1
cdSlider.Max = 2
cdSlider.Value = 0.42
cdSlider.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
cdSlider.ThumbSize = 16
cdSlider.Parent = gui

-- Close Button
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(0.5, 110, 0.1, 0)
closeButton.AnchorPoint = Vector2.new(0.5, 0)
closeButton.BackgroundColor3 = Color3.new(0.3, 0, 0)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Font = Enum.Font.SourceSansBold
closeButton.TextSize = 16
closeButton.Parent = gui

-- Settings
local settings = {
    enabled = false,
    autoEquip = true,
    range = 18,
    cooldown = 0.42
}

local lastAttack = 0
local auraConn = nil

-- Character refs
local char, root, humanoid
local function updateRefs()
    char = player.Character
    if char then
        root = char:FindFirstChild("HumanoidRootPart")
        humanoid = char:FindFirstChildOfClass("Humanoid")
    else
        root, humanoid = nil, nil
    end
end
updateRefs()
player.CharacterAdded:Connect(updateRefs)

-- Safe find AttackRemote
local function findAttackRemote()
    local Packages = ReplicatedStorage:FindFirstChild("Packages")
    if not Packages then return nil end

    local Index = Packages:FindFirstChild("_Index")
    if not Index then return nil end

    for _, child in ipairs(Index:GetChildren()) do
        if child.Name:find("sleitnick_knit@") then
            local knit = child:FindFirstChild("knit")
            if not knit then continue end

            local Services = knit:FindFirstChild("Services")
            if not Services then continue end

            local WeaponsManager = Services:FindFirstChild("WeaponsManager")
            if not WeaponsManager then continue end

            local RE = WeaponsManager:FindFirstChild("RE")
            if not RE then continue end

            local AttackRemote = RE:FindFirstChild("AttackRemote")
            if AttackRemote then
                return AttackRemote
            end
        end
    end
    return nil
end

-- Attack logic
local function attackLoop()
    if not settings.enabled or not char or not root or not humanoid or humanoid.Health <= 0 then
        return
    end

    local crowbar = char:FindFirstChild("CROWBAR") or player.Backpack:FindFirstChild("CROWBAR")
    if settings.autoEquip and crowbar and crowbar.Parent ~= char then
        crowbar.Parent = char
    end
    if not crowbar then return end

    if os.clock() - lastAttack < settings.cooldown then return end

    -- Find nearest zombie
    local nearest, minDist = nil, settings.range + 1
    local ServerZombies = Workspace:FindFirstChild("ServerZombies")
    if not ServerZombies then return end

    for _, z in ipairs(ServerZombies:GetChildren()) do
        local zr = z:FindFirstChild("HumanoidRootPart")
        local hum = z:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and zr then
            local d = (root.Position - zr.Position).Magnitude
            if d <= settings.range and d < minDist then
                minDist = d
                nearest = z
            end
        end
    end

    if nearest then
        local AttackRemote = findAttackRemote()
        if AttackRemote then
            AttackRemote:FireServer(crowbar, 0.4083333, nil, 2)
            lastAttack = os.clock()
        end
    end
end

-- Start/stop
local function setEnabled(v)
    settings.enabled = v
    toggleBtn.Text = "Toggle: " .. (v and "ON" or "OFF")
    toggleBtn.TextColor3 = v and Color3.new(0.3, 1, 0.3) or Color3.new(1, 0.3, 0.3)

    if v then
        if not auraConn then
            auraConn = RunService.Heartbeat:Connect(attackLoop)
        end
    else
        if auraConn then
            auraConn:Disconnect()
            auraConn = nil
        end
    end
end

-- Auto Equip toggle
local function setAutoEquip(v)
    settings.autoEquip = v
    autoEquipBtn.Text = "Auto Equip: " .. (v and "ON" or "OFF")
    autoEquipBtn.TextColor3 = v and Color3.new(0.3, 1, 0.3) or Color3.new(1, 0.3, 0.3)
end

-- Connect UI
toggleBtn.MouseButton1Click:Connect(function()
    setEnabled(not settings.enabled)
end)

autoEquipBtn.MouseButton1Click:Connect(function()
    setAutoEquip(not settings.autoEquip)
end)

rangeSlider.Changed:Connect(function(prop)
    if prop == "Value" then
        settings.range = rangeSlider.Value
        rangeLabel.Text = "Range: " .. math.floor(rangeSlider.Value)
    end
end)

cdSlider.Changed:Connect(function(prop)
    if prop == "Value" then
        settings.cooldown = cdSlider.Value
        cdLabel.Text = "Delay: " .. string.format("%.2fs", cdSlider.Value)
    end
end)

closeButton.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Start disabled
setEnabled(false)
print("✅ Simple Kill Aura GUI loaded! (Zombie RNG)")
