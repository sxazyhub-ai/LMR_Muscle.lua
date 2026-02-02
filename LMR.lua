local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Variables de personaje
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Configuración Auto Fuerza
local PET_NAME = "Swift Samurai"
local ROCK_NAME = "Rock5M"
local PROTEIN_EGG_NAME = "ProteinEgg"
local BASE_REP_SPEED = 1000
local SWIFT_SAMURAI_REP_SPEED = 2000
local PROTEIN_EGG_INTERVAL = 30 * 60
local DOUBLE_REP_MULTIPLIER = 2

local hasSwiftSamurai = false
local lastProteinEggTime = 0
local isAutoRepEnabled = false
local hasDoubleRepPass = true
local repAccumulator = 0

-- Configuración Auto Rebirth
local isAutoRebirthEnabled = false

-- Toggle para quitar partículas
local disableParticles = false

-- Funciones Auto Fuerza
local function equipPet()
    hasSwiftSamurai = false
    if LocalPlayer:FindFirstChild("petsFolder") and LocalPlayer.petsFolder:FindFirstChild("Unique") then
        for _, pet in pairs(LocalPlayer.petsFolder.Unique:GetChildren()) do
            if pet.Name == PET_NAME then
                ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet", pet)
                hasSwiftSamurai = true
                break
            end
        end
    end
end

local function eatProteinEgg()
    if LocalPlayer:FindFirstChild("Backpack") then
        for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
            if item.Name == PROTEIN_EGG_NAME then
                ReplicatedStorage.rEvents.eatEvent:FireServer("eat", item)
                break
            end
        end
    end
end

local function hitRock()
    local rock = Workspace:FindFirstChild(ROCK_NAME)
    if rock then
        HumanoidRootPart.CFrame = rock.CFrame * CFrame.new(0,0,-5)
        ReplicatedStorage.rEvents.hitEvent:FireServer("hit", rock)
    end
end

-- Funciones Auto Rebirth
local function unequipAllPets()
    if LocalPlayer:FindFirstChild("petsFolder") then
        for _, folder in pairs(LocalPlayer.petsFolder:GetChildren()) do
            if folder:IsA("Folder") then
                for _, pet in pairs(folder:GetChildren()) do
                    ReplicatedStorage.rEvents.equipPetEvent:FireServer("unequipPet", pet)
                end
            end
        end
    end
end

local function equipSpecificPet(petName)
    unequipAllPets()
    task.wait(0.1)
    if LocalPlayer.petsFolder:FindFirstChild("Unique") then
        for _, pet in pairs(LocalPlayer.petsFolder.Unique:GetChildren()) do
            if pet.Name == petName then
                ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet", pet)
            end
        end
    end
end

local function findMachine(name)
    local machine = Workspace:FindFirstChild(name)
    if not machine then
        for _, folder in pairs(Workspace:GetChildren()) do
            if folder:IsA("Folder") and folder.Name:find("machines") then
                machine = folder:FindFirstChild(name)
                if machine then break end
            end
        end
    end
    return machine
end

local function pressE()
    local vim = game:GetService("VirtualInputManager")
    vim:SendKeyEvent(true, "E", false, game)
    task.wait(0.1)
    vim:SendKeyEvent(false, "E", false, game)
end

-- Reconexión
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
end)

-- Función robusta para quitar partículas de fuerza
local function removeForceParticles()
    if not disableParticles then return end
    local char = LocalPlayer.Character
    if char then
        for _, obj in pairs(char:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                obj.Enabled = false
                obj:Destroy()
            end
        end
    end
    -- Limpiar workspace por si hay efectos clonados
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
            obj:Destroy()
        end
    end
end

-- Ejecutar cada frame
RunService.Heartbeat:Connect(removeForceParticles)

-- GUI principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MuscleScriptGUI"
screenGui.Parent = LocalPlayer.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0,200,0,220)
mainFrame.Position = UDim2.new(0,50,0,50)
mainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Título
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1,0,0,30)
titleLabel.Position = UDim2.new(0,0,0,0)
titleLabel.BackgroundColor3 = Color3.fromRGB(20,20,20)
titleLabel.BorderSizePixel = 0
titleLabel.Text = "LMR"
titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.TextScaled = true
titleLabel.Parent = mainFrame

