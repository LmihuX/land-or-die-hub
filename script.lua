--==========================================================================
--            ⚡ LXSCRIPT v2.0 - LAND OR DIE ⚡
--            Автор: LmihuX | Нажмите на иконку для меню
--            Плавающая кнопка в левом верхнем углу
--==========================================================================

if getgenv().LXScript then return end
getgenv().LXScript = true

--==========================================================================
-- ЗАГРУЗКА БИБЛИОТЕКИ
--==========================================================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ccdushii/DASDASDASDASDA/refs/heads/main/AAAAA"))()
if not Library then
    error("❌ Не удалось загрузить библиотеку!")
end

--==========================================================================
-- СЕРВИСЫ
--==========================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--==========================================================================
-- ПЕРЕМЕННЫЕ
--==========================================================================
local Cfg = {
    -- Авто-фарм миль
    AutoFarmMiles = false,
    -- Работа с самолётом (БЕЗ КД!)
    AutoFixRadio = false,
    AutoFixToilet = false,
    AutoSeatbelts = false,
    AutoFixAll = false,
    -- Движение
    Fly = false,
    FlySpeed = 100,
    Noclip = false,
    Speed = 16,
    -- Спавн предметов
    SpawnItems = false,
}

--==========================================================================
-- ФУНКЦИИ ДЛЯ ПОИСКА ОБЪЕКТОВ
--==========================================================================

local function FindPlane()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and (v.Name:lower():find("plane") or v.Name:lower():find("aircraft") or v.Name:lower():find("airplane")) then
            return v
        end
    end
    return nil
end

local function FindRadio()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("radio") or v.Name:lower():find("transmitter")) then
            return v
        end
    end
    return nil
end

local function FindToilet()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("toilet") or v.Name:lower():find("bathroom")) then
            return v
        end
    end
    return nil
end

local function FindSeatbelts()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("seatbelt") or v.Name:lower():find("belt") or v.Name:lower():find("seat")) then
            return v
        end
    end
    return nil
end

--==========================================================================
-- ФУНКЦИЯ ДЛЯ КЛИКА ПО ОБЪЕКТАМ (БЕЗ КД!)
--==========================================================================
local function ClickObject(obj)
    if not obj then return false end
    local clickDetector = obj:FindFirstChildWhichIsA("ClickDetector")
    if clickDetector then
        -- Многократный клик для гарантии (обход КД)
        for i = 1, 5 do
            fireclickdetector(clickDetector)
            task.wait(0.05)
        end
        return true
    end
    return false
end

--==========================================================================
-- ФУНКЦИЯ ТЕЛЕПОРТА
--==========================================================================
local function TeleportTo(pos)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(pos)
        return true
    end
    return false
end

--==========================================================================
-- СОЗДАНИЕ ПЛАВАЮЩЕЙ ИКОНКИ (ОСТРОВОК)
--==========================================================================
local function CreateFloatingIcon()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LXScriptIcon"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LP:WaitForChild("PlayerGui")
    
    -- Основная кнопка
    local iconButton = Instance.new("ImageButton")
    iconButton.Size = UDim2.new(0, 60, 0, 60)
    iconButton.Position = UDim2.new(0.02, 0, 0.1, 0)
    iconButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    iconButton.BackgroundTransparency = 0.2
    iconButton.BorderSizePixel = 0
    iconButton.Image = "rbxassetid://" .. (game:GetService("MarketplaceService"):GetProductInfo(6022824647).AssetId or "rbxassetid://6022824647")
    iconButton.ImageColor3 = Color3.fromRGB(255, 215, 0)
    -- Если картинка не загрузится, ставим текст
    iconButton.Parent = screenGui
    
    -- Свечение вокруг кнопки
    local glow = Instance.new("Frame")
    glow.Size = UDim2.new(1.3, 0, 1.3, 0)
    glow.Position = UDim2.new(-0.15, 0, -0.15, 0)
    glow.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    glow.BackgroundTransparency = 0.8
    glow.BorderSizePixel = 0
    glow.Parent = iconButton
    
    -- Текст на кнопке
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "⚡"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = iconButton
    
    -- Текст под кнопкой
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1.5, 0, 0, 20)
    textLabel.Position = UDim2.new(-0.25, 0, 1.1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = "LXscript"
    textLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
    textLabel.TextScaled = true
    textLabel.Font = Enum.Font.GothamBold
    textLabel.Parent = iconButton
    
    -- Анимация пульсации
    task.spawn(function()
        while true do
            TweenService:Create(glow, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                BackgroundTransparency = 0.6
            }):Play()
            task.wait(1)
            TweenService:Create(glow, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                BackgroundTransparency = 0.9
            }):Play()
            task.wait(1)
        end
    end)
    
    -- Анимация при наведении
    iconButton.MouseEnter:Connect(function()
        TweenService:Create(iconButton, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 70, 0, 70)
        }):Play()
    end)
    
    iconButton.MouseLeave:Connect(function()
        TweenService:Create(iconButton, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 60, 0, 60)
        }):Play()
    end)
    
    -- Перетаскивание иконки
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    
    iconButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = iconButton.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    iconButton.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            iconButton.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- Открытие меню при клике
    iconButton.MouseButton1Click:Connect(function()
        -- Показываем/скрываем меню
        local menu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
        if menu then
            menu.Enabled = not menu.Enabled
        end
    end)
    
    return iconButton
