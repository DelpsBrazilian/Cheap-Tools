local SN = loadstring(game:HttpGet("https://scriptnow.net/ui/v1.luau"))()

-- Serviços
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer

-- Configurações
local Config = {
    PlayerESP = false,
    EntityESP = false,
    ItemESP = false,
    SpeedEnabled = false,
    Speed = 16,
    FullBright = false,
    FOV = 120
}

local Highlights = {}
local OriginalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

-- Interface
local Window = SN:CreateWindow({
    Title = "Cheap Doors Tools",
    Subtitle = "Visual, movimento e câmera",
    ToggleKey = Enum.KeyCode.RightShift,
    Size = UDim2.fromOffset(500, 390),
    Theme = "Dark"
})

local VisualTab = Window:CreateTab("Visual")
local MovementTab = Window:CreateTab("Movimento")
local ItemsTab = Window:CreateTab("Itens")

-- Funções auxiliares
local function CreateESP(object, color, label)
    if not object or not object.Parent then return end
    if Highlights[object] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "CheapDoorsESP"
    highlight.Adornee = object
    highlight.FillColor = color
    highlight.OutlineColor = color
    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = object

    local adornee = object:FindFirstChild("Head")
        or object:FindFirstChildWhichIsA("BasePart")

    local billboard

    if adornee then
        billboard = Instance.new("BillboardGui")
        billboard.Name = "CheapDoorsLabel"
        billboard.Adornee = adornee
        billboard.Size = UDim2.fromOffset(150, 30)
        billboard.StudsOffset = Vector3.new(0, 2.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = object

        local text = Instance.new("TextLabel")
        text.Size = UDim2.fromScale(1, 1)
        text.BackgroundTransparency = 1
        text.Text = label or object.Name
        text.TextColor3 = color
        text.TextStrokeTransparency = 0.2
        text.TextScaled = true
        text.Font = Enum.Font.GothamBold
        text.Parent = billboard
    end

    Highlights[object] = {
        Highlight = highlight,
        Billboard = billboard
    }
end

local function RemoveESP(object)
    local data = Highlights[object]
    if not data then return end

    if data.Highlight then data.Highlight:Destroy() end
    if data.Billboard then data.Billboard:Destroy() end

    Highlights[object] = nil
end

local function ClearESP()
    for object in pairs(Highlights) do
        RemoveESP(object)
    end
end

-- ESP de pessoas
local function UpdatePlayers()
    if not Config.PlayerESP then return end

    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= Player and otherPlayer.Character then
            CreateESP(
                otherPlayer.Character,
                Color3.fromRGB(255, 100, 180),
                otherPlayer.Name
            )
        end
    end
end

-- Entidades reconhecidas
local EntityNames = {
    "rush", "ambush", "screech", "eyes", "seek",
    "figure", "dupe", "halt", "hide", "jack",
    "timothy", "dread", "sally", "shadow",
    "jeff", "skeleton", "albert", "glitch"
}

local function IsEntity(object)
    local name = object.Name:lower()

    for _, entityName in ipairs(EntityNames) do
        if name:find(entityName, 1, true) then
            return true
        end
    end

    return false
end

local function UpdateEntities()
    if not Config.EntityESP then return end

    for _, object in ipairs(Workspace:GetDescendants()) do
        if object:IsA("Model") and IsEntity(object) then
            CreateESP(
                object,
                Color3.fromRGB(255, 70, 70),
                object.Name
            )
        end
    end
end

-- ESP de itens
local ItemNames = {
    "crucifix", "lighter", "flashlight", "vitamins",
    "lockpick", "skeletonkey", "bandage", "battery",
    "shears", "candle", "glowstick", "key"
}

local function IsItem(object)
    local name = object.Name:lower()

    for _, itemName in ipairs(ItemNames) do
        if name:find(itemName, 1, true) then
            return true
        end
    end

    return false
end

local function UpdateItems()
    if not Config.ItemESP then return end

    for _, object in ipairs(Workspace:GetDescendants()) do
        if (object:IsA("Tool") or object:IsA("Model")) and IsItem(object) then
            CreateESP(
                object,
                Color3.fromRGB(90, 220, 255),
                object.Name
            )
        end
    end
end

-- Atualização do ESP
task.spawn(function()
    while task.wait(1) do
        UpdatePlayers()
        UpdateEntities()
        UpdateItems()

        if not Config.PlayerESP
        and not Config.EntityESP
        and not Config.ItemESP then
            ClearESP()
        end
    end
end)

-- Movimento
local function ApplySpeed()
    local character = Player.Character
    if not character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and Config.SpeedEnabled then
        humanoid.WalkSpeed = Config.Speed
    end
end

RunService.Heartbeat:Connect(function()
    if Config.SpeedEnabled then
        ApplySpeed()
    end
end)

Player.CharacterAdded:Connect(function()
    task.wait(1)
    ApplySpeed()
end)

-- FullBright
local function SetFullBright(enabled)
    Config.FullBright = enabled

    if enabled then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    else
        Lighting.Brightness = OriginalLighting.Brightness
        Lighting.ClockTime = OriginalLighting.ClockTime
        Lighting.GlobalShadows = OriginalLighting.GlobalShadows
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    end
end

-- FOV
local function SetFOV(value)
    Config.FOV = value

    local camera = Workspace.CurrentCamera
    if camera then
        camera.FieldOfView = value
    end
end

-- ABA VISUAL
VisualTab:CreateSection("ESP")

VisualTab:CreateToggle("ESP de pessoas", false, function(value)
    Config.PlayerESP = value
    if not value then
        ClearESP()
    end
end)

VisualTab:CreateToggle("ESP de entidades", false, function(value)
    Config.EntityESP = value
    if not value then
        ClearESP()
    end
end)

VisualTab:CreateToggle("ESP de itens", false, function(value)
    Config.ItemESP = value
    if not value then
        ClearESP()
    end
end)

-- ABA MOVIMENTO
MovementTab:CreateSection("Velocidade")

MovementTab:CreateSlider(
    "Velocidade",
    16,
    50,
    16,
    function(value)
        Config.Speed = value
        ApplySpeed()
    end
)

MovementTab:CreateToggle("Manter velocidade", false, function(value)
    Config.SpeedEnabled = value
    ApplySpeed()
end)

MovementTab:CreateSection("Iluminação e câmera")

MovementTab:CreateToggle("FullBright", false, function(value)
    SetFullBright(value)
end)

MovementTab:CreateButton("FOV 120", function()
    SetFOV(120)
end)

MovementTab:CreateSlider(
    "FOV personalizado",
    70,
    120,
    120,
    function(value)
        SetFOV(value)
    end
)

-- ABA ITENS
ItemsTab:CreateSection("Localização")

ItemsTab:CreateLabel("ESP destaca itens encontrados no mapa.")
ItemsTab:CreateLabel("Inclui crucifixo, chaves, baterias e outros.")
ItemsTab:CreateLabel("Pegue os itens usando a coleta normal do jogo.")

ItemsTab:CreateButton("Limpar ESP", function()
    ClearESP()
end)

-- Câmera após respawn
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait(0.2)
    SetFOV(Config.FOV)
end)

Window:SelectTab("Visual")
