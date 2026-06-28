-- Deobf By Nxisy Leaked in Nxisy Sources
-- RXXX LAGGER - Final Cleaned Payload (Light Blue Theme + Naruto Background)

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Configurações
local configFileName = "RXXXLagger_Keybind.json"
local currentToggleType = "Keyboard"
local currentToggleKey = Enum.KeyCode.V
local isLagging = false
local isWaitingForKey = false

-- Configurações de lag (intensidade)
local lagSettings = {
    TableIncrease = 0.005,
    Tries = 1,
    LoopWaitTime = 0.125,
    PartsPerLoop = 30  -- quantidade de partes criadas por ciclo
}

-- ==========================================
--         FUNÇÕES DE LAG (GENÉRICAS)
-- ==========================================

-- 1) Flood de remotes (tenta qualquer remote com "BlockList" ou genérico)
local function fireLagRemote()
    local targetRemote = pcall(function()
        return ReplicatedStorage:WaitForChild("SetPlayerBlockList", 3)
    end) and ReplicatedStorage:FindFirstChild("SetPlayerBlockList")
    
    if not targetRemote then
        -- Fallback: tenta qualquer RemoteEvent/Function no ReplicatedStorage
        for _, child in pairs(ReplicatedStorage:GetChildren()) do
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") or child:IsA("UnreliableRemoteEvent") then
                targetRemote = child
                break
            end
        end
    end
    
    if targetRemote then
        local data = generateLagPayload(lagSettings.TableIncrease)
        for i = 1, lagSettings.Tries do
            pcall(function()
                if targetRemote:IsA("RemoteEvent") or targetRemote:IsA("UnreliableRemoteEvent") then
                    targetRemote:FireServer(data)
                elseif targetRemote:IsA("RemoteFunction") then
                    targetRemote:InvokeServer(data)
                end
            end)
        end
    end
end

-- Gera tabelas aninhadas para sobrecarga de memória
local function generateLagPayload(intensity)
    local payloadData = {}
    local nestedStructure = {}
    table.insert(nestedStructure, {})
    local activeNode = nestedStructure[1]
    for i = 1, intensity do
        local newNode = {}
        table.insert(activeNode, newNode)
        activeNode = newNode
    end
    local limit = 25000 / (intensity + 2)
    for i = 1, limit do
        table.insert(payloadData, nestedStructure)
        if i % 3000 == 0 then task.wait() end
    end
    return payloadData
end

-- 2) Criação massiva de partes (lag visual/físico em qualquer jogo)
local function spawnLagParts(count)
    for _ = 1, count do
        local part = Instance.new("Part")
        part.Size = Vector3.new(math.random(1, 10), math.random(1, 10), math.random(1, 10))
        part.Position = Vector3.new(
            math.random(-100, 100),
            math.random(-50, 50),
            math.random(-100, 100)
        )
        part.Anchored = false
        part.Material = Enum.Material[{"Plastic", "Wood", "Metal", "Neon"}[math.random(1,4)]]
        part.BrickColor = BrickColor.Random()
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.CanCollide = true
        part.Parent = Workspace

        -- Adiciona um efeito extra com um MeshPart (opcional)
        if math.random() < 0.3 then
            local mesh = Instance.new("SpecialMesh")
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = "rbxasset://fonts/torso.mesh"  -- mesh padrão
            mesh.Scale = Vector3.new(math.random(1,3), math.random(1,3), math.random(1,3))
            mesh.Parent = part
        end
    end
end

-- 3) Otimização do cliente (mantida para reduzir FPS do próprio cliente – ajuda a dar lag)
local function optimizeClientPerformance()
    for _, desc in pairs(Workspace:GetDescendants()) do
        if desc:IsA("Texture") or desc:IsA("Decal") then
            desc:Destroy()
        elseif desc:IsA("Part") then
            if desc.Material ~= Enum.Material.Neon and desc.Material ~= Enum.Material.ForceField then
                desc.Material = Enum.Material.SmoothPlastic
            end
        end
    end
end

-- ==========================================
--            LOOP PRINCIPAL DE LAG
-- ==========================================
local function lagLoop()
    while isLagging do
        pcall(function()
            local networkClient = game:GetService("NetworkClient")
            networkClient:SetOutgoingKBPSLimit(math.huge)
        end)

        task.spawn(fireLagRemote)
        task.spawn(function() spawnLagParts(lagSettings.PartsPerLoop) end)
        
        task.wait(lagSettings.LoopWaitTime)
    end
end

local lagThread
local function startLagging()
    if lagThread then return end
    isLagging = true
    lagThread = task.spawn(lagLoop)
end

local function stopLagging()
    isLagging = false
    lagThread = nil
end

-- ==========================================
--         SALVAR/CARREGAR KEYBIND
-- ==========================================
local function saveKeybind()
    local data = { toggleType = currentToggleType, toggleKey = tostring(currentToggleKey) }
    pcall(writefile, configFileName, HttpService:JSONEncode(data))
