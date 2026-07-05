--==========================================================================
--            ⚡ LXSCRIPT v7.0 - LAND OR DIE ⚡
--            ЛЁГКАЯ ВЕРСИЯ | ГАРАНТИРОВАННАЯ ЗАГРУЗКА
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
-- ЗАГРУЗКА БИБЛИОТЕКИ (С ПРОВЕРКОЙ)
--==========================================================================
local Library
local success, err = pcall(function()
    Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ccdushii/DASDASDASDASDA/refs/heads/main/AAAAA"))()
end)

if not success or not Library then
    -- Если библиотека не загрузилась, создаём своё меню
    Library = {
        Notify = function(data)
            print("📢 " .. (data.Title or "") .. ": " .. (data.Content or ""))
        end,
        CreateWindow = function()
            return {
                CreateTab = function()
                    return {
                        CreateToggle = function() return {} end,
                        CreateButton = function() return {} end,
                        CreateSlider = function() return {} end,
                        CreateLabel = function() return {} end,
                        CreateSeparator = function() return {} end,
                    }
                end
            }
        end
    }
    print("⚠️ Библиотека не загружена, использован упрощённый интерфейс")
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

local SpoofedGamepasses = {}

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
-- ГЕЙМПАССЫ (ВРЕМЕННЫЕ)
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
    
    if Library.Notify then
        Library:Notify("🎫 Геймпассы", "Активированы!", 3)
    end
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
    
    if Library.Notify then
        Library:Notify("🎫 Геймпассы", "Деактивированы!", 2)
    end
end

--==========================================================================
-- БАЙПАСС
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
    
    if Library.Notify then
        Library:Notify("🛡️ Байпасс", "Активирован!", 3)
    end
end

local function DisableBypass()
    Cfg.Bypass = false
    if Library.Notify then
        Library:Notify("🛡️ Байпасс", "Деактивирован!", 2)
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
    
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, 160, 0, 45)
    container.Position = UDim2.new(0.5, -80, 0.02, 0)
    container.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
    container.BackgroundTransparency = 0.1
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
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
    
    -- Открытие меню
    container.MouseButton1Click:Connect(function()
        local menu = game:GetService("CoreGui"):FindFirstChild("Library_Environment")
        if menu then
            menu.Enabled = not menu.Enabled
        else
            -- Если меню нет, создаём его
            print("⚠️ Меню не найдено, перезапустите скрипт")
        end
    end)
    
    return container
end

