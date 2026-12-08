-- [[ VOIB HUB - COMPLETE FINAL BUILD ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    -- ESP Colors
    SurvivorColor = Color3.fromRGB(170, 0, 255), KillerColor = Color3.fromRGB(255, 0, 0),
    SCPColor = Color3.fromRGB(255, 255, 0), GenColor = Color3.fromRGB(255, 255, 255),
    PalletColor = Color3.fromRGB(0, 255, 0), WindowColor = Color3.fromRGB(255, 255, 255),
    HookColor = Color3.fromRGB(0, 255, 0), GateColor = Color3.fromRGB(255, 255, 255),
    TrapColor = Color3.fromRGB(255, 255, 255),
    
    -- Toggles
    EnableESP = false, EspSurvivor = false, EspKiller = false, EspBot = false, ModeOutline = false, ShowHookCount = false, EspName = false, EspDistance = false, EspHealthState = false,
    MapGenerator = false, MapGenProgress = false, MapPallet = false, MapWindow = false, MapHook = false, MapExitGate = false, MapTrap = false,
    FullBright = false, NoFog = false, NoShadow = false, LowGrafik = false, CleanSky = false, PotatoMode = false, TimeOfDay = 14,
    InfoFPS = false, InfoNextKiller = false, InfoNextMap = false, InfoStun = false, InfoKillerPerks = false, InfoKillerTracker = false, InfoVeilLine = false, InfoSpectator = false,
    
    -- Exclusive
    InvisibleGUI = false, InvisibleV2 = false, FastZigzag = false, AutoVault = false, AutoPalletSlide = false, FakeLag = false,
    FakeQuickRecovery = false, FakePerfectLanding = false, FakeFlowstate = false, FakeBrutalStrength = false, PerksCooldown = 10, AutoRun = false,
    
    -- Killer
    EnableAimbot = false, AimbotSmooth = 5, MeleeLockDist = 12, AntiBlind = false, InfinityLunge = false, AimLockHidden = false, AimLockToggle = false,
    AutoStalkMyers = false, AntiStunPallet = false, CureSilentAim = false, ThirdPersonKiller = false, AutoKillAll = false, AutoHook = false,
    SilentAimButcher = false, ShowLaser = false, ButcherMaxRange = 45, ChainSpeed = 140, SilentVeilOP = false, ShowTracer = false, ShowFOV = false, FOVRadius = 400, MaxDistVeil = 150,
    FastVaultKiller = false, FastBreakPallet = false, VaultSpeed = 2.5, SpeedBreak = 2,
    
    -- Survivor
    GodMode = false, DodgeSlash = false, UnlimitedVault = false, FastVault = false, NoFallDamage = false, AutoDodgeVeil = false,
    EnableAutoParry = false, ShowParryGUI = false, AntiFakeHit = false, ShowParryRadius = false, RadiusParry = 15, RadiusDistance = 10,
    AimLockFlashlight = false, OffsetFlashlight = 0.35, RiotShield = false, AutoTPKiller = false, DistanceRiot = 250, SpeedRiot = 18, JarakBelakang = 4,
    SkillCheckLegit = false, SkillCheckInstant = false, SkillCheckNormal = false, AutoSkillCheckTrap = false, RemoveSkillCheckTraps = false,
    SilentAimToF = false, InstantChargeToF = false, AutoPrediction = false, AntiZigzag = false, SmartPredict = false, EnableLaserToF = false, FOVCircleToF = false
}

-- [[ UI ENGINE ]] --
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VoibHub"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 650, 0, 450)
Main.Position = UDim2.new(0.5, -325, 0.5, -225)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", Main).Color = Color3.fromRGB(50, 50, 50)

local Top = Instance.new("Frame", Main)
Top.Size = UDim2.new(1, 0, 0, 35)
Top.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Top.BorderSizePixel = 0
Instance.new("UICorner", Top).CornerRadius = UDim.new(0, 6)
local TopFix = Instance.new("Frame", Top)
TopFix.Size = UDim2.new(1, 0, 0.5, 0); TopFix.Position = UDim2.new(0, 0, 0.5, 0)
TopFix.BackgroundColor3 = Color3.fromRGB(30, 30, 30); TopFix.BorderSizePixel = 0

local Title = Instance.new("TextLabel", Top)
Title.Text = " Voib Hub"; Title.Size = UDim2.new(0, 150, 1, 0); Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1; Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextXAlignment = Enum.TextXAlignment.Left; Title.Font = Enum.Font.GothamBold; Title.TextSize = 14

local CloseBtn = Instance.new("TextButton", Top)
CloseBtn.Text = "X"; CloseBtn.Size = UDim2.new(0, 35, 1, 0); CloseBtn.Position = UDim2.new(1, -35, 0, 0)
CloseBtn.BackgroundTransparency = 1; CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 14
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0, 160, 1, -35); Sidebar.Position = UDim2.new(0, 0, 0, 35)
Sidebar.BackgroundColor3 = Color3.fromRGB(25, 25, 25); Sidebar.BorderSizePixel = 0

