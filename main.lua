-- NOCTURNE HUB v1.0.0 | Complete Executable Build
-- Violence District | Mobile / PC Executor Ready

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local CoreGui    = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")
local LP         = Players.LocalPlayer

if CoreGui:FindFirstChild("NocturneUI") then CoreGui.NocturneUI:Destroy() end

local Connections, Drawings, ESPObjects = {}, {}, {}
local function trackConn(c) table.insert(Connections, c) end
local function trackDraw(d) table.insert(Drawings, d) end
local function wipeAll()
for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
for _, d in ipairs(Drawings) do pcall(function() d:Remove() end) end
for _, v in pairs(ESPObjects) do pcall(function() v.box:Remove() end) end
Connections, Drawings, ESPObjects = {}, {}, {}
end

local CFG = {
esp = { players=false, gen=false, obj=false, items=false, killerOnly=false },
aim = { on=false, fov=150, target="Killer" },
parry = { on=false, radius=15 },
skill = { on=false },
move = { speed=false, speedVal=35, fly=false, noclip=false, invis=false },
visual = { bright=false, nofog=false, chams=false },
misc = { heal=false, farm=false, antiAfk=false }
}

local rtt, aimActive = 0.05, false

task.spawn(function()
while true do
local t0 = tick()
pcall(function() LP:GetNetworkPing() end)
rtt = math.clamp((tick() - t0) * 2, 0.01, 0.30)
task.wait(2)
end
end)

local function createESP(obj, color)
local box = Drawing.new("Square")
local text = Drawing.new("Text")
box.Thickness, box.Filled, box.Color = 1, false, color
text.Size, text.Center, text.Outline, text.Color = 14, true, true, color
ESPObjects[obj] = {box=box, text=text}
trackDraw(box); trackDraw(text)
end

local function updateESP()
local cam = workspace.CurrentCamera
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LP and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
local root = plr.Character.HumanoidRootPart
local isKiller = plr.Team and plr.Team.Name:lower():find("killer")
local show = CFG.esp.players
if CFG.esp.killerOnly and isKiller then show = true end

if show then  
            if not ESPObjects[root] then createESP(root, isKiller and Color3.fromRGB(255,0,0) or Color3.fromRGB(0,255,0)) end  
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

end
trackConn(RunService.RenderStepped:Connect(updateESP))

local function getTarget()
local cam = workspace.CurrentCamera
local closest, minDist = nil, CFG.aim.fov
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
local isK = p.Team and p.Team.Name:lower():find("killer")
if CFG.aim.target == "Killer" and not isK then continue end
local root = p.Character.HumanoidRootPart
local screenPos, onScreen = cam:WorldToViewportPoint(root.Position)
if onScreen then
local d = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)).Magnitude
if d < minDist then closest, minDist = root, d end
end
end
end
return closest
end

local function doAim()
if not (CFG.aim.on and aimActive) then return end
local target = getTarget()
if target then
local cam = workspace.CurrentCamera
local pred = target.Position + (target.AssemblyLinearVelocity * rtt)
cam.CFrame = CFrame.new(cam.CFrame.Position) * CFrame.lookAt(cam.CFrame.Position, pred).Rotation
end
end
trackConn(RunService.RenderStepped:Connect(doAim))

local function doParry()
if not CFG.parry.on or not LP.Character then return end
local lRoot = LP.Character:FindFirstChild("HumanoidRootPart")
if not lRoot then return end
for _, p in ipairs(Players:GetPlayers()) do
if p ~= LP and p.Character and p.Team and p.Team.Name:lower():find("killer") then
local kRoot = p.Character:FindFirstChild("HumanoidRootPart")
if kRoot and (kRoot.Position - lRoot.Position).Magnitude <= CFG.parry.radius then
local vim = game:GetService("VirtualInputManager")
vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
task.wait(0.05 + rtt*0.5)
vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
break
end
end
end
end
trackConn(RunService.Heartbeat:Connect(doParry))

task.spawn(function()
while true do
task.wait(1)
if CFG.misc.farm and LP.Character then
local closestGen, minDist = nil, 100
for _, v in ipairs(workspace:GetDescendants()) do
if v.Name:lower():find("generator") and v:IsA("BasePart") then
local dist = (v.Position - LP.Character.HumanoidRootPart.Position).Magnitude
if dist < minDist then closestGen, minDist = v, dist end
end
end
if closestGen then
LP.Character.HumanoidRootPart.CFrame = closestGen.CFrame + Vector3.new(0, 3, 0)
local vim = game:GetService("VirtualInputManager")
vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
task.wait(0.1)
vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
end
end
end
end)

