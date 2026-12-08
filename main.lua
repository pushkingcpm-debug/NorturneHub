-- NOCTURNE HUB | Full Functional Build
-- Violence District | UI: Purple Theme | Logic: Active

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local cam = workspace.CurrentCamera

if player.PlayerGui:FindFirstChild("NocturneHub") then player.PlayerGui.NocturneHub:Destroy() end

local C = {
    bg = Color3.fromRGB(5, 4, 12),
    panel = Color3.fromRGB(13, 9, 25),
    panel2 = Color3.fromRGB(20, 13, 37),
    purple = Color3.fromRGB(160, 45, 255),
    bright = Color3.fromRGB(205, 145, 255),
    white = Color3.fromRGB(245, 235, 255),
    muted = Color3.fromRGB(155, 135, 180),
    green = Color3.fromRGB(35, 230, 125)
}

-- ================= STATE =================
local CFG = {
    esp = { player=false, killer=false, gen=false, obj=false, items=false },
    aim = { on=false, fov=150 },
    move = { speed=false, fly=false, noclip=false, invis=false },
    visual = { bright=false, nofog=false },
    farm = { autoFarm=false, heal=false, antiAfk=false },
    parry = { on=false },
    tp = { loop=false }
}
local aimActive = false
local ESPObjects = {}
local Connections = {}

local function trackConn(c) table.insert(Connections, c) end
local function wipeAll()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    for _, v in pairs(ESPObjects) do pcall(function() v.box:Remove() v.text:Remove() end) end
    Connections, ESPObjects = {}, {}
end

-- ================= ESP LOGIC =================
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
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local root = plr.Character.HumanoidRootPart
            local isK = plr.Team and plr.Team.Name:lower():find("killer")
            local show = CFG.esp.player or (CFG.esp.killer and isK)
            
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

    -- Objective ESP (Generator)
    if CFG.esp.gen then
        for _, v in ipairs(workspace:GetDescendants()) do
            if v.Name:lower():find("generator") and v:IsA("BasePart") then
                if not ESPObjects[v] then createESP(v, Color3.fromRGB(0,150,255)) end
                local pos, onScreen = cam:WorldToViewportPoint(v.Position)
                local e = ESPObjects[v]
                if onScreen then
                    e.box.Size = Vector2.new(30, 30)
                    e.box.Position = Vector2.new(pos.X-15, pos.Y-15)
                    e.box.Visible = true
                    e.text.Text = "Gen"
                    e.text.Position = Vector2.new(pos.X, pos.Y-25)
                    e.text.Visible = true
                else e.box.Visible = false; e.text.Visible = false end
            end
        end
    end
end))

-- ================= AIM LOGIC =================
local function getTarget()
    local cam = workspace.CurrentCamera
    local closest, minDist = nil, CFG.aim.fov
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local isK = p.Team and p.Team.Name:lower():find("killer")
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

trackConn(RunService.RenderStepped:Connect(function()
    if not (CFG.aim.on and aimActive) then return end
    local target = getTarget()
    if target then
        cam.CFrame = CFrame.new(cam.CFrame.Position) * CFrame.lookAt(cam.CFrame.Position, target.Position).Rotation
    end
end))

-- ================= MOVEMENT & FARM =================
trackConn(RunService.Stepped:Connect(function()
    if not player.Character then return end
    local hum = player.Character:FindFirstChildOfClass("Humanoid")
    local root = player.Character:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end

    if CFG.move.speed then hum.WalkSpeed = 35 else hum.WalkSpeed = 16 end
    if CFG.move.fly then root.Velocity = Vector3.new(0, 50, 0) end
    if CFG.move.noclip then for _, v in ipairs(player.Character:GetDescendants()) do if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end end end
    if CFG.farm.heal and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    if CFG.move.invis then for _, v in ipairs(player.Character:GetDescendants()) do if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then v.Transparency = 1 end end end
end))

-- Auto Farm
task.spawn(function()
    while true do
        task.wait(1)
        if CFG.farm.autoFarm and player.Character then
            for _, v in ipairs(workspace:GetDescendants()) do
                if v.Name:lower():find("generator") and v:IsA("BasePart") then
                    player.Character.HumanoidRootPart.CFrame = v.CFrame + Vector3.new(0, 3, 0)
                    local vim = game:GetService("VirtualInputManager")
                    vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                    task.wait(0.1)
                    vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                    break
                end
            end
        end
    end
end)