local UserFrame = Instance.new("Frame", Sidebar)
UserFrame.Size = UDim2.new(1, -20, 0, 50); UserFrame.Position = UDim2.new(0, 10, 1, -60)
UserFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35); UserFrame.BorderSizePixel = 0
Instance.new("UICorner", UserFrame).CornerRadius = UDim.new(0, 4)

local UserName = Instance.new("TextLabel", UserFrame)
UserName.Text = LocalPlayer.Name; UserName.Size = UDim2.new(1, -10, 0, 20); UserName.Position = UDim2.new(0, 10, 0, 5)
UserName.BackgroundTransparency = 1; UserName.TextColor3 = Color3.fromRGB(255, 255, 255)
UserName.TextXAlignment = Enum.TextXAlignment.Left; UserName.Font = Enum.Font.GothamBold; UserName.TextSize = 12

local UserSub = Instance.new("TextLabel", UserFrame)
UserSub.Text = "Violence District"; UserSub.Size = UDim2.new(1, -10, 0, 15); UserSub.Position = UDim2.new(0, 10, 0, 25)
UserSub.BackgroundTransparency = 1; UserSub.TextColor3 = Color3.fromRGB(150, 150, 150)
UserSub.TextXAlignment = Enum.TextXAlignment.Left; UserSub.Font = Enum.Font.Gotham; UserSub.TextSize = 10

local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1, -160, 1, -35); Content.Position = UDim2.new(0, 160, 0, 35)
Content.BackgroundColor3 = Color3.fromRGB(18, 18, 18); Content.BorderSizePixel = 0

local Scroll = Instance.new("ScrollingFrame", Content)
Scroll.Size = UDim2.new(1, 0, 1, 0); Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4; Scroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 8)
Instance.new("UIPadding", Scroll).PaddingLeft = UDim.new(0, 10); Instance.new("UIPadding", Scroll).PaddingTop = UDim.new(0, 10)

local function CreateSection(name)
    local f = Instance.new("Frame", Scroll)
    f.Size = UDim2.new(1, -10, 0, 28); f.BackgroundColor3 = Color3.fromRGB(35, 35, 35); f.BorderSizePixel = 0
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
    local t = Instance.new("TextLabel", f)
    t.Text = name; t.Size = UDim2.new(1, -20, 1, 0); t.Position = UDim2.new(0, 10, 0, 0)
    t.BackgroundTransparency = 1; t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.TextXAlignment = Enum.TextXAlignment.Left; t.Font = Enum.Font.GothamBold; t.TextSize = 12
end

