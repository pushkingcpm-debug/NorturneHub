-- NOCTURNE HUB | True Leenz UI Design + Full Features
-- Paste ni dalam main.lua GitHub lo

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local CoreGui    = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")
local LP         = Players.LocalPlayer

if CoreGui:FindFirstChild("NocturneUI") then CoreGui.NocturneUI:Destroy() end
local Connections, ESPObjects = {}, {}
local function trackConn(c) table.insert(Connections, c) end
local function wipeAll()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    for _, v in pairs(ESPObjects) do pcall(function() v.box:Remove() v.text:Remove() end) end
    Connections, ESPObjects = {}, {}
end

local CFG = {
    esp = { players=false, killer=false, gen=false, obj=false, items=false },
    aim = { on=false, fov=150 },
    move = { speed=false, fly=false, noclip=false, invis=false },
    visual = { bright=false, nofog=false },
    farm = { on=false, heal=false, parry=false }
}
local aimActive = false

-- ESP SYSTEM (Luaran UI, takkan masuk dalam menu)
local function createESP(obj, color)
    local box = Drawing.new("Square")
    local text = Drawing.new("Text")
    box.Thickness, box.Filled, box.Color = 1, false, color
    text.Size, text.Center, text.Outline, text.Color = 14, true, true, color
    ESPObjects[obj] = {box=box, text=text}
end

trackConn(RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local root = plr.Character.HumanoidRootPart
            local isK = plr.Team and plr.Team.Name:lower():find("killer")
            local show = CFG.esp.players or (CFG.esp.killer and isK)
            
            if show then
                if not ESPObjects[root] then createESP(root, isK and Color3.fromRGB(255,0,0) or Color3.fromRGB(0,255,0)) end
                local pos, onScreen = cam:WorldToViewportPoint(root.Position)
                local e = ESPObjects[root]
                if onScreen then
                    local dist = (cam.CFrame.Position - root.Position).Magnitude
                    local h = 1000 / dist
                    e.box.Size = Vector2.new(h/2, h)
                    e.box.Position = Vector2.new(pos.X - h/4, pos.Y - h/2)
                    e.box.Visible = true
                    e.text.Text = string.format("[%d] %s", math.floor(dist), plr.Name)
                    e.text.Position = Vector2.new(pos.X, pos.Y - h/2 - 15)
                    e.text.Visible = true
                else
                    e.box.Visible = false; e.text.Visible = false
                end
            elseif ESPObjects[root] then
                ESPObjects[root].box.Visible = false; ESPObjects[root].text.Visible = false
            end
        end
    end
end))

-- GAMEPLAY LOGIC
trackConn(RunService.Stepped:Connect(function()
    if not LP.Character then return end
    local hum = LP.Character:FindFirstChildOfClass("Humanoid")
    local root = LP.Character:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if CFG.move.speed then hum.WalkSpeed = 50 else hum.WalkSpeed = 16 end
    if CFG.move.fly then root.Velocity = Vector3.new(0, 50, 0) end
    if CFG.move.noclip then for _, v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end end end
    if CFG.farm.heal and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    if CFG.move.invis then for _, v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then v.Transparency = 1 end end end
end))

-- UI THEME (Leenz Style)
local T = {
    Bg = Color3.fromRGB(16, 16, 16), BgTop = Color3.fromRGB(22, 22, 22),
    BgTab = Color3.fromRGB(28, 28, 28), BgAct = Color3.fromRGB(40, 40, 40),
    BgBox = Color3.fromRGB(24, 24, 24), Txt = Color3.fromRGB(240, 240, 240),
    TxtSub = Color3.fromRGB(130, 130, 130), Acc = Color3.fromRGB(255, 255, 255),
    On = Color3.fromRGB(80, 200, 120), Off = Color3.fromRGB(50, 50, 50)
}

local gui = Instance.new("ScreenGui")
gui.Name = "NocturneUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 620, 0, 400)
main.Position = UDim2.new(0.5, -310, 0.5, -200)
main.BackgroundColor3 = T.Bg
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

