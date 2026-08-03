-- Zombie Hubz | MM2 (Fixed for Mobile)
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Theme
pcall(function()
    WindUI:AddTheme({
        Name = "ZombieGreen",
        Accent = Color3.fromHex("#1a3d2e"),
        Background = Color3.fromHex("#0f1f17"),
        Outline = Color3.fromHex("#4ade80"),
        Text = Color3.fromHex("#d1fae5"),
        Button = Color3.fromHex("#22c55e"),
        Icon = Color3.fromHex("#4ade80"),
        Toggle = Color3.fromHex("#4ade80"),
        Slider = Color3.fromHex("#22c55e"),
        Primary = Color3.fromHex("#22c55e"),
    })
end)

local Window = WindUI:CreateWindow({
    Title = "Zombie Hubz | MM2",
    Icon = "skull",
    Theme = "ZombieGreen",
    Size = UDim2.fromOffset(500, 420),
})

-- ================= MAIN =================
local Main = Window:Tab({ Title = "Main", Icon = "home" })

Main:Slider({
    Title = "WalkSpeed",
    Step = 1,
    Value = { Min = 16, Max = 80, Default = 16 },
    Callback = function(v)
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end
})

Main:Slider({
    Title = "JumpPower",
    Step = 1,
    Value = { Min = 50, Max = 100, Default = 50 },
    Callback = function(v)
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then
            h.UseJumpPower = true
            h.JumpPower = v
        end
    end
})

local infJump = false
Main:Toggle({
    Title = "Infinite Jump",
    Value = false,
    Callback = function(s) infJump = s end
})

UserInputService.JumpRequest:Connect(function()
    if infJump then
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

local noclipConn
Main:Toggle({
    Title = "Noclip",
    Value = false,
    Callback = function(state)
        if state then
            noclipConn = RunService.Stepped:Connect(function()
                local c = LocalPlayer.Character
                if c then
                    for _, p in pairs(c:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
            end)
        elseif noclipConn then
            noclipConn:Disconnect()
            noclipConn = nil
        end
    end
})

-- ================= ESP =================
local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })

local espEnabled = false
local showMurderer = true
local showSheriff = true
local showInnocent = false
local espObjects = {}

local Colors = {
    Murderer = Color3.fromRGB(255, 40, 40),
    Sheriff = Color3.fromRGB(40, 120, 255),
    Innocent = Color3.fromRGB(80, 255, 80)
}

