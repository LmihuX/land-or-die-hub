--==========================================================================
--            ⚡ LXSCRIPT v4.0 - LAND OR DIE ⚡
--            Жёлтый стиль | Овальный островок
--            Нажмите на ⚡LXscript⚡ для открытия меню
--==========================================================================

if getgenv().LXScript then return end
getgenv().LXScript = true

--==========================================================================
-- ЗАГРУЗКА БИБЛИОТЕКИ
--==========================================================================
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
    AutoFarmMiles = false,
    AutoFixRadio = false,
    AutoFixToilet = false,
    AutoSeatbelts = false,
    AutoFixAll = false,
    Fly = false,
    FlySpeed = 100,
    Noclip = false,
    Speed = 16,
}

--==========================================================================
-- СОЗДАНИЕ ОВАЛЬНОГО ОСТРОВКА С НЕОНОВОЙ ПОДСВЕТКОЙ
--==========================================================================
local function CreateNeonIsland()
    -- Удаляем старый островок
    local oldIcon = LP.PlayerGui:FindFirstChild("LXIsland")
    if oldIcon then oldIcon:Destroy() end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LXIsland"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = LP:WaitForChild("PlayerGui")
    
    -- ОСНОВНОЙ ОВАЛЬНЫЙ КОНТЕЙНЕР
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, 160, 0, 60)
    container.Position = UDim2.new(0.02, 0, 0.15, 0)
    container.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
    container.BackgroundTransparency = 0.1
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.Parent = screenGui
    
    -- Скругление (овал)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0) -- Полный овал
    corner.Parent = container
    
    -- НЕОНОВАЯ ПОДСВЕТКА (внешняя)
    local glowFrame = Instance.new("Frame")
    glowFrame.Size = UDim2.new(1.1, 0, 1.3, 0)
    glowFrame.Position = UDim2.new(-0.05, 0, -0.15, 0)
    glowFrame.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    glowFrame.BackgroundTransparency = 0.7
    glowFrame.BorderSizePixel = 0
    glowFrame.Parent = container
    
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(1, 0)
    glowCorner.Parent = glowFrame
    
    -- Внутреннее свечение
    local innerGlow = Instance.new("Frame")
    innerGlow.Size = UDim2.new(0.95, 0, 0.85, 0)
    innerGlow.Position = UDim2.new(0.025, 0, 0.075, 0)
    innerGlow.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    innerGlow.BackgroundTransparency = 0.85
    innerGlow.BorderSizePixel = 0
    innerGlow.Parent = container
    
    local innerCorner = Instance.new("UICorner")
    innerCorner.CornerRadius = UDim.new(1, 0)
    innerCorner.Parent = innerGlow
    
    -- ТЕКСТ НА ОСТРОВКЕ
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "⚡LXscript⚡"
    label.TextColor3 = Color3.fromRGB(255, 215, 0)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.TextStrokeColor3 = Color3.fromRGB(255, 150, 0)
    label.TextStrokeTransparency = 0.3
    label.Parent = container
    
    -- АНИМАЦИЯ ПУЛЬСАЦИИ НЕОНА
    task.spawn(function()
        while true do
            TweenService:Create(glowFrame, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
                BackgroundTransparency = 0.5
            }):Play()
            TweenService:Create(innerGlow, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
                BackgroundTransparency = 0.75
            }):Play()
            task.wait(0.8)
            
            TweenService:Create(glowFrame, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
                BackgroundTransparency = 0.8
            }):Play()
            TweenService:Create(innerGlow, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
                BackgroundTransparency = 0.9
            }):Play()
            task.wait(0.8)
        end
    end)
    
    -- АНИМАЦИЯ ПРИ НАВЕДЕНИИ
    container.MouseEnter:Connect(function()
        TweenService:Create(container, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 180, 0, 70)
        }):Play()
        TweenService:Create(glowFrame, TweenInfo.new(0.3), {
            BackgroundTransparency = 0.3
        }):Play()
    end)
    
    container.MouseLeave:Connect(function()
        TweenService:Create(container, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 160, 0, 60)
        }):Play()
        TweenService:Create(glowFrame, TweenInfo.new(0.3), {
            BackgroundTransparency = 0.7
        }):Play()
    end)
    
    -- ПЕРЕТАСКИВАНИЕ
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    
    container.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = container.Position
        end
    end)
    
    container.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
            local delta = input.Position - dragStart
            local newX = startPos.X.Scale + (startPos.X.Offset + delta.X) / game:GetService("GuiService").ScreenSize.X
            local newY = startPos.Y.Scale + (startPos.Y.Offset + delta.Y) / game:GetService("GuiService").ScreenSize.Y
            container.Position = UDim2.new(
                math.clamp(newX, 0, 1 - 0.15),
                0,
                math.clamp(newY, 0, 1 - 0.15),
                0
            )
        end
    end)
    
    -- ОТКРЫТИЕ МЕНЮ
    container.MouseButton1Click:Connect(function()
        local menu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
        if menu then
            menu.Enabled = not menu.Enabled
            -- Вспышка при открытии
            if menu.Enabled then
                TweenService:Create(glowFrame, TweenInfo.new(0.2), {
                    BackgroundTransparency = 0.1
                }):Play()
                task.wait(0.2)
                TweenService:Create(glowFrame, TweenInfo.new(0.3), {
                    BackgroundTransparency = 0.7
                }):Play()
            end
        end
    end)
    
    return container
