-- ================= LOAD RAYFIELD =================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Solar Hub",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "by SolarFn",
    Theme = "AmberGlow",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "solar"
    },
    KeySystem = true,
    KeySettings = {
        Title = "Solar Keys",
        Subtitle = "Key System",
        FileName = "solar_key",
        SaveKey = true,
        Key = {"Hello","solar123"}
    }
})

-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ================= MODULES =================
local Aimbot = loadstring(game:HttpGet("https://raw.githubusercontent.com/Exunys/Aimbot-V3/main/src/Aimbot.lua"))()
local chams = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/Roblox-Chams-Highlight/main/Highlight.lua"))()
local targethud = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/Lua-TargetHud/main/targethud.lua"))()
local speed = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/Lua-Speed/main/speed.lua"))()

-- ================= GLOBAL SETTINGS =================
getgenv().proximityShoot = {enabled=false, range=120}
getgenv().autoReload = false
getgenv().visibilityCheck = true
getgenv().fly = {enabled=false, speed=60}

-- ================= AIMBOT TAB =================
local aimbotTab = Window:CreateTab("Aimbot","crosshair")

task.spawn(function()
    Aimbot.Load()
    local s = getgenv().ExunysDeveloperAimbot
    s.Settings.Enabled = false
    s.Settings.TeamCheck = false
    s.Settings.AliveCheck = true
    s.Settings.WallCheck = false
    s.Settings.AimPart = "Head"
    s.Settings.Smoothness = 0.05
    s.Settings.Sensitivity = 0
    s.Settings.Distance = 1500
    s.FOVSettings.Visible = false
    s.FOVSettings.Radius = 300
end)

aimbotTab:CreateToggle({
    Name = "Aimbot",
    Callback = function(v)
        getgenv().ExunysDeveloperAimbot.Settings.Enabled = v
    end
})

aimbotTab:CreateKeybind({
    Name = "Aimbot Hold Key",
    CurrentKeybind = "MB2",
    HoldToInteract = true,
    Callback = function(k)
        getgenv().ExunysDeveloperAimbot.Settings.TriggerKey = k
    end
})

aimbotTab:CreateSection("Auto Shoot")

aimbotTab:CreateToggle({
    Name = "Proximity Auto Shoot",
    Callback = function(v)
        getgenv().proximityShoot.enabled = v
    end
})

aimbotTab:CreateSlider({
    Name = "Shoot Range",
    Range = {30,300},
    Increment = 10,
    CurrentValue = 120,
    Callback = function(v)
        getgenv().proximityShoot.range = v
    end
})

aimbotTab:CreateToggle({
    Name = "Visibility Check",
    CurrentValue = true,
    Callback = function(v)
        getgenv().visibilityCheck = v
    end
})

aimbotTab:CreateToggle({
    Name = "Auto Reload",
    Callback = function(v)
        getgenv().autoReload = v
    end
})

-- ================= VISUALS =================
local visualsTab = Window:CreateTab("Visuals","eye")

visualsTab:CreateToggle({
    Name = "Chams",
    Callback = function(v)
        getgenv().chams.enabled = v
    end
})

visualsTab:CreateToggle({
    Name = "Target HUD",
    Callback = function(v)
        getgenv().targethud.enabled = v
    end
})

-- ================= PLAYER TAB =================
local playerTab = Window:CreateTab("Player","user")

-- SPEED
playerTab:CreateToggle({
    Name = "Speed",
    Callback = function(v)
        getgenv().speed.enabled = v
    end
})

playerTab:CreateSlider({
    Name = "Speed Amount",
    Range = {16,300},
    Increment = 5,
    CurrentValue = 16,
    Callback = function(v)
        getgenv().speed.speed = v
    end
})

-- ================= FLY =================
playerTab:CreateSection("Fly")

local flyConn, att, lv, ao

local function startFly()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    att = Instance.new("Attachment", hrp)

    lv = Instance.new("LinearVelocity", hrp)
    lv.Attachment0 = att
    lv.MaxForce = math.huge

    ao = Instance.new("AlignOrientation", hrp)
    ao.Attachment0 = att
    ao.MaxTorque = math.huge
    ao.Responsiveness = 200

    flyConn = RunService.RenderStepped:Connect(function()
        if not getgenv().fly.enabled then return end
        local move = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Camera.CFrame.UpVector end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Camera.CFrame.UpVector end

        lv.VectorVelocity = move.Magnitude > 0 and move.Unit * getgenv().fly.speed or Vector3.zero
        ao.CFrame = Camera.CFrame
    end)
end

local function stopFly()
    if flyConn then flyConn:Disconnect() end
    if lv then lv:Destroy() end
    if ao then ao:Destroy() end
    if att then att:Destroy() end
end

playerTab:CreateToggle({
    Name = "Fly",
    Callback = function(v)
        getgenv().fly.enabled = v
        if v then startFly() else stopFly() end
    end
})

playerTab:CreateSlider({
    Name = "Fly Speed",
    Range = {20,300},
    Increment = 5,
    CurrentValue = 60,
    Callback = function(v)
        getgenv().fly.speed = v
    end
})

-- ================= AUTO SHOOT LOGIC =================
local lastReload = 0

RunService.RenderStepped:Connect(function()
    if not getgenv().proximityShoot.enabled then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local hum = plr.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local targetHRP = plr.Character.HumanoidRootPart
                if (targetHRP.Position - hrp.Position).Magnitude <= getgenv().proximityShoot.range then

                    if getgenv().visibilityCheck then
                        local params = RaycastParams.new()
                        params.FilterDescendantsInstances = {char}
                        params.FilterType = Enum.RaycastFilterType.Blacklist
                        local ray = workspace:Raycast(Camera.CFrame.Position, targetHRP.Position - Camera.CFrame.Position, params)
                        if not ray or not ray.Instance:IsDescendantOf(plr.Character) then
                            continue
                        end
                    end

                    VIM:SendMouseButtonEvent(0,0,0,true,game,0)
                    task.wait(0.02)
                    VIM:SendMouseButtonEvent(0,0,0,false,game,0)

                    if getgenv().autoReload and tick() - lastReload > 1.2 then
                        lastReload = tick()
                        VIM:SendKeyEvent(true, Enum.KeyCode.R, false, game)
                        task.wait(0.05)
                        VIM:SendKeyEvent(false, Enum.KeyCode.R, false, game)
                    end
                    break
                end
            end
        end
    end
end)

Rayfield:Notify({
    Title = "Solar Hub",
    Content = "Loaded Successfully",
    Duration = 5
})
