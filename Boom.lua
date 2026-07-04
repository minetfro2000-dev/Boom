local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")

-- ========== НАСТРОЙКИ ==========
local Settings = {
    AutoTWOH = { Enabled = false },
    AutoMiH = { Enabled = false },
    AutoDioBone = { Enabled = false },
    AutoFarm = { Enabled = false },
    AutoCollect = { Enabled = true },
    ESP = { Enabled = true },
    AntiAFK = { Enabled = true },
    NoFall = { Enabled = true },
    SpeedHack = { Enabled = false, Speed = 50 },
    TeleportToDio = { Enabled = false }
}

-- ========== ПОИСК REMOTE ==========
local function findAttackRemote()
    local remoteNames = {"AttackRemote", "Attack", "M1Remote", "Combat", "ClickRemote"}
    for _, name in ipairs(remoteNames) do
        local remote = ReplicatedStorage:FindFirstChild(name)
        if remote then return remote end
        remote = workspace:FindFirstChild(name)
        if remote then return remote end
    end
    for _, v in ipairs(ReplicatedStorage:GetChildren()) do
        if v:IsA("RemoteEvent") then return v end
    end
    return nil
end
local attackRemote = findAttackRemote()

-- ========== ПОИСК БОССОВ ==========
local function findDIO()
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local name = v.Name:lower()
            if name:find("dio") or name:find("heaven") or name:find("deo") then
                if v.Humanoid.Health > 0 then return v end
            end
        end
    end
    return nil
end

local function findBosses()
    local bosses = {}
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            if v.Humanoid.Health > 0 then
                table.insert(bosses, v)
            end
        end
    end
    return bosses
end

-- ========== ПОИСК ПРЕДМЕТОВ ==========
local function findItems()
    local items = {}
    for _, v in ipairs(workspace:GetChildren()) do
        if v:IsA("Tool") or (v:IsA("Part") and v.Name:find("Item")) then
            table.insert(items, v)
        end
    end
    return items
end

-- ========== АТАКА ==========
local function attackTarget(target)
    if not target or not attackRemote then return end
    local hrp = target:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local tween = TweenService:Create(rootPart, TweenInfo.new(0.5), { CFrame = CFrame.new(hrp.Position + Vector3.new(0, 0, 5)) })
    tween:Play()
    task.wait(0.6)

    local success = false
    pcall(function() attackRemote:FireServer() success = true end)
    if not success then pcall(function() attackRemote:FireServer("Attack") success = true end) end
    if not success then pcall(function() attackRemote:FireServer("M1") success = true end) end
    if not success then
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
    end
    task.wait(0.3)
end

-- ========== СБОР ПРЕДМЕТОВ ==========
local function collectItems()
    local items = findItems()
    for _, item in ipairs(items) do
        if (item.Position - rootPart.Position).Magnitude < 30 then
            rootPart.CFrame = CFrame.new(item.Position)
            task.wait(0.2)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            task.wait(0.05)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            task.wait(0.3)
        end
    end
end

-- ========== ANTI-AFK ==========
local function antiAFK()
    local vim = VirtualInputManager
    while Settings.AntiAFK.Enabled do
        vim:SendKeyEvent(true, Enum.KeyCode.W, false, game)
        task.wait(0.1)
        vim:SendKeyEvent(false, Enum.KeyCode.W, false, game)
        vim:SendKeyEvent(true, Enum.KeyCode.S, false, game)
        task.wait(0.1)
        vim:SendKeyEvent(false, Enum.KeyCode.S, false, game)
        task.wait(30)
    end
end

-- ========== NO FALL ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.NoFall.Enabled then
            local hrp = character:FindFirstChild("HumanoidRootPart")
            if hrp and hrp.Position.Y < -10 then
                hrp.CFrame = CFrame.new(0, 50, 0)
            end
        end
    end
end)

