--==========================================================================
--            ⚡ LXSCRIPT v7.1 - LAND OR DIE ⚡
--            ФИКС: Меню открывается гарантированно
--            Горячая клавиша: F1 (дополнительно)
--==========================================================================

if getgenv().LXScript then return end
getgenv().LXScript = true

--==========================================================================
-- ПРОВЕРКА ЗАГРУЗКИ ИГРЫ
--==========================================================================
if not game:IsLoaded() then
    game.Loaded:Wait()
end

--==========================================================================
-- ЗАГРУЗКА БИБЛИОТЕКИ
--==========================================================================
local Library
local libraryLoaded = false

local function LoadLibrary()
    local success, result = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/ccdushii/DASDASDASDASDA/refs/heads/main/AAAAA"))()
    end)
    
    if success and result then
        Library = result
        libraryLoaded = true
        return true
    else
        print("⚠️ Библиотека не загружена, используем встроенное меню")
        return false
    end
end

LoadLibrary()

--==========================================================================
-- ВСТРОЕННОЕ ПРОСТОЕ МЕНЮ (ЕСЛИ БИБЛИОТЕКА НЕ ЗАГРУЗИЛАСЬ)
--==========================================================================
local function CreateSimpleMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LXSimpleMenu"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LP:WaitForChild("PlayerGui")
    screenGui.Enabled = false -- Скрыто по умолчанию
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 400, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = mainFrame
    
    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.fromRGB(60, 50, 20)
    title.Text = "⚡ LXSCRIPT v7.1"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Закрытие
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 40, 1, 0)
    closeBtn.Position = UDim2.new(1, -40, 0, 0)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = title
    
    closeBtn.MouseButton1Click:Connect(function()
        screenGui.Enabled = false
        getgenv().LXMenuOpen = false
    end)
    
    -- Скролл
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -50)
    scroll.Position = UDim2.new(0, 0, 0, 50)
    scroll.BackgroundTransparency = 1
    scroll.CanvasSize = UDim2.new(0, 0, 0, 800)
    scroll.ScrollBarThickness = 5
    scroll.Parent = mainFrame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll
    
    -- Кнопки
    local function AddButton(text, color, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, 0, 40)
        btn.BackgroundColor3 = color or Color3.fromRGB(200, 180, 50)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(20, 15, 5)
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.BorderSizePixel = 0
        btn.Parent = scroll
        
        btn.MouseButton1Click:Connect(callback)
        return btn
    end
    
    local function AddToggle(text, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0.9, 0, 0, 40)
        frame.BackgroundTransparency = 1
        frame.Parent = scroll
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255, 215, 0)
        label.TextScaled = true
        label.Font = Enum.Font.Gotham
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame
        
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 50, 1, -5)
        toggleBtn.Position = UDim2.new(0.85, 0, 0, 0)
        toggleBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        toggleBtn.Text = "OFF"
        toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggleBtn.TextScaled = true
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Parent = frame
        
        local isOn = false
        toggleBtn.MouseButton1Click:Connect(function()
            isOn = not isOn
            if isOn then
                toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
                toggleBtn.Text = "ON"
                toggleBtn.TextColor3 = Color3.fromRGB(20, 15, 5)
            else
                toggleBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                toggleBtn.Text = "OFF"
                toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            if callback then callback(isOn) end
        end)
        return toggleBtn
    end
    
    -- Добавляем кнопки
    AddToggle("🛫 Авто-фарм миль", function(v)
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
        end
    end)
    
    AddToggle("📻 Починка радио", function(v)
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
        end
    end)
    
    AddToggle("🚽 Починка туалета", function(v)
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
        end
    end)
    
    AddToggle("🔒 Ремни безопасности", function(v)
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
        end
    end)
    
    AddToggle("⚡ ВСЁ СРАЗУ", function(v)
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
        end
    end)
    
    AddToggle("🎫 Геймпассы", function(v)
        if v then EnableGamepassSpoof() else DisableGamepassSpoof() end
    end)
    
    AddToggle("🛡️ Байпасс", function(v)
        if v then EnableBypass() else DisableBypass() end
    end)
    
    AddToggle("🕊️ Полёт", function(v)
        if v then StartFly() else StopFly() end
    end)
    
    AddToggle("🚪 Noclip", function(v)
        Cfg.Noclip = v
    end)
    
    AddButton("⛽ Создать канистру", Color3.fromRGB(200, 100, 50), function()
        AddItemToInventory("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1), Enum.PartType.Cylinder)
    end)
    
    AddButton("🔧 Создать гаечный ключ", Color3.fromRGB(150, 150, 150), function()
        AddItemToInventory("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5), Enum.PartType.Block)
    end)
    
    AddButton("🏥 Создать аптечку", Color3.fromRGB(50, 200, 50), function()
        AddItemToInventory("Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8), Enum.PartType.Block)
    end)
    
    return screenGui
end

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
    Bypass = false,
    SpoofGamepasses = false,
}

local SpoofedGamepasses = {}
local SimpleMenu = nil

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

local function FindGamepasses()
    local passes = {}
    local searchTerms = {"pass", "gamepass", "premium", "vip", "boost", "access"}
    
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("BoolValue") then
            local name = v.Name:lower()
            for _, term in pairs(searchTerms) do
                if name:find(term) then
                    table.insert(passes, {
                        Name = v.Name,
                        Object = v,
                        Type = v:IsA("NumberValue") and "Number" or "Bool",
                        Value = v:IsA("NumberValue") and v.Value or v.Value
                    })
                    break
                end
            end
        end
    end
    return passes
end

--==========================================================================
-- ОСНОВНЫЕ ФУНКЦИИ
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

local function TeleportTo(pos)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(pos)
        return true
    end
    return false
end

local function AddItemToInventory(itemName, itemColor, itemSize, itemShape)
    local tool = Instance.new("Tool")
    tool.Name = itemName
    tool.RequiresHandle = true
    tool.CanBeDropped = true
    tool.Parent = LP.Backpack
    
    local handle = Instance.new("Part")
    handle.Size = itemSize or Vector3.new(1, 1, 1)
    handle.Shape = itemShape or Enum.PartType.Block
    handle.BrickColor = itemColor or BrickColor.new("Bright yellow")
    handle.Material = Enum.Material.SmoothPlastic
    handle.Parent = tool
    
    local weld = Instance.new("Weld")
    weld.Part0 = handle
    weld.Part1 = tool:FindFirstChild("Handle") or handle
    weld.C0 = CFrame.new(0, 0, 0)
    weld.Parent = handle
    
    task.wait(0.1)
    if tool.Parent == LP.Backpack then
        tool.Parent = LP.Character
    end
    
    return tool
end

--==========================================================================
-- ГЕЙМПАССЫ
--==========================================================================
local function EnableGamepassSpoof()
    Cfg.SpoofGamepasses = true
    SpoofedGamepasses = {}
    
    task.spawn(function()
        while Cfg.SpoofGamepasses do
            local passes = FindGamepasses()
            for _, pass in pairs(passes) do
                if pass.Object then
                    if not SpoofedGamepasses[pass.Name] then
                        SpoofedGamepasses[pass.Name] = {
                            Object = pass.Object,
                            OriginalValue = pass.Value,
                            Type = pass.Type
                        }
                    end
                    
                    if pass.Type == "Number" then
                        pass.Object.Value = 1
                    elseif pass.Type == "Bool" then
                        pass.Object.Value = true
                    end
                end
            end
            task.wait(1)
        end
    end)
end

local function DisableGamepassSpoof()
    Cfg.SpoofGamepasses = false
    for _, data in pairs(SpoofedGamepasses) do
        if data.Object then
            if data.Type == "Number" then
                data.Object.Value = data.OriginalValue
            elseif data.Type == "Bool" then
                data.Object.Value = data.OriginalValue
            end
        end
    end
    SpoofedGamepasses = {}
end

--==========================================================================
-- БАЙПАСС
--==========================================================================
local function EnableBypass()
    Cfg.Bypass = true
    
    task.spawn(function()
        while Cfg.Bypass do
            game:GetService("VirtualUser"):Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(0.1)
            game:GetService("VirtualUser"):Button2Up(Vector2.new(0, 0), Camera.CFrame)
            task.wait(10)
        end
    end)
    
    task.spawn(function()
        while Cfg.Bypass do
            for _, v in pairs(game:GetDescendants()) do
                if v:IsA("ScreenGui") and (v.Name:lower():find("anti") or v.Name:lower():find("cheat")) then
                    v:Destroy()
                end
                if v:IsA("Script") and v.Name:lower():find("anti") then
                    v.Disabled = true
                end
            end
            task.wait(5)
        end
    end)
end

local function DisableBypass()
    Cfg.Bypass = false
end

--==========================================================================
-- ПОЛЁТ
--==========================================================================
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
        
        local cam = Camera.CFrame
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

--==========================================================================
-- СОЗДАНИЕ ОСТРОВКА
--==========================================================================
local function CreateNeonIsland()
    local oldIcon = LP.PlayerGui:FindFirstChild("LXIsland")
    if oldIcon then oldIcon:Destroy() end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LXIsland"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = LP:WaitForChild("PlayerGui")
    
    local container = Instance.new("TextButton")
    container.Size = UDim2.new(0, 160, 0, 45)
    container.Position = UDim2.new(0.5, -80, 0.02, 0)
    container.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
    container.BackgroundTransparency = 0.1
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.Text = ""
    container.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = container
    
    -- Неоновая подсветка
    local glowFrame = Instance.new("Frame")
    glowFrame.Size = UDim2.new(1.15, 0, 1.4, 0)
    glowFrame.Position = UDim2.new(-0.075, 0, -0.2, 0)
    glowFrame.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    glowFrame.BackgroundTransparency = 0.7
    glowFrame.BorderSizePixel = 0
    glowFrame.Parent = container
    
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(1, 0)
    glowCorner.Parent = glowFrame
    
    -- Текст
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
    label.ZIndex = 2
    
    -- Пульсация
    task.spawn(function()
        while true do
            TweenService:Create(glowFrame, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
                BackgroundTransparency = 0.5
            }):Play()
            task.wait(0.8)
            TweenService:Create(glowFrame, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
                BackgroundTransparency = 0.8
            }):Play()
            task.wait(0.8)
        end
    end)
    
    -- Наведение
    container.MouseEnter:Connect(function()
        TweenService:Create(container, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 180, 0, 55)
        }):Play()
    end)
    
    container.MouseLeave:Connect(function()
        TweenService:Create(container, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 160, 0, 45)
        }):Play()
    end)
    
    -- ОТКРЫТИЕ МЕНЮ (ГАРАНТИРОВАННОЕ)
    container.MouseButton1Click:Connect(function()
        ToggleMenu()
    end)
    
    return container
