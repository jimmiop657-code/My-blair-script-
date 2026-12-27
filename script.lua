print("Tarot Hub Script Loaded!")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

-- ====== CONFIG ======
local MIN_Y = 10
local MAX_Y = 150
local DEFAULT_Y = 20
local USE_TWEEN = true
local TWEEN_TIME = 0.4
-- ====================

local currentY = DEFAULT_Y
local isFloating = false
local floatConnection = nil
local espEnabled = false
local nightVisionEnabled = false
local speedBoostEnabled = false

local CURSED_NAMES = {
    BooBooDoll = true,
    ["Boo Boo Doll"] = true,
    BooBoo = true,
    Generator = true,
    SpiritBoard = true,
    ["Spirit Board"] = true,
    OuijaBoard = true,
    TarotCard = true,
    TarotCards = true,
    ["Tarot Card"] = true,
    ["Tarot Cards"] = true,
    CursedItem = true
}

-- Cleanup old instances
local oldUI = game.CoreGui:FindFirstChild("TarotHubUI")
if oldUI then oldUI:Destroy() end
local oldLoader = game.CoreGui:FindFirstChild("TarotHubLoader")
if oldLoader then oldLoader:Destroy() end

-- ====== LOADING SCREEN ======
local LoaderGui = Instance.new("ScreenGui")
LoaderGui.Name = "TarotHubLoader"
LoaderGui.ResetOnSpawn = false
LoaderGui.Parent = game.CoreGui

local LoaderFrame = Instance.new("Frame", LoaderGui)
LoaderFrame.Size = UDim2.new(0, 260, 0, 80)
LoaderFrame.Position = UDim2.new(0.5, -130, 0.5, -40)
LoaderFrame.BackgroundColor3 = Color3.fromRGB(20, 8, 30)
LoaderFrame.BackgroundTransparency = 0.1
LoaderFrame.BorderSizePixel = 0
Instance.new("UICorner", LoaderFrame).CornerRadius = UDim.new(0, 12)

local LoaderTitle = Instance.new("TextLabel", LoaderFrame)
LoaderTitle.Size = UDim2.new(1, 0, 0, 30)
LoaderTitle.Position = UDim2.new(0, 0, 0, 8)
LoaderTitle.BackgroundTransparency = 1
LoaderTitle.TextColor3 = Color3.fromRGB(255, 180, 255)
LoaderTitle.Text = "Tarot Hub Loading"
LoaderTitle.Font = Enum.Font.GothamBold
LoaderTitle.TextSize = 16

local BarBg = Instance.new("Frame", LoaderFrame)
BarBg.Size = UDim2.new(0, 220, 0, 12)
BarBg.Position = UDim2.new(0.5, -110, 0, 48)
BarBg.BackgroundColor3 = Color3.fromRGB(50, 20, 65)
BarBg.BorderSizePixel = 0
Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

local BarFill = Instance.new("Frame", BarBg)
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = Color3.fromRGB(220, 60, 140)
BarFill.BorderSizePixel = 0
Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(BarFill, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 1, 0)}):Play()
task.wait(0.85)
LoaderGui:Destroy()

-- ====== MAIN UI ======
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TarotHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Top circular minimize button
local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0, 44, 0, 44)
ToggleBtn.Position = UDim2.new(0, 20, 0, 80)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 12, 48)
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.TextColor3 = Color3.fromRGB(230, 100, 255)
ToggleBtn.Text = "-"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 28
ToggleBtn.BorderSizePixel = 0
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 310, 0, 360)
MainFrame.Position = UDim2.new(0.5, -155, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 8, 28)
MainFrame.BackgroundTransparency = 0.12
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.AnchorPoint = Vector2.new(0.5, 0)

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 14)

local UIStroke = Instance.new("UIStroke", MainFrame)
UIStroke.Color = Color3.fromRGB(170, 40, 130)
UIStroke.Thickness = 1.5

-- Opening Pop Animation
MainFrame.Size = UDim2.new(0, 0, 0, 0)
TweenService:Create(MainFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 310, 0, 360)
}):Play()

-- Header
local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(38, 12, 52)
Header.BackgroundTransparency = 0.05
Header.BorderSizePixel = 0
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 14)

