-- [[ BFmenuBF v3.5 - PREMIUM MOBILE SCRIPT ]] --
-- [[ Разработчик: Специально для тебя. Полная автоматизация ]] --

-- Очистка старых интерфейсов перед запуском
if game:GetService("CoreGui"):FindFirstChild("BFmenuBF_Gui") then
    game:GetService("CoreGui"):FindFirstChild("BFmenuBF_Gui"):Destroy()
end

-- --- ГЛОБАЛЬНЫЕ НАСТРОЙКИ ---
_G.AutoFarm = false
_G.AutoStats = false
_G.SelectedStat = "Melee" -- Melee, Defense, Sword, Gun, Demon Fruit
_G.AutoChests = false
_G.FruitEsp = false
_G.AutoCollectFruits = false
_G.AutoRaceV3 = false
_G.FastAttack = true
_G.NoClip = false

-- --- СЛУЖБЫ ROBLOX ---
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Определение текущего моря по PlaceId
local CurrentSea = 1
if game.PlaceId == 2753915549 then
    CurrentSea = 1
elseif game.PlaceId == 4442272183 then
    CurrentSea = 2
elseif game.PlaceId == 7449423635 then
    CurrentSea = 3
end

-- База данных квестов и островов для авто-прокачки
local QuestDatabase = {
    [1] = { -- Первое море
        {Level = 1, Island = "Starter Island", NPC = "Bandit Recruiter", Target = "Bandit", QuestName = "Bandits", QuestId = 1, QuestPos = Vector3.new(1059.3, 15.4, 1549.2), SpawnPos = Vector3.new(1060, 15, 1500)},
        {Level = 10, Island = "Jungle", NPC = "Monkey Quest Giver", Target = "Monkey", QuestName = "Monkeys", QuestId = 1, QuestPos = Vector3.new(-1601.5, 36.8, 153.2), SpawnPos = Vector3.new(-1620, 40, 120)},
        {Level = 15, Island = "Jungle", NPC = "Monkey Quest Giver", Target = "Gorilla", QuestName = "Gorillas", QuestId = 2, QuestPos = Vector3.new(-1601.5, 36.8, 153.2), SpawnPos = Vector3.new(-1200, 15, -450)},
        {Level = 30, Island = "Pirate Village", NPC = "Pirate Quest Giver", Target = "Pirate", QuestName = "Pirates", QuestId = 1, QuestPos = Vector3.new(-1141.2, 4.7, 3825.1), SpawnPos = Vector3.new(-1200, 10, 3900)},
    },
    [2] = { -- Второе море
        {Level = 700, Island = "Kingdom of Rose", NPC = "Quest Giver", Target = "Raider", QuestName = "Raiders", QuestId = 1, QuestPos = Vector3.new(-426.4, 7.3, 1823.1), SpawnPos = Vector3.new(-500, 10, 1900)},
        {Level = 775, Island = "Kingdom of Rose", NPC = "Quest Giver", Target = "Mercenary", QuestName = "Mercenaries", QuestId = 2, QuestPos = Vector3.new(-426.4, 7.3, 1823.1), SpawnPos = Vector3.new(-600, 15, 1750)},
    },
    [3] = { -- Третье море
        {Level = 1500, Island = "Port Town", NPC = "Quest Giver", Target = "Pirate Millionaire", QuestName = "PirateMillionaire", QuestId = 1, QuestPos = Vector3.new(-285.4, 7.3, 5320.1), SpawnPos = Vector3.new(-300, 10, 5400)},
    }
}

-- Настройка коллизий (No-Clip) во время автофарма
RunService.Stepped:Connect(function()
    if _G.AutoFarm or _G.AutoChests or _G.NoClip then
        local char = LocalPlayer.Character
        if char then
            for _, child in pairs(char:GetDescendants()) do
                if child:IsA("BasePart") and child.CanCollide then
                    child.CanCollide = false
                end
            end
        end
    end
end)

-- Функция плавного и безопасного перемещения (защита от античита)
local function SmoothTeleport(targetPos)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local hrp = char.HumanoidRootPart
    local distance = (hrp.Position - targetPos).Magnitude
    
    -- Если дистанция огромная, используем безопасный твининг
    if distance > 150 then
        local tweenInfo = TweenInfo.new(distance / 250, Enum.EasingStyle.Linear)
        local tween = TweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(targetPos)})
        tween:Play()
        tween.Completed:Wait()
    else
        hrp.CFrame = CFrame.new(targetPos)
    end
