--=====================================================================
-- LAND OR DIE HUB | by [Your Name]
-- Горячая клавиша: INSERT
--=====================================================================

if not game:IsLoaded() then game.Loaded:Wait() end

-- Проверка, что скрипт не запущен дважды
if getgenv().LandOrDieHub then return end
getgenv().LandOrDieHub = true

--=====================================================================
-- ЗАГРУЗКА БИБЛИОТЕКИ ДЛЯ GUI
--=====================================================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/ccdushii/DASDASDASDASDA/refs/heads/main/AAAAA"))()
if not Library then
    error("Не удалось загрузить библиотеку GUI")
end

--=====================================================================
-- СЕРВИСЫ И ПЕРЕМЕННЫЕ
--=====================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Состояние настроек
local Cfg = {
    -- Авто-фарм
    AutoFarm = false,
    AutoCollect = false,
    AutoAttack = false,
    
    -- Движение
    Fly = false,
    FlySpeed = 100,
    Noclip = false,
    Speed = 16,
    JumpPower = 50,
    InfiniteJump = false,
    
    -- Визуал
    ESP = false,
    Brightness = false,
}

--=====================================================================
-- СОЗДАНИЕ GUI (ОКНА)
--=====================================================================
local Window = Library:CreateWindow({
    Name = "Land or Die Hub",
    HideKey = Enum.KeyCode.Insert,
})

local FarmTab = Window:CreateTab("🌾 Фарм")
local MoveTab = Window:CreateTab("🚀 Движение")
local VisualTab = Window:CreateTab("👁️ Визуал")
local MiscTab = Window:CreateTab("⚙️ Разное")

--=====================================================================
-- ПОЛЕЗНЫЕ ФУНКЦИИ
--=====================================================================

-- Функция для поиска ресурсов рядом
function GetClosestResource(range)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    
    local closest = nil
    local closestDist = range or 100
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Parent ~= char then
            local name = v.Name:lower()
            if name:find("resource") or name:find("ore") or name:find("wood") or name:find("tree") then
                local dist = (root.Position - v.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = v
                end
            end
        end
    end
    return closest
end

-- Функция для телепортации
function TeleportTo(pos)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = CFrame.new(pos)
    end
end

-- Функция для симуляции клика
function ClickTarget(target)
    if not target then return end
    local clickDetector = target:FindFirstChildWhichIsA("ClickDetector")
    if clickDetector then
        fireclickdetector(clickDetector)
    end
end

--=====================================================================
-- АВТО-ФАРМ
--=====================================================================
FarmTab:CreateToggle({
    Name = "Авто-фарм ресурсов",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoFarm = v
        if v then
            task.spawn(function()
                while Cfg.AutoFarm do
                    local target = GetClosestResource(50)
                    if target then
                        TeleportTo(target.Position + Vector3.new(0, 3, 0))
                        wait(0.3)
                        ClickTarget(target)
                    end
                    wait(0.5)
                end
            end)
        end
    end
})

FarmTab:CreateToggle({
    Name = "Авто-сбор предметов",
    CurrentValue = false,
    Callback = function(v)
        Cfg.AutoCollect = v
        if v then
            task.spawn(function()
                while Cfg.AutoCollect do
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v:IsA("Tool") and v.Parent == workspace then
                            ClickTarget(v:FindFirstChildWhichIsA("ClickDetector"))
                        end
                    end
                    wait(0.2)
                end
            end)
        end
    end
})

FarmTab:CreateSeparator()

FarmTab:CreateButton({
    Name = "🌀 Телепорт к ресурсам",
    Callback = function()
        local target = GetClosestResource(999)
        if target then
            TeleportTo(target.Position + Vector3.new(0, 5, 0))
            Library:Notify("Телепорт выполнен!")
        else
            Library:Notify("Ресурсы не найдены!")
        end
    end
})

FarmTab:CreateButton({
    Name = "🧹 Очистить предметы на земле",
    Callback = function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Tool") and v.Parent == workspace then
                v:Destroy()
            end
        end
        Library:Notify("Предметы удалены!")
    end
})

--=====================================================================
-- ДВИЖЕНИЕ (ПОЛЕТ)
--=====================================================================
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
    Name = "Полёт (WASD + Space/Ctrl)",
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
    Name = "Noclip (проход сквозь стены)",
    CurrentValue = false,
    Callback = function(v) Cfg.Noclip = v end
})