local Logo = Instance.new("ImageLabel", Header)
Logo.Size = UDim2.new(0, 32, 0, 32)
Logo.Position = UDim2.new(0, 10, 0, 6)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://7733960981"
Logo.ScaleType = Enum.ScaleType.Fit

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.new(0, 50, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 210, 255)
Title.Text = "Tarot Hub"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left

-- Tabs
local TabBar = Instance.new("Frame", MainFrame)
TabBar.Size = UDim2.new(1, -20, 0, 34)
TabBar.Position = UDim2.new(0, 10, 0, 52)
TabBar.BackgroundTransparency = 1

local function makeTabButton(name, xPos)
    local btn = Instance.new("TextButton", TabBar)
    btn.Size = UDim2.new(0, 90, 1, 0)
    btn.Position = UDim2.new(0, xPos, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(55, 18, 75)
    btn.TextColor3 = Color3.fromRGB(230, 200, 255)
    btn.Text = name
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local HomeTabBtn = makeTabButton("Home", 0)
local MainTabBtn = makeTabButton("Main", 95)
local EspTabBtn  = makeTabButton("ESP", 190)

local ContentFrame = Instance.new("Frame", MainFrame)
ContentFrame.Size = UDim2.new(1, -20, 1, -98)
ContentFrame.Position = UDim2.new(0, 10, 0, 92)
ContentFrame.BackgroundTransparency = 1

-- Home Page
local HomePage = Instance.new("Frame", ContentFrame)
HomePage.Size = UDim2.new(1, 0, 1, 0)
HomePage.BackgroundTransparency = 1
HomePage.Visible = true

local HomeTitle = Instance.new("TextLabel", HomePage)
HomeTitle.Size = UDim2.new(1, 0, 0, 60)
HomeTitle.Position = UDim2.new(0, 0, 0, 30)
HomeTitle.BackgroundTransparency = 1
HomeTitle.TextColor3 = Color3.fromRGB(255, 80, 140)
HomeTitle.Text = "Welcome to Tarot Hub"
HomeTitle.Font = Enum.Font.GothamBold
HomeTitle.TextSize = 20

local HomeInfo = Instance.new("TextLabel", HomePage)
HomeInfo.Size = UDim2.new(1, 0, 0, 60)
HomeInfo.Position = UDim2.new(0, 0, 0, 90)
HomeInfo.BackgroundTransparency = 1
HomeInfo.TextColor3 = Color3.fromRGB(200, 180, 220)
HomeInfo.Text = "Select a tab above to begin."
HomeInfo.Font = Enum.Font.Gotham
HomeInfo.TextSize = 15

local RemoveBtn = Instance.new("TextButton", HomePage)
RemoveBtn.Size = UDim2.new(1, 0, 0, 42)
RemoveBtn.Position = UDim2.new(0, 0, 0, 160)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 50)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 15
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 8)

-- Main Page
local MainPage = Instance.new("Frame", ContentFrame)
MainPage.Size = UDim2.new(1, 0, 1, 0)
MainPage.BackgroundTransparency = 1
MainPage.Visible = false

local YLabel = Instance.new("TextLabel", MainPage)
YLabel.Size = UDim2.new(1, 0, 0, 28)
YLabel.Position = UDim2.new(0, 0, 0, 0)
YLabel.BackgroundTransparency = 1
YLabel.TextColor3 = Color3.fromRGB(230, 200, 255)
YLabel.Text = "Target Height Y = " .. currentY
YLabel.Font = Enum.Font.GothamBold
YLabel.TextSize = 16

local MinusBtn = Instance.new("TextButton", MainPage)
MinusBtn.Size = UDim2.new(0, 80, 0, 32)
MinusBtn.Position = UDim2.new(0, 0, 0, 36)
MinusBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
MinusBtn.TextColor3 = Color3.new(1,1,1)
MinusBtn.Text = "-5"
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 15
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 6)

local PlusBtn = Instance.new("TextButton", MainPage)
PlusBtn.Size = UDim2.new(0, 80, 0, 32)
PlusBtn.Position = UDim2.new(0, 90, 0, 36)
PlusBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
PlusBtn.TextColor3 = Color3.new(1,1,1)
PlusBtn.Text = "+5"
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 15
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 6)