end

-- Создаём иконку
CreateFloatingIcon()

--==========================================================================
-- СОЗДАНИЕ ОСНОВНОГО GUI
--==========================================================================
local Window = Library:CreateWindow({
    Name = "⚡ LXSCRIPT v2.0",
    HideKey = Enum.KeyCode.None, -- Отключаем стандартную клавишу
})

local FarmTab = Window:CreateTab("✈️ Самолёт")
local ItemTab = Window:CreateTab("🔧 Предметы")
local MoveTab = Window:CreateTab("🚀 Движение")

--==========================================================================
-- ВКЛАДКА "САМОЛЁТ" (БЕЗ КД!)
--==========================================================================

-- 1. Авто-фарм миль
FarmTab:CreateToggle({
    Name = "🛫 Авто-фарм миль (полёт)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoFarmMiles = v
        if v then
            task.spawn(function()
                while Cfg.AutoFarmMiles do
                    local plane = FindPlane()
                    if plane then
                        local rootPart = plane:FindFirstChild("HumanoidRootPart") or plane:FindFirstChild("PrimaryPart")
                        if rootPart then
                            TeleportTo(rootPart.Position + Vector3.new(0, 3, 0))
                            task.wait(0.3)
                            
                            -- Многократные клики для гарантии
                            ClickObject(rootPart)
                            
                            -- Симуляция управления
                            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                            if hum then
                                hum:Move(Vector3.new(1, 0, 0), true)
                                task.wait(0.1)
                                hum:Move(Vector3.new(-1, 0, 0), true)
                                task.wait(0.1)
                                hum:Move(Vector3.new(0, 0, 1), true)
                                task.wait(0.1)
                                hum:Move(Vector3.new(0, 0, -1), true)
                            end
                        end
                    end
                    task.wait(0.5) -- Быстрое повторение
                end
            end)
            Library:Notify("🛫 Авто-фарм", "Активирован!", 3)
        else
            Library:Notify("🛫 Авто-фарм", "Остановлен!", 2)
        end
    end
})

FarmTab:CreateSeparator()

-- 2. Починка радио (БЕЗ КД!)
FarmTab:CreateToggle({
    Name = "📻 Починка радио (БЕЗ КД!)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoFixRadio = v
        if v then
            task.spawn(function()
                while Cfg.AutoFixRadio do
                    local radio = FindRadio()
                    if radio then
                        TeleportTo(radio.Position + Vector3.new(0, 2, 0))
                        task.wait(0.1)
                        ClickObject(radio) -- Многократный клик
                    end
                    task.wait(0.3) -- Минимальная задержка
                end
            end)
            Library:Notify("📻 Починка радио", "Активирована (без КД)!", 3)
        else
            Library:Notify("📻 Починка радио", "Остановлена!", 2)
        end
    end
})