local function CreateToggle(name, default, callback)
    local f = Instance.new("Frame", Scroll)
    f.Size = UDim2.new(1, -10, 0, 25); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f)
    t.Text = name; t.Size = UDim2.new(1, -50, 1, 0); t.BackgroundTransparency = 1
    t.TextColor3 = Color3.fromRGB(200, 200, 200); t.TextXAlignment = Enum.TextXAlignment.Left; t.Font = Enum.Font.Gotham; t.TextSize = 12
    local bg = Instance.new("Frame", f)
    bg.Size = UDim2.new(0, 34, 0, 18); bg.Position = UDim2.new(1, -34, 0.5, -9)
    bg.BackgroundColor3 = default and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(50, 50, 50); bg.BorderSizePixel = 0
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
    local btn = Instance.new("TextButton", bg); btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""
    local circle = Instance.new("Frame", bg)
    circle.Size = UDim2.new(0, 14, 0, 14); circle.Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255); circle.BorderSizePixel = 0
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        bg.BackgroundColor3 = state and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(50, 50, 50)
        circle.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        callback(state)
    end)
end

local function CreateSlider(name, min, max, default, callback)
    local f = Instance.new("Frame", Scroll)
    f.Size = UDim2.new(1, -10, 0, 32); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f)
    t.Text = name; t.Size = UDim2.new(1, -50, 1, 0); t.BackgroundTransparency = 1
    t.TextColor3 = Color3.fromRGB(200, 200, 200); t.TextXAlignment = Enum.TextXAlignment.Left; t.Font = Enum.Font.Gotham; t.TextSize = 12
    local bg = Instance.new("Frame", f)
    bg.Size = UDim2.new(1, -20, 0, 3); bg.Position = UDim2.new(0, 10, 0, 20)
    bg.BackgroundColor3 = Color3.fromRGB(50, 50, 50); bg.BorderSizePixel = 0
    local fill = Instance.new("Frame", bg)
    fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(0, 255, 0); fill.BorderSizePixel = 0
    local btn = Instance.new("TextButton", f); btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""
    local dragging = false
    btn.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local p = math.clamp((i.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(p, 0, 1, 0); callback(math.floor(min + (max - min) * p))
        end
    end)
end

local function CreateColorPicker(name, default, callback)
    local f = Instance.new("Frame", Scroll)
    f.Size = UDim2.new(1, -10, 0, 25); f.BackgroundTransparency = 1
    local t = Instance.new("TextLabel", f)
    t.Text = name; t.Size = UDim2.new(1, -50, 1, 0); t.BackgroundTransparency = 1
    t.TextColor3 = Color3.fromRGB(200, 200, 200); t.TextXAlignment = Enum.TextXAlignment.Left; t.Font = Enum.Font.Gotham; t.TextSize = 12
    local box = Instance.new("TextButton", f)
    box.Size = UDim2.new(0, 40, 0, 18); box.Position = UDim2.new(1, -40, 0.5, -9)
    box.BackgroundColor3 = default; box.Text = ""; Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
    box.MouseButton1Click:Connect(function()
        local r = math.random(0, 255); local g = math.random(0, 255); local b = math.random(0, 255)
        box.BackgroundColor3 = Color3.fromRGB(r,g,b); callback(Color3.fromRGB(r,g,b))
    end)
end

local Tabs = {
    {name = "Killer", sections = {
        {name = "Killer Ability", toggles = {"Enable Aimbot", "Anti Blind", "Infinity Lunge", "Aim Lock Hidden", "Aim Lock Toggle", "Auto Stalk Myers", "Anti Stun Pallet", "Cure Silent Aim", "Third Person"}, sliders = {["Aimbot Smoothness"] = {1, 20, 5}, ["Melee Lock Distance"] = {1, 50, 12}}},
        {name = "Killall & Auto Hook", toggles = {"Auto Kill All", "Auto Hook"}},
        {name = "Butcher Silent Aim", toggles = {"Silent Aim Butcher", "Show Laser"}, sliders = {["Max Range"] = {1, 100, 45}, ["Chain Speed"] = {1, 200, 140}}},
        {name = "Veil Spear Silent Aim", toggles = {"Silent Veil OP", "Show Tracer", "Show FOV"}, sliders = {["FOV Radius"] = {100, 800, 400}, ["Max Distance"] = {50, 300, 150}}},
        {name = "Fast Pallet & Vault", toggles = {"Fast Vault", "Fast Break Pallet"}, sliders = {["Vault Speed"] = {1, 10, 2.5}, ["Speed Break"] = {1, 10, 2}}}
    }},
    {name = "Survivor", sections = {
        {name = "Survivor Ability", toggles = {"God Mode", "Dodge Slash Abys", "Unlimited Vault", "Fast Vault", "No Fall Damage", "Auto Dodge Veil"}},
        {name = "Auto Skill Check", toggles = {"Skill Check Legit", "Skill Check Instant", "Skill Check Normal", "Auto Skill Check Trap", "Remove Skill Check Traps"}},
        {name = "Silent Aim ToF", toggles = {"Silent Aim ToF", "Instant Charge ToF", "Auto Prediction", "Anti Zigzag", "Smart Predict", "Enable Laser", "FOV Circle"}},
        {name = "Auto Parry", toggles = {"Enable Auto Parry", "Show Parry GUI", "Anti Fake Hit", "Show Parry Radius"}, sliders = {["Radius Parry"] = {1, 50, 15}, ["Radius Distance"] = {1, 50, 10}}},
        {name = "Silent Flashlight", toggles = {"Aim Lock Flashlight"}, sliders = {["Offset"] = {1, 10, 3}}},
        {name = "Riot Shield", toggles = {"Riot Shield", "Auto TP Killer"}, sliders = {["Distance"] = {50, 500, 250}, ["Speed"] = {1, 50, 18}, ["Jarak Belakang"] = {1, 20, 4}}}
    }},
    {name = "ESP", sections = {
        {name = "ESP Colors", colors = {"Survivor Color", "Killer Color", "SCP Color", "Generator Color", "Pallet Color", "Window Color", "Hook Color", "Gate Color", "Bear Trap Color"}},
        {name = "ESP Players", toggles = {"Enable ESP", "ESP Survivor", "ESP Killer", "ESP Bot", "Mode Outline", "Show Hook Count", "ESP Name", "ESP Distance", "ESP Health State"}},
        {name = "ESP Maps", toggles = {"Generator", "Gen Numbr es & Progres", "Pallet", "Window / Vault", "Hook", "Exit Gate", "ESP Trap"}},
        {name = "World Effects", toggles = {"Full Bright", "No Fog", "No Shadow", "Low Grafik", "Clean Sky", "Potato Mode"}, sliders = {["Time Of Day"] = {1, 24, 14}}},
        {name = "Info Player", toggles = {"FPS + Ping", "Next Killer", "Next Map", "Stun Indicator", "Show Killer Perks", "Killer Tracker UI", "Veil Line (Survivor)", "Spectator"}}
    }},
    {name = "Exclusive", sections = {
        {name = "Invisible", toggles = {"Invisible GUI [Beta]", "Invisible V2 [Beta]"}},
        {name = "Fake Lag & Auto", toggles = {"Fast Zigzag", "Auto Vault", "Auto Pallet Slide", "Fake Lag"}},
        {name = "Fake Perks", toggles = {"Fake Quick Recovery", "Fake Perfect Landing", "Fake Flowstate", "Fake Brutal Strength"}, sliders = {["Perks Cooldown"] = {1, 60, 10}}},
        {name = "Movement", toggles = {"Auto Run [PC]"}}
    }}
}

local activeTab = nil
local function LoadTab(tabData)
    if activeTab == tabData.name then return end
    activeTab = tabData.name
    for _, v in pairs(Scroll:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    
    for _, sec in pairs(tabData.sections) do
        CreateSection(sec.name)
        if sec.colors then
            for _, col in pairs(sec.colors) do
                CreateColorPicker(col, Color3.fromRGB(255,255,255), function(c)
                    local key = col:gsub("%s+", ""); if Config[key] then Config[key] = c end
                end)
            end
        end
        if sec.toggles then
            for _, tgl in pairs(sec.toggles) do
                CreateToggle(tgl, false, function(s)
                    local key = tgl:gsub("%s+", ""):gsub("%[Beta%]", ""):gsub("%(.*%)", "") 
                    if Config[key] ~= nil then Config[key] = s end
                end)
            end
        end
        if sec.sliders then
            for sName, vals in pairs(sec.sliders) do
                CreateSlider(sName, vals[1], vals[2], vals[3], function(v)
                    local key = sName:gsub("%s+", ""); if Config[key] then Config[key] = v end
                end)
            end
        end
    end
end

local yPos = 10
for _, tab in pairs(Tabs) do
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, -20, 0, 30); btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundTransparency = 1; btn.Text = "  "..tab.name; btn.TextColor3 = Color3.fromRGB(150, 150, 150)
    btn.TextXAlignment = Enum.TextXAlignment.Left; btn.Font = Enum.Font.Gotham; btn.TextSize = 12
    btn.MouseButton1Click:Connect(function()
        for _, b in pairs(Sidebar:GetChildren()) do if b:IsA("TextButton") then b.TextColor3 = Color3.fromRGB(150, 150, 150); b.BackgroundTransparency = 1 end end
        btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.BackgroundTransparency = 0.9; LoadTab(tab)
    end)
    yPos = yPos + 35
end
LoadTab(Tabs[1])

-- [[ CORE LOGIC ]] --
local function getTarget(maxDist)
    local closest, shortest = nil, maxDist
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local isKiller = plr.Team and string.find(plr.Team.Name:lower(), "killer")
            if not isKiller and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
                local targetPart = plr.Character.HumanoidRootPart
                local dist = (targetPart.Position - Camera.CFrame.Position).Magnitude
                if dist <= maxDist and dist < shortest then shortest = dist; closest = targetPart end
            end
        end
    end
    return closest
end

local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    if (Config.SilentAimButcher or Config.SilentVeilOP or Config.SilentAimToF) and method == "FireServer" then
        local target = getTarget(Config.MaxDistVeil or 150)
        if target and tostring(self):find("Hit") then
            for i, v in pairs(args) do
                if typeof(v) == "CFrame" or typeof(v) == "Vector3" then args[i] = target.Position end
            end
            return oldNamecall(self, unpack(args))
        end
    end
    if (Config.SkillCheckInstant or Config.SkillCheckLegit) and method == "InvokeServer" then
        if tostring(self):find("SkillCheck") then return oldNamecall(self, true) end
    end
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

RunService.RenderStepped:Connect(function()
    Lighting.Ambient = Config.FullBright and Color3.fromRGB(200,200,200) or Color3.fromRGB(70,70,70)
    Lighting.FogEnd = Config.NoFog and 1e6 or 1000
    Lighting.GlobalShadows = not Config.NoShadow
    Lighting.ClockTime = Config.TimeOfDay

    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        if Config.GodMode and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.Health = LocalPlayer.Character.Humanoid.MaxHealth
        end
        if Config.AutoTPKiller then
            local killer = nil
            for _, p in pairs(Players:GetPlayers()) do
                if p.Team and string.find(p.Team.Name:lower(), "killer") then killer = p break end
            end
            if killer and killer.Character then
                local tPos = killer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, Config.JarakBelakang)
                LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame:Lerp(tPos, Config.SpeedRiot / 100)
            end
        end
    end
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local root = plr.Character.HumanoidRootPart
            local isKiller = plr.Team and string.find(plr.Team.Name:lower(), "killer")
            local hasESP = root:FindFirstChild("VoibBox")
            
            if Config.EnableESP then
                if ((isKiller and Config.EspKiller) or (not isKiller and Config.EspSurvivor)) and not hasESP then
                    local box = Instance.new("BoxHandleAdornment")
                   