local ModeBtn = Instance.new("TextButton", MainPage)
ModeBtn.Size = UDim2.new(0, 130, 0, 32)
ModeBtn.Position = UDim2.new(0, 180, 0, 36)
ModeBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 90)
ModeBtn.TextColor3 = Color3.new(1,1,1)
ModeBtn.Text = USE_TWEEN and "Mode: Tween" or "Mode: Instant"
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextSize = 13
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 6)

local TPButton = Instance.new("TextButton", MainPage)
TPButton.Size = UDim2.new(1, 0, 0, 50)
TPButton.Position = UDim2.new(0, 0, 0, 78)
TPButton.BackgroundColor3 = Color3.fromRGB(180, 35, 90)
TPButton.TextColor3 = Color3.new(1,1,1)
TPButton.Text = "Float: OFF"
TPButton.Font = Enum.Font.GothamBold
TPButton.TextSize = 20
Instance.new("UICorner", TPButton).CornerRadius = UDim.new(0, 8)

local ResetBtn = Instance.new("TextButton", MainPage)
ResetBtn.Size = UDim2.new(1, 0, 0, 34)
ResetBtn.Position = UDim2.new(0, 0, 0, 136)
ResetBtn.BackgroundColor3 = Color3.fromRGB(90, 30, 50)
ResetBtn.TextColor3 = Color3.new(1,1,1)
ResetBtn.Text = "Stop & Reset Y"
ResetBtn.Font = Enum.Font.GothamBold
ResetBtn.TextSize = 15
Instance.new("UICorner", ResetBtn).CornerRadius = UDim.new(0, 6)

local SpeedBtn = Instance.new("TextButton", MainPage)
SpeedBtn.Size = UDim2.new(1, 0, 0, 34)
SpeedBtn.Position = UDim2.new(0, 0, 0, 178)
SpeedBtn.BackgroundColor3 = Color3.fromRGB(70, 30, 100)
SpeedBtn.TextColor3 = Color3.new(1,1,1)
SpeedBtn.Text = "Speed Boost: OFF"
SpeedBtn.Font = Enum.Font.GothamBold
SpeedBtn.TextSize = 14
Instance.new("UICorner", SpeedBtn).CornerRadius = UDim.new(0, 6)

local ReservedLabel = Instance.new("TextLabel", MainPage)
ReservedLabel.Size = UDim2.new(1, 0, 0, 24)
ReservedLabel.Position = UDim2.new(0, 0, 0, 218)
ReservedLabel.BackgroundTransparency = 1
ReservedLabel.TextColor3 = Color3.fromRGB(255, 100, 160)
ReservedLabel.Text = "Made by jimmiop • All Rights Reserved"
ReservedLabel.Font = Enum.Font.GothamBold
ReservedLabel.TextSize = 12

-- ESP Page
local EspPage = Instance.new("Frame", ContentFrame)
EspPage.Size = UDim2.new(1, 0, 1, 0)
EspPage.BackgroundTransparency = 1
EspPage.Visible = false

local EspBtn = Instance.new("TextButton", EspPage)
EspBtn.Size = UDim2.new(1, 0, 0, 44)
EspBtn.Position = UDim2.new(0, 0, 0, 10)
EspBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
EspBtn.TextColor3 = Color3.new(1,1,1)
EspBtn.Text = "Cursed Items ESP: OFF"
EspBtn.Font = Enum.Font.GothamBold
EspBtn.TextSize = 16
Instance.new("UICorner", EspBtn).CornerRadius = UDim.new(0, 8)

local NVBtn = Instance.new("TextButton", EspPage)
NVBtn.Size = UDim2.new(1, 0, 0, 44)
NVBtn.Position = UDim2.new(0, 0, 0, 65)
NVBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 90)
NVBtn.TextColor3 = Color3.new(1,1,1)
NVBtn.Text = "Night Vision: OFF"
NVBtn.Font = Enum.Font.GothamBold
NVBtn.TextSize = 16
Instance.new("UICorner", NVBtn).CornerRadius = UDim.new(0, 8)

