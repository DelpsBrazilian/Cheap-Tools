
-- Cheap Doors Tools | LinoriaLib

local Repo = "https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/"
local Library = loadstring(game:HttpGet(Repo .. "Library.lua"))()

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer

-- WINDOW
local Window = Library:CreateWindow({
    Title = "Cheap Doors Tools",
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2
})

local Tabs = {
    Visual = Window:AddTab("Visual"),
    Movimento = Window:AddTab("Movimento"),
    Itens = Window:AddTab("Itens"),
    Config = Window:AddTab("Configurações")
}

local VisualBox = Tabs.Visual:AddLeftGroupbox("ESP")
local MovementBox = Tabs.Movimento:AddLeftGroupbox("Movimento")
local CameraBox = Tabs.Movimento:AddRightGroupbox("Câmera")
local LightingBox = Tabs.Visual:AddRightGroupbox("Iluminação")
local ItemsBox = Tabs.Itens:AddLeftGroupbox("Localização")
local MenuBox = Tabs.Config:AddLeftGroupbox("Interface")

-- CONFIG
local Speed = 24
local SpeedEnabled = false
local FOV = 120

local PlayerESP = false
local EntityESP = false
local ItemESP = false

local ESPObjects = {}

-- SPEED
local function SetSpeed(value)
    local Character = Player.Character
    if not Character then return end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    if Humanoid then
        Humanoid.WalkSpeed = value
    end
end

MovementBox:AddSlider("SpeedSlider", {
    Text = "Velocidade",
    Default = 24,
    Min = 16,
    Max = 50,
    Rounding = 0,
    Suffix = " studs/s",
    Callback = function(value)
        Speed = value
        if SpeedEnabled then
            SetSpeed(value)
        end
    end
})

MovementBox:AddToggle("SpeedToggle", {
    Text = "Ativar velocidade",
    Default = false,
    Callback = function(value)
        SpeedEnabled = value
        SetSpeed(value and Speed or 16)
    end
})

-- FOV
CameraBox:AddSlider("FOVSlider", {
    Text = "Campo de visão",
    Default = 120,
    Min = 70,
    Max = 120,
    Rounding = 0,
    Callback = function(value)
        FOV = value
        if Workspace.CurrentCamera then
            Workspace.CurrentCamera.FieldOfView = value
        end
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

LightingBox:AddToggle("FullBright", {
    Text = "FullBright",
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

-- ESP FUNCTIONS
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

local function AddESP(object, kind, color, displayName)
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
        text.Text = displayName or object.Name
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

-- ENTITY AND ITEM NAMES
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

-- SCANNERS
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

-- VISUAL TAB
VisualBox:AddToggle("PlayerESP", {
    Text = "ESP de pessoas",
    Default = false,
    Callback = function(value)
        PlayerESP = value
        if not value then ClearESP("player") end
    end
})

VisualBox:AddToggle("EntityESP", {
    Text = "ESP de entidades",
    Default = false,
    Callback = function(value)
        EntityESP = value
        if not value then ClearESP("entity") end
    end
})

VisualBox:AddToggle("ItemESP", {
    Text = "ESP de itens",
    Default = false,
    Callback = function(value)
        ItemESP = value
        if not value then ClearESP("item") end
    end
})

-- ITEMS TAB
ItemsBox:AddLabel("Destaque de itens encontrados no mapa.", true)

ItemsBox:AddButton({
    Text = "Atualizar ESP",
    Func = function()
        ScanItems()
    end
})

ItemsBox:AddButton({
    Text = "Limpar ESP",
    Func = function()
        PlayerESP = false
        EntityESP = false
        ItemESP = false
        ClearESP()
    end
})

-- CONFIG TAB
MenuBox:AddLabel("Cheap Doors Tools")
MenuBox:AddLabel("RightShift para abrir ou fechar o menu.")

MenuBox:AddButton({
    Text = "Descarregar interface",
    Func = function()
        Library:Unload()
    end
})

MenuBox:AddLabel("Ajustes locais podem ser limitados pelo jogo.", true)

-- UPDATE LOOP
task.spawn(function()
    while task.wait(1) do
        if Library.Unloaded then
            break
        end

        if PlayerESP then ScanPlayers() end
        if EntityESP then ScanEntities() end
        if ItemESP then ScanItems() end
    end
end)

-- RESPAWN
Player.CharacterAdded:Connect(function()
    task.wait(1)

    if SpeedEnabled then
        SetSpeed(Speed)
    end
end)

-- CAMERA
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait(0.2)

    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.FieldOfView = FOV
    end
end)

-- MENU KEY
MenuBox:AddLabel("Tecla do menu"):AddKeyPicker("MenuKeybind", {
    Default = "RightShift",
    NoUI = true,
    Text = "Abrir/fechar menu"
})

Library.ToggleKeybind = Options.MenuKeybind