end

local function loadKeybind()
    local success, content = pcall(readfile, configFileName)
    if success then
        local decoded = HttpService:JSONDecode(content)
        if decoded and decoded.toggleType and decoded.toggleKey then
            currentToggleType = decoded.toggleType
            pcall(function()
                currentToggleKey = Enum.KeyCode[decoded.toggleKey:gsub("Enum.KeyCode.", "")]
            end)
        end
    end
end

-- Executa otimização e carrega keybind
optimizeClientPerformance()
loadKeybind()

-- ==========================================
--                GUI (AZUL CLARO)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RXXXLagger"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 280, 0, 190)
MainFrame.Position = UDim2.new(0, 20, 0, 20)
MainFrame.BackgroundColor3 = Color3.fromRGB(173, 216, 230) -- azul claro
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- Fundo com imagem do Naruto
local NarutoImage = Instance.new("ImageLabel")
NarutoImage.Size = UDim2.new(1, 0, 1, 0)
NarutoImage.Position = UDim2.new(0, 0, 0, 0)
NarutoImage.BackgroundTransparency = 1
NarutoImage.Image = "https://i.imgur.com/3bQ4R9T.png" -- URL de imagem do Naruto (transparente)
NarutoImage.ScaleType = Enum.ScaleType.Fit
NarutoImage.Parent = MainFrame

-- Título
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -36, 0, 28)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "RXXX LAGGER"
TitleLabel.TextColor3 = Color3.fromRGB(0, 50, 100) -- azul escuro para contraste
TitleLabel.TextSize = 12
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = MainFrame

-- Botão fechar
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 20, 0, 20)
CloseButton.Position = UDim2.new(1, -26, 0, 4)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "−"
CloseButton.TextColor3 = Color3.fromRGB(0, 50, 100)
CloseButton.TextSize = 20
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = MainFrame
CloseButton.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Separador
local Separator = Instance.new("Frame")
Separator.Size = UDim2.new(1, -20, 0, 1)
Separator.Position = UDim2.new(0, 10, 0, 28)
Separator.BackgroundColor3 = Color3.fromRGB(100, 180, 230)
Separator.Parent = MainFrame

-- Header LAGGER
local LaggerHeader = Instance.new("TextLabel")
LaggerHeader.Size = UDim2.new(1, -20, 0, 16)
LaggerHeader.Position = UDim2.new(0, 10, 0, 34)
LaggerHeader.BackgroundTransparency = 1
LaggerHeader.Text = "LAGGER"
LaggerHeader.TextColor3 = Color3.fromRGB(0, 40, 80)
LaggerHeader.TextSize = 9
LaggerHeader.Font = Enum.Font.GothamBold
LaggerHeader.TextXAlignment = Enum.TextXAlignment.Left
LaggerHeader.Parent = MainFrame

-- Toggle Row
local ToggleRow = Instance.new("Frame")
ToggleRow.Size = UDim2.new(1, -20, 0, 34)
ToggleRow.Position = UDim2.new(0, 10, 0, 52)
ToggleRow.BackgroundColor3 = Color3.fromRGB(220, 240, 255)
ToggleRow.Parent = MainFrame
Instance.new("UICorner", ToggleRow).CornerRadius = UDim.new(0, 6)

local ToggleLabel = Instance.new("TextLabel")
ToggleLabel.Size = UDim2.new(1, -55, 1, 0)
ToggleLabel.Position = UDim2.new(0, 8, 0, 0)
ToggleLabel.BackgroundTransparency = 1
ToggleLabel.Text = "Enable Lagger"
ToggleLabel.TextColor3 = Color3.fromRGB(0, 40, 80)
ToggleLabel.TextSize = 11
ToggleLabel.Font = Enum.Font.Gotham
ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
ToggleLabel.Parent = ToggleRow

local ToggleTrack = Instance.new("Frame")
ToggleTrack.Size = UDim2.new(0, 34, 0, 18)
ToggleTrack.Position = UDim2.new(1, -42, 0.5, -9)
ToggleTrack.BackgroundColor3 = Color3.fromRGB(180, 210, 230)
ToggleTrack.Parent = ToggleRow
Instance.new("UICorner", ToggleTrack).CornerRadius = UDim.new(1, 0)

local ToggleKnob = Instance.new("Frame")
ToggleKnob.Size = UDim2.new(0, 12, 0, 12)
ToggleKnob.Position = UDim2.new(0, 3, 0.5, -6)
ToggleKnob.BackgroundColor3 = Color3.fromRGB(80, 120, 180)
ToggleKnob.Parent = ToggleTrack
Instance.new("UICorner", ToggleKnob).CornerRadius = UDim.new(1, 0)

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(1, 0, 1, 0)
ToggleButton.BackgroundTransparency = 1
ToggleButton.Text = ""
ToggleButton.Parent = ToggleTrack