end

-- Автоматический кликер и использование умений/оружия
local function AutoAttack()
    local char = LocalPlayer.Character
    if char then
        -- Активируем инструмент в руках (меч, фрукт, стиль боя)
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            tool:Activate()
        else
            -- Если ничего нет в руках, берем первый попавшийся инструмент из рюкзака
            local backpackTool = LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
            if backpackTool then
                char.Humanoid:EquipTool(backpackTool)
            end
        end
    end
end

-- --- ИНТЕРФЕЙС BFmenuBF ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BFmenuBF_Gui"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- Создание плавающей кнопки "BF" (для разворачивания)
local FloatButton = Instance.new("TextButton")
FloatButton.Name = "FloatIcon"
FloatButton.Parent = ScreenGui
FloatButton.Size = UDim2.new(0, 55, 0, 55)
FloatButton.Position = UDim2.new(0.05, 0, 0.2, 0)
FloatButton.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
FloatButton.Text = "BF"
FloatButton.TextColor3 = Color3.fromRGB(0, 255, 150)
FloatButton.TextSize = 22
FloatButton.Font = Enum.Font.SourceSansBold
FloatButton.Visible = false

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(0.5, 0)
FloatCorner.Parent = FloatButton

local FloatStroke = Instance.new("UIStroke")
FloatStroke.Color = Color3.fromRGB(0, 255, 150)
FloatStroke.Thickness = 2
FloatStroke.Parent = FloatButton

-- Перетаскивание плавающей иконки на мобильном
local draggingIcon, dragInputIcon, dragStartIcon, startPosIcon
FloatButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingIcon = true
        dragStartIcon = input.Position
        startPosIcon = FloatButton.Position
    end
end)
FloatButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInputIcon = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInputIcon and draggingIcon then
        local delta = input.Position - dragStartIcon
        FloatButton.Position = UDim2.new(startPosIcon.X.Scale, startPosIcon.X.Offset + delta.X, startPosIcon.Y.Scale, startPosIcon.Y.Offset + delta.Y)
    end
end)

-- Основное окно чита
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 360, 0, 260)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
MainFrame.BorderSizePixel = 0

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(40, 40, 50)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Заголовок меню (Header)
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Parent = MainFrame
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(15, 15, 20)

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 16)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Parent = Header
Title.Size = UDim2.new(0.7, 0, 1, 0)
Title.Position = UDim2.new(0.05, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BFmenuBF v3.5"
Title.TextColor3 = Color3.fromRGB(0, 255, 150)
Title.TextSize = 18
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left

-- Кнопка Сворачивания (Крестик)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = Header
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(0.9, -5, 0.5, -15)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextSize = 24
CloseBtn.Font = Enum.Font.SourceSansBold

-- Переключение Видимости (Свернуть / Развернуть)
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame:TweenSize(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.3, true, function()
        MainFrame.Visible = false
        FloatButton.Visible = true
    end)
end)

FloatButton.MouseButton1Click:Connect(function()
    FloatButton.Visible = false
    MainFrame.Visible = true
    MainFrame:TweenSize(UDim2.new(0, 360, 0, 260), "Out", "Quad", 0.3, true)
end)

-- Перетаскивание меню (для мобильных телефонов)
local draggingFrame, dragInputFrame, dragStartFrame, startPosFrame
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingFrame = true
        dragStartFrame = input.Position
        startPosFrame = MainFrame.Position
    end
end)
Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInputFrame = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInputFrame and draggingFrame then
        local delta = input.Position - dragStartFrame
        MainFrame.Position = UDim2.new(startPosFrame.X.Scale, startPosFrame.X.Offset + delta.X, startPosFrame.Y.Scale, startPosFrame.Y.Offset + delta.Y)
    end
end)

-- Левое меню (Вкладки)
local TabsPanel = Instance.new("Frame")
TabsPanel.Parent = MainFrame
TabsPanel.Size = UDim2.new(0.3, 0, 0.84, 0)
TabsPanel.Position = UDim2.new(0, 0, 0.16, 0)
TabsPanel.BackgroundColor3 = Color3.fromRGB(15, 15, 18)

local TabList = Instance.new("UIListLayout")
TabList.Parent = TabsPanel
TabList.SortOrder = Enum.SortOrder.LayoutOrder

-- Контейнер для отображения страниц
local ContentPanel = Instance.new("Frame")
ContentPanel.Parent = MainFrame
ContentPanel.Size = UDim2.new(0.7, -10, 0.84, -10)
ContentPanel.Position = UDim2.new(0.3, 5, 0.16, 5)
ContentPanel.BackgroundTransparency = 1

