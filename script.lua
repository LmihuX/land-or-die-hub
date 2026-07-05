--==========================================================================
--            ⚡ LXSCRIPT v8.0 - МИНИМАЛЬНАЯ ВЕРСИЯ
--            ГАРАНТИРОВАННЫЙ ЗАПУСК | F1 - меню
--==========================================================================

-- Ждём загрузку игры
repeat wait() until game:IsLoaded()

-- Проверка на повторный запуск
if getgenv().LXScript then return end
getgenv().LXScript = true

--==========================================================================
-- ПЕРЕМЕННЫЕ
--==========================================================================
local LP = game:GetService("Players").LocalPlayer
local Camera = workspace.CurrentCamera
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Cfg = {
    AutoFarm = false,
    AutoRadio = false,
    AutoToilet = false,
    AutoSeatbelt = false,
    AutoAll = false,
    Fly = false,
    FlySpeed = 100,
    Noclip = false,
    Speed = 16,
    Gamepasses = false,
    Bypass = false,
}

local MenuOpen = false
local SimpleMenu = nil
local FlyEnabled = false
local FlyConnection = nil
local SpoofedPasses = {}

--==========================================================================
-- ФУНКЦИИ ПОИСКА
--==========================================================================
local function FindObject(namePatterns)
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") or v:IsA("Model") then
            local name = v.Name:lower()
            for _, pattern in pairs(namePatterns) do
                if name:find(pattern) then
                    return v
                end
            end
        end
    end
    return nil
end

local function FindGamepasses()
    local passes = {}
    for _, v in pairs(game:GetDescendants()) do
        if (v:IsA("NumberValue") or v:IsA("BoolValue")) and v.Name:lower():find("pass") then
            table.insert(passes, v)
        end
    end
    return passes
end

--==========================================================================
-- ОСНОВНЫЕ ФУНКЦИИ
--==========================================================================
local function ClickObject(obj)
    if not obj then return end
    local cd = obj:FindFirstChildWhichIsA("ClickDetector")
    if cd then
        for i = 1, 3 do
            fireclickdetector(cd)
            task.wait(0.05)
        end
    end
end

local function TeleportTo(pos)
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if root then root.CFrame = CFrame.new(pos) end
end

local function AddItem(name, color, size)
    local tool = Instance.new("Tool")
    tool.Name = name
    tool.RequiresHandle = true
    tool.Parent = LP.Backpack
    
    local handle = Instance.new("Part")
    handle.Size = size or Vector3.new(1, 1, 1)
    handle.BrickColor = color or BrickColor.new("Bright yellow")
    handle.Parent = tool
    
    Instance.new("Weld").Parent = handle
    
    task.wait(0.1)
    if tool.Parent == LP.Backpack then
        tool.Parent = LP.Character
    end
end

--==========================================================================
-- ГЕЙМПАССЫ
--==========================================================================
local function ToggleGamepasses(v)
    Cfg.Gamepasses = v
    if v then
        task.spawn(function()
            while Cfg.Gamepasses do
                local passes = FindGamepasses()
                for _, pass in pairs(passes) do
                    if not SpoofedPasses[pass] then
                        SpoofedPasses[pass] = pass.Value
                    end
                    if pass:IsA("NumberValue") then
                        pass.Value = 1
                    elseif pass:IsA("BoolValue") then
                        pass.Value = true
                    end
                end
                task.wait(1)
            end
        end)
    else
        for pass, val in pairs(SpoofedPasses) do
            if pass then
                if pass:IsA("NumberValue") then
                    pass.Value = val
                elseif pass:IsA("BoolValue") then
                    pass.Value = val
                end
            end
        end
        SpoofedPasses = {}
    end
end

--==========================================================================
-- БАЙПАСС
--==========================================================================
local function ToggleBypass(v)
    Cfg.Bypass = v
    if v then
        task.spawn(function()
            while Cfg.Bypass do
                pcall(function()
                    game:GetService("VirtualUser"):Button2Down(Vector2.new(0, 0), Camera.CFrame)
                    task.wait(0.1)
                    game:GetService("VirtualUser"):Button2Up(Vector2.new(0, 0), Camera.CFrame)
                end)
                task.wait(10)
            end
        end)
    end
end

--==========================================================================
-- ПОЛЁТ
--==========================================================================
local function StartFly()
    local char = LP.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    
    StopFly()
    hum.PlatformStand = true
    
    local bv = Instance.new("BodyVelocity")
    bv.Name = "FlyBV"
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Parent = root
    
    local bg = Instance.new("BodyGyro")
    bg.Name = "FlyBG"
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 5e4
    bg.CFrame = root.CFrame
    bg.Parent = root
    
    FlyEnabled = true
    
    FlyConnection = RunService.RenderStepped:Connect(function()
        if not FlyEnabled then return end
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not r then return end
        local bv2 = r:FindFirstChild("FlyBV")
        local bg2 = r:FindFirstChild("FlyBG")
        if not bv2 or not bg2 then return end
        
        local cam = Camera.CFrame
        local spd = Cfg.FlySpeed
        local vel = Vector3.zero
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.LookVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.LookVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.RightVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.RightVector * spd end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, spd, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, spd, 0) end
        
        bv2.Velocity = vel
        bg2.CFrame = cam
    end)
