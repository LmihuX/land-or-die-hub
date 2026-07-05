--==========================================================================
--            ⚡ LXSCRIPT v6.0 - LAND OR DIE ⚡
--            ВРЕМЕННЫЕ ГЕЙМПАССЫ | БАЙПАСС
--            Нажмите на ⚡LXscript⚡ для открытия меню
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
local VirtualUser = game:GetService("VirtualUser")
local MarketplaceService = game:GetService("MarketplaceService")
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
    Bypass = false,
    SpoofGamepasses = false,
}

local MenuVisible = false
local SpoofedGamepasses = {}

--==========================================================================
-- ВРЕМЕННЫЕ ГЕЙМПАССЫ (СПУФИНГ)
--==========================================================================

-- Функция для поиска всех геймпассов в игре
local function FindGamepasses()
    local passes = {}
    
    -- Ищем в ReplicatedStorage
    for _, v in pairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("pass") or v.Name:lower():find("gamepass") then
            table.insert(passes, {Name = v.Name, Id = v.Value, Object = v})
        end
        if v:IsA("BoolValue") and v.Name:lower():find("pass") or v.Name:lower():find("gamepass") then
            table.insert(passes, {Name = v.Name, Id = v.Value, Object = v})
        end
    end
    
    -- Ищем в Players
    for _, player in pairs(Players:GetPlayers()) do
        for _, v in pairs(player:GetDescendants()) do
            if v:IsA("NumberValue") and v.Name:lower():find("pass") or v.Name:lower():find("gamepass") then
                table.insert(passes, {Name = v.Name, Id = v.Value, Object = v})
            end
            if v:IsA("BoolValue") and v.Name:lower():find("pass") or v.Name:lower():find("gamepass") then
                table.insert(passes, {Name = v.Name, Id = v.Value, Object = v})
            end
        end
    end
    
    -- Ищем в Workspace
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("pass") or v.Name:lower():find("gamepass") then
            table.insert(passes, {Name = v.Name, Id = v.Value, Object = v})
        end
        if v:IsA("BoolValue") and v.Name:lower():find("pass") or v.Name:lower():find("gamepass") then
            table.insert(passes, {Name = v.Name, Id = v.Value, Object = v})
        end
    end
    
    return passes
end

-- Активация геймпассов на время сессии
local function EnableGamepassSpoof()
    Cfg.SpoofGamepasses = true
    SpoofedGamepasses = {}
    
    task.spawn(function()
        while Cfg.SpoofGamepasses do
            local passes = FindGamepasses()
            
            for _, pass in pairs(passes) do
                if pass.Object then
                    -- Сохраняем оригинальное значение
                    if not SpoofedGamepasses[pass.Name] then
                        SpoofedGamepasses[pass.Name] = {
                            Object = pass.Object,
                            OriginalValue = pass.Object.Value,
                            Type = pass.Object:IsA("NumberValue") and "Number" or "Bool"
                        }
                    end
                    
                    -- Устанавливаем значение как "куплено"
                    if pass.Object:IsA("NumberValue") then
                        pass.Object.Value = 1
                    elseif pass.Object:IsA("BoolValue") then
                        pass.Object.Value = true
                    end
                end
            end
            
            -- Также спуфим через MarketplaceService
            pcall(function()
                -- Подменяем функцию проверки владения
                local oldUserOwns = MarketplaceService.UserOwnsGamePassAsync
                MarketplaceService.UserOwnsGamePassAsync = function(player, passId)
                    -- Возвращаем true для всех геймпассов
                    return true
                end
            end)
            
            -- Подмена в PlayerGui
            local playerGui = LP:FindFirstChild("PlayerGui")
            if playerGui then
                for _, v in pairs(playerGui:GetDescendants()) do
                    if v:IsA("NumberValue") and v.Name:lower():find("pass") then
                        v.Value = 1
                    end
                    if v:IsA("BoolValue") and v.Name:lower():find("pass") then
                        v.Value = true
                    end
                end
            end
            
            task.wait(1)
        end
    end)
    
    Library:Notify("🎫 Геймпассы", "Все пропуски активированы!", 3)
end

-- Отключение спуфинга
local function DisableGamepassSpoof()
    Cfg.SpoofGamepasses = false
    
    -- Восстанавливаем оригинальные значения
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
    
    -- Восстанавливаем функцию MarketplaceService
    pcall(function()
        MarketplaceService.UserOwnsGamePassAsync = nil
    end)
    
    Library:Notify("🎫 Геймпассы", "Деактивированы!", 2)