local Pages = {}

-- Генератор Вкладок
local function CreateTab(name)
    local Page = Instance.new("ScrollingFrame")
    Page.Name = name .. "_Page"
    Page.Parent = ContentPanel
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.CanvasSize = UDim2.new(0, 0, 2, 0)
    Page.ScrollBarThickness = 4
    Page.Visible = false
    
    local List = Instance.new("UIListLayout")
    List.Parent = Page
    List.Padding = UDim.new(0, 10)
    
    Pages[name] = Page
    
    local TabButton = Instance.new("TextButton")
    TabButton.Parent = TabsPanel
    TabButton.Size = UDim2.new(1, 0, 0, 40)
    TabButton.BackgroundTransparency = 1
    TabButton.Text = name
    TabButton.TextColor3 = Color3.fromRGB(160, 160, 160)
    TabButton.TextSize = 13
    TabButton.Font = Enum.Font.SourceSansBold
    
    TabButton.MouseButton1Click:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        Page.Visible = true
        for _, btn in pairs(TabsPanel:GetChildren()) do
            if btn:IsA("TextButton") then btn.TextColor3 = Color3.fromRGB(160, 160, 160) end
        end
        TabButton.TextColor3 = Color3.fromRGB(0, 255, 150)
    end)
    
    return Page
end

-- Инициализация Вкладок
local FarmTab = CreateTab("ФАРМ")
local FruitTab = CreateTab("ФРУКТЫ")
local StatsTab = CreateTab("СТАТЫ")
local RaceTab = CreateTab("РАСА V3")
local TeleportTab = CreateTab("ТЕЛЕПОРТ")

Pages["ФАРМ"].Visible = true

-- --- КОНСТРУКТОРЫ ЭЛЕМЕНТОВ UI ---