local EspNote = Instance.new("TextLabel", EspPage)
EspNote.Size = UDim2.new(1, 0, 0, 40)
EspNote.Position = UDim2.new(0, 0, 0, 120)
EspNote.BackgroundTransparency = 1
EspNote.TextColor3 = Color3.fromRGB(180, 160, 200)
EspNote.Text = "Real map items only: Boo Boo Doll,\nGenerator, Spirit Board, Tarot Cards"
EspNote.Font = Enum.Font.Gotham
EspNote.TextSize = 13

-- Tab switching
local function showPage(page)
    HomePage.Visible = (page == "Home")
    MainPage.Visible = (page == "Main")
    EspPage.Visible  = (page == "ESP")
end

HomeTabBtn.MouseButton1Click:Connect(function() showPage("Home") end)
MainTabBtn.MouseButton1Click:Connect(function() showPage("Main") end)
EspTabBtn.MouseButton1Click:Connect(function() showPage("ESP") end)

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    ToggleBtn.Text = MainFrame.Visible and "-" or "+"
end)

-- ====== FIXED FLOAT / TP LOGIC ======
local function getHRP()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function getYaw(hrp)
    local _, y = hrp.CFrame:ToOrientation()
    return y
end

local function moveToY(y)
    local hrp = getHRP()
    if not hrp then return end
    local yaw = getYaw(hrp)
    local target = CFrame.new(hrp.Position.X, y, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
    if USE_TWEEN then
        TweenService:Create(hrp, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Linear), {CFrame = target}):Play()
    else
        hrp.CFrame = target
    end
end

local function stopFloating()
    isFloating = false
    TPButton.Text = "Float: OFF"
    TPButton.BackgroundColor3 = Color3.fromRGB(180, 35, 90)
    if floatConnection then
        floatConnection:Disconnect()
        floatConnection = nil
    end
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then hum.PlatformStand = false end
        if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
    end
end

local function startFloating()
    isFloating = true
    TPButton.Text = "Float: ON"
    TPButton.BackgroundColor3 = Color3.fromRGB(40, 160, 110)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end
    end
    moveToY(currentY)

    floatConnection = RunService.Heartbeat:Connect(function()
        if not isFloating then return end
        local hrp = getHRP()
        if not hrp then return end
        local yaw = getYaw(hrp)
        local target = CFrame.new(hrp.Position.X, currentY, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
        if math.abs(hrp.Position.Y - currentY) > 0.5 then
            hrp.CFrame = target
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
    end)
end

MinusBtn.MouseButton1Click:Connect(function()
    currentY = math.max(MIN_Y, currentY - 5)
    YLabel.Text = "Target Height Y = " .. currentY
    if isFloating then moveToY(currentY) end
end)

PlusBtn.MouseButton1Click:Connect(function()
    currentY = math.min(MAX_Y, currentY + 5)
    YLabel.Text = "Target Height Y = " .. currentY
    if isFloating then moveToY(currentY) end
end)

ModeBtn.MouseButton1Click:Connect(function()
    USE_TWEEN = not USE_TWEEN
    ModeBtn.Text = USE_TWEEN and "Mode: Tween" or "Mode: Instant"
end)

TPButton.MouseButton1Click:Connect(function()
    if isFloating then stopFloating() else startFloating() end
end)

ResetBtn.MouseButton1Click:Connect(function()
    stopFloating()
    currentY = DEFAULT_Y
    YLabel.Text = "Target Height Y = " .. currentY
    moveToY(currentY)
end)

SpeedBtn.MouseButton1Click:Connect(function()
    speedBoostEnabled = not speedBoostEnabled
    SpeedBtn.Text = speedBoostEnabled and "Speed Boost: ON" or "Speed Boost: OFF"
    SpeedBtn.BackgroundColor3 = speedBoostEnabled and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(70, 30, 100)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = speedBoostEnabled and 32 or 16 end
    end
end)

-- ====== TONED NIGHT VISION ======
local function applyNightVision(on)
    nightVisionEnabled = on
    NVBtn.Text = on and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)

    if on then
        if not Lighting:FindFirstChild("TarotNV") then
            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "TarotNV"
            cc.Brightness = 0.12
            cc.Contrast = 0.05
            cc.Saturation = 0.0
            cc.Parent = Lighting
        end
        Lighting.Brightness = 1.3
        Lighting.Ambient = Color3.fromRGB(140, 140, 160)
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
    else
        local oldNV = Lighting:FindFirstChild("TarotNV")
        if oldNV then oldNV:Destroy() end
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end