MoveTab:CreateSlider({
    Name = "Скорость ходьбы",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        Cfg.Speed = v
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
})

MoveTab:CreateToggle({
    Name = "Бесконечные прыжки",
    CurrentValue = false,
    Callback = function(v) Cfg.InfiniteJump = v end
})

-- Обработка бесконечных прыжков
UserInputService.JumpRequest:Connect(function()
    if Cfg.InfiniteJump then
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState("Jumping") end
    end
end)

-- Восстановление полёта при респавне
LP.CharacterAdded:Connect(function()
    task.wait(1)
    if Cfg.Fly then StartFly() end
end)

--=====================================================================
-- ВИЗУАЛ
--=====================================================================
VisualTab:CreateToggle({
    Name = "ESP (подсветка игроков)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.ESP = v
        if v then
            task.spawn(function()
                while Cfg.ESP do
                    for _, player in pairs(Players:GetPlayers()) do
                        if player ~= LP then
                            local char = player.Character
                            if char then
                                local highlight = char:FindFirstChild("HighlightESP")
                                if not highlight then
                                    highlight = Instance.new("Highlight")
                                    highlight.Name = "HighlightESP"
                                    highlight.FillColor = Color3.fromRGB(255, 0, 0)
                                    highlight.FillTransparency = 0.5
                                    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                                    highlight.Parent = char
                                end
                            end
                        end
                    end
                    wait(0.5)
                end
            end)
        else
            for _, player in pairs(Players:GetPlayers()) do
                local char = player.Character
                if char then
                    local highlight = char:FindFirstChild("HighlightESP")
                    if highlight then highlight:Destroy() end
                end
            end
        end
    end
})

VisualTab:CreateToggle({
    Name = "Дневной режим (яркость)",
    CurrentValue = false,
    Callback = function(v)
        Cfg.Brightness = v
        if v then
            game.Lighting.Brightness = 5
            game.Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        else
            game.Lighting.Brightness = 1
            game.Lighting.Ambient = Color3.fromRGB(0, 0, 0)
        end
    end
})

--=====================================================================
-- РАЗНОЕ
--=====================================================================

-- Бессмертие (вкл/выкл)
local GodMode = false
MiscTab:CreateToggle({
    Name = "🛡️ Бессмертие",
    CurrentValue = false,
    Callback = function(v)
        GodMode = v
        if v then
            task.spawn(function()
                while GodMode do
                    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                    if hum then
                        hum.MaxHealth = math.huge
                        hum.Health = math.huge
                    end
                    wait(0.5)
                end
            end)
        end
    end
})

-- Кнопка: Убить всех
MiscTab:CreateButton({
    Name = "💀 Убить всех игроков",
    Callback = function()
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LP then
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.Health = 0
                end
            end
        end
        Library:Notify("Все игроки убиты!")
    end
})

-- Кнопка: Выгрузка хаба
MiscTab:CreateButton({
    Name = "❌ Выгрузить хаб",
    Callback = function()
        Cfg.AutoFarm = false
        Cfg.Fly = false
        Cfg.InfiniteJump = false
        StopFly()
        local cg = game:GetService("CoreGui")
        local ui = cg:FindFirstChild("Library_Environment")
        if ui then ui:Destroy() end
        getgenv().LandOrDieHub = false
        Library:Notify("Хаб выгружен!")
    end
})

--=====================================================================
-- ФИЗИЧЕСКИЙ ЦИКЛ (Noclip)
--=====================================================================
RunService.Stepped:Connect(function()
    local char = LP.Character
    if not char then return end
    
    -- Noclip
    if Cfg.Noclip then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    
    -- Скорость
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and Cfg.Speed ~= 16 then
        hum.WalkSpeed = Cfg.Speed
    end
end)

--=====================================================================
-- УВЕДОМЛЕНИЕ О ЗАГРУЗКЕ
--=====================================================================
Library:Notify({
    Title = "Land or Die Hub",
    Content = "Загружен! Нажмите INSERT для открытия меню.",
    Duration = 5
})

print("✅ Land or Die Hub успешно загружен!")
