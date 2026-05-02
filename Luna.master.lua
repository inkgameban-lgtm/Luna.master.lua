 -- ============================================
--           🌙 luna.master v4.0
--      Blox Fruits | AI FLY + AUTOFARM
--         MOBILE OPTIMIZED | TOPT Style
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local farming = false
local flying = false
local flyTarget = nil  -- Vector3 цель для ИИ-полёта
local statusMsg = "Готов!"

player.CharacterAdded:Connect(function(char)
    task.wait(1)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    rootPart = char:WaitForChild("HumanoidRootPart")
end)

-- ============================================
--           БАЗА КВЕСТОВ (WIKI)
-- ============================================

local Quests = {
    {min=1,   max=14,   mob="Bandit",             island="Starter Island",  pos=Vector3.new(977,10,1430)},
    {min=15,  max=29,   mob="Monkey",             island="Jungle",          pos=Vector3.new(1234,10,1500)},
    {min=30,  max=59,   mob="Gorilla",            island="Jungle",          pos=Vector3.new(1400,10,1600)},
    {min=60,  max=89,   mob="Pirate",             island="Pirate Village",  pos=Vector3.new(1000,10,1200)},
    {min=90,  max=119,  mob="Tough Customer",     island="Pirate Village",  pos=Vector3.new(900,10,1100)},
    {min=120, max=149,  mob="Desert Bandit",      island="Desert",          pos=Vector3.new(600,10,700)},
    {min=150, max=174,  mob="Desert Officer",     island="Desert",          pos=Vector3.new(500,10,650)},
    {min=175, max=224,  mob="Snow Trooper",       island="Frozen Village",  pos=Vector3.new(200,10,300)},
    {min=225, max=274,  mob="Winter Warrior",     island="Frozen Village",  pos=Vector3.new(150,10,250)},
    {min=275, max=299,  mob="Snowman",            island="Frozen Village",  pos=Vector3.new(100,10,200)},
    {min=300, max=374,  mob="Fishman Warrior",    island="Underwater City", pos=Vector3.new(-500,10,-400)},
    {min=375, max=449,  mob="Fishman Elder",      island="Underwater City", pos=Vector3.new(-600,10,-500)},
    {min=450, max=524,  mob="Marine Lieutenant",  island="Marine Fortress", pos=Vector3.new(-700,10,-600)},
    {min=525, max=574,  mob="Marine Captain",     island="Marine Fortress", pos=Vector3.new(-750,10,-650)},
    {min=575, max=624,  mob="Sky Bandit",         island="Sky Island",      pos=Vector3.new(-800,200,-700)},
    {min=625, max=699,  mob="Dark Master",        island="Sky Island",      pos=Vector3.new(-900,200,-800)},
    {min=700, max=799,  mob="Raider",             island="Kingdom of Rose", pos=Vector3.new(1000,10,-1000)},
    {min=800, max=874,  mob="Mercenary",          island="Kingdom of Rose", pos=Vector3.new(1050,10,-1050)},
    {min=875, max=949,  mob="Swan Pirate",        island="Kingdom of Rose", pos=Vector3.new(1100,10,-1100)},
    {min=950, max=999,  mob="Jungle Pirate",      island="Green Zone",      pos=Vector3.new(1150,10,-1150)},
    {min=1000,max=1049, mob="Zombie",             island="Graveyard",       pos=Vector3.new(1200,10,-1200)},
    {min=1050,max=1099, mob="Vampire",            island="Graveyard",       pos=Vector3.new(1250,10,-1250)},
    {min=1100,max=1199, mob="Snow Demon",         island="Snow Mountain",   pos=Vector3.new(1300,10,-1300)},
    {min=1200,max=1274, mob="Magma Ninja",        island="Hot and Cold",    pos=Vector3.new(1350,10,-1350)},
    {min=1275,max=1349, mob="Ice Demon",          island="Hot and Cold",    pos=Vector3.new(1400,10,-1400)},
    {min=1350,max=1424, mob="Factory Staff",      island="Cursed Ship",     pos=Vector3.new(1450,10,-1450)},
    {min=1425,max=1499, mob="Ship Deckhand",      island="Cursed Ship",     pos=Vector3.new(1500,10,-1500)},
    {min=1500,max=1574, mob="Forest Pirate",      island="Elf Island",      pos=Vector3.new(2000,10,2000)},
    {min=1575,max=1649, mob="Mythological Pirate",island="Great Tree",      pos=Vector3.new(2050,10,2050)},
    {min=1650,max=1699, mob="Toad",               island="Great Tree",      pos=Vector3.new(2100,10,2100)},
    {min=1700,max=1799, mob="Marine Commodore",   island="Great Tree",      pos=Vector3.new(2150,10,2150)},
    {min=1800,max=1874, mob="Kilo Admiral",       island="Great Tree",      pos=Vector3.new(2200,10,2200)},
    {min=1875,max=1999, mob="Cursed Pirate",      island="Floating Turtle", pos=Vector3.new(2300,10,2300)},
    {min=2000,max=2074, mob="Demonic Soul",       island="Haunted Castle",  pos=Vector3.new(2400,10,2400)},
    {min=2075,max=2199, mob="Peanut Scout",       island="Sea of Treats",   pos=Vector3.new(2500,10,2500)},
    {min=2200,max=2299, mob="Cookie Crafter",     island="Sea of Treats",   pos=Vector3.new(2550,10,2550)},
    {min=2300,max=2399, mob="Cocoa Warrior",      island="Sea of Treats",   pos=Vector3.new(2600,10,2600)},
    {min=2400,max=2524, mob="Candy Pirate",       island="Sea of Treats",   pos=Vector3.new(2650,10,2650)},
    {min=2525,max=2624, mob="Isle Champion",      island="Tiki Outpost",    pos=Vector3.new(2700,10,2700)},
    {min=2625,max=2800, mob="Tiki Outpost Guard", island="Tiki Outpost",    pos=Vector3.new(2750,10,2750)},
}