-- 3. Починка туалета (БЕЗ КД!)
FarmTab:CreateToggle({
    Name = "🚽 Починка туалета (БЕЗ КД!)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoFixToilet = v
        if v then
            task.spawn(function()
                while Cfg.AutoFixToilet do
                    local toilet = FindToilet()
                    if toilet then
                        TeleportTo(toilet.Position + Vector3.new(0, 2, 0))
                        task.wait(0.1)
                        ClickObject(toilet)
                    end
                    task.wait(0.3)
                end
            end)
            Library:Notify("🚽 Починка туалета", "Активирована (без КД)!", 3)
        else
            Library:Notify("🚽 Починка туалета", "Остановлена!", 2)
        end
    end
})

-- 4. Ремни безопасности (БЕЗ КД!)
FarmTab:CreateToggle({
    Name = "🔒 Ремни безопасности (БЕЗ КД!)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoSeatbelts = v
        if v then
            task.spawn(function()
                while Cfg.AutoSeatbelts do
                    local seatbelt = FindSeatbelts()
                    if seatbelt then
                        TeleportTo(seatbelt.Position + Vector3.new(0, 1, 0))
                        task.wait(0.1)
                        ClickObject(seatbelt)
                    end
                    task.wait(0.3)
                end
            end)
            Library:Notify("🔒 Ремни", "Активированы (без КД)!", 3)
        else
            Library:Notify("🔒 Ремни", "Остановлены!", 2)
        end
    end
})

-- 5. ВСЁ СРАЗУ (БЕЗ КД!)
FarmTab:CreateSeparator()
FarmTab:CreateToggle({
    Name = "⚡ ВСЁ СРАЗУ (БЕЗ КД!)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoFixAll = v
        if v then
            task.spawn(function()
                while Cfg.AutoFixAll do
                    -- Радио
                    local radio = FindRadio()
                    if radio then
                        TeleportTo(radio.Position + Vector3.new(0, 2, 0))
                        task.wait(0.05)
                        ClickObject(radio)
                    end
                    
                    -- Туалет
                    local toilet = FindToilet()
                    if toilet then
                        TeleportTo(toilet.Position + Vector3.new(0, 2, 0))
                        task.wait(0.05)
                        ClickObject(toilet)
                    end
                    
                    -- Ремни
                    local seatbelt = FindSeatbelts()
                    if seatbelt then
                        TeleportTo(seatbelt.Position + Vector3.new(0, 1, 0))
                        task.wait(0.05)
                        ClickObject(seatbelt)
                    end
                    
                    task.wait(0.2) -- Минимальная задержка
                end
            end)
            Library:Notify("⚡ ВСЁ СРАЗУ", "Активировано (без КД)!", 3)
        else
            Library:Notify("⚡ ВСЁ СРАЗУ", "Остановлено!", 2)
        end
    end
})

--==========================================================================
-- КНОПКИ ТЕЛЕПОРТАЦИИ
--==========================================================================
FarmTab:CreateSeparator()
FarmTab:CreateLabel("📌 Телепортация:")

FarmTab:CreateButton({
    Name = "✈️ К самолёту",
    Callback = function()
        local plane = FindPlane()
        if plane then
            local root = plane:FindFirstChild("HumanoidRootPart") or plane:FindFirstChild("PrimaryPart")
            if root then TeleportTo(root.Position + Vector3.new(0, 5, 0)) end
            Library:Notify("✈️ Телепорт", "К самолёту!", 2)
        else
            Library:Notify("✈️ Ошибка", "Самолёт не найден!", 2)
        end
    end
})

FarmTab:CreateButton({
    Name = "📻 К радио",
    Callback = function()
        local radio = FindRadio()
        if radio then TeleportTo(radio.Position + Vector3.new(0, 3, 0)) end
    end
})

FarmTab:CreateButton({
    Name = "🚽 К туалету",
    Callback = function()
        local toilet = FindToilet()
        if toilet then TeleportTo(toilet.Position + Vector3.new(0, 3, 0)) end
    end
})

--==========================================================================
-- ВКЛАДКА "ПРЕДМЕТЫ"
--==========================================================================

ItemTab:CreateLabel("🛠️ Спавн предметов:")

