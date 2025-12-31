-- ================= LOAD RAYFIELD =================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Solar Hub",
    LoadingTitle = "Loading Solar Hub",
    LoadingSubtitle = "by SolarFn",
    Theme = "AmberGlow",
    ConfigurationSaving = {Enabled = true, FolderName = "solar"},
    KeySystem = true,
    KeySettings = {
        Title = "solar keys",
        Subtitle = "Key System",
        FileName = "solar key",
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
local chams = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/Roblox-Chams-Highlight/refs/heads/main/Highlight.lua"))()
local targethud = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/Lua-TargetHud/refs/heads/main/targethud.lua"))()
local speed = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/Lua-Speed/refs/heads/main/speed.lua"))()

-- ================= GLOBAL SETTINGS =================
getgenv().autoShoot = {enabled=false, range=150}
getgenv().autoReload = true
getgenv().visibilityCheck = true

-- ================= AMMO FINDER =================
local function getAmmo(tool)
    for _,v in pairs(tool:GetDescendants()) do
        if (v:IsA("IntValue") or v:IsA("NumberValue")) then
            local n = v.Name:lower()
            if n:find("ammo") or n:find("clip") or n:find("bullet") then
                return v
            end
        end
    end
end

-- ================= AIMBOT TAB =================
local aimbotTab = Window:CreateTab("Aimbot","crosshair")
aimbotTab:CreateSection("Aimbot")

Aimbot.Load()
local AB = getgenv().ExunysDeveloperAimbot
AB.Settings.Enabled = false
AB.Settings.TeamCheck = false
AB.Settings.AimPart = "Head"
AB.FOVSettings.Radius = 250

aimbotTab:CreateToggle({
    Name="Enable Aimbot",
    Callback=function(v) AB.Settings.Enabled = v end
})

aimbotTab:CreateKeybind({
    Name="Hold Key",
    CurrentKeybind="MB2",
    HoldToInteract=true,
    Callback=function(k) AB.Settings.TriggerKey = k end
})

aimbotTab:CreateToggle({
    Name="Show FOV",
    Callback=function(v) AB.FOVSettings.Visible = v end
})

-- ================= AUTO SHOOT =================
aimbotTab:CreateSection("Auto Shoot")

aimbotTab:CreateToggle({
    Name="Auto Shoot (Nearby)",
    Callback=function(v) getgenv().autoShoot.enabled = v end
})

aimbotTab:CreateSlider({
    Name="Shoot Range",
    Range={50,300},
    Increment=10,
    CurrentValue=150,
    Callback=function(v) getgenv().autoShoot.range = v end
})

aimbotTab:CreateToggle({
    Name="Visibility Check",
    CurrentValue=true,
    Callback=function(v) getgenv().visibilityCheck = v end
})

-- ================= VISUALS =================
local visualsTab = Window:CreateTab("Visuals","crosshair")
visualsTab:CreateToggle({Name="Chams", Callback=function(v) chams.enabled=v end})
visualsTab:CreateToggle({Name="Target HUD", Callback=function(v) targethud.enabled=v end})

-- ================= PLAYER =================
local playerTab = Window:CreateTab("Player","crosshair")

-- SPEED
playerTab:CreateToggle({Name="Speed", Callback=function(v) speed.enabled=v end})
playerTab:CreateSlider({
    Name="Speed Amount", Range={0,1000}, Increment=5,
    CurrentValue=16, Callback=function(v) speed.speed=v end
})

-- ================= FLY =================
getgenv().fly = {enabled=false, speed=70}
local flyConn

local function startFly()
    local c = LocalPlayer.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local att = Instance.new("Attachment",hrp)
    local lv = Instance.new("LinearVelocity",hrp)
    lv.Attachment0=att lv.MaxForce=math.huge
    local ao = Instance.new("AlignOrientation",hrp)
    ao.Attachment0=att ao.MaxTorque=math.huge ao.Responsiveness=200

    flyConn = RunService.RenderStepped:Connect(function()
        if not getgenv().fly.enabled then return end
        local m = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then m+=Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then m-=Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then m-=Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then m+=Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then m+=Camera.CFrame.UpVector end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then m-=Camera.CFrame.UpVector end
        lv.VectorVelocity = m.Magnitude>0 and m.Unit*getgenv().fly.speed or Vector3.zero
        ao.CFrame = Camera.CFrame
    end)
end

playerTab:CreateToggle({
    Name="Fly",
    Callback=function(v)
        getgenv().fly.enabled=v
        if v then startFly() elseif flyConn then flyConn:Disconnect() end
    end
})

-- ================= NOCLIP =================
getgenv().noclip=false
playerTab:CreateToggle({
    Name="Noclip",
    Callback=function(v) getgenv().noclip=v end
})

RunService.Stepped:Connect(function()
    if getgenv().noclip and LocalPlayer.Character then
        for _,p in pairs(LocalPlayer.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end
end)

-- ================= AUTO SHOOT LOGIC =================
local lastShot=0
RunService.RenderStepped:Connect(function()
    if not getgenv().autoShoot.enabled then return end
    if tick()-lastShot<0.12 then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not hrp or not tool then return end

    local closest,dist=nil,math.huge
    for _,plr in pairs(Players:GetPlayers()) do
        if plr~=LocalPlayer and plr.Character then
            local hum=plr.Character:FindFirstChild("Humanoid")
            local head=plr.Character:FindFirstChild("Head")
            local thrp=plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health>0 and head and thrp then
                local d=(thrp.Position-hrp.Position).Magnitude
                if d<dist and d<=getgenv().autoShoot.range then
                    if getgenv().visibilityCheck then
                        local r=workspace:Raycast(Camera.CFrame.Position,head.Position-Camera.CFrame.Position)
                        if r and not r.Instance:IsDescendantOf(plr.Character) then continue end
                    end
                    closest=head dist=d
                end
            end
        end
    end

    if closest then
        lastShot=tick()
        VIM:SendMouseButtonEvent(0,0,0,true,game,0)
        task.wait(0.01)
        VIM:SendMouseButtonEvent(0,0,0,false,game,0)

        local ammo=getAmmo(tool)
        if ammo and ammo.Value<=0 then
            VIM:SendKeyEvent(true,Enum.KeyCode.R,false,game)
            task.wait(0.05)
            VIM:SendKeyEvent(false,Enum.KeyCode.R,false,game)
        end
    end
end)

Rayfield:Notify({Title="Solar Hub",Content="Loaded Successfully",Duration=5})