-- Botón minimizar
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0,30,0,30)
minimizeButton.Position = UDim2.new(1,-30,0,0)
minimizeButton.BackgroundColor3 = Color3.fromRGB(180,0,0)
minimizeButton.Text = "-"
minimizeButton.TextColor3 = Color3.fromRGB(255,255,255)
minimizeButton.Parent = mainFrame

local isMinimized = false
minimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    for _, child in pairs(mainFrame:GetChildren()) do
        if child ~= titleLabel and child ~= minimizeButton then
            child.Visible = not isMinimized
        end
    end
end)

-- Drag
local dragging = false
local dragInput, mousePos, framePos
titleLabel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        mousePos = input.Position
        framePos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
titleLabel.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - mousePos
        mainFrame.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X, framePos.Y.Scale, framePos.Y.Offset + delta.Y)
    end
end)

-- Botones
local function createButton(name, posY, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0,180,0,30)
    btn.Position = UDim2.new(0,10,0,posY)
    btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Text = text
    btn.Parent = mainFrame
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local autoRepButton = createButton("AutoRep", 40, "Auto Fuerza OFF", function()
    isAutoRepEnabled = not isAutoRepEnabled
    autoRepButton.Text = isAutoRepEnabled and "Auto Fuerza ON" or "Auto Fuerza OFF"
end)

local autoRebirthButton = createButton("AutoRebirth", 80, "Auto Rebirth OFF", function()
    isAutoRebirthEnabled = not isAutoRebirthEnabled
    autoRebirthButton.Text = isAutoRebirthEnabled and "Auto Rebirth ON" or "Auto Rebirth OFF"
end)

local particleToggleButton = createButton("Particles", 120, "Partículas OFF", function()
    disableParticles = not disableParticles
    particleToggleButton.Text = disableParticles and "Partículas ON" or "Partículas OFF"
end)

-- Loop Auto Fuerza
task.spawn(function()
    equipPet()
    while true do
        local dt = task.wait(0.03)
        if isAutoRepEnabled then
            local targetSpeed = SWIFT_SAMURAI_REP_SPEED
            if hasDoubleRepPass then
                targetSpeed = targetSpeed * DOUBLE_REP_MULTIPLIER
            end
            repAccumulator = repAccumulator + (targetSpeed * dt)
            local reps = math.floor(repAccumulator)
            if reps > 0 then
                for _=1,reps do
                    LocalPlayer.muscleEvent:FireServer("rep")
                end
                repAccumulator = repAccumulator - reps
            end

            if tick() - lastProteinEggTime >= PROTEIN_EGG_INTERVAL then
                eatProteinEgg()
                lastProteinEggTime = tick()
            end

            if tick() % 5 < 0.1 then
                hitRock()
            end
        end
    end
end)

-- Loop Auto Rebirth
task.spawn(function()
    while true do
        task.wait()
        if isAutoRebirthEnabled then
            local rebirths = LocalPlayer.leaderstats.Rebirths.Value
            local targetStrength = 10000 + (5000 * rebirths)
            if LocalPlayer.ultimatesFolder:FindFirstChild("Golden Rebirth") then
                local golden = LocalPlayer.ultimatesFolder["Golden Rebirth"].Value
                targetStrength = math.floor(targetStrength * (1 - (golden*0.1)))
            end

            equipSpecificPet("Swift Samurai")
            task.wait(0.1)
            while LocalPlayer.leaderstats.Strength.Value < targetStrength do
                for i=1,10 do
                    LocalPlayer.muscleEvent:FireServer("rep")
                end
                task.wait()
            end

            equipSpecificPet("Tribal Overlord")
            local machine = findMachine("Jungle Bar Lift")
            if machine and machine:FindFirstChild("interactSeat") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = machine.interactSeat.CFrame * CFrame.new(0,3,0)
                repeat
                    task.wait(0.1)
                    pressE()
                until LocalPlayer.Character.Humanoid.Sit
            end

            local currentRebirths = LocalPlayer.leaderstats.Rebirths.Value
            repeat
                ReplicatedStorage.rEvents.rebirthRemote:InvokeServer("rebirthRequest")
                task.wait(0.1)
            until LocalPlayer.leaderstats.Rebirths.Value > currentRebirths
            task.wait()
        end
    end
end)local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Variables de personaje
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- Configuración Auto Fuerza
local PET_NAME = "Swift Samurai"
local ROCK_NAME = "Rock5M"
local PROTEIN_EGG_NAME = "ProteinEgg"
local BASE_REP_SPEED = 1000
local SWIFT_SAMURAI_REP_SPEED = 2000
local PROTEIN_EGG_INTERVAL = 30 * 60
local DOUBLE_REP_MULTIPLIER = 2

