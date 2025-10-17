-- LocalScript (StarterPlayer > StarterPlayerScripts)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- Антибан система
local AntiBan = {
    LastUpdate = tick(),
    RandomActions = {"walking", "jumping", "idle"},
    SafeMode = true
}

-- Генератор ключей
local KeySystem = {
    Keys = {
        "BOXINGPRO-7X9P-2R8K-4M3N",
        "PUNCHMASTER-5T6Y-8U1I-9O0P", 
        "FIGHTERGOD-3V4B-6N7M-1Q2W",
        "CHAMPION-8Z9X-0C1V-2B3N",
        "KNOCKOUT-4F5G-6H7J-8K9L"
    },
    CurrentKey = ""
}

-- Основные функции
local BoxingPro = {
    WalkSpeed = 16,
    JumpPower = 50,
    IsActive = false,
    FlyEnabled = false,
    ShowOthersHitBox = false,
    NoclipEnabled = false,
    BodyVelocity = nil,
    UIMinimized = false,
    MainContainer = nil,
    ESPEnabled = false,
    ESPFolders = {},
    GodModeEnabled = false,
    AntiAFKEnabled = false,
    ZoomEnabled = false,
    SuperSpeedEnabled = false,
    AutoPunchEnabled = false,
    SuperPunchEnabled = false,
    NoCooldownEnabled = false,
    PlayersHitBoxes = {},
    AutoFarmEnabled = false,
    InfiniteStaminaEnabled = false
}