local function getLevel()
    for _, child in ipairs(player:GetChildren()) do
        local lvl = child:FindFirstChild("Level") or child:FindFirstChild("Lvl")
        if lvl then return lvl.Value end
    end
    return 1
end

local function getQuest(lvl)
    for _, q in ipairs(Quests) do
        if lvl >= q.min and lvl <= q.max then return q end
    end
    return Quests[#Quests]
end

-- ============================================
--     ИИ-ПОЛЁТ: летит к цели как AI
--     Не зависит от камеры — сам знает куда
-- ============================================

local flyBody = nil
local flyGyro = nil
local AI_FLY_SPEED = 180  -- скорость ИИ-полёта

local function enableFlight()
    if flyBody then return end
    flyBody = Instance.new("BodyVelocity")
    flyBody.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    flyBody.Velocity = Vector3.zero
    flyBody.Parent = rootPart

    flyGyro = Instance.new("BodyGyro")
    flyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    flyGyro.P = 1e6
    flyGyro.D = 100
    flyGyro.Parent = rootPart

    if humanoid then humanoid.PlatformStand = true end
end

local function disableFlight()
    if flyBody then flyBody:Destroy() flyBody = nil end
    if flyGyro then flyGyro:Destroy() flyGyro = nil end
    if humanoid then humanoid.PlatformStand = false end
    flyTarget = nil
end

-- ИИ-логика полёта: летит к flyTarget плавно
RunService.Heartbeat:Connect(function()
    if not rootPart or not humanoid then return end
    local shouldFly = flying or farming

    if shouldFly then
        if not flyBody then enableFlight() end

        if flyTarget then
            -- ИИ летит к цели
            local myPos = rootPart.Position
            local direction = (flyTarget - myPos)
            local dist = direction.Magnitude

            if dist > 5 then
                -- Нормализуем и умножаем на скорость
                local velocity = direction.Unit * AI_FLY_SPEED
                flyBody.Velocity = velocity
                -- Поворачиваем персонажа в сторону полёта
                flyGyro.CFrame = CFrame.lookAt(myPos, flyTarget)
            else
                -- Прилетели! Останавливаемся
                flyBody.Velocity = Vector3.zero
                flyTarget = nil
            end
        else
            -- Без цели — зависаем на месте (не падаем)
            flyBody.Velocity = Vector3.new(0, 0, 0)
        end
    else
        if flyBody then disableFlight() end
    end
end)

-- ============================================
--           ПОИСК МОБОВ
-- ============================================

local function findMob(name)
    local nearest, minDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local root = obj:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 then
                if string.lower(obj.Name):find(string.lower(name), 1, true) then
                    local dist = (rootPart.Position - root.Position).Magnitude
                    if dist < minDist then
                        minDist = dist
                        nearest = obj
                    end
                end
            end
        end
    end
    return nearest, minDist
end

local function meleeAttack(mob)
    if not mob or not rootPart then return end
    local root = mob:FindFirstChild("HumanoidRootPart")
    if root then
        rootPart.CFrame = CFrame.lookAt(
            rootPart.Position,
            Vector3.new(root.Position.X, rootPart.Position.Y, root.Position.Z)
        )
    end
    pcall(function()
        mouse1press()
        task.wait(0.04)
        mouse1release()
    end)
end

-- ============================================
-- АВТОФАРМ — ИИ сам летит к мобу
-- ============================================

task.spawn(function()
    while true do
        task.wait(0.05)

        if not farming then
            statusMsg = "✅ Готов!"
            continue
        end

        if not humanoid or humanoid.Health <= 0 then
            statusMsg = "💀 Умер..."
            task.wait(2)
            continue
        end

        local lvl = getLevel()
        local quest = getQuest(lvl)
        local mob, dist = findMob(quest.mob)

        if mob then
            local root = mob:FindFirstChild("HumanoidRootPart")
            if not root then continue end

            if dist > 12 then
                -- ИИ летит к мобу
                statusMsg = "✈️ Лечу к: " .. quest.mob
                flyTarget = root.Position + Vector3.new(0, 2, -3)
                task.wait(0.1)
            else
                -- Атакуем
                flyTarget = nil
                statusMsg = "⚔️ Атакую: " .. quest.mob .. " | Lv." .. lvl
                local hum = mob:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    meleeAttack(mob)
                end
            end
        else
            -- Моб не найден — летим в зону квеста
            statusMsg = "🗺️ Лечу на: " .. quest.island
            flyTarget = quest.pos + Vector3.new(0, 15, 0)
            task.wait(1.5)
        end
    end
end)

-- ============================================
--        GUI — СТИЛЬ TOPT.CC (МОБИЛКА)
-- ============================================

pcall(function()
    local old = player.PlayerGui:FindFirstChild("LunaMaster")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "LunaMaster"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = player.PlayerGui

-- ========== ГЛАВНОЕ ОКНО ==========
local win = Instance.new("Frame")
win.Size = UDim2.new(0, 370, 0, 500)
win.Position = UDim2.new(0.5, -185, 0.5, -250)
win.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
win.BorderSizePixel = 0
win.Active = true
win.Draggable = true
win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 18)

-- Тень окна
local shadow = Instance.new("Frame")
shadow.Size = UDim2.new(1, 12, 1, 12)
shadow.Position = UDim2.new(0, -6, 0, -6)
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.6
shadow.BorderSizePixel = 0
shadow.ZIndex = -1
shadow.Parent = win
Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 24)

