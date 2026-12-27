print("Tarot Hub Script Loaded!")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

local MIN_Y = 10
local MAX_Y = 100
local DEFAULT_Y = 20
local USE_TWEEN = true
local TWEEN_TIME = 0.4

local currentY = DEFAULT_Y
local isFloating = false
local floatConn = nil
local espEnabled = false
local nvEnabled = false

local CURSED = {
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
    ["Tarot Cards"] = true
}

-- Clean old UI
for _, name in ipairs({"TarotHubUI", "TarotHubLoader"}) do
    local old = game.CoreGui:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ===== LOADING BAR =====
local LoaderGui = Instance.new("ScreenGui")
LoaderGui.Name = "TarotHubLoader"
LoaderGui.ResetOnSpawn = false
LoaderGui.Parent = game.CoreGui

local LFrame = Instance.new("Frame", LoaderGui)
LFrame.Size = UDim2.new(0, 240, 0, 76)
LFrame.Position = UDim2.new(0.5, -120, 0.5, -38)
LFrame.BackgroundColor3 = Color3.fromRGB(22, 8, 32)
LFrame.BackgroundTransparency = 0.1
LFrame.BorderSizePixel = 0
Instance.new("UICorner", LFrame).CornerRadius = UDim.new(0, 12)

local LTitle = Instance.new("TextLabel", LFrame)
LTitle.Size = UDim2.new(1, 0, 0, 28)
LTitle.Position = UDim2.new(0, 0, 0, 8)
LTitle.BackgroundTransparency = 1
LTitle.TextColor3 = Color3.fromRGB(255, 180, 255)
LTitle.Text = "Tarot Hub Loading"
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 16

local LBarBg = Instance.new("Frame", LFrame)
LBarBg.Size = UDim2.new(0, 200, 0, 10)
LBarBg.Position = UDim2.new(0.5, -100, 0, 48)
LBarBg.BackgroundColor3 = Color3.fromRGB(55, 20, 70)
LBarBg.BorderSizePixel = 0
Instance.new("UICorner", LBarBg).CornerRadius = UDim.new(1, 0)

local LBarFill = Instance.new("Frame", LBarBg)
LBarFill.Size = UDim2.new(0, 0, 1, 0)
LBarFill.BackgroundColor3 = Color3.fromRGB(220, 60, 140)
LBarFill.BorderSizePixel = 0
Instance.new("UICorner", LBarFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(LBarFill, TweenInfo.new(0.7, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 1, 0)}):Play()
task.wait(0.75)
LoaderGui:Destroy()

-- ===== MAIN UI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TarotHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0, 44, 0, 44)
ToggleBtn.Position = UDim2.new(0, 20, 0, 80)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 12, 48)
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.TextColor3 = Color3.fromRGB(230, 100, 255)
ToggleBtn.Text = "-"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 26
ToggleBtn.BorderSizePixel = 0
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 300, 0, 345)
MainFrame.Position = UDim2.new(0.5, -150, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 8, 28)
MainFrame.BackgroundTransparency = 0.12
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(170, 40, 130)
Stroke.Thickness = 1.5

-- Pop animation
MainFrame.Size = UDim2.new(0, 0, 0, 0)
TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 300, 0, 345)
}):Play()

-- Header
local Header = Instance.new("Frame", MainFrame)
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundColor3 = Color3.fromRGB(38, 12, 52)
Header.BackgroundTransparency = 0.05
Header.BorderSizePixel = 0
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 14)

local Logo = Instance.new("ImageLabel", Header)
Logo.Size = UDim2.new(0, 30, 0, 30)
Logo.Position = UDim2.new(0, 10, 0, 7)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://7733960981"
Logo.ScaleType = Enum.ScaleType.Fit

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(1, -55, 1, 0)
Title.Position = UDim2.new(0, 48, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 210, 255)
Title.Text = "Tarot Hub"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 19
Title.TextXAlignment = Enum.TextXAlignment.Left

-- Tabs
local TabBar = Instance.new("Frame", MainFrame)
TabBar.Size = UDim2.new(1, -20, 0, 32)
TabBar.Position = UDim2.new(0, 10, 0, 50)
TabBar.BackgroundTransparency = 1