NVBtn.MouseButton1Click:Connect(function()
    applyNightVision(not nightVisionEnabled)
end)

-- ====== FIXED CURSED ITEM ESP ======
local espObjects = {}
local espTracked = {}
local espLoopConn = nil

local function clearESP()
    for part, data in pairs(espObjects) do
        if data.hl then data.hl:Destroy() end
        if data.billboard then data.billboard:Destroy() end
    end
    espObjects = {}
    espTracked = {}
end

local function createESPForPart(part, labelText)
    if espTracked[part] then return end
    espTracked[part] = true

    local hl = Instance.new("Highlight")
    hl.Name = "TarotESP"
    hl.Adornee = part
    hl.FillColor = Color3.fromRGB(255, 30, 80)
    hl.OutlineColor = Color3.fromRGB(200, 60, 255)
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0
    hl.Parent = part

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TarotESPLabel"
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 120, 0, 28)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part

    local text = Instance.new("TextLabel", billboard)
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.TextColor3 = Color3.fromRGB(255, 80, 140)
    text.TextStrokeTransparency = 0
    text.Text = labelText
    text.Font = Enum.Font.GothamBold
    text.TextSize = 13

    espObjects[part] = {hl = hl, billboard = billboard}
end

local function isRealMapItem(v)
    -- Must be in workspace (not CoreGui/UI)
    if not v:IsDescendantOf(workspace) then return false end
    -- Must have 3D position
    if v:IsA("BasePart") then
        return v.Position.Magnitude > 0
    end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
        return p ~= nil
    end
    return false
end

local function scanCursedItems()
    for _, v in ipairs(workspace:GetDescendants()) do
        if CURSED_NAMES[v.Name] and isRealMapItem(v) then
            if v:IsA("BasePart") then
                createESPForPart(v, v.Name)
            elseif v:IsA("Model") then
                local part = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
                if part then
                    createESPForPart(part, v.Name)
                end
            end
        end
    end
end

local function setESP(on)
    espEnabled = on
    EspBtn.Text = on and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    EspBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)

    if on then
        scanCursedItems()
        espLoopConn = task.spawn(function()
            while espEnabled do
                task.wait(2)
                if espEnabled then
                    clearESP()
                    scanCursedItems()
                end
            end
        end)
    else
        clearESP()
        if espLoopConn then
            task.cancel(espLoopConn)
            espLoopConn = nil
        end
    end
end

EspBtn.MouseButton1Click:Connect(function()
    setESP(not espEnabled)
end)

-- ====== REMOVE / UNLOAD ======
local function unloadHub()
    stopFloating()
    if espEnabled then setESP(false) end
    if nightVisionEnabled then applyNightVision(false) end
    if floatConnection then floatConnection:Disconnect() end
    if espLoopConn then task.cancel(espLoopConn) end
    ScreenGui:Destroy()
end

RemoveBtn.MouseButton1Click:ConneInstance.new("TextLabel", MainPage)
ReservedLabel.Size = UDim2.new(1, 0, 0, 24)
ReservedLabel.Position = UDim2.new(0, 0, 0, 218)
ReservedLabel.BackgroundTransparency = 1
ReservedLabel.TextColor3 = Color3.fromRGB(255, 100, 160)
ReservedLabel.Text = "Made by jimmiop • All Rights Reserved"
ReservedLabel.Font = Enum.Font.GothamBold
ReservedLabel.TextSize = 12

-- ESP Page
local EspPage = Instance.new("Frame", ContentFrame)
EspPage.Size = UDim2.new(1, 0, 1, 0)
EspPage.BackgroundTransparency = 1
EspPage.Visible = false