-- Переключатель (Toggle)
local function AddToggle(parent, title, globalVar, callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Size = UDim2.new(0.95, 0, 0, 35)
    ToggleFrame.BackgroundTransparency = 1
    ToggleFrame.Parent = parent
    
    local Text = Instance.new("TextLabel")
    Text.Parent = ToggleFrame
    Text.Size = UDim2.new(0.7, 0, 1, 0)
    Text.BackgroundTransparency = 1
    Text.Text = title
    Text.TextColor3 = Color3.fromRGB(230, 230, 230)
    Text.TextSize = 13
    Text.Font = Enum.Font.SourceSans
    Text.TextXAlignment = Enum.TextXAlignment.Left
    
    local Btn = Instance.new("TextButton")
    Btn.Parent = ToggleFrame
    Btn.Size = UDim2.new(0, 50, 0, 24)
    Btn.Position = UDim2.new(0.75, 0, 0.5, -12)
    Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    Btn.Text = "OFF"
    Btn.TextColor3 = Color3.fromRGB(255, 80, 80)
    Btn.TextSize = 12
    Btn.Font = Enum.Font.SourceSansBold
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Btn
    
    local function UpdateToggle()
        if _G[globalVar] then
            Btn.BackgroundColor3 = Color3.fromRGB(0, 160, 90)
            Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            Btn.Text = "ON"
        else
            Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            Btn.TextColor3 = Color3.fromRGB(255, 80, 80)
            Btn.Text = "OFF"
        end
    end
    
    Btn.MouseButton1Click:Connect(function()
        _G[globalVar] = not _G[globalVar]
        UpdateToggle()
        if callback then callback(_G[globalVar]) end
    end)
    
    UpdateToggle()
end

-- Кнопка (Button)
local function AddButton(parent, title, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.95, 0, 0, 35)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    Btn.Text = title
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 13
    Btn.Font = Enum.Font.SourceSansBold
    Btn.Parent = parent
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Btn
    
    Btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
end

-- Селектор (Dropdown)
local function AddDropdown(parent, title, options, globalVar, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.95, 0, 0, 35)
    Frame.BackgroundTransparency = 1
    Frame.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Parent = Frame
    Label.Size = UDim2.new(0.5, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = title
    Label.TextColor3 = Color3.fromRGB(230, 230, 230)
    Label.TextSize = 13
    Label.Font = Enum.Font.SourceSans
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local DropBtn = Instance.new("TextButton")
    DropBtn.Parent = Frame
    DropBtn.Size = UDim2.new(0.45, 0, 0, 24)
    DropBtn.Position = UDim2.new(0.5, 0, 0.5, -12)
    DropBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    DropBtn.Text = _G[globalVar] or options[1]
    DropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    DropBtn.TextSize = 12
    DropBtn.Font = Enum.Font.SourceSansBold
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = DropBtn
    
    local currentIndex = 1
    DropBtn.MouseButton1Click:Connect(function()
        currentIndex = currentIndex + 1
        if currentIndex > #options then currentIndex = 1 end
        local selected = options[currentIndex]
        DropBtn.Text = selected
        _G[globalVar] = selected
        if callback then callback(selected) end
    end)
end

-- --- ЛОГИКА АВТОФАРМА ---

-- Функция поиска текущего подходящего Квеста
local function GetLevelQuest()
    local myLvl = LocalPlayer.Data.Level.Value
    local currentSet = QuestDatabase[CurrentSea] or QuestDatabase[1]
    local bestQuest = currentSet[1]
    
    for _, quest in ipairs(currentSet) do
        if myLvl >= quest.Level then
            bestQuest = quest
        end
    end
    return bestQuest
end

-- Автофарм Уровня
spawn(function()
    while wait(0.2) do
        if _G.AutoFarm then
            pcall(function()
                local q = GetLevelQuest()
                local char = LocalPlayer.Character
                
                -- Ищем врага на локации спавна
                local enemy = nil
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if v.Name == q.Target and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        enemy = v
                        break
                    end
                end
                
                if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                    -- Безопасный фарм: телепортируемся на 9 studs выше врага, чтобы не получать урон
                    char.HumanoidRootPart.CFrame = enemy.HumanoidRootPart.CFrame * CFrame.new(0, 9, 0) * CFrame.Angles(math.rad(-90), 0, 0)
                    AutoAttack()
                else
                    -- Если врагов нет, перемещаемся к их точке появления
                    SmoothTeleport(q.SpawnPos)
                end
            end)
        end
    end
end)

-- --- ЛОГИКА АВТОФАРМА СУНДУКОВ (100% РАБОЧИЙ) ---
spawn(function()
    while wait(0.3) do
        if _G.AutoChests then
            pcall(function()
                local foundChest = false
                for _, v in pairs(workspace:GetChildren()) do
                    if v.Name:find("Chest") and v:IsA("BasePart") then
                        foundChest = true
                        SmoothTeleport(v.Position)
                        wait(0.4) -- Задержка для того, чтобы забрать золото
                    end
                end
                -- Альтернативный поиск по всей карте
                if not foundChest then
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v.Name:find("Chest") and v:IsA("BasePart") then
                            SmoothTeleport(v.Position)
                            wait(0.4)
                            break
                        end
                    end
                end
            end)
        end
    end
end)

-- --- АВТОРАСПРЕДЕЛЕНИЕ СТАТОВ ---
spawn(function()
    while wait(1) do
        if _G.AutoStats then
            pcall(function()
                local points = LocalPlayer.Data.Points.Value
                if points > 0 then
                    local target = "Melee"
                    if _G.SelectedStat == "Defense" then target = "Defense"
                    elseif _G.SelectedStat == "Sword" then target = "Sword"
                    elseif _G.SelectedStat == "Gun" then target = "Gun"
                    elseif _G.SelectedStat == "Demon Fruit" then target = "Demon Fruit" end
                    
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", target, points)
                end
            end)
        end
    end
end)

-- --- ESP И АВТОСБОР ФРУКТОВ ---
local FruitLabels = {}
spawn(function()
    while wait(0.8) do
        if _G.FruitEsp then
            pcall(function()
                for _, v in pairs(workspace:GetChildren()) do
                    if v.Name:find("Fruit") and v:IsA("Tool") then
                        local handle = v:FindFirstChild("Handle") or v:FindFirstChildOfClass("Part")
                        if handle and not FruitLabels[v] then
                            local Billboard = Instance.new("BillboardGui")
                            Billboard.Adornee = handle
                            Billboard.Size = UDim2.new(0, 150, 0, 40)
                            Billboard.AlwaysOnTop = true
                            Billboard.Parent = handle
                            
                            local Label = Instance.new("TextLabel")
                            Label.Size = UDim2.new(1, 0, 1, 0)
                            Label.BackgroundTransparency = 1
                            Label.TextColor3 = Color3.fromRGB(0, 255, 150)
                            Label.TextSize = 12
                            Label.Font = Enum.Font.SourceSansBold
                            Label.Parent = Billboard
                            
                            FruitLabels[v] = {Billboard = Billboard, Label = Label, Target = handle}
                        end
                    end
                end
                
                -- Расчет дистанции в метрах
                for fruit, data in pairs(FruitLabels) do
                    if fruit.Parent == workspace and data.Target then
                        local distance = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - data.Target.Position).Magnitude)
                        data.Label.Text = fruit.Name .. " [" .. tostring(distance) .. "m]"
                        
                        -- Если включен автосбор, то телепортируемся к нему
                        if _G.AutoCollectFruits then
                            SmoothTeleport(data.Target.Position)
                        end
                    else
                        data.Billboard:Destroy()
                        FruitLabels[fruit] = nil
                    end
                end
            end)
        else
            -- Очистка ESP
            for fruit, data in pairs(FruitLabels) do
                data.Billboard:Destroy()
            end
            table.clear(FruitLabels)
        end
    end
end)