end

-- Создаём островок
CreateNeonIsland()

--==========================================================================
-- НАСТРОЙКА ИНТЕРФЕЙСА (ЖЁЛТЫЙ СТИЛЬ)
--==========================================================================
local function StyleMenuYellow()
    local menu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
    if not menu then return end
    
    -- Меняем все цвета на жёлтые оттенки
    for _, child in pairs(menu:GetDescendants()) do
        if child:IsA("Frame") then
            if child.BackgroundColor3 == Color3.fromRGB(20, 20, 30) then
                child.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
                child.BackgroundTransparency = 0.05
            end
            if child.BackgroundColor3 == Color3.fromRGB(40, 40, 60) then
                child.BackgroundColor3 = Color3.fromRGB(60, 50, 20)
                child.BackgroundTransparency = 0.1
            end
            if child.BackgroundColor3 == Color3.fromRGB(100, 100, 100) then
                child.BackgroundColor3 = Color3.fromRGB(200, 180, 50)
            end
        end
        
        if child:IsA("TextLabel") or child:IsA("TextButton") then
            if child.TextColor3 == Color3.fromRGB(255, 255, 255) then
                child.TextColor3 = Color3.fromRGB(255, 215, 0)
            end
            if child.TextColor3 == Color3.fromRGB(200, 200, 200) then
                child.TextColor3 = Color3.fromRGB(255, 200, 100)
            end
        end
        
        if child:IsA("TextButton") then
            if child.BackgroundColor3 == Color3.fromRGB(60, 60, 90) then
                child.BackgroundColor3 = Color3.fromRGB(200, 180, 50)
                child.TextColor3 = Color3.fromRGB(20, 15, 5)
            end
            if child.BackgroundColor3 == Color3.fromRGB(0, 120, 255) then
                child.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
                child.TextColor3 = Color3.fromRGB(20, 15, 5)
            end
        end
    end
    
    -- Меняем заголовок окна
    local titleFrame = menu:FindFirstChild("TitleFrame")
    if titleFrame then
        titleFrame.BackgroundColor3 = Color3.fromRGB(60, 50, 20)
        local title = titleFrame:FindFirstChild("Title")
        if title then
            title.TextColor3 = Color3.fromRGB(255, 215, 0)
        end
    end
end

--==========================================================================
-- ФУНКЦИИ ПОИСКА
--==========================================================================
local function FindPlane()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and (v.Name:lower():find("plane") or v.Name:lower():find("aircraft")) then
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
        if v:IsA("BasePart") and (v.Name:lower():find("seatbelt") or v.Name:lower():find("belt")) then
            return v
        end
    end
    return nil