local EspBtn = Instance.new("TextButton", EspPage)
EspBtn.Size = UDim2.new(1, 0, 0, 44)
EspBtn.Position = UDim2.new(0, 0, 0, 10)
EspBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
EspBtn.TextColor3 = Color3.new(1,1,1)
EspBtn.Text = "Cursed Items ESP: OFF"
EspBtn.Font = Enum.Font.GothamBold
EspBtn.TextSize = 16
Instance.new("UICorner", EspBtn).CornerRadius = UDim.new(0, 8)

local NVBtn = Instance.new("TextButton", EspPage)
NVBtn.Size = UDim2.new(1, 0, 0, 44)
NVBtn.Position = UDim2.new(0, 0, 0, 65)
NVBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 90)
NVBtn.TextColor3 = Color3.new(1,1,1)
NVBtn.Text = "Night Vision: OFF"
NVBtn.Font = Enum.Font.GothamBold
NVBtn.TextSize = 16
Instance.new("UICorner", NVBtn).CornerRadius = UDim.new(0, 8)

local EspNote = Instance.new("TextLabel", EspPage)
EspNote.Size = UDim2.new(1, 0, 0, 40)
EspNote.Position = UDim2.new(0, 0, 0, 120)
EspNote.BackgroundTransparency = 1
EspNote.TextColor3 = Color3.fromRGB(180, 160, 200)
EspNote.Text = "Real map items only: Boo Boo Doll,\nGenerator, Spirit Board, Tarot Cards"
EspNote.Font = Enum.Font.Gotham
EspNote.TextSize = 13

-- Tab switching
local function showPage(page)
    HomePage.Visible = (page == "Home")
    MainPage.Visible = (page == "Main")
    EspPage.Visible  = (page == "ESP")
end

HomeTabBtn.MouseButton1Click:Connect(function() showPage("Home") end)
MainTabBtn.MouseButton1Click:Connect(function() showPage("Main") end)
EspTabBtn.MouseButton1Click:Connect(function() showPage("ESP") end)

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    ToggleBtn.Text = MainFrame.Visible and "-" or "+"
end)

-- ====== FIXED FLOAT / TP LOGIC ======
local function getHRP()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function getYaw(hrp)
    local _, y = hrp.CFrame:ToOrientation()
    return y
end

local function moveToY(y)
    local hrp = getHRP()
    if not hrp then return end
    local yaw = getYaw(hrp)
    local target = CFrame.new(hrp.Position.X, y, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
    if USE_TWEEN then
        TweenService:Create(hrp, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Linear), {CFrame = target}):Play()
    else
        hrp.CFrame = target
    end
end

local function stopFloating()
    isFloating = false
    TPButton.Text = "Float: OFF"
    TPButton.BackgroundColor3 = Color3.fromRGB(180, 35, 90)
    if floatConnection then
        floatConnection:Disconnect()
        floatConnection = nil
    end
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then hum.PlatformStand = false end
        if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
    end
end

local function startFloating()
    isFloating = true
    TPButton.Text = "Float: ON"
    TPButton.BackgroundColor3 = Color3.fromRGB(40, 160, 110)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = true
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end
    end
    moveToY(currentY)

    floatConnection = RunService.Heartbeat:Connect(function()
        if not isFloating then return end
        local hrp = getHRP()
        if not hrp then return end
        local yaw = getYaw(hrp)
        local target = CFrame.new(hrp.Position.X, currentY, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
        if math.abs(hrp.Position.Y - currentY) > 0.5 then
            hrp.CFrame = target
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
    end)
end

MinusBtn.MouseButton1Click:Connect(function()
    currentY = math.max(MIN_Y, currentY - 5)
    YLabel.Text = "Target Height Y = " .. currentY
    if isFloating then moveToY(currentY) end
end)

PlusBtn.MouseButton1Click:Connect(function()
    currentY = math.min(MAX_Y, currentY + 5)
    YLabel.Text = "Target Height Y = " .. currentY
    if isFloating then moveToY(currentY) end
end)

ModeBtn.MouseButton1Click:Connect(function()
    USE_TWEEN = not USE_TWEEN
    ModeBtn.Text = USE_TWEEN and "Mode: Tween" or "Mode: Instant"
end)

TPButton.MouseButton1Click:Connect(function()
    if isFloating then stopFloating() else startFloating() end
end)

ResetBtn.MouseButton1Click:Connect(function()
    stopFloating()
    currentY = DEFAULT_Y
    YLabel.Text = "Target Height Y = " .. currentY
    moveToY(currentY)
end)

SpeedBtn.MouseButton1Click:Connect(function()
    speedBoostEnabled = not speedBoostEnabled
    SpeedBtn.Text = speedBoostEnabled and "Speed Boost: ON" or "Speed Boost: OFF"
    SpeedBtn.BackgroundColor3 = speedBoostEnabled and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(70, 30, 100)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = speedBoostEnabled and 32 or 16 end
    end
end)

-- ====== TONED NIGHT VISION ======
local function applyNightVision(on)
    nightVisionEnabled = on
    NVBtn.Text = on and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)

    if on then
        if not Lighting:FindFirstChild("TarotNV") then
            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "TarotNV"
            cc.Brightness = 0.12
            cc.Contrast = 0.05
            cc.Saturation = 0.0
            cc.Parent = Lighting
        end
        Lighting.Brightness = 1.3
        Lighting.Ambient = Color3.fromRGB(140, 140, 160)
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
    else
        local oldNV = Lighting:FindFirstChild("TarotNV")
        if oldNV then oldNV:Destroy() end
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end