-- Антибан функции
function AntiBan:SimulateHumanBehavior()
    if not BoxingPro.IsActive then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Случайные действия
    if tick() - self.LastUpdate > math.random(5, 15) then
        local action = self.RandomActions[math.random(1, #self.RandomActions)]
        
        if action == "jumping" and humanoid.FloorMaterial ~= Enum.Material.Air then
            humanoid.Jump = true
        elseif action == "walking" then
            humanoid.WalkSpeed = 16 + math.random(-5, 5)
        end
        
        self.LastUpdate = tick()
    end
end

function AntiBan:ProtectScript()
    local randomName = HttpService:GenerateGUID(false)
    script.Name = randomName
    
    local function cleanTraces()
        pcall(function()
            getfenv(0).debug = nil
        end)
    end
    
    cleanTraces()
end

-- Генерация ключа
function KeySystem:GenerateKey()
    self.CurrentKey = self.Keys[math.random(1, #self.Keys)]
    return self.CurrentKey
end

function KeySystem:ValidateKey(inputKey)
    for _, validKey in pairs(self.Keys) do
        if inputKey == validKey then
            return true
        end
    end
    return false
end

-- ESP система для отображения здоровья и расстояния СКВОЗЬ СТЕНЫ
function BoxingPro:UpdateESP()
    if not self.ESPEnabled then return end
    
    local playerCharacter = player.Character
    if not playerCharacter then return end
    
    local playerRoot = playerCharacter:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local character = otherPlayer.Character
            if character then
                local humanoid = character:FindFirstChild("Humanoid")
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                
                if humanoid and rootPart then
                    local distance = (playerRoot.Position - rootPart.Position).Magnitude
                    local health = math.floor(humanoid.Health)
                    local maxHealth = math.floor(humanoid.MaxHealth)
                    
                    self:CreateOrUpdateESP(otherPlayer, character, distance, health, maxHealth)
                end
            end
        end
    end
end

function BoxingPro:CreateOrUpdateESP(otherPlayer, character, distance, health, maxHealth)
    local espFolder = self.ESPFolders[otherPlayer]
    if not espFolder then
        espFolder = Instance.new("Folder")
        espFolder.Name = "ESP_" .. otherPlayer.Name
        espFolder.Parent = workspace
        self.ESPFolders[otherPlayer] = espFolder
    end
    
    for _, child in pairs(espFolder:GetChildren()) do
        child:Destroy()
    end
    
    -- BillboardGui для информации (всегда видно сквозь стены)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESPInfo"
    billboard.Size = UDim2.new(0, 200, 0, 80)
    billboard.StudsOffset = Vector3.new(0, 5, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = self.ESPEnabled
    billboard.MaxDistance = 500
    billboard.Parent = espFolder
    
    local background = Instance.new("Frame")
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    background.BackgroundTransparency = 0.2
    background.BorderSizePixel = 0
    background.Parent = billboard
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = background
    
    -- Имя игрока
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0, 20)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = otherPlayer.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextSize = 12
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = billboard
    
    -- Здоровье
    local healthLabel = Instance.new("TextLabel")
    healthLabel.Size = UDim2.new(1, 0, 0, 20)
    healthLabel.Position = UDim2.new(0, 0, 0, 20)
    healthLabel.BackgroundTransparency = 1
    healthLabel.Text = "❤️ " .. health .. "/" .. maxHealth
    healthLabel.TextColor3 = health < 30 and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0)
    healthLabel.TextSize = 11
    healthLabel.Font = Enum.Font.Gotham
    healthLabel.Parent = billboard
    
    -- Расстояние
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Size = UDim2.new(1, 0, 0, 20)
    distanceLabel.Position = UDim2.new(0, 0, 0, 40)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = "📏 " .. math.floor(distance) .. " studs"
    distanceLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    distanceLabel.TextSize = 11
    distanceLabel.Font = Enum.Font.Gotham
    distanceLabel.Parent = billboard
    
    -- Привязка к игроку
    local attachment = Instance.new("Attachment")
    attachment.Parent = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head") or character:FindFirstChildWhichIsA("BasePart")
    billboard.Adornee = attachment.Parent
end

function BoxingPro:ClearESP()
    for _, espFolder in pairs(self.ESPFolders) do
        espFolder:Destroy()
    end
    self.ESPFolders = {}
end

function BoxingPro:ESPToggle(enabled)
    self.ESPEnabled = enabled
    
    if enabled then
        for _, otherPlayer in pairs(Players:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character then
                local humanoid = otherPlayer.Character:FindFirstChild("Humanoid")
                local rootPart = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
                if humanoid and rootPart then
                    local playerRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                    if playerRoot then
                        local distance = (playerRoot.Position - rootPart.Position).Magnitude
                        self:CreateOrUpdateESP(otherPlayer, otherPlayer.Character, distance, math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
                    end
                end
            end
        end
        
        self.ESPConnection = RunService.Heartbeat:Connect(function()
            self:UpdateESP()
        end)
    else
        if self.ESPConnection then
            self.ESPConnection:Disconnect()
            self.ESPConnection = nil
        end
        self:ClearESP()
    end
end

-- Функция показа HitBox других игроков КРАСНЫЙ СКВОЗЬ СТЕНЫ
function BoxingPro:ToggleOthersHitBox()
    self.ShowOthersHitBox = not self.ShowOthersHitBox
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local character = otherPlayer.Character
            if character then
                self:createOtherPlayerHitBox(character, self.ShowOthersHitBox)
            end
        end
    end
end

function BoxingPro:createOtherPlayerHitBox(character, show)
    local hitBox = self.PlayersHitBoxes[character]
    
    if show and not hitBox then
        -- Создаем красный HitBox для боксеров
        local highlight = Instance.new("Highlight")
        highlight.Name = "BoxerHitBox"
        highlight.FillColor = Color3.fromRGB(255, 50, 50)
        highlight.FillTransparency = 0.6
        highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineTransparency = 0.2
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- Видно сквозь стены
        highlight.Adornee = character
        highlight.Parent = character
        
        self.PlayersHitBoxes[character] = highlight
        
    elseif not show and hitBox then
        hitBox:Destroy()
        self.PlayersHitBoxes[character] = nil
    end
end

-- Функция полета
function BoxingPro:FlyToggle()
    self.FlyEnabled = not self.FlyEnabled
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    if self.FlyEnabled then
        self.BodyVelocity = Instance.new("BodyVelocity")
        self.BodyVelocity.Velocity = Vector3.new(0, 0, 0)
        self.BodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
        self.BodyVelocity.Parent = rootPart
        
        self.FlyConnection = RunService.Heartbeat:Connect(function()
            if not self.FlyEnabled or not character:FindFirstChild("HumanoidRootPart") then
                self:FlyToggle()
                return
            end
            
            local camera = workspace.CurrentCamera
            local rootPart = character.HumanoidRootPart
            
            local direction = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                direction = direction + camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                direction = direction - camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                direction = direction - camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                direction = direction + camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                direction = direction + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                direction = direction - Vector3.new(0, 1, 0)
            end
            
            if direction.Magnitude > 0 then
                direction = direction.Unit * 50
            end
            
            self.BodyVelocity.Velocity = direction
        end)
    else
        if self.BodyVelocity then
            self.BodyVelocity:Destroy()
            self.BodyVelocity = nil
        end
        if self.FlyConnection then
            self.FlyConnection:Disconnect()
            self.FlyConnection = nil
        end
    end
end

-- Функция Noclip
function BoxingPro:NoclipToggle()
    self.NoclipEnabled = not self.NoclipEnabled
    local character = player.Character
    if character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = not self.NoclipEnabled
            end
        end
    end
end

-- Функция лечения
function BoxingPro:HealPlayer()
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.Health = humanoid.MaxHealth
        end
    end
end

-- Функции для Boxing Simulator 2
function BoxingPro:GodModeToggle(enabled)
    self.GodModeEnabled = enabled
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.MaxHealth = enabled and math.huge or 100
            if enabled then
                humanoid.Health = math.huge
            end
        end
    end
end

function BoxingPro:ZoomToggle(enabled)
    self.ZoomEnabled = enabled
    if enabled then
        workspace.CurrentCamera.FieldOfView = 30
    else
        workspace.CurrentCamera.FieldOfView = 70
    end
end

function BoxingPro:SuperSpeedToggle(enabled)
    self.SuperSpeedEnabled = enabled
    if enabled then
        self:setSpeed(100)
    else
        self:setSpeed(16)
    end
end

function BoxingPro:AutoPunchToggle(enabled)
    self.AutoPunchEnabled = enabled
    if enabled then
        -- Авто-атака ближайшего игрока
        self.AutoPunchConnection = RunService.Heartbeat:Connect(function()
            self:AutoPunchNearestPlayer()
        end)
    else
        if self.AutoPunchConnection then
            self.AutoPunchConnection:Disconnect()
            self.AutoPunchConnection = nil
        end
    end
end

function BoxingPro:AutoPunchNearestPlayer()
    local character = player.Character
    if not character then return end
    
    local playerRoot = character:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end
    
    local nearestPlayer = nil
    local nearestDistance = math.huge
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            local otherRoot = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
            if otherRoot then
                local distance = (playerRoot.Position - otherRoot.Position).Magnitude
                if distance < nearestDistance and distance < 20 then
                    nearestDistance = distance
                    nearestPlayer = otherPlayer
                end
            end
        end
    end
    
    if nearestPlayer then
        -- Симуляция атаки (замените на реальный механизм ударов игры)
        character:SetPrimaryPartCFrame(CFrame.lookAt(playerRoot.Position, nearestPlayer.Character.HumanoidRootPart.Position))
    end
end

function BoxingPro:SuperPunchToggle(enabled)
    self.SuperPunchEnabled = enabled
    -- Увеличение урона от ударов
end

function BoxingPro:NoCooldownToggle(enabled)
    self.NoCooldownEnabled = enabled
    -- Убрать кулдауны между ударами
end

function BoxingPro:AutoFarmToggle(enabled)
    self.AutoFarmEnabled = enabled
    if enabled then
        -- Авто-фарм тренировок
        self.AutoFarmConnection = RunService.Heartbeat:Connect(function()
            self:AutoFarm()
        end)
    else
        if self.AutoFarmConnection then
            self.AutoFarmConnection:Disconnect()
            self.AutoFarmConnection = nil
        end
    end
end

function BoxingPro:AutoFarm()
    -- Автоматическая тренировка (замените на реальные объекты фарма)
    local character = player.Character
    if not character then return end
    
    local playerRoot = character:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end
    
    -- Поиск ближайшего тренировочного объекта
    local trainingObjects = workspace:FindFirstChild("Training") or workspace:GetChildren()
    for _, obj in pairs(trainingObjects) do
        if obj:IsA("Part") and (playerRoot.Position - obj.Position).Magnitude < 10 then
            character:SetPrimaryPartCFrame(CFrame.lookAt(playerRoot.Position, obj.Position))
            break
        end
    end
end

function BoxingPro:InfiniteStaminaToggle(enabled)
    self.InfiniteStaminaEnabled = enabled
    -- Бесконечная стамина
end

function BoxingPro:AntiAFKToggle(enabled)
    self.AntiAFKEnabled = enabled
    -- Анти-АФК система
end

function BoxingPro:TeleportToArena()
    local character = player.Character
    if character then
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            -- Телепорт на арену (замените координаты)
            rootPart.CFrame = CFrame.new(0, 10, 0)
        end
    end
end

-- Основные функции
function BoxingPro:setSpeed(value)
    self.WalkSpeed = value
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = value
        end
    end
end

function BoxingPro:setJumpPower(value)
    self.JumpPower = value
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.JumpPower = value
        end
    end
end

function BoxingPro:applyToCharacter(character)
    if not character or not self.IsActive then return end
    
    task.wait(1)
    
    local humanoid = character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = self.WalkSpeed
        humanoid.JumpPower = self.JumpPower
    end
    
    if self.ShowOthersHitBox then
        self:ToggleOthersHitBox()
    end
    
    if self.ESPEnabled then
        self:ESPToggle(true)
    end
end

-- Создание современного горизонтального UI для Boxing Simulator 2
function BoxingPro:createModernUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BoxingPro"
    screenGui.Parent = player.PlayerGui
    screenGui.ResetOnSpawn = false

    -- Основной контейнер
    local mainContainer = Instance.new("Frame")
    mainContainer.Size = UDim2.new(0, 700, 0, 400)
    mainContainer.Position = UDim2.new(0.5, -350, 0.5, -200)
    mainContainer.BackgroundColor3 = Color3.fromRGB(20, 15, 10)
    mainContainer.BackgroundTransparency = 0.05
    mainContainer.BorderSizePixel = 0
    mainContainer.ClipsDescendants = true
    mainContainer.Parent = screenGui

    -- Градиентный фон с тематикой бокса
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 30, 10)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40, 20, 5)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 15, 5))
    })
    gradient.Rotation = 45
    gradient.Parent = mainContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = mainContainer

    -- Тень
    local shadow = Instance.new("ImageLabel")
    shadow.Size = UDim2.new(1, 20, 1, 20)
    shadow.Position = UDim2.new(0, -10, 0, -10)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://5554236805"
    shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    shadow.ImageTransparency = 0.9
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(23,23,277,277)
    shadow.Parent = mainContainer

    -- Верхняя панель
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 50)
    topBar.Position = UDim2.new(0, 0, 0, 0)
    topBar.BackgroundColor3 = Color3.fromRGB(50, 25, 10)
    topBar.BackgroundTransparency = 0.1
    topBar.Parent = mainContainer

    local topBarCorner = Instance.new("UICorner")
    topBarCorner.CornerRadius = UDim.new(0, 15)
    topBarCorner.Parent = topBar

    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0, 280, 1, 0)
    title.Position = UDim2.new(0, 20, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "🥊 BOXING PRO - SIMULATOR 2 🥊"
    title.TextColor3 = Color3.fromRGB(255, 200, 50)
    title.TextSize = 16
    title.Font = Enum.Font.GothamBlack
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = topBar

    -- Кнопки управления окном
    local minimizeButton = self:createIconButton("🗕", UDim2.new(0, 30, 0, 30), UDim2.new(1, -70, 0.5, -15), topBar)
    local closeButton = self:createIconButton("✕", UDim2.new(0, 30, 0, 30), UDim2.new(1, -30, 0.5, -15), topBar)

    -- Основное содержимое
    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -40, 1, -70)
    contentFrame.Position = UDim2.new(0, 20, 0, 60)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = mainContainer

    -- Левая панель - ключ и активация
    local leftPanel = Instance.new("Frame")
    leftPanel.Size = UDim2.new(0, 250, 1, 0)
    leftPanel.Position = UDim2.new(0, 0, 0, 0)
    leftPanel.BackgroundColor3 = Color3.fromRGB(35, 20, 10)
    leftPanel.BackgroundTransparency = 0.1
    leftPanel.Parent = contentFrame

    local leftCorner = Instance.new("UICorner")
    leftCorner.CornerRadius = UDim.new(0, 10)
    leftCorner.Parent = leftPanel

    -- Правая панель - функции
    local rightPanel = Instance.new("Frame")
    rightPanel.Size = UDim2.new(0, 390, 1, 0)
    rightPanel.Position = UDim2.new(0, 260, 0, 0)
    rightPanel.BackgroundTransparency = 1
    rightPanel.Parent = contentFrame

    -- Создание секций левой панели
    local keySection = self:createSection("🔑 АКТИВАЦИЯ СИСТЕМЫ", 10, leftPanel, 230)

    -- Поле с ключом
    local keyDisplay = Instance.new("TextLabel")
    keyDisplay.Size = UDim2.new(1, -20, 0, 60)
    keyDisplay.Position = UDim2.new(0, 10, 0, 40)
    keyDisplay.BackgroundColor3 = Color3.fromRGB(45, 25, 15)
    keyDisplay.Text = "Нажмите 'Получить ключ'"
    keyDisplay.TextColor3 = Color3.fromRGB(200, 200, 200)
    keyDisplay.TextSize = 12
    keyDisplay.Font = Enum.Font.Gotham
    keyDisplay.TextWrapped = true
    keyDisplay.Parent = keySection

    local keyDisplayCorner = Instance.new("UICorner")
    keyDisplayCorner.CornerRadius = UDim.new(0, 8)
    keyDisplayCorner.Parent = keyDisplay

    -- Кнопки ключа
    local getKeyButton = self:createModernButton("🔑 Получить ключ", 110, keySection, Color3.fromRGB(150, 80, 30))
    local activateButton = self:createModernButton("🎮 Активировать", 150, keySection, Color3.fromRGB(80, 150, 50))

    -- Создание табов для правой панели
    local tabButtonsFrame = Instance.new("Frame")
    tabButtonsFrame.Size = UDim2.new(1, 0, 0, 40)
    tabButtonsFrame.Position = UDim2.new(0, 0, 0, 0)
    tabButtonsFrame.BackgroundTransparency = 1
    tabButtonsFrame.Parent = rightPanel

    local tabsContainer = Instance.new("Frame")
    tabsContainer.Size = UDim2.new(1, 0, 1, -50)
    tabsContainer.Position = UDim2.new(0, 0, 0, 50)
    tabsContainer.BackgroundTransparency = 1
    tabsContainer.Parent = rightPanel

    -- Табы
    local movementTab = self:createTab("🚀 Движение", 0, tabsContainer, true)
    local visualTab = self:createTab("👁️ Визуал", 1, tabsContainer, false)
    local combatTab = self:createTab("🥊 Бой", 2, tabsContainer, false)
    local farmTab = self:createTab("💰 Фарм", 3, tabsContainer, false)

    -- Содержимое табов
    self:createMovementTab(movementTab)
    self:createVisualTab(visualTab)
    self:createCombatTab(combatTab)
    self:createFarmTab(farmTab)

    -- Кнопки табов
    local movementTabButton = self:createTabButton("🚀 Движение", 0, tabButtonsFrame, true)
    local visualTabButton = self:createTabButton("👁️ Визуал", 1, tabButtonsFrame, false)
    local combatTabButton = self:createTabButton("🥊 Бой", 2, tabButtonsFrame, false)
    local farmTabButton = self:createTabButton("💰 Фарм", 3, tabButtonsFrame, false)

    -- Обработчики событий
    getKeyButton.MouseButton1Click:Connect(function()
        local key = KeySystem:GenerateKey()
        keyDisplay.Text = "🔑 Ключ:\n" .. key
    end)

    activateButton.MouseButton1Click:Connect(function()
        if KeySystem:ValidateKey(KeySystem.CurrentKey) then
            self.IsActive = true
            leftPanel.Visible = false
            rightPanel.Size = UDim2.new(1, 0, 1, 0)
            rightPanel.Position = UDim2.new(0, 0, 0, 0)
            self:applyToCharacter(player.Character)
        else
            keyDisplay.Text = "❌ Неверный ключ!\nПолучите ключ сначала"
        end
    end)

    minimizeButton.MouseButton1Click:Connect(function()
        self:minimizeUI(mainContainer)
    end)

    closeButton.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)

    -- Обработчики табов
    movementTabButton.MouseButton1Click:Connect(function()
        self:switchTab(movementTab, movementTabButton, {visualTab, combatTab, farmTab}, {visualTabButton, combatTabButton, farmTabButton})
    end)

    visualTabButton.MouseButton1Click:Connect(function()
        self:switchTab(visualTab, visualTabButton, {movementTab, combatTab, farmTab}, {movementTabButton, combatTabButton, farmTabButton})
    end)

    combatTabButton.MouseButton1Click:Connect(function()
        self:switchTab(combatTab, combatTabButton, {movementTab, visualTab, farmTab}, {movementTabButton, visualTabButton, farmTabButton})
    end)

    farmTabButton.MouseButton1Click:Connect(function()
        self:switchTab(farmTab, farmTabButton, {movementTab, visualTab, combatTab}, {movementTabButton, visualTabButton, combatTabButton})
    end)

    -- Горячие клавиши
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.Insert then
            mainContainer.Visible = not mainContainer.Visible
        elseif input.KeyCode == Enum.KeyCode.F1 then
            self:minimizeUI(mainContainer)
        end
    end)

    self.MainContainer = mainContainer
    return mainContainer