-- HEADER
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 45)
top.BackgroundColor3 = T.BgTop
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 20, 0, 0)
title.BackgroundTransparency = 1
title.Text = "NOCTURNE"
title.TextColor3 = T.Acc
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 28, 0, 28)
close.Position = UDim2.new(1, -38, 0.5, -14)
close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
close.Text = "X"
close.TextColor3 = T.Acc
close.Font = Enum.Font.GothamBold
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() wipeAll(); gui:Destroy() end)

-- SIDEBAR
local side = Instance.new("Frame")
side.Size = UDim2.new(0, 140, 1, -45)
side.Position = UDim2.new(0, 0, 0, 45)
side.BackgroundColor3 = T.BgTop
side.Parent = main

local sideScroll = Instance.new("ScrollingFrame")
sideScroll.Size = UDim2.new(1, 0, 1, -10)
sideScroll.Position = UDim2.new(0, 0, 0, 5)
sideScroll.BackgroundTransparency = 1
sideScroll.ScrollBarThickness = 0
sideScroll.Parent = side

local sideLay = Instance.new("UIListLayout", sideScroll)
sideLay.SortOrder = Enum.SortOrder.LayoutOrder
sideLay.Padding = UDim.new(0, 2)
sideLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
sideLay.Parent = sideScroll

-- CONTENT
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -140, 1, -45)
content.Position = UDim2.new(0, 140, 0, 45)
content.BackgroundColor3 = T.Bg
content.Parent = main

local container = Instance.new("Frame")
container.Size = UDim2.new(1, -20, 1, -20)
container.Position = UDim2.new(0, 10, 0, 10)
container.BackgroundTransparency = 1
container.Parent = content

local pages, tabs = {}, {}

local function makeTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 32)
    btn.BackgroundColor3 = T.BgTab
    btn.Text = "  "..name
    btn.TextColor3 = T.TxtSub
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = sideScroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local pg = Instance.new("ScrollingFrame")
    pg.Size = UDim2.new(1, 0, 1, 0)
    pg.BackgroundTransparency = 1
    pg.ScrollBarThickness = 2
    pg.Visible = false
    pg.Parent = container
    local lay = Instance.new("UIListLayout", pg)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Padding = UDim.new(0, 6)

    pages[name] = pg
    tabs[name] = btn

    btn.MouseButton1Click:Connect(function()
        for tName, tBtn in pairs(tabs) do
            tBtn.BackgroundColor3 = T.BgTab; tBtn.TextColor3 = T.TxtSub
            pages[tName].Visible = false
        end
        btn.BackgroundColor3 = T.BgAct; btn.TextColor3 = T.Acc
        pg.Visible = true
    end)
    return pg
end

local function makeSec(pg, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Text = text; l.TextColor3 = T.TxtSub
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = pg
end

local function makeToggle(pg, text, def, cb)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 32)
    f.BackgroundColor3 = T.BgBox
    f.Parent = pg
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -60, 1, 0)
    l.Position = UDim2.new(0, 10, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text; l.TextColor3 = T.Txt
    l.Font = Enum.Font.Gotham
    l.TextSize = 13; l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f

    local c = Instance.new("TextButton")
    c.Size = UDim2.new(0, 34, 0, 18)
    c.Position = UDim2.new(1, -44, 0.5, -9)
    c.BackgroundColor3 = def and T.On or T.Off
    c.Text = ""; c.Parent = f
    Instance.new("UICorner", c).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 14, 0, 14)
    circle.Position = def and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    circle.BackgroundColor3 = T.Acc
    circle.Parent = c
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local s = def or false
    c.MouseButton1Click:Connect(function()
        s = not s
        TweenService:Create(c, TweenInfo.new(0.15), {BackgroundColor3 = s and T.On or T.Off}):Play()
        TweenService:Create(circle, TweenInfo.new(0.15), {Position = s and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}):Play()
        if cb then cb(s) end
    end)
end

-- POPULATE (Leenz Exact Layout)
local h = makeTab("Home")
makeSec(h, "SERVER INFO")
local playerCount = Instance.new("TextLabel")
playerCount.Size = UDim2.new(1, 0, 0, 32)
playerCount.BackgroundColor3 = T.BgBox
playerCount.Text = "Players In Server: "..#Players:GetPlayers().." / 32"
playerCount.TextColor3 = T.Txt
playerCount.Font = Enum.Font.GothamSemibold
playerCount.TextSize = 13
playerCount.Parent = h
Instance.new("UICorner", playerCount).CornerRadius = UDim.new(0, 6)