-- ========== SPEED HACK ==========
task.spawn(function()
    while task.wait(0.1) do
        if Settings.SpeedHack.Enabled then
            local hum = character:FindFirstChild("Humanoid")
            if hum then
                hum.WalkSpeed = Settings.SpeedHack.Speed
            end
        end
    end
end)

-- ========== СОЗДАНИЕ КРАСИВОГО GUI ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "YBAHub"
ScreenGui.Parent = player.PlayerGui
ScreenGui.ResetOnSpawn = false

-- Тёмный фон с размытием
local Blur = Instance.new("BlurEffect")
Blur.Parent = game:GetService("Lighting")
Blur.Size = 0

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 380, 0, 500)
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MainFrame.BackgroundTransparency = 0.15
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

-- Закругление через UICorner
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = MainFrame

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ YBA HUB v4.0"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- Кнопка закрытия
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -40, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseButton.BorderSizePixel = 0
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 16
CloseButton.Parent = TitleBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseButton

local function toggleMenu()
    local targetTransparency = MainFrame.BackgroundTransparency == 0.15 and 1 or 0.15
    local targetSize = MainFrame.Size == UDim2.new(0, 380, 0, 500) and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 380, 0, 500)
    
    local tween1 = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        BackgroundTransparency = targetTransparency
    })
    local tween2 = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = targetSize
    })
    tween1:Play()
    tween2:Play()
end

CloseButton.MouseButton1Click:Connect(toggleMenu)

-- Кнопка открытия (появляется когда меню скрыто)
local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 50, 0, 50)
OpenButton.Position = UDim2.new(0, 10, 0, 10)
OpenButton.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
OpenButton.BorderSizePixel = 0
OpenButton.Text = "⚡"
OpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenButton.Font = Enum.Font.GothamBold
OpenButton.TextSize = 24
OpenButton.Visible = false
OpenButton.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(0, 12)
OpenCorner.Parent = OpenButton

OpenButton.MouseButton1Click:Connect(function()
    OpenButton.Visible = false
    MainFrame.Visible = true
    toggleMenu()
end)

-- Следим за закрытием
MainFrame:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
    if MainFrame.BackgroundTransparency == 1 then
        OpenButton.Visible = true
    end
end)

-- ========== СОЗДАНИЕ КНОПОК ==========
local function createButton(parent, text, position, color, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.9, 0, 0, 35)
    button.Position = UDim2.new(0.05, 0, position, 0)
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 14
    button.Parent = parent
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = button
    
    button.MouseButton1Click:Connect(callback)
    return button
end

local function createToggleButton(parent, text, position, setting)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.9, 0, 0, 35)
    button.Position = UDim2.new(0.05, 0, position, 0)
    button.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    button.BorderSizePixel = 0
    button.Text = "⏹ " .. text
    button.TextColor3 = Color3.fromRGB(200, 200, 200)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 14
    button.Parent = parent
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = button
    
    button.MouseButton1Click:Connect(function()
        setting.Enabled = not setting.Enabled
        if setting.Enabled then
            button.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
            button.Text = "▶ " .. text
            button.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            button.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
            button.Text = "⏹ " .. text
            button.TextColor3 = Color3.fromRGB(200, 200, 200)
        end
    end)
    return button
end

-- Создаём кнопки
local buttonY = 0.12

createToggleButton(MainFrame, "AUTO TWOH", buttonY, Settings.AutoTWOH)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "AUTO MIH", buttonY, Settings.AutoMiH)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "AUTO DIO BONE", buttonY, Settings.AutoDioBone)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "AUTO FARM", buttonY, Settings.AutoFarm)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "AUTO COLLECT", buttonY, Settings.AutoCollect)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "ESP", buttonY, Settings.ESP)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "ANTI-AFK", buttonY, Settings.AntiAFK)
buttonY = buttonY + 0.09

createToggleButton(MainFrame, "NO FALL", buttonY, Settings.NoFall)
buttonY = buttonY + 0.09