local function makeTab(name, x)
    local b = Instance.new("TextButton", TabBar)
    b.Size = UDim2.new(0, 88, 1, 0)
    b.Position = UDim2.new(0, x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(55, 18, 75)
    b.TextColor3 = Color3.fromRGB(230, 200, 255)
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local HomeTab = makeTab("Home", 0)
local MainTab = makeTab("Main", 92)
local EspTab  = makeTab("ESP", 184)

local Content = Instance.new("Frame", MainFrame)
Content.Size = UDim2.new(1, -20, 1, -92)
Content.Position = UDim2.new(0, 10, 0, 88)
Content.BackgroundTransparency = 1

-- HOME
local HomePage = Instance.new("Frame", Content)
HomePage.Size = UDim2.new(1, 0, 1, 0)
HomePage.BackgroundTransparency = 1

local HTitle = Instance.new("TextLabel", HomePage)
HTitle.Size = UDim2.new(1, 0, 0, 50)
HTitle.Position = UDim2.new(0, 0, 0, 25)
HTitle.BackgroundTransparency = 1
HTitle.TextColor3 = Color3.fromRGB(255, 80, 140)
HTitle.Text = "Welcome to Tarot Hub"
HTitle.Font = Enum.Font.GothamBold
HTitle.TextSize = 19

local HInfo = Instance.new("TextLabel", HomePage)
HInfo.Size = UDim2.new(1, 0, 0, 50)
HInfo.Position = UDim2.new(0, 0, 0, 80)
HInfo.BackgroundTransparency = 1
HInfo.TextColor3 = Color3.fromRGB(200, 180, 220)
HInfo.Text = "Select a tab above to begin."
HInfo.Font = Enum.Font.Gotham
HInfo.TextSize = 14

local RemoveBtn = Instance.new("TextButton", HomePage)
RemoveBtn.Size = UDim2.new(1, 0, 0, 40)
RemoveBtn.Position = UDim2.new(0, 0, 0, 145)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 50)
RemoveBtn.TextColor3 = Color3.new(1, 1, 1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 14
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 8)

-- MAIN
local MainPage = Instance.new("Frame", Content)
MainPage.Size = UDim2.new(1, 0, 1, 0)
MainPage.BackgroundTransparency = 1
MainPage.Visible = false

local YLabel = Instance.new("TextLabel", MainPage)
YLabel.Size = UDim2.new(1, 0, 0, 26)
YLabel.Position = UDim2.new(0, 0, 0, 0)
YLabel.BackgroundTransparency = 1
YLabel.TextColor3 = Color3.fromRGB(230, 200, 255)
YLabel.Text = "Target Height Y = " .. currentY
YLabel.Font = Enum.Font.GothamBold
YLabel.TextSize = 15

local MinusBtn = Instance.new("TextButton", MainPage)
MinusBtn.Size = UDim2.new(0, 78, 0, 30)
MinusBtn.Position = UDim2.new(0, 0, 0, 34)
MinusBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
MinusBtn.TextColor3 = Color3.new(1, 1, 1)
MinusBtn.Text = "-5"
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 14
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 6)

local PlusBtn = Instance.new("TextButton", MainPage)
PlusBtn.Size = UDim2.new(0, 78, 0, 30)
PlusBtn.Position = UDim2.new(0, 86, 0, 34)
PlusBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
PlusBtn.TextColor3 = Color3.new(1, 1, 1)
PlusBtn.Text = "+5"
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 14
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 6)

local ModeBtn = Instance.new("TextButton", MainPage)
ModeBtn.Size = UDim2.new(0, 126, 0, 30)
ModeBtn.Position = UDim2.new(0, 172, 0, 34)
ModeBtn.BackgroundColor3 = Color3.fromRGB(120, 30, 90)
ModeBtn.TextColor3 = Color3.new(1, 1, 1)
ModeBtn.Text = "Mode: Tween"
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextSize = 12
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 6)

local TPButton = Instance.new("TextButton", MainPage)
TPButton.Size = UDim2.new(1, 0, 0, 46)
TPButton.Position = UDim2.new(0, 0, 0, 74)
TPButton.BackgroundColor3 = Color3.fromRGB(180, 35, 90)
TPButton.TextColor3 = Color3.new(1, 1, 1)
TPButton.Text = "Float: OFF"
TPButton.Font = Enum.Font.GothamBold
TPButton.TextSize = 18
Instance.new("UICorner", TPButton).CornerRadius = UDim.new(0, 8)