local hasSwiftSamurai = false
local lastProteinEggTime = 0
local isAutoRepEnabled = false
local hasDoubleRepPass = true
local repAccumulator = 0

-- Configuración Auto Rebirth
local isAutoRebirthEnabled = false

-- Toggle para quitar partículas
local disableParticles = false

-- Funciones Auto Fuerza
local function equipPet()
    hasSwiftSamurai = false
    if LocalPlayer:FindFirstChild("petsFolder") and LocalPlayer.petsFolder:FindFirstChild("Unique") then
        for _, pet in pairs(LocalPlayer.petsFolder.Unique:GetChildren()) do
            if pet.Name == PET_NAME then
                ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet", pet)
                hasSwiftSamurai = true
                break
            end
        end
    end
end

local function eatProteinEgg()
    if LocalPlayer:FindFirstChild("Backpack") then
        for _, item in pairs(LocalPlayer.Backpack:GetChildren()) do
            if item.Name == PROTEIN_EGG_NAME then
                ReplicatedStorage.rEvents.eatEvent:FireServer("eat", item)
                break
            end
        end
    end
end

local function hitRock()
    local rock = Workspace:FindFirstChild(ROCK_NAME)
    if rock then
        HumanoidRootPart.CFrame = rock.CFrame * CFrame.new(0,0,-5)
        ReplicatedStorage.rEvents.hitEvent:FireServer("hit", rock)
    end
end

-- Funciones Auto Rebirth
local function unequipAllPets()
    if LocalPlayer:FindFirstChild("petsFolder") then
        for _, folder in pairs(LocalPlayer.petsFolder:GetChildren()) do
            if folder:IsA("Folder") then
                for _, pet in pairs(folder:GetChildren()) do
                    ReplicatedStorage.rEvents.equipPetEvent:FireServer("unequipPet", pet)
                end
            end
        end
    end
end

local function equipSpecificPet(petName)
    unequipAllPets()
    task.wait(0.1)
    if LocalPlayer.petsFolder:FindFirstChild("Unique") then
        for _, pet in pairs(LocalPlayer.petsFolder.Unique:GetChildren()) do
            if pet.Name == petName then
                ReplicatedStorage.rEvents.equipPetEvent:FireServer("equipPet", pet)
            end
        end
    end
end

local function findMachine(name)
    local machine = Workspace:FindFirstChild(name)
    if not machine then
        for _, folder in pairs(Workspace:GetChildren()) do
            if folder:IsA("Folder") and folder.Name:find("machines") then
                machine = folder:FindFirstChild(name)
                if machine then break end
            end
        end
    end
    return machine
end

local function pressE()
    local vim = game:GetService("VirtualInputManager")
    vim:SendKeyEvent(true, "E", false, game)
    task.wait(0.1)
    vim:SendKeyEvent(false, "E", false, game)
end

-- Reconexión
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
end)

-- Función robusta para quitar partículas de fuerza
local function removeForceParticles()
    if not disableParticles then return end
    local char = LocalPlayer.Character
    if char then
        for _, obj in pairs(char:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                obj.Enabled = false
                obj:Destroy()
            end
        end
    end
    -- Limpiar workspace por si hay efectos clonados
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
            obj.Enabled = false
            obj:Destroy()
        end
    end
end

-- Ejecutar cada frame
RunService.Heartbeat:Connect(removeForceParticles)

-- GUI principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MuscleScriptGUI"
screenGui.Parent = LocalPlayer.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0,200,0,220)
mainFrame.Position = UDim2.new(0,50,0,50)
mainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Título
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1,0,0,30)
titleLabel.Position = UDim2.new(0,0,0,0)
titleLabel.BackgroundColor3 = Color3.fromRGB(20,20,20)
titleLabel.BorderSizePixel = 0
titleLabel.Text = "LMR"
titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.TextScaled = true
titleLabel.Parent = mainFrame