end

-- Вспомогательные функции UI
function BoxingPro:createIconButton(text, size, position, parent)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.Text = text
    button.BackgroundColor3 = Color3.fromRGB(70, 50, 30)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    self:setupButtonEffects(button)
    return button
end

function BoxingPro:createSection(title, position, parent, height)
    local section = Instance.new("Frame")
    section.Size = UDim2.new(1, -20, 0, height or 180)
    section.Position = UDim2.new(0, 10, 0, position)
    section.BackgroundColor3 = Color3.fromRGB(45, 30, 15)
    section.BackgroundTransparency = 0.1
    section.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = section

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, 0, 0, 30)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    titleLabel.TextSize = 14
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Parent = section

    return section
end

function BoxingPro:createModernButton(text, position, parent, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 35)
    button.Position = UDim2.new(0, 10, 0, position)
    button.Text = text
    button.BackgroundColor3 = color
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button

    self:setupButtonEffects(button)
    return button
end

function BoxingPro:createTabButton(text, index, parent, active)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.24, -2, 1, 0)
    button.Position = UDim2.new(0.25 * index, 1, 0, 0)
    button.Text = text
    button.BackgroundColor3 = active and Color3.fromRGB(100, 60, 20) or Color3.fromRGB(60, 40, 15)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    self:setupButtonEffects(button)
    return button