end

--==========================================================================
-- ФУНКЦИЯ КЛИКА (БЕЗ КД)
--==========================================================================
local function ClickObject(obj)
    if not obj then return false end
    local clickDetector = obj:FindFirstChildWhichIsA("ClickDetector")
    if clickDetector then
        for i = 1, 3 do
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
-- ФУНКЦИЯ ДОБАВЛЕНИЯ ПРЕДМЕТОВ В ИНВЕНТАРЬ
--==========================================================================
local function AddItemToInventory(itemName, itemColor, itemSize, itemShape)
    local tool = Instance.new("Tool")
    tool.Name = itemName
    tool.RequiresHandle = true
    tool.CanBeDropped = true
    tool.Parent = LP.Backpack -- Сразу в инвентарь
    
    local handle = Instance.new("Part")
    handle.Size = itemSize or Vector3.new(1, 1, 1)
    handle.Shape = itemShape or Enum.PartType.Block
    handle.BrickColor = itemColor or BrickColor.new("Bright yellow")
    handle.Material = Enum.Material.SmoothPlastic
    handle.Parent = tool
    
    -- Привязываем к инструменту
    local weld = Instance.new("Weld")
    weld.Part0 = handle
    weld.Part1 = tool:FindFirstChild("Handle") or handle
    weld.C0 = CFrame.new(0, 0, 0)
    weld.Parent = handle
    
    -- Автоматически экипируем
    task.wait(0.1)
    if tool.Parent == LP.Backpack then
        tool.Parent = LP.Character
    end
    
    return tool
end

--==========================================================================
-- СОЗДАНИЕ МЕНЮ (ЖЁЛТЫЙ СТИЛЬ)
--==========================================================================
local Window = Library:CreateWindow({
    Name = "⚡ LXSCRIPT v4.0",
    HideKey = Enum.KeyCode.None,
})

-- Применяем жёлтый стиль
task.wait(0.5)
StyleMenuYellow()

-- Вкладки
local FarmTab = Window:CreateTab("✈️ Самолёт")
local ItemTab = Window:CreateTab("🔧 Предметы")
local MoveTab = Window:CreateTab("🚀 Движение")

--==========================================================================
-- ВКЛАДКА "САМОЛЁТ"
--==========================================================================

FarmTab:CreateToggle({
    Name = "🛫 Авто-фарм миль",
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
                            task.wait(0.2)
                            ClickObject(rootPart)
                        end
                    end
                    task.wait(0.5)
                end
            end)
            Library:Notify("🛫 Авто-фарм", "Активирован!", 3)
        else
            Library:Notify("🛫 Авто-фарм", "Остановлен!", 2)
        end
    end
})

FarmTab:CreateSeparator()

FarmTab:CreateToggle({
    Name = "📻 Починка радио (БЕЗ КД)",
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
                        ClickObject(radio)
                    end
                    task.wait(0.3)
                end
            end)
            Library:Notify("📻 Починка радио", "Активирована!", 3)
        else
            Library:Notify("📻 Починка радио", "Остановлена!", 2)
        end
    end
})

FarmTab:CreateToggle({
    Name = "🚽 Починка туалета (БЕЗ КД)",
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
            Library:Notify("🚽 Починка туалета", "Активирована!", 3)
        else
            Library:Notify("🚽 Починка туалета", "Остановлена!", 2)
        end
    end
})

FarmTab:CreateToggle({
    Name = "🔒 Ремни безопасности (БЕЗ КД)",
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
            Library:Notify("🔒 Ремни", "Активированы!", 3)
        else
            Library:Notify("🔒 Ремни", "Остановлены!", 2)
        end
    end
})