--==========================================================================
-- СОЗДАНИЕ МЕНЮ
--==========================================================================
local function CreateMenu()
    if not Library or not Library.CreateWindow then
        print("⚠️ Библиотека не загружена, меню не создано")
        return nil
    end
    
    local Window = Library:CreateWindow({
        Name = "⚡ LXSCRIPT v7.0",
        HideKey = Enum.KeyCode.None,
    })
    
    local FarmTab = Window:CreateTab("✈️ Самолёт")
    local ItemTab = Window:CreateTab("🔧 Предметы")
    local MoveTab = Window:CreateTab("🚀 Движение")
    local GamepassTab = Window:CreateTab("🎫 Геймпассы")
    local BypassTab = Window:CreateTab("🛡️ Байпасс")
    
    --==========================================================================
    -- ГЕЙМПАССЫ
    --==========================================================================
    GamepassTab:CreateToggle({
        Name = "🎫 Активировать все геймпассы",
        CurrentValue = false,
        Callback = function(v)
            if v then EnableGamepassSpoof() else DisableGamepassSpoof() end
        end
    })
    
    GamepassTab:CreateButton({
        Name = "🔍 Найти геймпассы",
        Callback = function()
            local passes = FindGamepasses()
            if #passes > 0 then
                if Library.Notify then
                    Library:Notify("🔍 Найдено", #passes .. " геймпассов", 3)
                end
                for _, pass in pairs(passes) do
                    print("Геймпасс: " .. pass.Name)
                end
            else
                if Library.Notify then
                    Library:Notify("🔍 Геймпассы", "Не найдены!", 2)
                end
            end
        end
    })
    
    --==========================================================================
    -- САМОЛЁТ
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
                if Library.Notify then
                    Library:Notify("🛫 Авто-фарм", "Активирован!", 3)
                end
            else
                if Library.Notify then
                    Library:Notify("🛫 Авто-фарм", "Остановлен!", 2)
                end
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
                if Library.Notify then
                    Library:Notify("📻 Починка радио", "Активирована!", 3)
                end
            else
                if Library.Notify then
                    Library:Notify("📻 Починка радио", "Остановлена!", 2)
                end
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
                if Library.Notify then
                    Library:Notify("🚽 Починка туалета", "Активирована!", 3)
                end
            else
                if Library.Notify then
                    Library:Notify("🚽 Починка туалета", "Остановлена!", 2)
                end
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
                if Library.Notify then
                    Library:Notify("🔒 Ремни", "Активированы!", 3)
                end
            else
                if Library.Notify then
                    Library:Notify("🔒 Ремни", "Остановлены!", 2)
                end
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
                if Library.Notify then
                    Library:Notify("⚡ ВСЁ СРАЗУ", "Активировано!", 3)
                end
            else
                if Library.Notify then
                    Library:Notify("⚡ ВСЁ СРАЗУ", "Остановлено!", 2)
                end
            end
        end
    })
    
    --==========================================================================
    -- ПРЕДМЕТЫ
    --==========================================================================
    ItemTab:CreateButton({
        Name = "⛽ Создать канистру",
        Callback = function()
            AddItemToInventory("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1), Enum.PartType.Cylinder)
            if Library.Notify then
                Library:Notify("⛽ Канистра", "Добавлена!", 2)
            end
        end
    })
    
    ItemTab:CreateButton({
        Name = "⛽ Создать БОЛЬШУЮ канистру",
        Callback = function()
            AddItemToInventory("BigFuelCan", BrickColor.new("Bright red"), Vector3.new(2, 4, 2), Enum.PartType.Cylinder)
            if Library.Notify then
                Library:Notify("⛽ Большая канистра", "Добавлена!", 2)
            end
        end
    })
    
    ItemTab:CreateButton({
        Name = "🔧 Создать гаечный ключ",
        Callback = function()
            AddItemToInventory("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5), Enum.PartType.Block)
            if Library.Notify then
                Library:Notify("🔧 Гаечный ключ", "Добавлен!", 2)
            end
        end
    })
    
    ItemTab:CreateButton({
        Name = "🏥 Создать аптечку",
        Callback = function()
            AddItemToInventory("Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8), Enum.PartType.Block)
            if Library.Notify then
                Library:Notify("🏥 Аптечка", "Добавлена!", 2)
            end
        end
    })
    
    ItemTab:CreateButton({
        Name = "📦 Создать ВСЕ предметы",
        Callback = function()
            AddItemToInventory("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1), Enum.PartType.Cylinder)
            task.wait(0.1)
            AddItemToInventory("BigFuelCan", BrickColor.new("Bright red"), Vector3.new(2, 4, 2), Enum.PartType.Cylinder)
            task.wait(0.1)
            AddItemToInventory("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5), Enum.PartType.Block)
            task.wait(0.1)
            AddItemToInventory("Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8), Enum.PartType.Block)
            if Library.Notify then
                Library:Notify("📦 Все предметы", "Добавлены!", 3)
            end
        end
    })
    
    --==========================================================================
    -- ДВИЖЕНИЕ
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
    
    MoveTab:CreateToggle({
        Name = "🕊️ Полёт (WASD + Space/Ctrl)",
        CurrentValue = false,
        Callback = function(v)
            if v then
                StartFly()
                if Library.Notify then
                    Library:Notify("🕊️ Полёт", "Активирован!", 2)
                end
            else
                StopFly()
                if Library.Notify then
                    Library:Notify("🕊️ Полёт", "Остановлен!", 2)
                end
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
    -- БАЙПАСС
    --==========================================================================
    BypassTab:CreateToggle({
        Name = "🛡️ Активировать Байпасс",
        CurrentValue = false,
        Callback = function(v)
            if v then EnableBypass() else DisableBypass() end
        end
    })
    
    BypassTab:CreateButton({
        Name = "🔒 Блокировка детекторов",
        Callback = function()
            local count = 0
            for _, v in pairs(game:GetDescendants()) do
                if v:IsA("ScreenGui") and (v.Name:lower():find("anti") or v.Name:lower():find("cheat")) then
                    v:Destroy()
                    count = count + 1
                end
                if v:IsA("Script") and v.Name:lower():find("anti") then
                    v.Disabled = true
                    count = count + 1
                end
            end
            if Library.Notify then
                Library:Notify("🔒 Блокировка", "Удалено " .. count .. " детекторов!", 3)
            end
        end
    })
    
    return Window
end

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
CreateNeonIsland()
CreateMenu()

print("✅ LXSCRIPT v7.0 ЗАГРУЖЕН!")
print("📌 Нажмите на ⚡LXscript⚡ в центре сверху")

-- Уведомление в консоль
wait(1)
print("⚡ Все функции активированы!")
print("🎫 Геймпассы доступны во вкладке 'Геймпассы'")