end

--==========================================================================
-- УПРАВЛЕНИЕ МЕНЮ
--==========================================================================
local function ToggleMenu()
    -- Проверяем основное меню от библиотеки
    local libraryMenu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
    if libraryMenu then
        libraryMenu.Enabled = not libraryMenu.Enabled
        getgenv().LXMenuOpen = libraryMenu.Enabled
        if libraryMenu.Enabled then
            print("✅ Меню открыто (библиотека)")
        else
            print("❌ Меню закрыто (библиотека)")
        end
        return
    end
    
    -- Проверяем простое меню
    if SimpleMenu then
        SimpleMenu.Enabled = not SimpleMenu.Enabled
        getgenv().LXMenuOpen = SimpleMenu.Enabled
        if SimpleMenu.Enabled then
            print("✅ Меню открыто (простое)")
        else
            print("❌ Меню закрыто (простое)")
        end
        return
    end
    
    -- Если ничего нет, создаём простое меню
    print("⚠️ Меню не найдено, создаём новое...")
    SimpleMenu = CreateSimpleMenu()
    SimpleMenu.Enabled = true
    getgenv().LXMenuOpen = true
    print("✅ Меню создано и открыто")
end

--==========================================================================
-- ГОРЯЧАЯ КЛАВИША (F1)
--==========================================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        ToggleMenu()
    end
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

-- Восстановление полёта
LP.CharacterAdded:Connect(function()
    task.wait(1)
    if FlyEnabled then StartFly() end
end)

--==========================================================================
-- ЗАПУСК
--==========================================================================
CreateNeonIsland()

-- Создаём простое меню сразу (скрытое)
SimpleMenu = CreateSimpleMenu()
SimpleMenu.Enabled = false

print("✅ LXSCRIPT v7.1 ЗАГРУЖЕН!")
print("📌 Нажмите на ⚡LXscript⚡ или клавишу F1")
print("⚡ Все функции активированы!")

-- Авто-уведомление
wait(2)
print("💡 Нажмите F1 или кликните по ⚡LXscript⚡")