-- Спавн канистры
ItemTab:CreateButton({
    Name = "⛽ Спавн канистры",
    Callback = function()
        local tool = Instance.new("Tool")
        tool.Name = "FuelCan"
        tool.RequiresHandle = true
        
        local handle = Instance.new("Part")
        handle.Size = Vector3.new(1, 2, 1)
        handle.Shape = Enum.PartType.Cylinder
        handle.BrickColor = BrickColor.new("Bright red")
        handle.Material = Enum.Material.SmoothPlastic
        handle.Parent = tool
        
        local weld = Instance.new("Weld")
        weld.Part0 = handle
        weld.Part1 = LP.Character:FindFirstChild("HumanoidRootPart")
        weld.C0 = CFrame.new(0, 2, 0)
        weld.Parent = handle
        
        tool.Parent = LP.Character
        Library:Notify("⛽ Канистра", "Создана!", 2)
    end
})

-- Спавн большой канистры
ItemTab:CreateButton({
    Name = "⛽ Спавн БОЛЬШОЙ канистры",
    Callback = function()
        local tool = Instance.new("Tool")
        tool.Name = "BigFuelCan"
        tool.RequiresHandle = true
        
        local handle = Instance.new("Part")
        handle.Size = Vector3.new(2, 4, 2)
        handle.Shape = Enum.PartType.Cylinder
        handle.BrickColor = BrickColor.new("Bright red")
        handle.Material = Enum.Material.SmoothPlastic
        handle.Parent = tool
        
        local weld = Instance.new("Weld")
        weld.Part0 = handle
        weld.Part1 = LP.Character:FindFirstChild("HumanoidRootPart")
        weld.C0 = CFrame.new(0, 2.5, 0)
        weld.Parent = handle
        
        tool.Parent = LP.Character
        Library:Notify("⛽ Большая канистра", "Создана!", 2)
    end
})

-- Спавн гаечного ключа
ItemTab:CreateButton({
    Name = "🔧 Спавн гаечного ключа",
    Callback = function()
        local tool = Instance.new("Tool")
        tool.Name = "Wrench"
        tool.RequiresHandle = true
        
        local handle = Instance.new("Part")
        handle.Size = Vector3.new(0.5, 1.5, 0.5)
        handle.BrickColor = BrickColor.new("Silver")
        handle.Material = Enum.Material.Metal
        handle.Parent = tool
        
        local weld = Instance.new("Weld")
        weld.Part0 = handle
        weld.Part1 = LP.Character:FindFirstChild("HumanoidRootPart")
        weld.C0 = CFrame.new(0, 1.5, 0)
        weld.Parent = handle
        
        tool.Parent = LP.Character
        Library:Notify("🔧 Гаечный ключ", "Создан!", 2)
    end
})

-- Спавн аптечки
ItemTab:CreateButton({
    Name = "🏥 Спавн аптечки",
    Callback = function()
        local tool = Instance.new("Tool")
        tool.Name = "Medkit"
        tool.RequiresHandle = true
        
        local handle = Instance.new("Part")
        handle.Size = Vector3.new(1, 0.5, 0.8)
        handle.BrickColor = BrickColor.new("Bright green")
        handle.Material = Enum.Material.SmoothPlastic
        handle.Parent = tool
        
        local cross = Instance.new("Part")
        cross.Size = Vector3.new(0.8, 0.1, 0.1)
        cross.BrickColor = BrickColor.new("White")
        cross.Material = Enum.Material.SmoothPlastic
        cross.Position = handle.Position + Vector3.new(0, 0.4, 0)
        cross.Parent = tool
        
        local cross2 = Instance.new("Part")
        cross2.Size = Vector3.new(0.1, 0.3, 0.1)
        cross2.BrickColor = BrickColor.new("White")
        cross2.Material = Enum.Material.SmoothPlastic
        cross2.Position = handle.Position + Vector3.new(0, 0.4, 0)
        cross2.Parent = tool
        
        local weld = Instance.new("Weld")
        weld.Part0 = handle
        weld.Part1 = LP.Character:FindFirstChild("HumanoidRootPart")
        weld.C0 = CFrame.new(0, 2, 0)
        weld.Parent = handle
        
        tool.Parent = LP.Character
        Library:Notify("🏥 Аптечка", "Создана!", 2)
    end
})