-- ========== ШАПКА (как TOPT.CC) ==========
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 60)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
header.BorderSizePixel = 0
header.ZIndex = 3
header.Parent = win
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 18)

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.BackgroundColor3 = Color3.fromRGB(58, 58, 60)
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 4
headerLine.Parent = header

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -100, 1, 0)
titleLbl.Position = UDim2.new(0, 18, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 18
titleLbl.Text = "🌙 luna.master  |  Blox Fruits"
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 4
titleLbl.Parent = header

-- Кнопка закрыть
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -46, 0.5, -16)
closeBtn.BackgroundColor3 = Color3.fromRGB(58, 58, 60)
closeBtn.TextColor3 = Color3.fromRGB(160, 160, 165)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "✕"
closeBtn.TextSize = 16
closeBtn.BorderSizePixel = 0
closeBtn.ZIndex = 5
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)
closeBtn.TouchTap:Connect(function() win.Visible = false end)

-- ========== КНОПКА ОТКРЫТЬ ==========
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 54, 0, 54)
openBtn.Position = UDim2.new(0, 8, 0.5, -27)
openBtn.BackgroundColor3 = Color3.fromRGB(44, 44, 46)
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Font = Enum.Font.GothamBold
openBtn.Text = "🌙"
openBtn.TextSize = 24
openBtn.BorderSizePixel = 0
openBtn.ZIndex = 5
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)
openBtn.MouseButton1Click:Connect(function() win.Visible = true end)
openBtn.TouchTap:Connect(function() win.Visible = true end)

-- ========== ТАБ-БАР (как TOPT.CC) ==========
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -24, 0, 48)
tabBar.Position = UDim2.new(0, 12, 0, 68)
tabBar.BackgroundColor3 = Color3.fromRGB(44, 44, 46)
tabBar.BorderSizePixel = 0
tabBar.Parent = win
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 14)

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabBar

local tabPadding = Instance.new("UIPadding")
tabPadding.PaddingLeft = UDim.new(0, 4)
tabPadding.PaddingRight = UDim.new(0, 4)
tabPadding.Parent = tabBar

-- Контент-зона
local contentZone = Instance.new("Frame")
contentZone.Size = UDim2.new(1, -24, 0, 360)
contentZone.Position = UDim2.new(0, 12, 0, 124)
contentZone.BackgroundTransparency = 1
contentZone.Parent = win

local pages = {}