end

--==========================================================================
-- БАЙПАСС (Защита)
--==========================================================================
local function EnableBypass()
    Cfg.Bypass = true
    
    task.spawn(function()
        while Cfg.Bypass do
            VirtualUser:Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(0.1)
            VirtualUser:Button2Up(Vector2.new(0, 0), Camera.CFrame)
            task.wait(10)
        end
    end)
    
    task.spawn(function()
        while Cfg.Bypass do
            for _, v in pairs(game:GetDescendants()) do
                if v:IsA("ScreenGui") and (v.Name:lower():find("anti") or v.Name:lower():find("cheat") or v.Name:lower():find("detect")) then
                    v.Enabled = false
                    v:Destroy()
                end
                if v:IsA("Script") and v.Name:lower():find("anti") then
                    v.Disabled = true
                end
            end
            task.wait(5)
        end
    end)
    
    Library:Notify("🛡️ Байпасс", "Активирован!", 3)
end

local function DisableBypass()
    Cfg.Bypass = false
    Library:Notify("🛡️ Байпасс", "Деактивирован!", 2)
end

--==========================================================================
-- СОЗДАНИЕ ОСТРОВКА (СВЕРХУ ПО ЦЕНТРУ)
--==========================================================================
local function CreateNeonIsland()
    local oldIcon = LP.PlayerGui:FindFirstChild("LXIsland")
    if oldIcon then oldIcon:Destroy() end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LXIsland"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = LP:WaitForChild("PlayerGui")
    
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, 180, 0, 50)
    container.Position = UDim2.new(0.5, -90, 0.02, 0)
    container.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
    container.BackgroundTransparency = 0.1
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = container
    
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
    
    -- Пульсация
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
    
    -- Наведение
    container.MouseEnter:Connect(function()
        TweenService:Create(container, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 200, 0, 60)
        }):Play()
        TweenService:Create(glowFrame, TweenInfo.new(0.3), {
            BackgroundTransparency = 0.3
        }):Play()
    end)
    
    container.MouseLeave:Connect(function()
        TweenService:Create(container, TweenInfo.new(0.3), {
            Size = UDim2.new(0, 180, 0, 50)
        }):Play()
        TweenService:Create(glowFrame, TweenInfo.new(0.3), {
            BackgroundTransparency = 0.7
        }):Play()
    end)
    
    -- Открытие меню
    container.MouseButton1Click:Connect(function()
        local menu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
        if menu then
            MenuVisible = not MenuVisible
            menu.Enabled = MenuVisible
            
            if MenuVisible then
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

--==========================================================================
-- СОЗДАНИЕ МЕНЮ
--==========================================================================
local function CreateMenu()
    local Window = Library:CreateWindow({
        Name = "⚡ LXSCRIPT v6.0",
        HideKey = Enum.KeyCode.None,
    })
    
    task.wait(0.3)
    StyleMenuYellow()
    
    local FarmTab = Window:CreateTab("✈️ Самолёт")
    local ItemTab = Window:CreateTab("🔧 Предметы")
    local MoveTab = Window:CreateTab("🚀 Движение")
    local GamepassTab = Window:CreateTab("🎫 Геймпассы")
    local BypassTab = Window:CreateTab("🛡️ Байпасс")
    
    --==========================================================================
    -- ВКЛАДКА "ГЕЙМПАССЫ"
    --==========================================================================
    
    GamepassTab:CreateLabel("🎫 АКТИВАЦИЯ ГЕЙМПАССОВ")
    GamepassTab:CreateLabel("Временно активирует все пропуски в игре")
    GamepassTab:CreateSeparator()
    
    GamepassTab:CreateToggle({
        Name = "🎫 Активировать все геймпассы",
        CurrentValue = false,
        Callback = function(v)
            if v then
                EnableGamepassSpoof()
            else
                DisableGamepassSpoof()
            end
        end
    })
    
    GamepassTab:CreateSeparator()
    
    GamepassTab:CreateButton({
        Name = "🔍 Найти геймпассы в игре",
        Callback = function()
            local passes = FindGamepasses()
            if #passes > 0 then
                Library:Notify("🔍 Найдено геймпассов", #passes .. " шт.", 3)
                for _, pass in pairs(passes) do
                    print("Геймпасс: " .. pass.Name .. " | Значение: " .. tostring(pass.Object.Value))
                end
            else
                Library:Notify("🔍 Геймпассы", "Не найдены!", 2)
            end
        end
    })
    
    GamepassTab:CreateButton({
        Name = "🔄 Обновить геймпассы",
        Callback = function()
            if Cfg.SpoofGamepasses then
                DisableGamepassSpoof()
                task.wait(0.5)
                EnableGamepassSpoof()
                Library:Notify("🔄 Геймпассы", "Обновлены!", 2)
            else
                Library:Notify("🔄 Геймпассы", "Сначала активируйте!", 2)
            end
        end
    })
    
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
    -- ВКЛАДКА "ПРЕДМЕТЫ"
    --==========================================================================
    
    ItemTab:CreateLabel("🛠️ Создать предметы в инвентарь:")
    
    ItemTab:CreateButton({
        Name = "⛽ Создать канистру",
        Callback = function()
            AddItemToInventory("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1), Enum.PartType.Cylinder)
            Library:Notify("⛽ Канистра", "Добавлена в инвентарь!", 2)
        end
    })
    
    ItemTab:CreateButton({
        Name = "⛽ Создать БОЛЬШУЮ канистру",
        Callback = function()
            AddItemToInventory("BigFuelCan", BrickColor.new("Bright red"), Vector3.new(2, 4, 2), Enum.PartType.Cylinder)
            Library:Notify("⛽ Большая канистра", "Добавлена в инвентарь!", 2)
        end
    })
    
    ItemTab:CreateButton({
        Name = "🔧 Создать гаечный ключ",
        Callback = function()
            AddItemToInventory("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5), Enum.PartType.Block)
            Library:Notify("🔧 Гаечный ключ", "Добавлен в инвентарь!", 2)
        end
    })
    
    ItemTab:CreateButton({
        Name = "🏥 Создать аптечку",
        Callback = function()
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
    
    LP.CharacterAdded:Connect(function()
        task.wait(1)
        if FlyEnabled then StartFly() end
    end)
    
    --==========================================================================
    -- ВКЛАДКА "БАЙПАСС"
    --==========================================================================
    
    BypassTab:CreateLabel("🛡️ ЗАЩИТА И БАЙПАСС")
    BypassTab:CreateSeparator()
    
    BypassTab:CreateToggle({
        Name = "🛡️ Активировать Байпасс",
        CurrentValue = false,
        Callback = function(v)
            if v then
                EnableBypass()
            else
                DisableBypass()
            end
        end
    })
    
    BypassTab:CreateSeparator()
    
    BypassTab:CreateButton({
        Name = "🔒 Блокировка детекторов",
        Callback = function()
            task.spawn(function()
                local count = 0
                for _, v in pairs(game:GetDescendants()) do
                    if v:IsA("ScreenGui") and (v.Name:lower():find("anti") or v.Name:lower():find("cheat") or v.Name:lower():find("detect")) then
                        v:Destroy()
                        count = count + 1
                    end
                    if v:IsA("Script") and v.Name:lower():find("anti") then
                        v.Disabled = true
                        count = count + 1
                    end
                end
                Library:Notify("🔒 Блокировка", "Удалено " .. count .. " детекторов!", 3)
            end)
        end
    })
    
    BypassTab:CreateButton({
        Name = "🧹 Очистка логов",
        Callback = function()
            game:GetService("LogService"):SetLoggingEnabled(false)
            Library:Notify("🧹 Очистка", "Логи отключены!", 2)
        end
    })
    
    return Window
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
-- ФУНКЦИЯ КЛИКА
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
-- ФУНКЦИЯ ДОБАВЛЕНИЯ ПРЕДМЕТОВ
--==========================================================================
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
-- СТИЛЬ МЕНЮ (ЖЁЛТЫЙ)
--==========================================================================
local function StyleMenuYellow()
    local menu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
    if not menu then return end
    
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
-- ЗАПУСК
--==========================================================================
CreateNeonIsland()
CreateMenu()
task.wait(0.5)
StyleMenuYellow()

Library:Notify("⚡ LXSCRIPT v6.0", "Геймпассы + Байпасс!", 5)
print("✅ LXSCRIPT v6.0 загружен!")
print("📌 Нажмите на ⚡LXscript⚡ для открытия меню")