local ResetBtn = Instance.new("TextButton", MainPage)
ResetBtn.Size = UDim2.new(1, 0, 0, 32)
ResetBtn.Position = UDim2.new(0, 0, 0, 128)
ResetBtn.BackgroundColor3 = Color3.fromRGB(90, 30, 50)
ResetBtn.TextColor3 = Color3.new(1, 1, 1)
ResetBtn.Text = "Stop & Reset Y"
ResetBtn.Font = Enum.Font.GothamBold
ResetBtn.TextSize = 14
Instance.new("UICorner", ResetBtn).CornerRadius = UDim.new(0, 6)

local ResLabel = Instance.new("TextLabel", MainPage)
ResLabel.Size = UDim2.new(1, 0, 0, 24)
ResLabel.Position = UDim2.new(0, 0, 0, 175)
ResLabel.BackgroundTransparency = 1
ResLabel.TextColor3 = Color3.fromRGB(255, 100, 160)
ResLabel.Text = "Made by jimmiop • All Rights Reserved"
ResLabel.Font = Enum.Font.GothamBold
ResLabel.TextSize = 12

-- ESP PAGE
local EspPage = Instance.new("Frame", Content)
EspPage.Size = UDim2.new(1, 0, 1, 0)
EspPage.BackgroundTransparency = 1
EspPage.Visible = false

local EspBtn = Instance.new("TextButton", EspPage)
EspBtn.Size = UDim2.new(1, 0, 0, 42)
EspBtn.Position = UDim2.new(0, 0, 0, 10)
EspBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
EspBtn.TextColor3 = Color3.new(1, 1, 1)
EspBtn.Text = "Cursed Items ESP: OFF"
EspBtn.Font = Enum.Font.GothamBold
EspBtn.TextSize = 15
Instance.new("UICorner", EspBtn).CornerRadius = UDim.new(0, 8)

local NVBtn = Instance.new("TextButton", EspPage)
NVBtn.Size = UDim2.new(1, 0, 0, 42)
NVBtn.Position = UDim2.new(0, 0, 0, 62)
NVBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 90)
NVBtn.TextColor3 = Color3.new(1, 1, 1)
NVBtn.Text = "Night Vision: OFF"
NVBtn.Font = Enum.Font.GothamBold
NVBtn.TextSize = 15
Instance.new("UICorner", NVBtn).CornerRadius = UDim.new(0, 8)

local EspNote = Instance.new("TextLabel", EspPage)
EspNote.Size = UDim2.new(1, 0, 0, 40)
EspNote.Position = UDim2.new(0, 0, 0, 115)
EspNote.BackgroundTransparency = 1
EspNote.TextColor3 = Color3.fromRGB(180, 160, 200)
EspNote.Text = "ESP: Boo Boo Doll, Generator,\nSpirit Board, Tarot Cards"
EspNote.Font = Enum.Font.Gotham
EspNote.TextSize = 12

local function showPage(p)
    HomePage.Visible = (p == "Home")
    MainPage.Visible = (p == "Main")
    EspPage.Visible  = (p == "ESP")
end
HomeTab.MouseButton1Click:Connect(function() showPage("Home") end)
MainTab.MouseButton1Click:Connect(function() showPage("Main") end)
EspTab.MouseButton1Click:Connect(function() showPage("ESP") end)

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    ToggleBtn.Text = MainFrame.Visible and "-" or "+"
end)

-- ===== FLOAT / TP (ANCHORED - NO VOID DEATH) =====
local function getHRP()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function setFloat(on)
    local hrp = getHRP()
    if not hrp then return end
    isFloating = on
    TPButton.Text = on and "Float: ON" or "Float: OFF"
    TPButton.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(180, 35, 90)

    if floatConn then floatConn:Disconnect() floatConn = nil end

    if on then
        local _, yaw = hrp.CFrame:ToOrientation()
        hrp.Anchored = true
        hrp.CFrame = CFrame.new(hrp.Position.X, currentY, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
        floatConn = RunService.Heartbeat:Connect(function()
            if not isFloating then return end
            local h = getHRP()
            if not h then return end
            local _, y2 = h.CFrame:ToOrientation()
            h.Anchored = true
            h.CFrame = CFrame.new(h.Position.X, currentY, h.Position.Z) * CFrame.Angles(0, y2, 0)
        end)
    else
        hrp.Anchored = false
    end
end

local function updateY()
    YLabel.Text = "Target Height Y = " .. currentY
    if isFloating then
        local hrp = getHRP()
        if hrp then
            local _, yaw = hrp.CFrame:ToOrientation()
            local target = CFrame.new(hrp.Position.X, currentY, hrp.Position.Z) * CFrame.Angles(0, yaw, 0)
            if USE_TWEEN then
                TweenService:Create(hrp, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Linear), {CFrame = target}):Play()
            else
                hrp.CFrame = target
            end
        end
    end