local function updateToggleVisuals(state)
    local tweenInfo = TweenInfo.new(0.15)
    if state then
        TweenService:Create(ToggleTrack, tweenInfo, {BackgroundColor3 = Color3.fromRGB(100, 200, 255)}):Play()
        TweenService:Create(ToggleKnob, tweenInfo, {Position = UDim2.new(0, 19, 0.5, -6), BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()
        startLagging()
    else
        TweenService:Create(ToggleTrack, tweenInfo, {BackgroundColor3 = Color3.fromRGB(180, 210, 230)}):Play()
        TweenService:Create(ToggleKnob, tweenInfo, {Position = UDim2.new(0, 3, 0.5, -6), BackgroundColor3 = Color3.fromRGB(80, 120, 180)}):Play()
        stopLagging()
    end
end

ToggleButton.MouseButton1Click:Connect(function()
    updateToggleVisuals(not isLagging)
end)

-- Keybind Row
local KeybindHeader = Instance.new("TextLabel")
KeybindHeader.Size = UDim2.new(1, -20, 0, 16)
KeybindHeader.Position = UDim2.new(0, 10, 0, 94)
KeybindHeader.BackgroundTransparency = 1
KeybindHeader.Text = "KEYBIND"
KeybindHeader.TextColor3 = Color3.fromRGB(0, 40, 80)
KeybindHeader.TextSize = 9
KeybindHeader.Font = Enum.Font.GothamBold
KeybindHeader.TextXAlignment = Enum.TextXAlignment.Left
KeybindHeader.Parent = MainFrame

local KeybindRow = Instance.new("Frame")
KeybindRow.Size = UDim2.new(1, -20, 0, 34)
KeybindRow.Position = UDim2.new(0, 10, 0, 112)
KeybindRow.BackgroundColor3 = Color3.fromRGB(220, 240, 255)
KeybindRow.Parent = MainFrame
Instance.new("UICorner", KeybindRow).CornerRadius = UDim.new(0, 6)

local KeybindLabel = Instance.new("TextLabel")
KeybindLabel.Size = UDim2.new(1, -50, 1, 0)
KeybindLabel.Position = UDim2.new(0, 8, 0, 0)
KeybindLabel.BackgroundTransparency = 1
KeybindLabel.Text = "Toggle Key"
KeybindLabel.TextColor3 = Color3.fromRGB(0, 40, 80)
KeybindLabel.TextSize = 11
KeybindLabel.Font = Enum.Font.Gotham
KeybindLabel.TextXAlignment = Enum.TextXAlignment.Left
KeybindLabel.Parent = KeybindRow

local BindDisplay = Instance.new("TextLabel")
BindDisplay.Size = UDim2.new(0, 120, 1, 0)
BindDisplay.Position = UDim2.new(1, -126, 0, 0)
BindDisplay.BackgroundTransparency = 1
BindDisplay.TextColor3 = Color3.fromRGB(0, 40, 80)
BindDisplay.TextSize = 11
BindDisplay.Font = Enum.Font.GothamBold
BindDisplay.TextXAlignment = Enum.TextXAlignment.Right
BindDisplay.Parent = KeybindRow

local BindButton = Instance.new("TextButton")
BindButton.Size = UDim2.new(1, 0, 1, 0)
BindButton.BackgroundTransparency = 1
BindButton.Text = ""
BindButton.Parent = KeybindRow

local function renderKeyText()
    local cleanName = tostring(currentToggleKey):gsub("Enum.KeyCode.", "")
    if currentToggleType == "Keyboard" then
        BindDisplay.Text = cleanName
    else
        BindDisplay.Text = "Gamepad: " .. cleanName
    end
end

BindButton.MouseButton1Click:Connect(function()
    if isWaitingForKey then return end
    isWaitingForKey = true
    BindDisplay.Text = "..."
    BindDisplay.TextColor3 = Color3.fromRGB(255,255,255)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if isWaitingForKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            currentToggleType = "Keyboard"
            currentToggleKey = input.KeyCode
            isWaitingForKey = false
            BindDisplay.TextColor3 = Color3.fromRGB(0, 40, 80)
            renderKeyText()
            saveKeybind()
        elseif string.match(tostring(input.UserInputType), "Gamepad") then
            currentToggleType = "Gamepad"
            currentToggleKey = input.KeyCode
            isWaitingForKey = false
            BindDisplay.TextColor3 = Color3.fromRGB(0, 40, 80)
            renderKeyText()
            saveKeybind()
        end
    else
        if not gameProcessed then
            if currentToggleType == "Keyboard" and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == currentToggleKey then
                updateToggleVisuals(not isLagging)
            elseif currentToggleType == "Gamepad" and string.match(tostring(input.UserInputType), "Gamepad") and input.KeyCode == currentToggleKey then
                updateToggleVisuals(not isLagging)
            end
        end
    end
end)

renderKeyText()