local SpeedButton = createButton(MainFrame, "⚡ SPEED HACK (50)", buttonY, Color3.fromRGB(200, 150, 0))
buttonY = buttonY + 0.09
SpeedButton.MouseButton1Click:Connect(function()
    Settings.SpeedHack.Enabled = not Settings.SpeedHack.Enabled
    if Settings.SpeedHack.Enabled then
        SpeedButton.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
        SpeedButton.Text = "⚡ SPEED HACK ON"
    else
        SpeedButton.BackgroundColor3 = Color3.fromRGB(200, 150, 0)
        SpeedButton.Text = "⚡ SPEED HACK (50)"
    end
end)

local TeleportButton = createButton(MainFrame, "📍 TELEPORT TO DIO", buttonY, Color3.fromRGB(0, 100, 200))
TeleportButton.MouseButton1Click:Connect(function()
    local dio = findDIO()
    if dio and dio:FindFirstChild("HumanoidRootPart") then
        rootPart.CFrame = CFrame.new(dio.HumanoidRootPart.Position + Vector3.new(0, 0, 10))
    end
end)

-- Статус
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 30)
StatusLabel.Position = UDim2.new(0, 0, 0.92, 0)
StatusLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
StatusLabel.BackgroundTransparency = 0.6
StatusLabel.Text = "Status: Ready"
StatusLabel.TextColor3 = Color3.fromRGB(150, 200, 255)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.Parent = MainFrame

-- ========== ОСНОВНЫЕ ЦИКЛЫ ==========

-- ESP
task.spawn(function()
    while task.wait(0.1) do
        if Settings.ESP.Enabled then
            for _, v in ipairs(workspace:GetChildren()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                    local highlight = v:FindFirstChild("ESP_Highlight")
                    if not highlight then
                        highlight = Instance.new("Highlight")
                        highlight.Name = "ESP_Highlight"
                        highlight.Parent = v
                        highlight.FillColor = Color3.fromRGB(255, 0, 0)
                        highlight.FillTransparency = 0.4
                        highlight.OutlineColor = Color3.fromRGB(255, 200, 0)
                        highlight.OutlineTransparency = 0.3
                    end
                end
            end
        else
            for _, v in ipairs(workspace:GetChildren()) do
                local highlight = v:FindFirstChild("ESP_Highlight")
                if highlight then highlight:Destroy() end
            end
        end
    end
end)

-- AUTO TWOH
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoTWOH.Enabled then
            StatusLabel.Text = "🔍 Searching DIO..."
            local dio = findDIO()
            if dio then
                StatusLabel.Text = "⚔️ Attacking DIO..."
                attackTarget(dio)
                if Settings.AutoCollect.Enabled then collectItems() end
            else
                StatusLabel.Text = "❌ DIO not found"
                rootPart.CFrame = CFrame.new(math.random(-30, 30), 0, math.random(-30, 30))
            end
        end
    end
end)

-- AUTO MIH
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoMiH.Enabled then
            StatusLabel.Text = "🔍 Farming MiH..."
            local dio = findDIO()
            if dio then
                StatusLabel.Text = "⚔️ Attacking DIO for MiH..."
                attackTarget(dio)
                collectItems()
            end
        end
    end
end)

-- AUTO DIO BONE
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoDioBone.Enabled then
            StatusLabel.Text = "🦴 Farming DIO's Bone..."
            local dio = findDIO()
            if dio then
                attackTarget(dio)
                collectItems()
            end
        end
    end
end)

-- AUTO FARM (убивает всех боссов)
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoFarm.Enabled then
            StatusLabel.Text = "🌾 Auto Farming..."
            local bosses = findBosses()
            for _, boss in ipairs(bosses) do
                attackTarget(boss)
                task.wait(0.5)
            end
            collectItems()
        end
    end
end)

-- AUTO COLLECT
task.spawn(function()
    while task.wait(2) do
        if Settings.AutoCollect.Enabled then
            collectItems()
        end
    end
end)

-- ANTI-AFK
task.spawn(antiAFK)

print("✅ YBA HUB v4.0 LOADED!")
print("📌 Press ✕ to hide/show menu")