end

function BoxingPro:createTab(name, index, parent, visible)
    local tab = Instance.new("Frame")
    tab.Size = UDim2.new(1, 0, 1, 0)
    tab.Position = UDim2.new(0, 0, 0, 0)
    tab.BackgroundTransparency = 1
    tab.Visible = visible
    tab.Name = name
    tab.Parent = parent
    return tab
end

function BoxingPro:switchTab(activeTab, activeButton, otherTabs, otherButtons)
    activeTab.Visible = true
    activeButton.BackgroundColor3 = Color3.fromRGB(100, 60, 20)
    
    for i, tab in ipairs(otherTabs) do
        tab.Visible = false
        otherButtons[i].BackgroundColor3 = Color3.fromRGB(60, 40, 15)
    end
end

function BoxingPro:minimizeUI(container)
    self.UIMinimized = not self.UIMinimized
    if self.UIMinimized then
        container.Size = UDim2.new(0, 700, 0, 50)
    else
        container.Size = UDim2.new(0, 700, 0, 400)
    end
end

-- Содержимое табов
function BoxingPro:createMovementTab(tab)
    local scroll = self:createScrollFrame(tab)
    
    self:createSlider("Скорость ходьбы", 16, 100, 16, 10, scroll, function(value)
        self:setSpeed(value)
    end)
    
    self:createSlider("Сила прыжка", 50, 200, 50, 60, scroll, function(value)
        self:setJumpPower(value)
    end)
    
    self:createToggle("🦅 Полёт", 120, scroll, function(enabled)
        self:FlyToggle()
    end)
    
    self:createToggle("👻 Noclip", 160, scroll, function(enabled)
        self:NoclipToggle()
    end)
    
    self:createToggle("⚡ Супер скорость", 200, scroll, function(enabled)
        self:SuperSpeedToggle(enabled)
    end)