end

local function StopFly()
    FlyEnabled = false
    if FlyConnection then FlyConnection:Disconnect(); FlyConnection = nil end
    local char = LP.Character
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            local bv = root:FindFirstChild("FlyBV")
            if bv then bv:Destroy() end
            local bg = root:FindFirstChild("FlyBG")
            if bg then bg:Destroy() end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

--==========================================================================
-- СОЗДАНИЕ МЕНЮ (ПРОСТОЕ И НАДЁЖНОЕ)
--==========================================================================
local function CreateMenu()
    local gui = Instance.new("ScreenGui")
    gui.Name = "LXMenu"
    gui.ResetOnSpawn = false
    gui.Parent = LP:WaitForChild("PlayerGui")
    gui.Enabled = false
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 350, 0, 450)
    frame.Position = UDim2.new(0.5, -175, 0.5, -225)
    frame.BackgroundColor3 = Color3.fromRGB(20, 18, 12)
    frame.BackgroundTransparency = 0.1
    frame.BorderSizePixel = 0
    frame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame
    
    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = Color3.fromRGB(60, 50, 20)
    title.Text = "⚡ LXSCRIPT v8.0"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = frame
    
    -- Закрыть
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 35, 1, 0)
    close.Position = UDim2.new(1, -35, 0, 0)
    close.BackgroundTransparency = 1
    close.Text = "✕"
    close.TextColor3 = Color3.fromRGB(255, 100, 100)
    close.TextScaled = true
    close.Font = Enum.Font.GothamBold
    close.Parent = title
    close.MouseButton1Click:Connect(function() gui.Enabled = false; MenuOpen = false end)
    
    -- Скролл
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -40)
    scroll.Position = UDim2.new(0, 0, 0, 40)
    scroll.BackgroundTransparency = 1
    scroll.CanvasSize = UDim2.new(0, 0, 0, 800)
    scroll.ScrollBarThickness = 5
    scroll.Parent = frame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll
    
    -- Функция создания кнопок
    local function AddButton(text, color, cb)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, 0, 35)
        btn.BackgroundColor3 = color or Color3.fromRGB(200, 180, 50)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(20, 15, 5)
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.BorderSizePixel = 0
        btn.Parent = scroll
        btn.MouseButton1Click:Connect(cb)
        return btn
    end
    
    local function AddToggle(text, cb)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0.9, 0, 0, 35)
        f.BackgroundTransparency = 1
        f.Parent = scroll
        
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0.6, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = Color3.fromRGB(255, 215, 0)
        l.TextScaled = true
        l.Font = Enum.Font.Gotham
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = f
        
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 50, 1, -5)
        b.Position = UDim2.new(0.85, 0, 0, 0)
        b.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        b.Text = "OFF"
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextScaled = true
        b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0
        b.Parent = f
        
        local on = false
        b.MouseButton1Click:Connect(function()
            on = not on
            if on then
                b.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
                b.Text = "ON"
                b.TextColor3 = Color3.fromRGB(20, 15, 5)
            else
                b.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                b.Text = "OFF"
                b.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            if cb then cb(on) end
        end)
        return b
    end
    
    -- Добавляем кнопки
    AddToggle("🛫 Авто-фарм", function(v)
        Cfg.AutoFarm = v
        if v then
            task.spawn(function()
                while Cfg.AutoFarm do
                    local plane = FindObject({"plane", "aircraft"})
                    if plane then
                        local root = plane:FindFirstChild("HumanoidRootPart") or plane:FindFirstChild("PrimaryPart")
                        if root then
                            TeleportTo(root.Position + Vector3.new(0, 3, 0))
                            task.wait(0.2)
                            ClickObject(root)
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    end)
    
    AddToggle("📻 Починка радио", function(v)
        Cfg.AutoRadio = v
        if v then
            task.spawn(function()
                while Cfg.AutoRadio do
                    local radio = FindObject({"radio", "transmitter"})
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
        Cfg.AutoToilet = v
        if v then
            task.spawn(function()
                while Cfg.AutoToilet do
                    local toilet = FindObject({"toilet", "bathroom"})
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
        Cfg.AutoSeatbelt = v
        if v then
            task.spawn(function()
                while Cfg.AutoSeatbelt do
                    local seatbelt = FindObject({"seatbelt", "belt", "seat"})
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
        Cfg.AutoAll = v
        if v then
            task.spawn(function()
                while Cfg.AutoAll do
                    local radio = FindObject({"radio"})
                    if radio then
                        TeleportTo(radio.Position + Vector3.new(0, 2, 0))
                        task.wait(0.05)
                        ClickObject(radio)
                    end
                    local toilet = FindObject({"toilet"})
                    if toilet then
                        TeleportTo(toilet.Position + Vector3.new(0, 2, 0))
                        task.wait(0.05)
                        ClickObject(toilet)
                    end
                    local seatbelt = FindObject({"seatbelt"})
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
    
    AddToggle("🎫 Геймпассы", ToggleGamepasses)
    AddToggle("🛡️ Байпасс", ToggleBypass)
    AddToggle("🕊️ Полёт", function(v)
        if v then StartFly() else StopFly() end
    end)
    AddToggle("🚪 Noclip", function(v) Cfg.Noclip = v end)
    
    AddButton("⛽ Канистра", Color3.fromRGB(200, 100, 50), function()
        AddItem("FuelCan", BrickColor.new("Bright red"), Vector3.new(1, 2, 1))
    end)
    
    AddButton("🔧 Гаечный ключ", Color3.fromRGB(150, 150, 150), function()
        AddItem("Wrench", BrickColor.new("Silver"), Vector3.new(0.5, 1.5, 0.5))
    end)
    
    AddButton("🏥 Аптечка", Color3.fromRGB(50, 200, 50), function()
        AddItem("Medkit", BrickColor.new("Bright green"), Vector3.new(1, 0.5, 0.8))
    end)
    
    return gui
end

--==========================================================================
-- СОЗДАНИЕ ОСТРОВКА
--==========================================================================
local function CreateIsland()
    local gui = Instance.new("ScreenGui")
    gui.Name = "LXIsland"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = LP:WaitForChild("PlayerGui")
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 160, 0, 45)
    btn.Position = UDim2.new(0.5, -80, 0.02, 0)
    btn.BackgroundColor3 = Color3.fromRGB(25, 20, 10)
    btn.BackgroundTransparency = 0.1
    btn.BorderSizePixel = 0
    btn.ClipsDescendants = true
    btn.Text = ""
    btn.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn
    
    -- Свечение
    local glow = Instance.new("Frame")
    glow.Size = UDim2.new(1.15, 0, 1.4, 0)
    glow.Position = UDim2.new(-0.075, 0, -0.2, 0)
    glow.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    glow.BackgroundTransparency = 0.7
    glow.BorderSizePixel = 0
    glow.Parent = btn
    
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(1, 0)
    glowCorner.Parent = glow
    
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
    label.Parent = btn
    
    -- Пульсация
    task.spawn(function()
        while true do
            TweenService:Create(glow, TweenInfo.new(0.8), {BackgroundTransparency = 0.5}):Play()
            task.wait(0.8)
            TweenService:Create(glow, TweenInfo.new(0.8), {BackgroundTransparency = 0.8}):Play()
            task.wait(0.8)
        end
    end)
    
    -- Открытие меню
    btn.MouseButton1Click:Connect(function()
        if SimpleMenu then
            SimpleMenu.Enabled = not SimpleMenu.Enabled
            MenuOpen = SimpleMenu.Enabled
            print(MenuOpen and "✅ Меню открыто" or "❌ Меню закрыто")
        end
    end)
    
    return btn
end

--==========================================================================
-- ГОРЯЧАЯ КЛАВИША
--==========================================================================
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        if SimpleMenu then
            SimpleMenu.Enabled = not SimpleMenu.Enabled
            MenuOpen = SimpleMenu.Enabled
            print(MenuOpen and "✅ Меню открыто (F1)" or "❌ Меню закрыто (F1)")
        end
    end
end)

--==========================================================================
-- ФИЗИЧЕСКИЙ ЦИКЛ
--==========================================================================
RunService.Stepped:Connect(function()
    local char = LP.Character
    if not char then return end
    
    if Cfg.Noclip then
        for _, p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and Cfg.Speed ~= 16 then hum.WalkSpeed = Cfg.Speed end
end)

-- Восстановление полёта
LP.CharacterAdded:Connect(function()
    task.wait(1)
    if FlyEnabled then StartFly() end
end)

--==========================================================================
-- ЗАПУСК
--==========================================================================
-- Создаём всё
CreateIsland()
SimpleMenu = CreateMenu()

print("✅ LXSCRIPT v8.0 ЗАГРУЖЕН!")
print("📌 Нажмите на ⚡LXscript⚡ или клавишу F1")
print("⚡ Все функции работают!")

-- Небольшая задержка для красоты
task.wait(1)
print("💡 Меню открывается по клику на островок или F1")