NVBtn.MouseButton1Click:Connect(function()
    applyNightVision(not nightVisionEnabled)
end)

-- ====== FIXED CURSED ITEM ESP ======
local espObjects = {}
local espTracked = {}
local espLoopConn = nil

local function clearESP()
    for part, data in pairs(espObjects) do
        if data.hl then data.hl:Destroy() end
        if data.billboard then data.billboard:Destroy() end
    end
    espObjects = {}
    espTracked = {}
end

local function createESPForPart(part, labelText)
    if espTracked[part] then return end
    espTracked[part] = true

    local hl = Instance.new("Highlight")
    hl.Name = "TarotESP"
    hl.Adornee = part
    hl.FillColor = Color3.fromRGB(255, 30, 80)
    hl.OutlineColor = Color3.fromRGB(200, 60, 255)
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0
    hl.Parent = part

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TarotESPLabel"
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 120, 0, 28)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part

    local text = Instance.new("TextLabel", billboard)
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.TextColor3 = Color3.fromRGB(255, 80, 140)
    text.TextStrokeTransparency = 0
    text.Text = labelText
    text.Font = Enum.Font.GothamBold
    text.TextSize = 13

    espObjects[part] = {hl = hl, billboard = billboard}
end

local function isRealMapItem(v)
    -- Must be in workspace (not CoreGui/UI)
    if not v:IsDescendantOf(workspace) then return false end
    -- Must have 3D position
    if v:IsA("BasePart") then
        return v.Position.Magnitude > 0
    end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
        return p ~= nil
    end
    return false
end

local function scanCursedItems()
    for _, v in ipairs(workspace:GetDescendants()) do
        if CURSED_NAMES[v.Name] and isRealMapItem(v) then
            if v:IsA("BasePart") then
                createESPForPart(v, v.Name)
            elseif v:IsA("Model") then
                local part = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
                if part then
                    createESPForPart(part, v.Name)
                end
            end
        end
    end
end

local function setESP(on)
    espEnabled = on
    EspBtn.Text = on and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    EspBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)

    if on then
        scanCursedItems()
        espLoopConn = task.spawn(function()
            while espEnabled do
                task.wait(2)
                if espEnabled then
                    clearESP()
                    scanCursedItems()
                end
            end
        end)
    else
        clearESP()
        if espLoopConn then
            task.cancel(espLoopConn)
            espLoopConn = nil
        end
    end
end

EspBtn.MouseButton1Click:Connect(function()
    setESP(not espEnabled)
end)

-- ====== REMOVE / UNLOAD ======
local function unloadHub()
    stopFloating()
    if espEnabled then setESP(false) end
    if nightVisionEnabled then applyNightVision(false) end
    if floatConnection then floatConnection:Disconnect() end
    if espLoopConn then task.cancel(espLoopConn) end
    ScreenGui:Destroy()
end

RemoveBtn.MouseButton1Click:Conne