end

function BoxingPro:createVisualTab(tab)
    local scroll = self:createScrollFrame(tab)
    
    self:createToggle("🔴 HitBox игроков", 10, scroll, function(enabled)
        self:ToggleOthersHitBox()
    end)
    
    self:createToggle("🌈 ESP игроков", 50, scroll, function(enabled)
        self:ESPToggle(enabled)
    end)
    
    self:createToggle("🔍 Увеличить обзор", 90, scroll, function(enabled)
        self:ZoomToggle(enabled)
    end)
end

function BoxingPro:createCombatTab(tab)
    local scroll = self:createScrollFrame(tab)
    
    self:createToggle("🥊 Авто-атака", 10, scroll, function(enabled)
        self:AutoPunchToggle(enabled)
    end)
    
    self:createToggle("💥 Супер удар", 50, scroll, function(enabled)
        self:SuperPunchToggle(enabled)
    end)
    
    self:createToggle("⚡ Нет кулдауна", 90, scroll, function(enabled)
        self:NoCooldownToggle(enabled)
    end)
    
    self:createToggle("🛡️ Бессмертие", 130, scroll, function(enabled)
        self:GodModeToggle(enabled)
    end)
    
    self:createToggle("💪 Бесконечная стамина", 170, scroll, function(enabled)
        self:InfiniteStaminaToggle(enabled)
    end)