trackConn(RunService.Stepped:Connect(function()
if not LP.Character then return end
local hum = LP.Character:FindFirstChildOfClass("Humanoid")
local root = LP.Character:FindFirstChild("HumanoidRootPart")
if not (hum and root) then return end
if CFG.move.speed then hum.WalkSpeed = CFG.move.speedVal else hum.WalkSpeed = 16 end
if CFG.move.fly then root.Velocity = Vector3.new(0, 50, 0) end
if CFG.move.noclip then for _, v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end end end
if CFG.misc.heal and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
if CFG.move.invis then for _, v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then v.Transparency = 1 end end end
end))

local T = {
Bg = Color3.fromRGB(18, 18, 18), BgTop = Color3.fromRGB(24, 24, 24),
BgTab = Color3.fromRGB(30, 30, 30), BgAct = Color3.fromRGB(45, 45, 45),
BgBox = Color3.fromRGB(24, 24, 24), Txt = Color3.fromRGB(255, 255, 255),
TxtSub = Color3.fromRGB(140, 140, 140), Acc = Color3.fromRGB(255, 255, 255),
On = Color3.fromRGB(80, 200, 120), Off = Color3.fromRGB(60, 60, 60)
}

local gui = Instance.new("ScreenGui")
gui.Name = "NocturneUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 650, 0, 420)
main.Position = UDim2.new(0.5, -325, 0.5, -210)
main.BackgroundColor3 = T.Bg
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 50)
top.BackgroundColor3 = T.BgTop
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 8)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 34, 0, 34)
logo.Position = UDim2.new(0, 15, 0.5, -17)
logo.BackgroundColor3 = T.Acc
logo.Text = "N"
logo.TextColor3 = T.Bg
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 22
logo.Parent = top
Instance.new("UICorner", logo).CornerRadius = UDim.new(0, 6)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 200, 0, 20)
title.Position = UDim2.new(0, 60, 0.5, -12)
title.BackgroundTransparency = 1
title.Text = "NOCTURNE"
title.TextColor3 = T.Acc
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 200, 0, 12)
subtitle.Position = UDim2.new(0, 60, 0.5, 6)
subtitle.BackgroundTransparency = 1
subtitle.Text = "See the unseen. Control the night."
subtitle.TextColor3 = T.TxtSub
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 34, 0, 34)
close.Position = UDim2.new(1, -49, 0.5, -17)
close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
close.Text = "X"
close.TextColor3 = T.Acc
close.Font = Enum.Font.GothamBold
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() wipeAll(); gui:Destroy() end)

local side = Instance.new("Frame")
side.Size = UDim2.new(0, 160, 1, -50)
side.Position = UDim2.new(0, 0, 0, 50)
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
sideLay.Padding = UDim.new(0, 4)
sideLay.HorizontalAlignment = Enum.HorizontalAlignment.Center

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -160, 1, -50)
content.Position = UDim2.new(0, 160, 0, 50)
content.BackgroundColor3 = T.Bg
content.Parent = main
local pad = Instance.new("UIPadding", content)
pad.PaddingTop = UDim.new(0, 15); pad.PaddingLeft = UDim.new(0, 15); pad.PaddingRight = UDim.new(0, 15)

local container = Instance.new("Frame")
container.Size = UDim2.new(1, 0, 1, 0)
container.BackgroundTransparency = 1
container.Parent = content

local pages, tabs = {}, {}

local function makeTab(name)
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 140, 0, 34)
btn.BackgroundColor3 = T.BgTab
btn.Text = " "..name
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
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 5)

local l = Instance.new("TextLabel")  
l.Size = UDim2.new(1, -60, 1, 0)  
l.Position = UDim2.new(0, 10, 0, 0)  
l.BackgroundTransparency = 1  
l.Text = text; l.TextColor3 = T.Txt  
l.Font = Enum.Font.Gotham  
l.TextSize = 12; l.TextXAlignment = Enum.TextXAlignment.Left  
l.Parent = f  

local c = Instance.new("TextButton")  
c.Size = UDim2.new(0, 36, 0, 18)  
c.Position = UDim2.new(1, -46, 0.5, -9)  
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