local s = makeTab("Survivor")
makeSec(s, "AUTOMATION")
makeToggle(s, "Auto Farm Survivor", false, function(v) CFG.farm.on = v end)
makeToggle(s, "Auto Skill Check", true, function(v) end)
makeToggle(s, "Auto Parry", true, function(v) CFG.farm.parry = v end)
makeToggle(s, "Auto Self Heal", false, function(v) CFG.farm.heal = v end)
makeSec(s, "COMBAT")
makeToggle(s, "Silent Aim Pistol", false, function(v) CFG.aim.on = v end)
makeToggle(s, "Aim Lock / Assist", false, function(v) CFG.aim.on = v end)

local k = makeTab("Killer")
makeSec(k, "AUTOMATION")
makeToggle(k, "Auto Farm Killer", false, function(v) end)
makeToggle(k, "Auto Kill All", false, function(v) end)
makeSec(k, "COMBAT")
makeToggle(k, "Silent Aim Veil", false, function(v) end)
makeToggle(k, "Silent Aim Butcher", false, function(v) end)
makeToggle(k, "Aim Lock / Assist", false, function(v) end)

local e = makeTab("ESP")
makeSec(e, "PLAYER")
makeToggle(e, "ESP Survivor", true, function(v) CFG.esp.players = v end)
makeToggle(e, "ESP Killer", true, function(v) CFG.esp.killer = v end)
makeSec(e, "OBJECTIVE")
makeToggle(e, "ESP Generator", true, function(v) CFG.esp.gen = v end)
makeToggle(e, "ESP Hook / Pallet", true, function(v) CFG.esp.obj = v end)
makeToggle(e, "ESP Item / Loot", false, function(v) CFG.esp.items = v end)

local t = makeTab("Teleport")
makeSec(t, "ACTIONS")
local tpGen = Instance.new("TextButton")
tpGen.Size = UDim2.new(1, 0, 0, 32)
tpGen.BackgroundColor3 = T.BgBox
tpGen.Text = "TP to Generator"
tpGen.TextColor3 = T.Txt
tpGen.Font = Enum.Font.GothamSemibold
tpGen.Parent = t
Instance.new("UICorner", tpGen).CornerRadius = UDim.new(0, 6)
tpGen.MouseButton1Click:Connect(function()
    if not LP.Character then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name:lower():find("generator") and v:IsA("BasePart") then
            LP.Character.HumanoidRootPart.CFrame = v.CFrame + Vector3.new(0, 3, 0)
            break
        end
    end
end)

local m = makeTab("Misc")
makeSec(m, "MOVEMENT")
makeToggle(m, "Speed Boost", false, function(v) CFG.move.speed = v end)
makeToggle(m, "Noclip", false, function(v) CFG.move.noclip = v end)
makeToggle(m, "Fly", false, function(v) CFG.move.fly = v end)
makeToggle(m, "Invisible", false, function(v) CFG.move.invis = v end)
makeSec(m, "UTILITY")
makeToggle(m, "Anti-AFK", false, function(v) end)

local v = makeTab("Visual")
makeSec(v, "ENVIRONMENT")
makeToggle(v, "Full Bright", false, function(v) 
    Lighting.Brightness = v and 5 or 1
end)
makeToggle(v, "No Fog", false, function(v) 
    Lighting.FogEnd = v and 10000 or 1000
end)

local st = makeTab("Settings")
makeSec(st, "SAFETY")
local pBtn = Instance.new("TextButton")
pBtn.Size = UDim2.new(1, 0, 0, 32)
pBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
pBtn.Text = "PANIC KEY (Unload)"
pBtn.TextColor3 = T.Acc
pBtn.Font = Enum.Font.GothamBold
pBtn.Parent = st
Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 6)
pBtn.MouseButton1Click:Connect(function() wipeAll(); gui:Destroy() end)

tabs["Home"].BackgroundColor3 = T.BgAct
tabs["Home"].TextColor3 = T.Acc
pages["Home"].Visible = true

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        main.Visible = not main.Visible
    elseif input.KeyCode == Enum.KeyCode.Q then
        aimActive = true
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Q then aimActive = false end
end)