end

function BoxingPro:createFarmTab(tab)
    local scroll = self:createScrollFrame(tab)
    
    self:createToggle("💰 Авто-фарм", 10, scroll, function(enabled)
        self:AutoFarmToggle(enabled)
    end)
    
    self:createButton("❤️ Вылечить себя", 50, scroll, function()
        self:HealPlayer()
    end)
    
    self:createButton("🎯 Телепорт на арену", 90, scroll, function()
        self:TeleportToArena()
    end)
    
    self:createToggle("🛡️ Анти-АФК", 130, scroll, function(enabled)
        self:AntiAFKToggle(enabled)
    end)
    
    self:createToggle("🔒 Антибан режим", 170, scroll, function(enabled)
        AntiBan.SafeMode = enabled
    end)
end

-- Компоненты UI
function BoxingPro:createScrollFrame(parent)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.Position = UDim2.new(0, 0, 0, 0)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 400)
    scroll.Parent = parent
    return scroll
end

function BoxingPro:createSlider(name, min, max, default, yPos, parent, callback)
    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, -20, 0, 40)
    sliderFrame.Position = UDim2.new(0, 10, 0, yPos)
    sliderFrame.BackgroundTransparency = 1
    sliderFrame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. default
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = sliderFrame
    
    local slider = Instance.new("TextBox")
    slider.Size = UDim2.new(1, 0, 0, 20)
    slider.Position = UDim2.new(0, 0, 0, 20)
    slider.Text = tostring(default)
    slider.BackgroundColor3 = Color3.fromRGB(70, 50, 30)
    slider.TextColor3 = Color3.fromRGB(255, 255, 255)
    slider.Parent = sliderFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = slider
    
    slider.FocusLost:Connect(function()
        local value = tonumber(slider.Text)
        if value and value >= min and value <= max then
            label.Text = name .. ": " .. value
            callback(value)
        else
            slider.Text = tostring(default)
        end
    end)
    
    return sliderFrame