FarmTab:CreateSeparator()
FarmTab:CreateToggle({
    Name = "⚡ ВСЁ СРАЗУ (БЕЗ КД)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoFixAll = v
        if v then
            task.spawn(function()
                while Cfg.AutoFixAll do
                    local radio = FindRadio()
                    if radio then
                        TeleportTo(radio.Position + Vector3.new(0, 2, 0))
                        task.wait(0.05)
                        ClickObject(radio)
                    end
                    
                    local toilet = FindToilet()
                    if toilet then
                        TeleportTo(toilet.Position + Vector3.new(0, 2, 0))
                        task.wait(0.05)
                        ClickObject(toilet)
                    end
                    
                    local seatbelt = FindSeatbelts()
                    if seatbelt then
                        TeleportTo(seatbelt.Position + Vector3.new(0, 1, 0))
                        task.wait(0.05)
                        ClickObject(seatbelt)
                    end
                    
                    task.wait(0.2)
                end
            end)
            Library:Notify("⚡ ВСЁ СРАЗУ", "Активировано!", 3)
        else
            Library:Notify("⚡ ВСЁ СРАЗУ", "Остановлено!", 2)
        end
    end
})

--==========================================================================
-- ВКЛАДКА "ПРЕДМЕТЫ" (В ИНВЕНТАРЬ)
--==========================================================================

ItemTab:CreateLabel("🛠️ Создать предметы в инвентарь:")