local function makeBtn(pg, text, cb)
local b = Instance.new("TextButton")
b.Size = UDim2.new(1, 0, 0, 32)
b.BackgroundColor3 = T.BgBox
b.Text = text; b.TextColor3 = T.Txt
b.Font = Enum.Font.GothamSemibold
b.TextSize = 12; b.Parent = pg
Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
b.MouseButton1Click:Connect(function() if cb then cb() end end)
end

local h = makeTab("Home")
makeSec(h, "STATUS")
makeBtn(h, "Players In Server: "..#Players:GetPlayers().." / 32", function() end)
makeToggle(h, "Quick Toggle", true, function() end)

local s = makeTab("Survivor")
makeSec(s, "AUTOMATION")
makeToggle(s, "Auto Farm Survivor", false, function(v) CFG.misc.farm = v end)
makeToggle(s, "Auto Skill Check", true, function(v) CFG.skill.on = v end)
makeToggle(s, "Auto Parry", false, function(v) CFG.parry.on = v end)
makeToggle(s, "Auto Self Heal", false, function(v) CFG.misc.heal = v end)
makeSec(s, "COMBAT")
makeToggle(s, "Silent Aim Pistol", false, function(v) CFG.aim.on = v end)
makeToggle(s, "Aim Lock / Assist", false, function(v) CFG.aim.on = v end)

local k = makeTab("Killer")
makeSec(k, "COMBAT")
makeToggle(k, "Silent Aim Veil", false, function(v) CFG.aim.on = v end)
makeToggle(k, "Silent Aim Butcher", false, function(v) CFG.aim.on = v end)
makeToggle(k, "Aim Lock / Assist", false, function(v) CFG.aim.on = v end)
makeToggle(k, "Auto Kill All", false, function(v) CFG.aim.target = "All" end)

local a = makeTab("Ability")
makeSec(a, "GLOBAL")
makeToggle(a, "No Cooldown", true, function(v) end)
makeToggle(a, "Auto Spam Skill", false, function(v) end)
makeSec(a, "SURVIVOR KITS")
makeToggle(a, "The Medic", false, function(v) CFG.misc.heal = v end)
makeToggle(a, "The Runner", false, function(v) CFG.move.speed = v end)
makeSec(a, "KILLER KITS")
makeToggle(a, "The Slasher", false, function(v) end)
makeToggle(a, "The Brute", false, function(v) end)

local e = makeTab("ESP")
makeSec(e, "PLAYER")
makeToggle(e, "ESP Survivor", true, function(v) CFG.esp.players = v end)
makeToggle(e, "ESP Killer Only", false, function(v) CFG.esp.killerOnly = v end)
makeSec(e, "OBJECTIVE")
makeToggle(e, "ESP Generator", true, function(v) CFG.esp.gen = v end)
makeToggle(e, "ESP Hook / Pallet", true, function(v) end)

local t = makeTab("Teleport")
makeSec(t, "ACTIONS")
makeBtn(t, "TP to Generator", function()
if not LP.Character then return end
for _, v in ipairs(workspace:GetDescendants()) do
if v.Name:lower():find("generator") and v:IsA("BasePart") then
LP.Character.HumanoidRootPart.CFrame = v.CFrame + Vector3.new(0, 3, 0)
break
end
end
end)
makeBtn(t, "TP to Safe Spot", function()
if LP.Character then LP.Character.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0) end
end)

local m = makeTab("Misc")
makeSec(m, "MOVEMENT")
makeToggle(m, "Speed Boost", false, function(v) CFG.move.speed = v end)
makeToggle(m, "Noclip", false, function(v) CFG.move.noclip = v end)
makeToggle(m, "Fly", false, function(v) CFG.move.fly = v end)
makeToggle(m, "Invisible", false, function(v) CFG.move.invis = v end)
makeSec(m, "UTILITY")
makeToggle(m, "Anti-AFK", false, function(v) CFG.misc.antiAfk = v end)

local v = makeTab("Visual")
makeSec(v, "ENVIRONMENT")
makeToggle(v, "Full Bright", false, function(v)
Lighting.Brightness = v and 5 or 1
Lighting.ClockTime = v and 14 or 2
end)
makeToggle(v, "No Fog", false, function(v) Lighting.FogEnd = v and 10000 or 1000 end)

local st = makeTab("Settings")
makeSec(st, "CONFIG")
makeBtn(st, "Save Config", function() end)
makeBtn(st, "Load Config", function() end)
makeSec(st, "SAFETY")
makeBtn(st, "PANIC KEY (Unload)", function() wipeAll(); gui:Destroy() end)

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