local function getRole(player)
    if player == LocalPlayer then return nil end
    local char = player.Character
    if not char then return nil end
    local backpack = player:FindFirstChild("Backpack")

    if char:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife")) then
        return "Murderer"
    end
    if char:FindFirstChild("Gun") or char:FindFirstChild("Revolver") 
    or (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver"))) then
        return "Sheriff"
    end
    return "Innocent"
end

local function clearESP()
    for _, objs in pairs(espObjects) do
        for _, obj in pairs(objs) do
            pcall(function() if obj and obj.Parent then obj:Destroy() end end)
        end
    end
    table.clear(espObjects)
end

local function createESP(player, role)
    if not player.Character then return end
    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local success, highlight = pcall(function()
        local h = Instance.new("Highlight")
        h.Adornee = player.Character
        h.FillColor = Colors[role]
        h.OutlineColor = Colors[role]
        h.FillTransparency = 0.55
        h.OutlineTransparency = 0
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = player.Character
        return h
    end)

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = player.Character:FindFirstChild("Head") or hrp
    billboard.Size = UDim2.new(0, 130, 0, 26)
    billboard.StudsOffset = Vector3.new(0, 2.6, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = player.Character

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = role .. " | " .. player.Name
    label.TextColor3 = Colors[role]
    label.TextStrokeTransparency = 0.4
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.Parent = billboard

    espObjects[player] = {highlight, billboard}
end

local function updateESP()
    clearESP()
    if not espEnabled then return end

    for _, player in pairs(Players:GetPlayers()) do
        local role = getRole(player)
        if role then
            if (role == "Murderer" and showMurderer)
            or (role == "Sheriff" and showSheriff)
            or (role == "Innocent" and showInnocent) then
                createESP(player, role)
            end
        end
    end
end

ESPTab:Toggle({
    Title = "Enable ESP",
    Value = false,
    Callback = function(state)
        espEnabled = state
        if state then updateESP() else clearESP() end
    end
})

ESPTab:Toggle({
    Title = "Show Murderer",
    Value = true,
    Callback = function(s) showMurderer = s if espEnabled then updateESP() end end
})

ESPTab:Toggle({
    Title = "Show Sheriff",
    Value = true,
    Callback = function(s) showSheriff = s if espEnabled then updateESP() end end
})

ESPTab:Toggle({
    Title = "Show Innocent",
    Value = false,
    Callback = function(s) showInnocent = s if espEnabled then updateESP() end end
})

ESPTab:Button({
    Title = "Refresh ESP",
    Callback = function()
        if espEnabled then updateESP() end
    end
})

task.spawn(function()
    while task.wait(1.5) do
        if espEnabled then updateESP() end
    end
end)

-- ================= COMBAT =================
local Combat = Window:Tab({ Title = "Combat", Icon = "target" })

local silentAim = false
local silentTarget = "Murderer"
local silentSmooth = 0.3

Combat:Toggle({
    Title = "Silent Aim",
    Value = false,
    Callback = function(s) silentAim = s end
})

Combat:Dropdown({
    Title = "Aim Target",
    Values = {"Murderer", "Nearest"},
    Value = "Murderer",
    Callback = function(v) silentTarget = v end
})

Combat:Slider({
    Title = "Smoothness",
    Step = 0.01,
    Value = { Min = 0.1, Max = 0.6, Default = 0.3 },
    Callback = function(v) silentSmooth = v end
})

local flingPower = 400
Combat:Button({
    Title = "Fling Nearest",
    Callback = function()
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end

        local closest, dist = nil, math.huge
        for _, plr in pairs(Players:GetPlayers()) do
            if plr \\~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local d = (plr.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = plr
                end
            end
        end

        if closest and closest.Character then
            local targetRoot = closest.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bv.Velocity = Vector3.new(0, flingPower, 0) + (targetRoot.Position - myRoot.Position).Unit * flingPower
                bv.Parent = targetRoot
                game:GetService("Debris"):AddItem(bv, 0.25)
                WindUI:Notify({ Title = "Fling", Content = "Flung " .. closest.Name, Duration = 2 })
            end
        end
    end
})

RunService.RenderStepped:Connect(function()
    if not silentAim then return end
    local myChar = LocalPlayer.Character
    if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end

    local targetPart = nil
    local shortest = math.huge

    for _, plr in pairs(Players:GetPlayers()) do
        if plr \\~= LocalPlayer and plr.Character then
            local role = getRole(plr)
            local part = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
            if part then
                local dist = (part.Position - myChar.HumanoidRootPart.Position).Magnitude
                if silentTarget == "Murderer" then
                    if role == "Murderer" and dist < shortest then
                        shortest = dist
                        targetPart = part
                    end
                else
                    if dist < shortest then
                        shortest = dist
                        targetPart = part
                    end
                end
            end
        end
    end

    if targetPart then
        local current = Camera.CFrame
        local desired = CFrame.lookAt(current.Position, targetPart.Position)
        Camera.CFrame = current:Lerp(desired, silentSmooth)
    end
end)

-- ================= FARM =================
local Farm = Window:Tab({ Title = "Farm", Icon = "coins" })

Farm:Button({
    Title = "Teleport to Nearest Coin",
    Callback = function()
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return end

        local closest, dist = nil, math.huge
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name == "Coin" or string.find(string.lower(obj.Name), "coin")) then
                local d = (obj.Position - myRoot.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = obj
                end
            end
        end

        if closest then
            myRoot.CFrame = closest.CFrame + Vector3.new(0, 3, 0)
            WindUI:Notify({ Title = "Farm", Content = "Teleported to coin", Duration = 2 })
        end
    end
})

-- ================= MISC =================
local Misc = Window:Tab({ Title = "Misc", Icon = "settings" })

Misc:Button({
    Title = "Notify My Role",
    Callback = function()
        local char = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local role = "Innocent"
        if char and (char:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife"))) then
            role = "Murderer"
        elseif char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver") or (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver")))) then
            role = "Sheriff"
        end
        WindUI:Notify({ Title = "Your Role", Content = role, Duration = 3 })
    end
})

Misc:Button({
    Title = "Reset Character",
    Callback = function()
        if LocalPlayer.Character then
            LocalPlayer.Character:BreakJoints()
        end
    end
})

Misc:Button({
    Title = "Rejoin",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end
})

print("Zombie Hubz | MM2 loaded successfully")
