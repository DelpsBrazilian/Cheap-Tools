
local SN = loadstring(game:HttpGet("https://scriptnow.net/ui/v1.luau"))()

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

local Window = SN:CreateWindow({
    Title = "Cheap Doors Tools",
    Subtitle = "Visual, movimento e câmera",
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(500, 390),
    Theme = "Dark"
})

local Visual = Window:CreateTab("Visual")
local Movement = Window:CreateTab("Movimento")
local Items = Window:CreateTab("Itens")

-- CONFIGURAÇÕES
local Speed = 24
local SpeedEnabled = false
local FOV = 120

local PlayerESP = false
local EntityESP = false
local ItemESP = false

local ESPObjects = {}

-- VELOCIDADE
local function SetSpeed(value)
    local Character = Player.Character
    if not Character then return end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    if Humanoid then
        Humanoid.WalkSpeed = value
    end
end

Movement:CreateSection("Velocidade")

Movement:CreateSlider({
    Name = "Velocidade",
    Min = 16,
    Max = 50,
    Default = 24,
    Step = 1,
    Callback = function(value)
        Speed = value
        if SpeedEnabled then
            SetSpeed(Speed)
        end
    end
})

Movement:CreateToggle({
    Name = "Ativar velocidade",
    Default = false,
    Callback = function(enabled)
        SpeedEnabled = enabled
        SetSpeed(enabled and Speed or 16)
    end
})

-- FULLBRIGHT
local OldLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

Movement:CreateToggle({
    Name = "FullBright",
    Default = false,
    Callback = function(enabled)
        if enabled then
            Lighting.Brightness = 3
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        else
            for property, value in pairs(OldLighting) do
                Lighting[property] = value
            end
        end
    end
})

-- FOV
Movement:CreateSlider({
    Name = "FOV",
    Min = 70,
    Max = 120,
    Default = 120,
    Step = 1,
    Callback = function(value)
        FOV = value
        if Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = value
        end
    end
})

-- ESP
local function ClearESP(kind)
    for object, data in pairs(ESPObjects) do
        if not kind or data.kind == kind then
            if data.highlight then
                data.highlight:Destroy()
            end
            if data.label then
                data.label:Destroy()
            end
            ESPObjects[object] = nil
        end
    end
end

local function AddESP(object, kind, color, name)
    if not object or not object.Parent or ESPObjects[object] then
        return
    end

    local part

    if object:IsA("Model") then
        part = object:FindFirstChild("Head")
            or object:FindFirstChild("HumanoidRootPart")
            or object:FindFirstChildWhichIsA("BasePart")
    elseif object:IsA("Tool") then
        part = object:FindFirstChild("Handle")
            or object:FindFirstChildWhichIsA("BasePart")
    elseif object:IsA("BasePart") then
        part = object
    end

    local highlight

    if object:IsA("Model") or object:IsA("BasePart") then
        highlight = Instance.new("Highlight")
        highlight.Adornee = object
        highlight.FillColor = color
        highlight.OutlineColor = color
        highlight.FillTransparency = 0.7
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = object
    end

    local label

    if part then
        label = Instance.new("BillboardGui")
        label.Adornee = part
        label.Size = UDim2.fromOffset(150, 25)
        label.StudsOffset = Vector3.new(0, 2, 0)
        label.AlwaysOnTop = true
        label.Parent = Player:WaitForChild("PlayerGui")

        local text = Instance.new("TextLabel")
        text.Size = UDim2.fromScale(1, 1)
        text.BackgroundTransparency = 1
        text.Text = name or object.Name
        text.TextColor3 = color
        text.TextStrokeTransparency = 0.2
        text.Font = Enum.Font.GothamBold
        text.TextSize = 13
        text.Parent = label
    end

    ESPObjects[object] = {
        kind = kind,
        highlight = highlight,
        label = label
    }
end

local EntityNames = {
    "rush", "ambush", "screech", "eyes",
    "seek", "figure", "dupe", "halt",
    "hide", "jack", "timothy", "dread",
    "sally", "shadow", "jeff", "skeleton",
    "glitch"
}

local ItemNames = {
    "lighter", "flashlight", "vitamin",
    "lockpick", "key", "candle",
    "shears", "bandage", "battery",
    "glowstick"
}

local function Matches(name, list)
    name = string.lower(name)

    for _, word in ipairs(list) do
        if string.find(name, word, 1, true) then
            return true
        end
    end

    return false
end

local function ScanPlayers()
    if not PlayerESP then
        ClearESP("player")
        return
    end

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= Player and other.Character then
            AddESP(
                other.Character,
                "player",
                Color3.fromRGB(255, 120, 190),
                other.DisplayName
            )
        end
    end
end

local function ScanEntities()
    if not EntityESP then
        ClearESP("entity")
        return
    end

    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("Model")
            and not (Player.Character and object == Player.Character)
            and Matches(object.Name, EntityNames) then

            AddESP(
                object,
                "entity",
                Color3.fromRGB(255, 85, 85),
                object.Name
            )
        end
    end
end

local function ScanItems()
    if not ItemESP then
        ClearESP("item")
        return
    end

    for _, object in ipairs(Workspace:GetDescendants()) do
        if (object:IsA("Tool") or object:IsA("Model"))
            and Matches(object.Name, ItemNames) then

            AddESP(
                object,
                "item",
                Color3.fromRGB(90, 220, 255),
                object.Name
            )
        end
    end
end

Visual:CreateSection("ESP")

Visual:CreateToggle({
    Name = "ESP de pessoas",
    Default = false,
    Callback = function(enabled)
        PlayerESP = enabled
        if not enabled then ClearESP("player") end
    end
})

Visual:CreateToggle({
    Name = "ESP de entidades",
    Default = false,
    Callback = function(enabled)
        EntityESP = enabled
        if not enabled then ClearESP("entity") end
    end
})

Visual:CreateToggle({
    Name = "ESP de itens",
    Default = false,
    Callback = function(enabled)
        ItemESP = enabled
        if not enabled then ClearESP("item") end
    end
})

-- ITENS
Items:CreateSection("Localização")

Items:CreateLabel(
    "Destaca itens que já estão disponíveis no mapa."
)

Items:CreateLabel(
    "A coleta continua sendo feita normalmente no jogo."
)

Items:CreateButton({
    Name = "Atualizar ESP",
    Callback = function()
        ScanItems()
    end
})

Items:CreateButton({
    Name = "Limpar ESP",
    Callback = function()
        PlayerESP = false
        EntityESP = false
        ItemESP = false
        ClearESP()
    end
})

-- ATUALIZAÇÃO
task.spawn(function()
    while task.wait(1) do
        if PlayerESP then ScanPlayers() end
        if EntityESP then ScanEntities() end
        if ItemESP then ScanItems() end
    end
end)

Player.CharacterAdded:Connect(function()
    task.wait(1)

    if SpeedEnabled then
        SetSpeed(Speed)
    end
end)

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait(0.2)

    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.FieldOfView = FOV
    end
end)

Window:SelectTab("Movimento")