end

MinusBtn.MouseButton1Click:Connect(function()
    currentY = math.max(MIN_Y, currentY - 5)
    updateY()
end)
PlusBtn.MouseButton1Click:Connect(function()
    currentY = math.min(MAX_Y, currentY + 5)
    updateY()
end)
ModeBtn.MouseButton1Click:Connect(function()
    USE_TWEEN = not USE_TWEEN
    ModeBtn.Text = USE_TWEEN and "Mode: Tween" or "Mode: Instant"
end)
TPButton.MouseButton1Click:Connect(function()
    setFloat(not isFloating)
end)
ResetBtn.MouseButton1Click:Connect(function()
    setFloat(false)
    currentY = DEFAULT_Y
    updateY()
    local hrp = getHRP()
    if hrp then
        hrp.CFrame = CFrame.new(hrp.Position.X, currentY, hrp.Position.Z)
    end
end)

-- ===== NIGHT VISION (SMOOTH) =====
local function setNV(on)
    nvEnabled = on
    NVBtn.Text = on and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)

    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end

    if on then
        local cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "TarotNV"
        cc.Brightness = 0.12
        cc.Contrast = 0.05
        cc.Saturation = 0.0
        cc.Parent = Lighting
        Lighting.Brightness = 1.25
        Lighting.Ambient = Color3.fromRGB(140, 140, 160)
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end
NVBtn.MouseButton1Click:Connect(function() setNV(not nvEnabled) end)

-- ===== CURSED ESP (CLEAN, NO DUPLICATE) =====
local tracked = {}
local espLoop = nil

local function clearESP()
    for part, data in pairs(tracked) do
        if data.hl then data.hl:Destroy() end
        if data.bb then data.bb:Destroy() end
    end
    tracked = {}
end

local function addESP(part, label)
    if tracked[part] then return end
    if not part:IsDescendantOf(workspace) then return end

    local hl = Instance.new("Highlight")
    hl.Adornee = part
    hl.FillColor = Color3.fromRGB(255, 30, 80)
    hl.OutlineColor = Color3.fromRGB(200, 60, 255)
    hl.FillTransparency = 0.55
    hl.Parent = part

    local bb = Instance.new("BillboardGui")
    bb.Adornee = part
    bb.Size = UDim2.new(0, 110, 0, 26)
    bb.StudsOffset = Vector3.new(0, 2.5, 0)
    bb.AlwaysOnTop = true
    bb.Parent = part

    local txt = Instance.new("TextLabel", bb)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(255, 80, 140)
    txt.TextStrokeTransparency = 0
    txt.Text = label
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 12

    tracked[part] = {hl = hl, bb = bb}
end

local function scanESP()
    for _, v in ipairs(workspace:GetDescendants()) do
        if CURSED[v.Name] then
            if v:IsA("BasePart") and v.Position.Magnitude > 0 then
                addESP(v, v.Name)
            elseif v:IsA("Model") then
                local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
                if p then addESP(p, v.Name) end
            end
        end
    end
end

local function setESP(on)
    espEnabled = on
    EspBtn.Text = on and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    EspBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)

    if on then
        scanESP()
        espLoop = task.spawn(function()
            while espEnabled do
                task.wait(2)
                if espEnabled then
                    clearESP()
                    scanESP()
                end
            end
        end)
    else
        clearESP()
        if espLoop then task.cancel(espLoop) espLoop = nil end
    end
end
EspBtn.MouseButton1Click:Connect(function() setESP(not espEnabled) end)

-- ===== UNLOAD =====
local function unload()
    setFloat(false)
    if espEnabled then setESP(false) end
    if nvEnabled then setNV(false) end
    if floatConn then floatConn:Disconnect() end
    if espLoop then task.cancel(espLoop) end
    ScreenGui:Destroy()
end
RemoveBtn.MouseButton1Click:Connect(unload)

player.CharacterAdded:Connect(function()
    task.wait(1)
    setFloat(false)
end)