-- Спавн всех предметов
ItemTab:CreateButton({
    Name = "📦 Спавн всех предметов",
    Callback = function()
        local items = {
            {"Канистра", "FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1)},
            {"Большая канистра", "BigFuelCan", BrickColor.new("Bright red"), Vector3.new(2, 4, 2)},
            {"Гаечный ключ", "Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5)},
            {"Аптечка", "Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8)},
        }
        
        for i, item in pairs(items) do
            local tool = Instance.new("Tool")
            tool.Name = item[2]
            tool.RequiresHandle = true
            
            local handle = Instance.new("Part")
            handle.Size = item[4]
            handle.BrickColor = item[3]
            handle.Material = Enum.Material.SmoothPlastic
            handle.Parent = tool
            
            local weld = Instance.new("Weld")
            weld.Part0 = handle
            weld.Part1 = LP.Character:FindFirstChild("HumanoidRootPart")
            weld.C0 = CFrame.new(0, 2 + i, 0)
            weld.Parent = handle
            
            tool.Parent = LP.Character
        end
        
        Library:Notify("📦 Все предметы", "Созданы!", 2)
    end
})

--==========================================================================
-- ВКЛАДКА "ДВИЖЕНИЕ"
--==========================================================================

-- Полёт
local FlyBV, FlyBG, FlyConn

local function StartFly()
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    
    if not root or not hum then return end
    StopFly()
    
    hum.PlatformStand = true
    
    FlyBG = Instance.new("BodyGyro")
    FlyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    FlyBG.P = 5e4
    FlyBG.CFrame = root.CFrame
    FlyBG.Parent = root
    
    FlyBV = Instance.new("BodyVelocity")
    FlyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    FlyBV.Velocity = Vector3.zero
    FlyBV.Parent = root
    
    FlyConn = RunService.RenderStepped:Connect(function()
        if not Cfg.Fly then return end
        local cam = Camera.CFrame
        local spd = Cfg.FlySpeed
        local vel = Vector3.zero
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.LookVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.LookVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.RightVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.RightVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.yAxis * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.yAxis * spd end
        
        FlyBV.Velocity = vel
        FlyBG.CFrame = cam
    end)
end

local function StopFly()
    if FlyConn then FlyConn:Disconnect(); FlyConn = nil end
    if FlyBV then FlyBV:Destroy(); FlyBV = nil end
    if FlyBG then FlyBG:Destroy(); FlyBG = nil end
    
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then 
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end

MoveTab:CreateToggle({
    Name = "🕊️ Полёт (WASD + Space/Ctrl)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.Fly = v
        if v then StartFly() else StopFly() end
    end
})

MoveTab:CreateSlider({
    Name = "Скорость полёта",
    Range = {10, 500},
    Increment = 10,
    CurrentValue = 100,
    Callback = function(v) Cfg.FlySpeed = v end
})

MoveTab:CreateSeparator()

MoveTab:CreateToggle({
    Name = "🚪 Noclip (проход сквозь стены)",
    CurrentValue = false,
    Callback = function(v) Cfg.Noclip = v end
})

MoveTab:CreateSlider({
    Name = "🏃 Скорость ходьбы",
    Range = {16, 100},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        Cfg.Speed = v
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
})

-- Восстановление полёта
LP.CharacterAdded:Connect(function()
    task.wait(1)
    if Cfg.Fly then StartFly() end
end)

--==========================================================================
-- ФИЗИЧЕСКИЙ ЦИКЛ
--==========================================================================
RunService.Stepped:Connect(function()
    local char = LP.Character
    if not char then return end
    
    if Cfg.Noclip then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and Cfg.Speed ~= 16 then
        hum.WalkSpeed = Cfg.Speed
    end
end)

--==========================================================================
-- ЗАПУСК
--==========================================================================
Library:Notify("⚡ LXSCRIPT v2.0", "Нажмите на ⚡ в углу для меню!", 5)
print("✅ LXSCRIPT v2.0 загружен!")
print("📌 Нажмите на иконку ⚡ в левом верхнем углу")