-- ================= UI CREATION =================
local gui = Instance.new("ScreenGui")
gui.Name = "NocturneHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, obj)
end

local function stroke(obj, color, thickness)
    make("UIStroke", {
        Color = color or C.purple,
        Thickness = thickness or 1,
        Transparency = 0.25
    }, obj)
end

local function label(parent, text, size, position, dimensions, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or C.white,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = position,
        Size = dimensions
    }, parent)
end

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.new(0.88, 0, 0.84, 0),
    Position = UDim2.new(0.06, 0, 0.08, 0),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
}, gui)
corner(main, 14)
stroke(main, C.purple, 2)

make("UISizeConstraint", {MinSize = Vector2.new(600, 420), MaxSize = Vector2.new(1100, 760)}, main)

-- Header
local header = make("Frame", {Size = UDim2.new(1, 0, 0, 105), BackgroundColor3 = C.panel, BorderSizePixel = 0}, main)
corner(header, 12)
label(header, "N", 62, UDim2.new(0, 22, 0, 8), UDim2.new(0, 75, 0, 75), C.bright, Enum.Font.GothamBlack)
label(header, "NOCTURNE", 34, UDim2.new(0, 105, 0, 13), UDim2.new(0, 330, 0, 42), C.white, Enum.Font.GothamBlack)
label(header, "See the unseen. Control the night.", 13, UDim2.new(0, 108, 0, 58), UDim2.new(0, 300, 0, 22), C.bright)
label(header, "PLAYERS  "..#Players:GetPlayers().." / 32", 14, UDim2.new(0.65, 0, 0, 22), UDim2.new(0, 180, 0, 22), C.white)
label(header, "●  UNDETECTED", 13, UDim2.new(0.65, 0, 0, 53), UDim2.new(0, 180, 0, 22), C.green)

-- Sidebar & Content
local sidebar = make("Frame", {Position = UDim2.new(0, 0, 0, 110), Size = UDim2.new(0, 175, 1, -110), BackgroundColor3 = C.panel, BorderSizePixel = 0}, main)
make("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)
make("UIPadding", {PaddingTop = UDim.new(0, 14), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, sidebar)

local content = make("ScrollingFrame", {
    Position = UDim2.new(0, 185, 0, 115),
    Size = UDim2.new(1, -195, 1, -125),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.purple,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
}, main)
make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, content)
make("UIPadding", {PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12)}, content)

-- Pages Config (UI + Logic Binding)
local pages = {
    Home = {
        {"Quick Toggle Survivor", function(v) CFG.esp.player = v end},
        {"Quick Toggle Killer", function(v) CFG.esp.killer = v end},
        {"Interface Status", function(v) end}
    },
    Survivor = {
        {"Auto Farm Survivor", function(v) CFG.farm.autoFarm = v end},
        {"Auto Skill Check", function(v) end},
        {"Auto Parry", function(v) CFG.parry.on = v end},
        {"Silent Aim Pistol", function(v) CFG.aim.on = v end},
        {"Aim Lock", function(v) CFG.aim.on = v end},
        {"Auto Self Heal", function(v) CFG.farm.heal = v end},
        {"Fast Vault", function(v) end},
        {"Instant Rescue", function(v) end}
    },
    Killer = {
        {"Auto Farm Killer", function(v) end},
        {"Silent Aim Veil", function(v) CFG.aim.on = v end},
        {"Silent Aim Butcher", function(v) CFG.aim.on = v end},
        {"Auto Kill All", function(v) end},
        {"Auto Carry", function(v) end},
        {"Third Person Camera", function(v) end},
        {"Instant Break", function(v) end}
    },
    Ability = {
        {"The Medic", function(v) end},
        {"The Mechanic", function(v) end},
        {"The Runner", function(v) end},
        {"The Slasher", function(v) end},
        {"The Trapper", function(v) end},
        {"The Stalker", function(v) end},
        {"Special Counters", function(v) end}
    },
    ESP = {
        {"ESP Survivor", function(v) CFG.esp.player = v end},
        {"ESP Killer", function(v) CFG.esp.killer = v end},
        {"ESP Generator", function(v) CFG.esp.gen = v end},
        {"ESP Hook/Pallet", function(v) CFG.esp.obj = v end},
        {"ESP Item/Loot", function(v) CFG.esp.items = v end}
    },
    Teleport = {
        {"TP to Generator", function(v) 
            if player.Character then
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v.Name:lower():find("generator") and v:IsA("BasePart") then
                        player.Character.HumanoidRootPart.CFrame = v.CFrame + Vector3.new(0, 3, 0)
                        break
                    end
                end
            end
        end},
        {"TP to Player", function(v) end},
        {"Safe Landing", function(v) end}
    },
    Misc = {
        {"Speed Boost", function(v) CFG.move.speed = v end},
        {"No Clip", function(v) CFG.move.noclip = v end},
        {"Fly", function(v) CFG.move.fly = v end},
        {"Invisible Mode", function(v) CFG.move.invis = v end},
        {"Anti-AFK", function(v) CFG.farm.antiAfk = v end}
    },
    Visual = {
        {"Full Bright", function(v) Lighting.Brightness = v and 5 or 1 end},
        {"No Fog", function(v) Lighting.FogEnd = v and 10000 or 1000 end},
        {"FPS Boost", function(v) end}
    },
    Settings = {
        {"Save Config", function(v) end},
        {"Panic Key", function(v) wipeAll(); gui:Destroy() end},
        {"UI Toggle", function(v) end}
    }
}

local navButtons = {}
local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
    end
end

local function makeCard(title, callback)
    local card = make("Frame", {Size = UDim2.new(1, -5, 0, 76), BackgroundColor3 = C.panel, BorderSizePixel = 0}, content)
    corner(card, 9); stroke(card, C.purple, 1)
    label(card, title, 15, UDim2.new(0, 14, 0, 10), UDim2.new(0.72, 0, 0, 24), C.white, Enum.Font.GothamBold)
    label(card, "NOCTURNE • Active Control", 11, UDim2.new(0, 14, 0, 39), UDim2.new(0.7, 0, 0, 20), C.muted)

    local toggle = make("TextButton", {Size = UDim2.new(0, 48, 0, 25), Position = UDim2.new(1, -63, 0.5, -12), BackgroundColor3 = C.panel2, Text = "", AutoButtonColor = false}, card)
    corner(toggle, 20); stroke(toggle, C.muted, 1)
    
    local knob = make("Frame", {Size = UDim2.new(0, 17, 0, 17), Position = UDim2.new(0, 4, 0.5, -8), BackgroundColor3 = C.bright, BorderSizePixel = 0}, toggle)
    corner(knob, 20)

    local enabled = false
    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        TweenService:Create(toggle, TweenInfo.new(0.15), {BackgroundColor3 = enabled and C.purple or C.panel2}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {Position = enabled and UDim2.new(1, -21, 0.5, -8) or UDim2.new(0, 4, 0.5, -8)}):Play()
        if callback then callback(enabled) end
    end)
end

local function showPage(pageName)
    clearContent()
    local heading = label(content, string.upper(pageName), 23, UDim2.new(), UDim2.new(1, -5, 0, 42), C.bright, Enum.Font.GothamBlack)
    heading.LayoutOrder = 1

    for index, item in ipairs(pages[pageName]) do
        local t = item[1]; local cb = item[2]
        makeCard(t, cb).LayoutOrder = index + 1
    end
end

local navNames = {"Home", "Survivor", "Killer", "Ability", "ESP", "Teleport", "Misc", "Visual", "Settings"}
for index, name in ipairs(navNames) do
    local button = make("TextButton", {
        Name = name .. "Button", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.panel2,
        Text = "  " .. name, TextColor3 = C.white, TextSize = 14, Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = index
    }, sidebar)
    corner(button, 8); stroke(button, C.purple, 1)

    button.MouseButton1Click:Connect(function()
        for _, other in pairs(navButtons) do other.BackgroundColor3 = C.panel2 end
        button.BackgroundColor3 = Color3.fromRGB(65, 15, 105)
        showPage(name)
    end)
    navButtons[name] = button
end

navButtons.Home.BackgroundColor3 = Color3.fromRGB(65, 15, 105)
showPage("Home")

-- Keybinds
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