local function newPage()
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 0
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.Visible = false
    f.Parent = contentZone

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = f

    return f
end

local function switchTab(name)
    for k, v in pairs(pages) do
        local on = k == name
        if on then
            v.btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            v.btn.TextColor3 = Color3.fromRGB(20, 20, 20)
        else
            v.btn.BackgroundColor3 = Color3.fromRGB(44, 44, 46)
            v.btn.TextColor3 = Color3.fromRGB(160, 160, 165)
        end
        v.page.Visible = on
    end
end

local function addTab(icon, name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 82, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(44, 44, 46)
    btn.TextColor3 = Color3.fromRGB(160, 160, 165)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Text = icon .. " " .. name
    btn.BorderSizePixel = 0
    btn.Parent = tabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 11)
    local pg = newPage()
    pages[name] = {btn = btn, page = pg}
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
    btn.TouchTap:Connect(function() switchTab(name) end)
    return pg
end

-- ========== СОЗДАЁМ ТАБЫ ==========
local farmPage  = addTab("🌾", "Auto Farm")
local movePage  = addTab("✈️", "Movement")
local tpPage    = addTab("⚡", "TP")
local settPage  = addTab("⚙️", "Settings")

-- ========== UI УТИЛИТЫ ==========

-- Карточка-контейнер
local function mkSection(page, title)
    -- Заголовок секции
    local titleF = Instance.new("TextLabel")
    titleF.Size = UDim2.new(1, 0, 0, 24)
    titleF.BackgroundTransparency = 1
    titleF.TextColor3 = Color3.fromRGB(140, 140, 145)
    titleF.Font = Enum.Font.Gotham
    titleF.TextSize = 13
    titleF.Text = title
    titleF.TextXAlignment = Enum.TextXAlignment.Left
    titleF.Parent = page

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Color3.fromRGB(44, 44, 46)
    card.BorderSizePixel = 0
    card.Parent = page
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

    local cardLayout = Instance.new("UIListLayout")
    cardLayout.Padding = UDim.new(0, 0)
    cardLayout.FillDirection = Enum.FillDirection.Vertical
    cardLayout.Parent = card

    return card
end

-- Разделитель
local function mkDivider(parent)
    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, -24, 0, 1)
    div.BackgroundColor3 = Color3.fromRGB(58, 58, 60)
    div.BorderSizePixel = 0
    div.Parent = parent
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = div
end

-- Строка с тоглом (стиль iOS)
local function mkToggleRow(parent, icon, label, sublabel, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 60)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local iconL = Instance.new("TextLabel")
    iconL.Size = UDim2.new(0, 36, 0, 36)
    iconL.Position = UDim2.new(0, 12, 0.5, -18)
    iconL.BackgroundColor3 = Color3.fromRGB(60, 60, 62)
    iconL.TextColor3 = Color3.new(1,1,1)
    iconL.Font = Enum.Font.GothamBold
    iconL.TextSize = 18
    iconL.Text = icon
    iconL.BorderSizePixel = 0
    iconL.Parent = row
    Instance.new("UICorner", iconL).CornerRadius = UDim.new(0, 10)

    local nameL = Instance.new("TextLabel")
    nameL.Size = UDim2.new(1, -130, 0, 20)
    nameL.Position = UDim2.new(0, 58, 0.5, sublabel ~= "" and -14 or -10)
    nameL.BackgroundTransparency = 1
    nameL.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameL.Font = Enum.Font.GothamBold
    nameL.TextSize = 15
    nameL.Text = label
    nameL.TextXAlignment = Enum.TextXAlignment.Left
    nameL.Parent = row

    if sublabel and sublabel ~= "" then
        local subL = Instance.new("TextLabel")
        subL.Size = UDim2.new(1, -130, 0, 16)
        subL.Position = UDim2.new(0, 58, 0.5, 4)
        subL.BackgroundTransparency = 1
        subL.TextColor3 = Color3.fromRGB(140, 140, 145)
        subL.Font = Enum.Font.Gotham
        subL.TextSize = 12
        subL.Text = sublabel
        subL.TextXAlignment = Enum.TextXAlignment.Left
        subL.Parent = row
    end

    -- iOS-стиль переключатель
    local toggleBG = Instance.new("Frame")
    toggleBG.Size = UDim2.new(0, 52, 0, 31)
    toggleBG.Position = UDim2.new(1, -66, 0.5, -15)
    toggleBG.BackgroundColor3 = Color3.fromRGB(72, 72, 74)
    toggleBG.BorderSizePixel = 0
    toggleBG.Parent = row
    Instance.new("UICorner", toggleBG).CornerRadius = UD