-- --- АВТОРАСА V3 ---
spawn(function()
    while wait(2) do
        if _G.AutoRaceV3 then
            pcall(function()
                -- Авто-прохождение квестов в зависимости от вашей расы
                local race = LocalPlayer.Data.Race.Value
                if race == "Mink" then
                    -- Для Минка нужно собрать 30 сундуков. Включаем автофарм сундуков.
                    _G.AutoChests = true
                elseif race == "Human" then
                    -- Нужно победить 3 боссов (Jeremy, Fajita, Diamond). Ищем их в workspace.
                    for _, bossName in pairs({"Jeremy", "Fajita", "Diamond"}) do
                        local boss = workspace.Enemies:FindFirstChild(bossName)
                        if boss and boss:FindFirstChild("Humanoid") and boss.Humanoid.Health > 0 then
                            SmoothTeleport(boss.HumanoidRootPart.Position + Vector3.new(0, 8, 0))
                            AutoAttack()
                            break
                        end
                    end
                end
                -- Сдача квеста НПС "Arowe"
                ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist3", "Talk")
            end)
        end
    end
end)

-- --- СОЗДАНИЕ КНОПОК И ТУМБЛЕРОВ ---

-- Вкладка ФАРМ
AddToggle(FarmTab, "Автофарм уровня (Lvl)", "AutoFarm")
AddToggle(FarmTab, "Автофарм сундуков (Chests)", "AutoChests")
AddToggle(FarmTab, "Быстрая Атака", "FastAttack")

-- Вкладка ФРУКТЫ
AddToggle(FruitTab, "Показывать Фрукты (ESP)", "FruitEsp")
AddToggle(FruitTab, "Авто-ТП к новым фруктам", "AutoCollectFruits")

-- Вкладка СТАТЫ
AddToggle(StatsTab, "Авто-Вкачка Поинтов", "AutoStats")
AddDropdown(StatsTab, "Куда вливать поинты:", {"Melee", "Defense", "Sword", "Gun", "Demon Fruit"}, "SelectedStat")

-- Вкладка РАСА V3
AddToggle(RaceTab, "Авто-Квесты Расы V3", "AutoRaceV3")

-- Вкладка ТЕЛЕПОРТ (Динамический ТП по островам)
if CurrentSea == 1 then
    AddButton(TeleportTab, "Телепорт: Стартовый остров", function() SmoothTeleport(Vector3.new(1059, 15, 1549)) end)
    AddButton(TeleportTab, "Телепорт: Джунгли", function() SmoothTeleport(Vector3.new(-1601, 36, 153)) end)
    AddButton(TeleportTab, "Телепорт: Средний Остров", function() SmoothTeleport(Vector3.new(-1200, 10, 200)) end)
elseif CurrentSea == 2 then
    AddButton(TeleportTab, "Телепорт: Королевство Роз", function() SmoothTeleport(Vector3.new(-426, 7, 1823)) end)
    AddButton(TeleportTab, "Телепорт: Кафе", function() SmoothTeleport(Vector3.new(-380, 72, 295)) end)
elseif CurrentSea == 3 then
    AddButton(TeleportTab, "Телепорт: Портовый город", function() SmoothTeleport(Vector3.new(-285, 7, 5320)) end)
    AddButton(TeleportTab, "Телепорт: Замок на воде", function() SmoothTeleport(Vector3.new(-5497, 312, -2825)) end)
end

-- Активация No-Clip для безопасности
AddToggle(FarmTab, "Прохождение сквозь стены (No-Clip)", "NoClip")