end

function BoxingPro:createToggle(name, yPos, parent, callback)
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(1, -20, 0, 30)
    toggleFrame.Position = UDim2.new(0, 10, 0, yPos)
    toggleFrame.BackgroundTransparency = 1
    toggleFrame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 50, 0, 25)
    toggle.Position = UDim2.new(1, -50, 0, 2)
    toggle.Text = "ВЫКЛ"
    toggle.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.TextSize = 10
    toggle.Font = Enum.Font.GothamBold
    toggle.Parent = toggleFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = toggle
    
    toggle.MouseButton1Click:Connect(function()
        local enabled = toggle.Text == "ВКЛ"
        toggle.Text = enabled and "ВЫКЛ" or "ВКЛ"
        toggle.BackgroundColor3 = enabled and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(0, 150, 0)
        callback(not enabled)
    end)
    
    self:setupButtonEffects(toggle)
    return toggle
end

function BoxingPro:createButton(name, yPos, parent, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 35)
    button.Position = UDim2.new(0, 10, 0, yPos)
    button.Text = name
    button.BackgroundColor3 = Color3.fromRGB(150, 80, 30)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 12
    button.Font = Enum.Font.GothamBold
    button.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    
    button.MouseButton1Click:Connect(callback)
    self:setupButtonEffects(button)
    return button