-- Канистра
ItemTab:CreateButton({
    Name = "⛽ Создать канистру",
    Callback = function()
        AddItemToInventory("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1), Enum.PartType.Cylinder)
        Library:Notify("⛽ Канистра", "Добавлена в инвентарь!", 2)
    end
})

-- Большая канистра
ItemTab:CreateButton({
    Name = "⛽ Создать БОЛЬШУЮ канистру",
    Callback = function()
        AddItemToInventory("BigFuelCan", BrickColor.new("Bright red"), Vector3.new(2, 4, 2), Enum.PartType.Cylinder)
        Library:Notify("⛽ Большая канистра", "Добавлена в инвентарь!", 2)
    end
})

-- Гаечный ключ
ItemTab:CreateButton({
    Name = "🔧 Создать гаечный ключ",
    Callback = function()
        AddItemToInventory("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5), Enum.PartType.Block)
        Library:Notify("🔧 Гаечный ключ", "Добавлен в инвентарь!", 2)
    end
})

-- Аптечка
ItemTab:CreateButton({
    Name = "🏥 Создать аптечку",
    Callback = function()
        local tool = AddItemToInventory("Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8), Enum.PartType.Block)
        
        -- Добавляем крест на аптечку
        task.wait(0.1)
        local handle = tool:FindFirstChild("Handle")
        if handle then
            local cross1 = Instance.new("Part")
            cross1.Size = Vector3.new(0.8, 0.08, 0.08)
            cross1.BrickColor = BrickColor.new("White")
            cross1.Material = Enum.Material.SmoothPlastic
            cross1.Position = handle.Position + Vector3.new(0, 0.3, 0)
            cross1.Parent = tool
            
            local cross2 = Instance.new("Part")
            cross2.Size = Vector3.new(0.08, 0.25, 0.08)
            cross2.BrickColor = BrickColor.new("White")
            cross2.Material = Enum.Material.SmoothPlastic
            cross2.Position = handle.Position + Vector3.new(0, 0.3, 0)
            cross2.Parent = tool
            
            local weld1 = Instance.new("Weld")
            weld1.Part0 = cross1
            weld1.Part1 = handle
            weld1.C0 = CFrame.new(0, 0.3, 0)
            weld1.Parent = cross1
            
            local weld2 = Instance.new("Weld")
            weld2.Part0 = cross2
            weld2.Part1 = handle
            weld2.C0 = CFrame.new(0, 0.3, 0)
            weld2.Parent = cross2
        end
        
        Library:Notify("🏥 Аптечка", "Добавлена в инвентарь!", 2)
    end
})

ItemTab:CreateSeparator()
ItemTab:CreateButton({
    Name = "📦 Создать ВСЕ предметы",
    Callback = function()
        AddItemToInventory("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1), Enum.PartType.Cylinder)
        task.wait(0.1)
        AddItemToInventory("BigFuelCan", BrickColor.new("Bright red"), Vector3.new(2, 4, 2), Enum.PartType.Cylinder)
        task.wait(0.1)
        AddItemToInventory("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5), Enum.PartType.Block)
        task.wait(0.1)
        
        local tool = AddItemToInventory("Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8), Enum.PartType.Block)
        
        task.wait(0.1)
        local handle = tool:FindFirstChild("Handle")
        if handle then
            local cross1 = Instance.new("Part")
            cross1.Size = Vector3.new(0.8, 0.08, 0.08)
            cross1.BrickColor = BrickColor.new("White")
            cross1.Material = Enum.Material.SmoothPlastic
            cross1.Position = handle.Position + Vector3.new(0, 0.3, 0)
            cross1.Parent = tool
            
            local cross2 = Instance.new("Part")
            cross2.Size = Vector3.new(0.08, 0.25, 0.08)
            cross2.BrickColor = BrickColor.new("White")
            cross2.Material = Enum.Material.SmoothPlastic
            cross2.Position = handle.Position + Vector3.new(0, 0.3, 0)
            cross2.Parent = tool
            
            local weld1 = Instance.new("Weld")
            weld1.Part0 = cross1
            weld1.Part1 = handle
            weld1.C0 = CFrame.new(0, 0.3, 0)
            weld1.Parent = cross1
            
            local weld2 = Instance.new("Weld")
            weld2.Part0 = cross2
            weld2.Part1 = handle
            weld2.C0 = CFrame.new(0, 0.3, 0)
            weld2.Parent = cross2
        end
        
        Library:Notify("📦 Все предметы", "Добавлены в инвентарь!", 3)
    end
})

--==========================================================================
-- ВКЛАДКА "ДВИЖЕНИЕ"
--==========================================================================

-- ПОЛЁТ
local FlyEnabled = false
local FlySpeed = 100
local FlyConnection = nil

local function StartFly()
    local char = LP.Character
    if not char then return end
    
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    
    StopFly()
    
    hum.PlatformStand = true
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Name = "FlyVelocity"
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root
    
    local bodyGyro = Instance.new("BodyGyro")
    bodyGyro.Name = "FlyGyro"
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.P = 5e4
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root
    
    FlyEnabled = true
    
    FlyConnection = RunService.RenderStepped:Connect(function()
        if not FlyEnabled then return end
        
        local newRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not newRoot then return end
        
        local velocity = newRoot:FindFirstChild("FlyVelocity")
        local gyro = newRoot:FindFirstChild("FlyGyro")
        
        if not velocity or not gyro then return end
        
        local cam = workspace.CurrentCamera.CFrame
        local speed = FlySpeed
        local vel = Vector3.zero
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, speed, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, speed, 0) end
        
        velocity.Velocity = vel
        gyro.CFrame = cam
    end)
end

local function StopFly()
    FlyEnabled = false
    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end
    
    local char = LP.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            local bv = root:FindFirstChild("FlyVelocity")
            if bv then bv:Destroy() end
            local bg = root:FindFirstChild("FlyGyro")
            if bg then bg:Destroy() end
        end
        
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
end

MoveTab:CreateToggle({
    Name = "🕊️ Полёт (WASD + Space/Ctrl)",
    CurrentValue = false,
    Callback = function(v)
        if v then
            StartFly()
            Library:Notify("🕊️ Полёт", "Активирован!", 2)
        else
            StopFly()
            Library:Notify("🕊️ Полёт", "Остановлен!", 2)
        end
    end
})

MoveTab:CreateSlider({
    Name = "Скорость полёта",
    Range = {10, 500},
    Increment = 10,
    CurrentValue = 100,
    Callback = function(v) FlySpeed = v end
})

MoveTab:CreateSeparator()

MoveTab:CreateToggle({
    Name = "🚪 Noclip (сквозь стены)",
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
    if FlyEnabled then StartFly() end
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
Library:Notify("⚡ LXSCRIPT v4.0", "Нажмите на ⚡LXscript⚡", 5)
print("✅ LXSCRIPT v4.0 загружен!")