-- Botón minimizar
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0,30,0,30)
minimizeButton.Position = UDim2.new(1,-30,0,0)
minimizeButton.BackgroundColor3 = Color3.fromRGB(180,0,0)
minimizeButton.Text = "-"
minimizeButton.TextColor3 = Color3.fromRGB(255,255,255)
minimizeButton.Parent = mainFrame

local isMinimized = false
minimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    for _, child in pairs(mainFrame:GetChildren()) do
        if child ~= titleLabel and child ~= minimizeButton then
            child.Visible = not isMinimized
        end
    end
end)

-- Drag
local dragging = false
local dragInput, mousePos, framePos
titleLabel.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        mousePos = input.Position
        framePos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
titleLabel.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - mousePos
        mainFrame.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X, framePos.Y.Scale, framePos.Y.Offset + delta.Y)
    end
end)

-- Botones
local function createButton(name, posY, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0,180,0,30)
    btn.Position = UDim2.new(0,10,0,posY)
    btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Text = text
    btn.Parent = mainFrame
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local autoRepButton = createButton("AutoRep", 40, "Auto Fuerza OFF", function()
    isAutoRepEnabled = not isAutoRepEnabled
    autoRepButton.Text = isAutoRepEnabled and "Auto Fuerza ON" or "Auto Fuerza OFF"
end)

local autoRebirthButton = createButton("AutoRebirth", 80, "Auto Rebirth OFF", function()
    isAutoRebirthEnabled = not isAutoRebirthEnabled
    autoRebirthButton.Text = isAutoRebirthEnabled and "Auto Rebirth ON" or "Auto Rebirth OFF"
end)

local particleToggleButton = createButton("Particles", 120, "Partículas OFF", function()
    disableParticles = not disableParticles
    particleToggleButton.Text = disableParticles and "Partículas ON" or "Partículas OFF"
end)

-- Loop Auto Fuerza
task.spawn(function()
    equipPet()
    while true do
        local dt = task.wait(0.03)
        if isAutoRepEnabled then
            local targetSpeed = SWIFT_SAMURAI_REP_SPEED
            if hasDoubleRepPass then
                targetSpeed = targetSpeed * DOUBLE_REP_MULTIPLIER
            end
            repAccumulator = repAccumulator + (targetSpeed * dt)
            local reps = math.floor(repAccumulator)
            if reps > 0 then
                for _=1,reps do
                    LocalPlayer.muscleEvent:FireServer("rep")
                end
                repAccumulator = repAccumulator - reps
            end

            if tick() - lastProteinEggTime >= PROTEIN_EGG_INTERVAL then
                eatProteinEgg()
                lastProteinEggTime = tick()
            end

            if tick() % 5 < 0.1 then
                hitRock()
            end
        end
    end
end)

-- Loop Auto Rebirth
task.spawn(function()
    while true do
        task.wait()
        if isAutoRebirthEnabled then
            local rebirths = LocalPlayer.leaderstats.Rebirths.Value
            local targetStrength = 10000 + (5000 * rebirths)
            if LocalPlayer.ultimatesFolder:FindFirstChild("Golden Rebirth") then
                local golden = LocalPlayer.ultimatesFolder["Golden Rebirth"].Value
                targetStrength = math.floor(targetStrength * (1 - (golden*0.1)))
            end

            equipSpecificPet("Swift Samurai")
            task.wait(0.1)
            while LocalPlayer.leaderstats.Strength.Value < targetStrength do
                for i=1,10 do
                    LocalPlayer.muscleEvent:FireServer("rep")
                end
                task.wait()
            end

            equipSpecificPet("Tribal Overlord")
            local machine = findMachine("Jungle Bar Lift")
            if machine and machine:FindFirstChild("interactSeat") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = machine.interactSeat.CFrame * CFrame.new(0,3,0)
                repeat
                    task.wait(0.1)
                    pressE()
                until LocalPlayer.Character.Humanoid.Sit
            end

            local currentRebirths = LocalPlayer.leaderstats.Rebirths.Value
            repeat
                ReplicatedStorage.rEvents.rebirthRemote:InvokeServer("rebirthRequest")
                task.wait(0.1)
            until LocalPlayer.leaderstats.Rebirths.Value > currentRebirths
            task.wait()
        end
    end
end)