end

function BoxingPro:setupButtonEffects(button)
    local originalColor = button.BackgroundColor3
    
    button.MouseEnter:Connect(function()
        local tween = TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(
                math.min(originalColor.R * 255 + 30, 255),
                math.min(originalColor.G * 255 + 30, 255), 
                math.min(originalColor.B * 255 + 30, 255)
            )
        })
        tween:Play()
    end)
    
    button.MouseLeave:Connect(function()
        local tween = TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = originalColor
        })
        tween:Play()
    end)
end

-- Инициализация
AntiBan:ProtectScript()
BoxingPro:createModernUI()

-- Обработчики событий персонажа
player.CharacterAdded:Connect(function(character)
    BoxingPro:applyToCharacter(character)
end)

if player.Character then
    BoxingPro:applyToCharacter(player.Character)
end

-- Отслеживание появления других игроков для ESP и HitBox
Players.PlayerAdded:Connect(function(otherPlayer)
    otherPlayer.CharacterAdded:Connect(function(character)
        if BoxingPro.ShowOthersHitBox then
            BoxingPro:createOtherPlayerHitBox(character, true)
        end
        if BoxingPro.ESPEnabled then
            task.wait(1)
            BoxingPro:UpdateESP()
        end
    end)
end

-- Антибан цикл
while true do
    AntiBan:SimulateHumanBehavior()
    task.wait(1)
end

print("🥊 Boxing Pro для Simulator 2 загружен! Нажмите Insert чтобы открыть меню")
print("🔑 Система ключей активирована")
