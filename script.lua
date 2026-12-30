print("TAROT UI v43.0 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- ==========================================
-- 1. DATA & CONFIGURATION
-- ==========================================
local GHOST_DATA = {
    ["Banshee"] = {"Freezing","SLS","GhostOrbs"},
    ["Demon"] = {"Freezing","Writing","SpiritBox"},
    ["Faejkur"] = {"Freezing","Writing","EMF5"},
    ["Harrow"] = {"Writing","GhostOrbs","SLS"},
    ["Lament"] = {"EMF5","GhostOrbs","SpiritBox"},
    ["Mare"] = {"Freezing","SpiritBox","SLS"},
    ["Nook"] = {"Freezing","GhostOrbs","EMF5"},
    ["Poltergeist"] = {"UV","GhostOrbs","SpiritBox"},
    ["Revenant"] = {"EMF5","Writing","UV"},
    ["Shade"] = {"EMF5","Writing","SLS"},
    ["Spirit"] = {"Writing","UV","SpiritBox"},
    ["Strigoi"] = {"UV","GhostOrbs","Water"},
    ["Vuult"] = {"EMF5","GhostOrbs","SLS"},
    ["Wraith"] = {"Freezing","GhostOrbs","SLS"},
    ["Yama"] = {"Writing","SpiritBox","SLS"},
    ["Yurei"] = {"Freezing","UV","SpiritBox"},
    ["ZoZo"] = {"EMF5","UV","SpiritBox"},
    ["Jiangshi"] = {"Freezing","UV","SLS"},
    ["Phantom"] = {"UV","GhostOrbs","SLS"},
    ["Oni"] = {"Writing","UV","SLS"},
    ["Krasue"] = {"Freezing","UV","EMF5"},
}

local GHOSTS = {
    "harbinger","clown","dreamlurker","ghost","martyr","cryptic",
    "smiley","harold","ikiryo","krasue","hunchback","gunch",
    "scarecrow","skull trooper","headless","evil santa",
    "krampus","huntress"
}

local CURSED = {
    BooBooDoll=true, ["Boo Boo Doll"]=true, BooBoo=true,
    FuseBox=true, ["Fuse Box"]=true, Generator=true, Breaker=true, ElectricalBox=true,
    SpiritBoard=true, ["Spirit Board"]=true, OuijaBoard=true,
    TarotCard=true, TarotCards=true, ["Tarot Card"]=true, ["Tarot Cards"]=true,
    SummoningCircle=true, ["Summoning Circle"]=true, Altar=true,
    MusicBox=true, ["Music Box"]=true
}

local evidenceState = {
    EMF5=false, Freezing=false, Writing=false, UV=false,
    GhostOrbs=false, SpiritBox=false, SLS=false, Water=false, Salt=false,
}
local manualEv = {}
local emfPartName = "N/A"
local playerSanity = "N/A"
local flickerCount, objectThrowCount, huntCount, emfPeakCount = 0, 0, 0, 0
local singingDetected = false
local revenantHint = false

local espOn, ghostOn, roomOn, orbOn, huntOn = false, false, false, false, false
local fullbrightOn, smoothCamOn, genEspOn, slsEspOn = false, false, false, false
local infiniteStaminaOn, doubleStaminaOn, freePassOn, unkillableOn = false, false, false, false
local evidenceOn = false

local tracked = {}
local EvGui = nil
local curSpeed = 16
local coldestRoomName, coldestRoomTemp = "N/A", 10
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 10, nil
local huntStart, huntActive, lastSeenHunt = 0, false, 0

-- Shared cache (filled by single-pass scanner to avoid mobile lag)
local cachedGhosts = {}
local cachedOrbs = {}
local cachedGenerators = {}
local cachedCursed = {}
local cachedSLSWriting = {}
local lastObjectPositions = {}

-- Cleanup old GUIs
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- ==========================================
-- 2. HELPER FUNCTIONS
-- ==========================================
local function blacklisted(n)
    n = tostring(n):lower()
    return n:find("barrier",1,true) or n:find("node",1,true) or n:find("writingbook",1,true)
        or n:find("writing book",1,true) or n:find("mesh",1,true) or n:find("spiritbox",1,true)
        or n:find("spirit box",1,true) or n:find("porcelain",1,true)
end

local function isGhost(n)
    n = tostring(n):lower()
    if blacklisted(n) then return false end
    if n:find("anomaly",1,true) or n:find("sls",1,true) or n:find("orb",1,true) or n:find("writing",1,true) then
        return false
    end
    for _, k in ipairs(GHOSTS) do
        if k ~= "ghost" and n:find(k,1,true) then return true end
    end
    if n == "ghost" or n == "ghost_entity" or n == "ghostmodel" or n == "blair_ghost" then
        return true
    end
    return false
end

local function getPart(v)
    if not v then return nil end
    if v:IsA("BasePart") and v.Position.Magnitude > 0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart",true)
        if p and p.Position.Magnitude > 0 then return p end
    end
    return nil
end

-- ==========================================
-- 3. 10-SECOND SMOOTH LOADING SCREEN
-- ==========================================
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotHubLoader"
L.ResetOnSpawn = false
L.DisplayOrder = 200

local LF = Instance.new("Frame", L)
LF.Size = UDim2.new(0, 300, 0, 95)
LF.Position = UDim2.new(0.5, -150, 0.5, -47)
LF.BackgroundColor3 = Color3.fromRGB(14, 7, 22)
LF.BackgroundTransparency = 0.04
Instance.new("UICorner", LF).CornerRadius = UDim.new(0, 14)

local LSt = Instance.new("UIStroke", LF)
LSt.Color = Color3.fromRGB(210, 55, 140)
LSt.Thickness = 2

local LTitle = Instance.new("TextLabel", LF)
LTitle.Size = UDim2.new(1, 0, 0, 28)
LTitle.Position = UDim2.new(0, 0, 0, 10)
LTitle.BackgroundTransparency = 1
LTitle.TextColor3 = Color3.fromRGB(255, 190, 235)
LTitle.Text = "TAROT UI Loading..."
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 17

local LSub = Instance.new("TextLabel", LF)
LSub.Size = UDim2.new(1, -20, 0, 18)
LSub.Position = UDim2.new(0, 10, 0, 36)
LSub.BackgroundTransparency = 1
LSub.TextColor3 = Color3.fromRGB(165, 140, 195)
LSub.Text = "Initializing modules... 0%"
LSub.Font = Enum.Font.Gotham
LSub.TextSize = 11

local LBg = Instance.new("Frame", LF)
LBg.Size = UDim2.new(0, 250, 0, 12)
LBg.Position = UDim2.new(0.5, -125, 0, 64)
LBg.BackgroundColor3 = Color3.fromRGB(42, 20, 64)
Instance.new("UICorner", LBg).CornerRadius = UDim.new(1, 0)

local LFill = Instance.new("Frame", LBg)
LFill.Size = UDim2.new(0, 0, 1, 0)
LFill.BackgroundColor3 = Color3.fromRGB(235, 60, 145)
Instance.new("UICorner", LFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(LFill, TweenInfo.new(9.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
    Size = UDim2.new(1, 0, 1, 0)
}):Play()

local loadSteps = {
    "Connecting to Blair Engine...",
    "Caching Ghost Entities...",
    "Syncing SLS & Writing Scanner...",
    "Optimizing ESP Pipeline...",
    "Building Tarot Interface...",
    "Finalizing v43.0 Modules..."
}
task.spawn(function()
    for i, step in ipairs(loadSteps) do
        LSub.Text = string.format("%s (%d%%)", step, math.floor((i / #loadSteps) * 95))
        task.wait(1.5)
    end
end)

-- Start UI build concurrently during 10s load
task.spawn(function()
    task.wait(9.8)
    LSub.Text = "Ready! 100%"
    task.wait(0.2)
    if LF then
        TweenService:Create(LF, TweenInfo.new(0.3), {BackgroundTransparency = 1, Size = UDim2.new(0, 260, 0, 85), Position = UDim2.new(0.5, -130, 0.5, -42)}):Play()
        task.wait(0.3)
    end
    L:Destroy()
end)

-- ==========================================
-- 4. BUILD TAROT UI (FITS MOBILE, UNLOCKED)
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0, 44, 0, 44)
Toggle.Position = UDim2.new(0, 16, 0, 86)
Toggle.BackgroundColor3 = Color3.fromRGB(24, 12, 38)
Toggle.TextColor3 = Color3.fromRGB(245, 90, 165)
Toggle.Text = "T"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 21
Toggle.Visible = false
Toggle.ZIndex = 100
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(1, 0)
local TStroke = Instance.new("UIStroke", Toggle)
TStroke.Color = Color3.fromRGB(205, 55, 140)
TStroke.Thickness = 2

-- Main Window (fits comfortably in mobile landscape)
local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 390, 0, 295)
Main.Position = UDim2.new(0.5, -195, 0.18, 0)
Main.BackgroundColor3 = Color3.fromRGB(14, 8, 22)
Main.BackgroundTransparency = 0.02
Main.Active = false -- allows children & scrolling to receive touch cleanly
Main.Visible = false
Main.ZIndex = 10
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(190, 50, 130)
MainStroke.Thickness = 1.8

-- Header
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Color3.fromRGB(20, 10, 32)
Header.ZIndex = 11
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0, 180, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(248, 238, 255)
Title.Text = "TAROT UI  v43.0"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 12

local SearchBox = Instance.new("TextBox", Header)
SearchBox.Size = UDim2.new(0, 120, 0, 24)
SearchBox.Position = UDim2.new(0, 195, 0, 7)
SearchBox.BackgroundColor3 = Color3.fromRGB(30, 16, 46)
SearchBox.PlaceholderText = "Search..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 125, 170)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(235, 225, 245)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.ZIndex = 12
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -58, 0, 6)
MinBtn.BackgroundColor3 = Color3.fromRGB(34, 18, 50)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(225, 205, 245)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.ZIndex = 12
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -28, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 18, 36)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 110, 140)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 12
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local HeaderLine = Instance.new("Frame", Main)
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.Position = UDim2.new(0, 0, 0, 38)
HeaderLine.BackgroundColor3 = Color3.fromRGB(65, 28, 88)
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 11

-- Sidebar
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0, 50, 1, -39)
Sidebar.Position = UDim2.new(0, 0, 0, 39)
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 9, 28)
Sidebar.ZIndex = 11
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local SideLine = Instance.new("Frame", Main)
SideLine.Size = UDim2.new(0, 1, 1, -39)
SideLine.Position = UDim2.new(0, 50, 0, 39)
SideLine.BackgroundColor3 = Color3.fromRGB(55, 25, 78)
SideLine.BorderSizePixel = 0
SideLine.ZIndex = 11

-- Content Container
local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1, -58, 1, -46)
Content.Position = UDim2.new(0, 55, 0, 44)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.ZIndex = 12

local function makeSideBtn(icon, y)
    local b = Instance.new("TextButton", Sidebar)
    b.Size = UDim2.new(0, 36, 0, 36)
    b.Position = UDim2.new(0, 7, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(30, 15, 46)
    b.TextColor3 = Color3.fromRGB(220, 190, 245)
    b.Text = icon
    b.Font = Enum.Font.GothamBold
    b.TextSize = 17
    b.ZIndex = 12
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

    local ind = Instance.new("Frame", b)
    ind.Size = UDim2.new(0, 3, 0, 20)
    ind.Position = UDim2.new(0, -4, 0, 8)
    ind.BackgroundColor3 = Color3.fromRGB(245, 70, 135)
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.ZIndex = 13
    return b, ind
end

local HomeTab, HomeInd = makeSideBtn("⌂", 8)
local MainTab, MainInd = makeSideBtn("★", 50)
local EspTab,  EspInd  = makeSideBtn("◉", 92)
local EvTab,   EvInd   = makeSideBtn("✦", 134)
local MoreTab, MoreInd = makeSideBtn("◎", 176)

local function makeScrollPage()
    local p = Instance.new("ScrollingFrame", Content)
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(190, 60, 140)
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.ScrollingEnabled = true
    p.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    p.Visible = false
    p.Active = true
    p.ZIndex = 12
    return p
end

local function makeSection(parent, titleText, y)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1, -10, 0, 18)
    lbl.Position = UDim2.new(0, 5, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(155, 125, 180)
    lbl.Text = string.upper(titleText)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 13
    return y + 20
end

-- Smooth animated toggle row
local function makeToggleRow(parent, text, y, callback, initialState)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, -8, 0, 34)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
    row.Text = ""
    row.AutoButtonColor = false
    row.ZIndex = 13
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = Color3.fromRGB(48, 26, 70)
    stroke.Thickness = 1

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1, -86, 1, 0)
    txt.Position = UDim2.new(0, 10, 0, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(232, 220, 242)
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 14

    local statusLbl = Instance.new("TextLabel", row)
    statusLbl.Size = UDim2.new(0, 42, 1, 0)
    statusLbl.Position = UDim2.new(1, -52, 0, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(155, 130, 180)
    statusLbl.Text = "NONE"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 14

    local sw = Instance.new("Frame", row)
    sw.Size = UDim2.new(0, 30, 0, 15)
    sw.Position = UDim2.new(1, -36, 0, 9.5)
    sw.BackgroundColor3 = Color3.fromRGB(42, 24, 62)
    sw.ZIndex = 14
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local dot = Instance.new("Frame", sw)
    dot.Size = UDim2.new(0, 11, 0, 11)
    dot.Position = UDim2.new(0, 2, 0, 2)
    dot.BackgroundColor3 = Color3.fromRGB(140, 115, 165)
    dot.BorderSizePixel = 0
    dot.ZIndex = 15
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local state = initialState or false
    local function render(animate)
        local info = animate and TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or TweenInfo.new(0)
        TweenService:Create(sw, info, {BackgroundColor3 = state and Color3.fromRGB(195, 45, 125) or Color3.fromRGB(42, 24, 62)}):Play()
        TweenService:Create(dot, info, {
            Position = state and UDim2.new(1, -13, 0, 2) or UDim2.new(0, 2, 0, 2),
            BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(140, 115, 165)
        }):Play()
        statusLbl.Text = state and "ACTIVE" or "NONE"
        statusLbl.TextColor3 = state and Color3.fromRGB(255, 95, 155) or Color3.fromRGB(150, 125, 175)
    end
    render(false)

    row.MouseButton1Click:Connect(function()
        state = not state
        render(true)
        if callback then callback(state) end
    end)

    return row, y + 40
end

-- ==========================================
-- 5. POPULATE TABS
-- ==========================================
-- 5.1 HOME
local HomeP = makeScrollPage()
local hy = makeSection(HomeP, "Session & Client", 4)

local execCard = Instance.new("Frame", HomeP)
execCard.Size = UDim2.new(1, -8, 0, 32)
execCard.Position = UDim2.new(0, 4, 0, hy)
execCard.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
execCard.ZIndex = 13
Instance.new("UICorner", execCard).CornerRadius = UDim.new(0, 8)
local execLbl = Instance.new("TextLabel", execCard)
execLbl.Size = UDim2.new(1, -14, 1, 0)
execLbl.Position = UDim2.new(0, 8, 0, 0)
execLbl.BackgroundTransparency = 1
execLbl.TextColor3 = Color3.fromRGB(225, 210, 245)
execLbl.Text = "Executor: Delta | Platform: Mobile | v43.0"
execLbl.Font = Enum.Font.GothamBold
execLbl.TextSize = 11
execLbl.TextXAlignment = Enum.TextXAlignment.Left
execLbl.ZIndex = 14
hy = hy + 40

hy = makeSection(HomeP, "Live Telemetry", hy)

local topPredLbl = Instance.new("TextLabel", HomeP)
topPredLbl.Size = UDim2.new(1, -8, 0, 32)
topPredLbl.Position = UDim2.new(0, 4, 0, hy)
topPredLbl.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
topPredLbl.TextColor3 = Color3.fromRGB(255, 190, 230)
topPredLbl.Text = "Top Predicted: Scanning..."
topPredLbl.Font = Enum.Font.GothamBold
topPredLbl.TextSize = 11
topPredLbl.TextXAlignment = Enum.TextXAlignment.Left
topPredLbl.ZIndex = 13
Instance.new("UICorner", topPredLbl).CornerRadius = UDim.new(0, 8)
hy = hy + 38

local huntStatLbl = Instance.new("TextLabel", HomeP)
huntStatLbl.Size = UDim2.new(1, -8, 0, 32)
huntStatLbl.Position = UDim2.new(0, 4, 0, hy)
huntStatLbl.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
huntStatLbl.TextColor3 = Color3.fromRGB(190, 235, 210)
huntStatLbl.Text = "Hunting Status: Calm (Safe)"
huntStatLbl.Font = Enum.Font.GothamBold
huntStatLbl.TextSize = 11
huntStatLbl.TextXAlignment = Enum.TextXAlignment.Left
huntStatLbl.ZIndex = 13
Instance.new("UICorner", huntStatLbl).CornerRadius = UDim.new(0, 8)
hy = hy + 42

local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1, -8, 0, 34)
RemoveBtn.Position = UDim2.new(0, 4, 0, hy)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 25, 55)
RemoveBtn.TextColor3 = Color3.new(1, 1, 1)
RemoveBtn.Text = "Unload / Remove Tarot UI"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 12
RemoveBtn.ZIndex = 13
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 8)

-- 5.2 MAIN
local MainP = makeScrollPage()
local my = makeSection(MainP, "Movement & Player Modifiers", 4)

local SpeedRow = Instance.new("Frame", MainP)
SpeedRow.Size = UDim2.new(1, -8, 0, 32)
SpeedRow.Position = UDim2.new(0, 4, 0, my)
SpeedRow.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
SpeedRow.ZIndex = 13
Instance.new("UICorner", SpeedRow).CornerRadius = UDim.new(0, 8)
local speedLbl = Instance.new("TextLabel", SpeedRow)
speedLbl.Size = UDim2.new(1, -14, 1, 0)
speedLbl.Position = UDim2.new(0, 8, 0, 0)
speedLbl.BackgroundTransparency = 1
speedLbl.TextColor3 = Color3.fromRGB(232, 220, 242)
speedLbl.Text = "Speed Multiplier: 16"
speedLbl.Font = Enum.Font.GothamBold
speedLbl.TextSize = 11
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.ZIndex = 14
my = my + 38

local function applySpeed()
    speedLbl.Text = "Speed Multiplier: " .. curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end

local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0, 86, 0, 26)
MinusS.Position = UDim2.new(0, 4, 0, my)
MinusS.BackgroundColor3 = Color3.fromRGB(62, 24, 92)
MinusS.TextColor3 = Color3.new(1, 1, 1)
MinusS.Text = "-10 Speed"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 11
MinusS.ZIndex = 13
Instance.new("UICorner", MinusS).CornerRadius = UDim.new(0, 6)

local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0, 86, 0, 26)
PlusS.Position = UDim2.new(0, 96, 0, my)
PlusS.BackgroundColor3 = Color3.fromRGB(62, 24, 92)
PlusS.TextColor3 = Color3.new(1, 1, 1)
PlusS.Text = "+10 Speed"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 11
PlusS.ZIndex = 13
Instance.new("UICorner", PlusS).CornerRadius = UDim.new(0, 6)

MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(60, curSpeed + 10) applySpeed() end)
my = my + 34

_, my = makeToggleRow(MainP, "Infinite Stamina", my, function(v) infiniteStaminaOn = v end)
_, my = makeToggleRow(MainP, "Double Stamina", my, function(v) doubleStaminaOn = v end)
_, my = makeToggleRow(MainP, "Free Gamepasses (Night Vision & Sanity)", my, function(v)
    freePassOn = v
    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end
    if v then
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"; cc.Brightness = 0.14
        Lighting.Brightness = 1.3
        Lighting.Ambient = Color3.fromRGB(145, 145, 165)
        Lighting.OutdoorAmbient = Color3.fromRGB(145, 145, 165)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end)
_, my = makeToggleRow(MainP, "Unkillable (Platform)", my, function(v) unkillableOn = v end)

my = makeSection(MainP, "Ghost Room Automation", my)
_, my = makeToggleRow(MainP, "Hunting Alert", my, function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)
_, my = makeToggleRow(MainP, "Freezing / Coolest Room ESP", my, function(v)
    roomOn = v
    clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    if v then
        updateColdestRoom()
        if lockedRoomPart then
            addESP(lockedRoomPart, string.format("%s | %.1f C", coldestRoomName, coldestRoomTemp), "room")
            roomTrackedKey = lockedRoomPart
        end
    end
end)

-- 5.3 ESP
local EspP = makeScrollPage()
local ey = makeSection(EspP, "World & Atmosphere", 4)

_, ey = makeToggleRow(EspP, "Fullbright", ey, function(v)
    fullbrightOn = v
    if v then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(200, 200, 210)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 210)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end)
_, ey = makeToggleRow(EspP, "Smooth Camera", ey, function(v)
    smoothCamOn = v
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = v and 85 or 70 end
end)
_, ey = makeToggleRow(EspP, "Hunting Alert", ey, function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)
_, ey = makeToggleRow(EspP, "Evidences UI Overlay", ey, function(v)
    evidenceOn = v
    if v then
        if EvGui then EvGui:Destroy() end
        EvGui = Instance.new("ScreenGui", game.CoreGui)
        EvGui.Name = "TarotEvidence"
        EvGui.ResetOnSpawn = false
        local f = Instance.new("Frame", EvGui)
        f.Name = "Panel"
        f.Size = UDim2.new(0, 240, 0, 220)
        f.Position = UDim2.new(0.5, -120, 0.5, -110)
        f.BackgroundColor3 = Color3.fromRGB(18, 9, 28)
        f.Active = true
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1, 0, 0, 24)
        tt.Position = UDim2.new(0, 0, 0, 5)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255, 145, 215)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 14
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1, -14, 0, 21)
            l.Position = UDim2.new(0, 7, 0, 30 + (i - 1) * 24)
            l.BackgroundTransparency = 1
            l.TextColor3 = Color3.fromRGB(215, 195, 235)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Font = Enum.Font.Gotham
            l.TextSize = 12
        end
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

ey = makeSection(EspP, "Entity & Object ESPs", ey)
_, ey = makeToggleRow(EspP, "ESP Ghost", ey, function(v) ghostOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Coolest Room", ey, function(v)
    roomOn = v
    clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    if v then
        updateColdestRoom()
        if lockedRoomPart then
            addESP(lockedRoomPart, string.format("%s | %.1f C", coldestRoomName, coldestRoomTemp), "room")
            roomTrackedKey = lockedRoomPart
        end
    end
end)
_, ey = makeToggleRow(EspP, "ESP Cursed Items", ey, function(v) espOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Generator / Breaker", ey, function(v) genEspOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Ghost Orbs", ey, function(v) orbOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP SLS / Writing Book", ey, function(v) slsEspOn = v; syncESP() end)

-- 5.4 EVIDENCE TAB
local EvP = makeScrollPage()
local evTitle = Instance.new("TextLabel", EvP)
evTitle.Size = UDim2.new(1, -8, 0, 22)
evTitle.Position = UDim2.new(0, 4, 0, 4)
evTitle.BackgroundTransparency = 1
evTitle.TextColor3 = Color3.fromRGB(255, 150, 220)
evTitle.Text = "EVIDENCE SCANNER"
evTitle.Font = Enum.Font.GothamBold
evTitle.TextSize = 12
evTitle.TextXAlignment = Enum.TextXAlignment.Left
evTitle.ZIndex = 13

local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1, -8, 0, 34)
EvidenceBtn.Position = UDim2.new(0, 4, 0, 30)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55, 18, 85)
EvidenceBtn.TextColor3 = Color3.new(1, 1, 1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 12
EvidenceBtn.ZIndex = 13
Instance.new("UICorner", EvidenceBtn).CornerRadius = UDim.new(0, 8)

local EvReadLbl = Instance.new("TextLabel", EvP)
EvReadLbl.Size = UDim2.new(1, -8, 0, 195)
EvReadLbl.Position = UDim2.new(0, 4, 0, 70)
EvReadLbl.BackgroundColor3 = Color3.fromRGB(20, 11, 32)
EvReadLbl.TextColor3 = Color3.fromRGB(225, 205, 245)
EvReadLbl.Text = "Scanning evidence..."
EvReadLbl.Font = Enum.Font.GothamBold
EvReadLbl.TextSize = 11
EvReadLbl.TextWrapped = true
EvReadLbl.TextXAlignment = Enum.TextXAlignment.Left
EvReadLbl.TextYAlignment = Enum.TextYAlignment.Top
EvReadLbl.ZIndex = 13
Instance.new("UICorner", EvReadLbl).CornerRadius = UDim.new(0, 8)

-- 5.5 MORE TAB (Manual Evidence + AI Guesser)
local MoreP = makeScrollPage()
local moreHeader = Instance.new("TextLabel", MoreP)
moreHeader.Size = UDim2.new(1, -8, 0, 22)
moreHeader.Position = UDim2.new(0, 4, 0, 4)
moreHeader.BackgroundTransparency = 1
moreHeader.TextColor3 = Color3.fromRGB(255, 190, 235)
moreHeader.Text = "SMART GHOST GUESSER"
moreHeader.Font = Enum.Font.GothamBold
moreHeader.TextSize = 12
moreHeader.TextXAlignment = Enum.TextXAlignment.Left
moreHeader.ZIndex = 13

local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
local evButtons = {}
local yPos = 28
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", MoreP)
    btn.Size = UDim2.new(1, -8, 0, 24)
    btn.Position = UDim2.new(0, 4, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(28, 15, 44)
    btn.TextColor3 = Color3.fromRGB(225, 210, 240)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.ZIndex = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        evidenceState[key] = not (evidenceState[key] or false)
        manualEv[key] = evidenceState[key]
        btn.Text = label .. ": " .. (evidenceState[key] and "YES" or "NO")
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = evidenceState[key] and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(28, 15, 44)
        }):Play()
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 28
end

local GuessLbl = Instance.new("TextLabel", MoreP)
GuessLbl.Size = UDim2.new(1, -8, 0, 180)
GuessLbl.Position = UDim2.new(0, 4, 0, yPos + 6)
GuessLbl.BackgroundColor3 = Color3.fromRGB(20, 11, 32)
GuessLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 13
Instance.new("UICorner", GuessLbl).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 6. TAB SWITCHING, SMOOTH DRAG & CONTROLS
-- ==========================================
local pages = { H=HomeP, M=MainP, E=EspP, V=EvP, More=MoreP }

local function show(p)
    for k, page in pairs(pages) do
        page.Visible = (k == p)
        if k == p then page.CanvasPosition = Vector2.new(0, 0) end
    end
    local tabs = {
        H = {HomeTab, HomeInd},
        M = {MainTab, MainInd},
        E = {EspTab, EspInd},
        V = {EvTab, EvInd},
        More = {MoreTab, MoreInd}
    }
    for k, pair in pairs(tabs) do
        local active = (k == p)
        pair[2].Visible = active
        TweenService:Create(pair[1], TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(60, 24, 86) or Color3.fromRGB(30, 15, 46)
        }):Play()
    end
end

HomeTab.MouseButton1Click:Connect(function() show("H") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
EvTab.MouseButton1Click:Connect(function() show("V") end)
MoreTab.MouseButton1Click:Connect(function() show("More") end)
show("H")

-- Reveal UI after 10s loader
task.spawn(function()
    task.wait(10.0)
    Main.Visible = true
    Toggle.Visible = true
    Main.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 390, 0, 295)
    }):Play()
end)

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    Toggle.Visible = true
end)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    Toggle.Visible = true
end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    if Main.Visible then
        Main.Size = UDim2.new(0, 360, 0, 270)
        TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 390, 0, 295)
        }):Play()
    end
end)

-- Smooth Mobile + PC Dragging on Header/Title
local dragging, dragInput, dragStart, startPos
Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
Title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local t = input.Target
        if t and (t:IsA("TextButton") or t:IsA("TextBox")) then return end
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput or (dragging and input.UserInputType == Enum.UserInputType.Touch) then
        if dragging then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end
end)

-- ==========================================
-- 7. HUNT BANNER
-- ==========================================
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame", BG)
Banner.Size = UDim2.new(0, 300, 0, 36)
Banner.Position = UDim2.new(0.5, -150, 0, 8)
Banner.BackgroundColor3 = Color3.fromRGB(28, 18, 38)
Banner.BackgroundTransparency = 0.08
Banner.Visible = false
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0, 8)
local BStroke = Instance.new("UIStroke", Banner)
BStroke.Color = Color3.fromRGB(220, 50, 90)
BStroke.Thickness = 2
local BText = Instance.new("TextLabel", Banner)
BText.Size = UDim2.new(1, 0, 1, 0)
BText.BackgroundTransparency = 1
BText.TextColor3 = Color3.fromRGB(230, 220, 240)
BText.Text = "No Hunt Detected"
BText.Font = Enum.Font.GothamBold
BText.TextSize = 13
local TimerLbl = Instance.new("TextLabel", BG)
TimerLbl.Size = UDim2.new(0, 200, 0, 20)
TimerLbl.Position = UDim2.new(0.5, -100, 0, 46)
TimerLbl.BackgroundTransparency = 1
TimerLbl.TextColor3 = Color3.fromRGB(255, 100, 130)
TimerLbl.Font = Enum.Font.GothamBold
TimerLbl.TextSize = 13
TimerLbl.Visible = false

-- ==========================================
-- 8. ESP HELPERS
-- ==========================================
local function addESP(part, label, kind, fullModel)
    local key = fullModel or part
    if not part or tracked[key] or not part:IsDescendantOf(workspace) then return end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Adornee = fullModel or part
        if kind=="ghost" then hl.FillColor=Color3.fromRGB(255,0,0) hl.OutlineColor=Color3.fromRGB(255,60,60)
        elseif kind=="room" then hl.FillColor=Color3.fromRGB(0,200,255) hl.OutlineColor=Color3.fromRGB(150,240,255)
        elseif kind=="orb" then hl.FillColor=Color3.fromRGB(0,255,150) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="emf" then hl.FillColor=Color3.fromRGB(255,200,0) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="sls" then hl.FillColor=Color3.fromRGB(180,0,255) hl.OutlineColor=Color3.fromRGB(230,150,255)
        elseif kind=="writing" then hl.FillColor=Color3.fromRGB(255,160,0) hl.OutlineColor=Color3.new(1,1,1)
        else hl.FillColor=Color3.fromRGB(255,30,80) hl.OutlineColor=Color3.fromRGB(200,60,255) end
        hl.FillTransparency = 0.55
        hl.Parent = part
        local bb = Instance.new("BillboardGui")
        bb.Adornee = part
        bb.Size = UDim2.new(0, 170, 0, 26)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local t = Instance.new("TextLabel", bb)
        t.Size = UDim2.new(1, 0, 1, 0)
        t.BackgroundTransparency = 1
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,70,70)
            or kind=="room" and Color3.fromRGB(100,230,255)
            or kind=="orb" and Color3.fromRGB(100,255,180)
            or kind=="emf" and Color3.fromRGB(255,220,80)
            or kind=="sls" and Color3.fromRGB(220,130,255)
            or kind=="writing" and Color3.fromRGB(255,190,80)
            or Color3.fromRGB(255,80,140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 11
        tracked[key] = {hl=hl, bb=bb, part=part, label=t, modelName=(fullModel and fullModel.Name) or part.Name, isGhostKind=(kind=="ghost")}
    end)
end

local function clearRoomESP()
    if roomTrackedKey and tracked[roomTrackedKey] then
        pcall(function()
            if tracked[roomTrackedKey].hl then tracked[roomTrackedKey].hl:Destroy() end
            if tracked[roomTrackedKey].bb then tracked[roomTrackedKey].bb:Destroy() end
        end)
        tracked[roomTrackedKey] = nil
        roomTrackedKey = nil
    end
end

function syncESP()
    if espOn then
        for _, v in ipairs(cachedCursed) do
            local p = getPart(v)
            if p then addESP(p, v.Name, "cursed", v) end
        end
    end
    if genEspOn then
        for _, v in ipairs(cachedGenerators) do
            local p = getPart(v)
            if p then addESP(p, "GENERATOR", "emf", v) end
        end
    end
    if ghostOn then
        for _, v in ipairs(cachedGhosts) do
            local p = getPart(v)
            if p then addESP(p, v.Name, "ghost", v) end
        end
    end
    if orbOn then
        for _, v in ipairs(cachedOrbs) do
            local p = getPart(v)
            if p then addESP(p, "GHOST ORB", "orb", v) end
        end
    end
    if slsEspOn then
        for _, item in ipairs(cachedSLSWriting) do
            local p = getPart(item.obj)
            if p then addESP(p, item.tag, item.kind, item.obj) end
        end
    end
end

-- ==========================================
-- 9. EVIDENCE, AI GUESSER & ROOM LOGIC
-- ==========================================
local function readSanity()
    for _, v in ipairs(player:GetChildren()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            if tostring(v.Name):lower():find("sanity", 1, true) then return tostring(v.Value) end
        end
    end
    local san = player:GetAttribute("Sanity")
    if san then return tostring(san) end
    return "N/A"
end

function updateColdestRoom()
    local thermo = nil
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tostring(tool.Name):lower():find("thermo", 1, true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") then
                        local num = tonumber(d.Text:match("[-+]?%d+%.?%d*"))
                        if num then thermo = num break end
                    elseif d:IsA("NumberValue") or d:IsA("StringValue") then
                        local num = tonumber(d.Value)
                        if num then thermo = num break end
                    end
                end
            end
        end
    end
    thermoTemp = thermo

    if thermo and thermo <= 0 then
        if not roomLocked or thermo < lockedRoomTemp - 0.3 then
            roomLocked = true; lockedRoomTemp = thermo
            lockedRoomName = "Ghost Room"
            lockedRoomPart = char and char:FindFirstChild("HumanoidRootPart")
        end
    end

    if roomLocked then
        coldestRoomName = lockedRoomName
        coldestRoomTemp = lockedRoomTemp
        return
    end

    if thermo then
        coldestRoomTemp = thermo
        coldestRoomName = "Thermometer"
        lockedRoomPart = char and char:FindFirstChild("HumanoidRootPart")
    else
        coldestRoomTemp = 10.0
        coldestRoomName = "N/A"
    end
end

local function updateEvidenceAndAI()
    playerSanity = readSanity()
    local confirmed = {}
    for k, v in pairs(evidenceState) do
        if v and (k == "EMF5" or k == "Freezing" or k == "Writing" or k == "UV" or k == "GhostOrbs" or k == "SpiritBox" or k == "SLS" or k == "Water") then
            table.insert(confirmed, k)
        end
    end
    if #confirmed > 3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end

    local scores = {}
    for ghostName, ghostEvidences in pairs(GHOST_DATA) do
        local matchCount, mismatchCount = 0, 0
        for _, ev in ipairs(ghostEvidences) do
            if evidenceState[ev] then matchCount = matchCount + 1 else mismatchCount = mismatchCount + 1 end
        end
        for ev, isOn in pairs(evidenceState) do
            if isOn then
                local found = false
                for _, gev in ipairs(ghostEvidences) do if gev == ev then found = true break end end
                if not found then mismatchCount = mismatchCount + 1 end
            end
        end
        table.insert(scores, {name=ghostName, match=matchCount, mismatch=mismatchCount, total=#ghostEvidences})
    end
    table.sort(scores, function(a, b)
        if a.match ~= b.match then return a.match > b.match end
        return a.mismatch < b.mismatch
    end)

    local topName, topConf = "Scanning...", 0
    if #confirmed > 0 and scores[1] then
        topName = scores[1].name .. " (" .. scores[1].match .. "/" .. scores[1].total .. ")"
        topConf = math.floor((scores[1].match / math.max(1, scores[1].total)) * 100)
    end

    topPredLbl.Text = "Top Predicted: " .. topName
    huntStatLbl.Text = huntActive and "Hunting Status: HUNTING!" or "Hunting Status: Calm (Safe)"
    huntStatLbl.TextColor3 = huntActive and Color3.fromRGB(255, 90, 110) or Color3.fromRGB(190, 235, 210)

    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label .. ": " .. (on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(28, 15, 44)
    end

    local safeTemp = (coldestRoomTemp and coldestRoomTemp < 100) and coldestRoomTemp or 0
    local lines = {
        "Freezing: " .. (evidenceState.Freezing and "YES" or "NO") .. string.format(" (%.1f C)", safeTemp),
        "EMF 5: " .. (evidenceState.EMF5 and "YES" or "NO") .. " | " .. emfPartName,
        "Writing: " .. (evidenceState.Writing and "YES" or "NO"),
        "SLS: " .. (evidenceState.SLS and "YES" or "NO"),
        "UV: " .. (evidenceState.UV and "YES" or "NO"),
        "Orbs: " .. (evidenceState.GhostOrbs and "YES" or "NO"),
        "Spirit Box: " .. (evidenceState.SpiritBox and "YES" or "NO"),
    }
    EvReadLbl.Text = table.concat(lines, "\n")

    if evidenceOn and EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then
            for i, txt in ipairs(lines) do
                local l = f:FindFirstChild("Line" .. i)
                if l then l.Text = txt end
            end
        end
    end

    local special = ""
    if singingDetected then special = special .. "Possible Banshee (Singing)\n" end
    if flickerCount >= 3 then special = special .. "Possible Yama (Flickers)\n" end
    if objectThrowCount >= 2 then special = special .. "Possible Poltergeist (Objects)\n" end
    if huntCount >= 3 then special = special .. "Possible Demon (Hunts)\n" end
    if revenantHint then special = special .. "Possible Revenant (Fast Chase)\n" end

    local top = {}
    for i = 1, math.min(4, #scores) do
        if scores[i].match >= 2 then
            table.insert(top, scores[i].name .. " (" .. scores[i].match .. "/" .. scores[i].total .. ")")
        end
    end

    GuessLbl.Text =
        "Top: " .. topName .. "\n" ..
        "Confidence: " .. topConf .. "%\n" ..
        "Evidence: " .. #confirmed .. "/3 confirmed\n" ..
        "Activity: " .. (flickerCount + objectThrowCount) .. " | EMF/min: " .. emfPeakCount .. "\n" ..
        "Sanity: " .. playerSanity .. "\n" ..
        "Hunts: " .. huntCount .. "\n" ..
        "Possible: " .. (#top > 0 and table.concat(top, ", ") or "None yet") .. "\n" ..
        special
end

local function openEvidencePanel()
    if EvGui then EvGui:Destroy() end
    EvGui = Instance.new("ScreenGui", game.CoreGui)
    EvGui.Name = "TarotEvidence"
    EvGui.ResetOnSpawn = false
    local f = Instance.new("Frame", EvGui)
    f.Name = "Panel"
    f.Size = UDim2.new(0, 240, 0, 220)
    f.Position = UDim2.new(0.5, -120, 0.5, -110)
    f.BackgroundColor3 = Color3.fromRGB(18, 9, 28)
    f.Active = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
    local tt = Instance.new("TextLabel", f)
    tt.Size = UDim2.new(1, 0, 0, 24)
    tt.Position = UDim2.new(0, 0, 0, 5)
    tt.BackgroundTransparency = 1
    tt.TextColor3 = Color3.fromRGB(255, 145, 215)
    tt.Text = "Evidence Panel"
    tt.Font = Enum.Font.GothamBold
    tt.TextSize = 14
    for i = 1, 7 do
        local l = Instance.new("TextLabel", f)
        l.Name = "Line" .. i
        l.Size = UDim2.new(1, -14, 0, 21)
        l.Position = UDim2.new(0, 7, 0, 30 + (i - 1) * 24)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(215, 195, 235)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 12
    end
end

EvidenceBtn.MouseButton1Click:Connect(function()
    evidenceOn = not evidenceOn
    EvidenceBtn.Text = evidenceOn and "Evidence Panel: ON" or "Evidence Panel: OFF"
    TweenService:Create(EvidenceBtn, TweenInfo.new(0.18), {
        BackgroundColor3 = evidenceOn and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(55, 18, 85)
    }):Play()
    if evidenceOn then
        openEvidencePanel()
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

-- ==========================================
-- 10. SINGLE-PASS ANTI-LAG WORLD SCANNER
-- ==========================================
local function scanWorldSinglePass()
    local ghosts, orbs, gens, cursed, slswriting = {}, {}, {}, {}, {}
    local writingFound, slsFound, uvFound, spiritFound, emfFound, orbFound = false, false, false, false, false, false
    local bestEMF, bestEMFRoom = 0, "N/A"
    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position

    for _, v in ipairs(workspace:GetDescendants()) do
        local name = v.Name
        local nl = string.lower(name)

        -- Ghost check
        if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(nl) then
            table.insert(ghosts, v)
        end

        -- Cursed & Generators
        if CURSED[name] and not blacklisted(nl) then
            table.insert(cursed, v)
        elseif nl:find("generator",1,true) or nl:find("breaker",1,true) or nl:find("fusebox",1,true) or nl:find("fuse box",1,true) then
            table.insert(gens, v)
        end

        -- Orbs
        if nl == "ghostorb" or nl == "ghost orb" or nl == "orb" then
            table.insert(orbs, v)
            orbFound = true
        end

        -- SLS / Anomaly
        if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" then
            slsFound = true
            table.insert(slswriting, {obj=v, tag="SLS / Anomaly", kind="sls"})
        end

        -- Writing Book
        if nl:find("writing",1,true) then
            table.insert(slswriting, {obj=v, tag="Writing Book", kind="writing"})
            for k, a in pairs(v:GetAttributes()) do
                local kl = tostring(k):lower()
                if (kl:find("written") or kl:find("ink") or kl:find("scribble")) and a == true then writingFound = true end
            end
            for _, d in ipairs(v:GetDescendants()) do
                local dn = tostring(d.Name):lower()
                if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) then
                    writingFound = true
                elseif (d:IsA("Decal") or d:IsA("Texture")) and (dn:find("ink",1,true) or dn:find("write",1,true) or dn:find("scribble",1,true)) then
                    writingFound = true
                end
            end
        end

        -- UV Prints
        if not uvFound and (nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true)) then
            uvFound = true
        end

        -- EMF Values
        if v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
            if nl:find("emf",1,true) then
                local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) or 0
                if val > bestEMF and val <= 5.5 then
                    bestEMF = val
                    bestEMFRoom = v.Parent and v.Parent.Name or "N/A"
                end
            end
        end

        -- Sounds (Spirit / Flicker / Sing)
        if v:IsA("Sound") and v.IsPlaying then
            if nl:find("whisper",1,true) or nl:find("spirit",1,true) or nl:find("voice",1,true) or nl:find("response",1,true) then
                local part = v.Parent
                if part and part:IsA("BasePart") and myPos then
                    if (part.Position - myPos).Magnitude < 60 then spiritFound = true end
                else
                    spiritFound = true
                end
            elseif nl:find("flicker",1,true) or nl:find("light",1,true) or nl:find("electronic",1,true) then
                flickerCount = flickerCount + 1
            elseif nl:find("sing",1,true) or nl:find("hum",1,true) or nl:find("lullaby",1,true) or nl:find("hymn",1,true) then
                singingDetected = true
            end
        end

        -- Moving Props (Poltergeist)
        if v:IsA("BasePart") and (nl:find("prop",1,true) or nl:find("object",1,true) or nl:find("item",1,true)) then
            local old = lastObjectPositions[v]
            if old and (v.Position - old).Magnitude > 8 then
                objectThrowCount = objectThrowCount + 1
            end
            lastObjectPositions[v] = v.Position
        end
    end

    -- Held EMF Check
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and string.lower(tool.Name):find("emf", 1, true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") then
                        local val = tonumber(d.Text:match("%d+%.?%d*"))
                        if val and val > bestEMF and val <= 5.5 then bestEMF = val; bestEMFRoom = "EMF Reader" end
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then
                        local val = tonumber(d.Value)
                        if val and val > bestEMF and val <= 5.5 then bestEMF = val; bestEMFRoom = "EMF Reader" end
                    end
                end
            end
        end
    end

    if bestEMF >= 5 then
        emfFound = true
        emfPartName = bestEMFRoom
        emfPeakCount = emfPeakCount + 1
    end

    -- Update caches
    cachedGhosts = ghosts
    cachedOrbs = orbs
    cachedGenerators = gens
    cachedCursed = cursed
    cachedSLSWriting = slswriting

    -- Update Evidence State respecting manual override
    if emfFound and manualEv.EMF5 ~= false then evidenceState.EMF5 = true end
    if writingFound and manualEv.Writing ~= false then evidenceState.Writing = true end
    if slsFound and manualEv.SLS ~= false then evidenceState.SLS = true end
    if uvFound and manualEv.UV ~= false then evidenceState.UV = true end
    if spiritFound and manualEv.SpiritBox ~= false then evidenceState.SpiritBox = true end
    if orbFound and manualEv.GhostOrbs ~= false then evidenceState.GhostOrbs = true end
    if (roomLocked or (thermoTemp and thermoTemp <= 0) or (coldestRoomTemp and coldestRoomTemp <= 0)) and manualEv.Freezing ~= false then
        evidenceState.Freezing = true
    end
end

local function getHuntState()
    for _, name in ipairs({"Hunting","IsHunting","HuntActive","Hunt"}) do
        local v = workspace:FindFirstChild(name, true)
        if v and v:IsA("BoolValue") then return v.Value end
        local v2 = ReplicatedStorage:FindFirstChild(name, true)
        if v2 and v2:IsA("BoolValue") then return v2.Value end
    end
    local a = workspace:GetAttribute("Hunting")
    if a ~= nil then return a end
    return nil
end

-- ==========================================
-- 11. OPTIMIZED THREADED LOOPS (NO HEARTBEAT LAG)
-- ==========================================
-- Loop A: Fast movement & player state (0.25s)
task.spawn(function()
    while true do
        local char = player.Character
        local h = char and char:FindFirstChildOfClass("Humanoid")
        if h then
            if h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end
            if infiniteStaminaOn then
                local stam = char:FindFirstChild("Stamina", true)
                if stam and stam:IsA("NumberValue") then stam.Value = 100 end
            end
            if doubleStaminaOn then
                local stam = char:FindFirstChild("Stamina", true)
                if stam and stam:IsA("NumberValue") then stam.Value = math.max(stam.Value, 200) end
            end
            if unkillableOn then
                if h.MaxHealth < 9999 then h.MaxHealth = 9999 end
                if h.Health < 9000 then h.Health = 9999 end
            end
        end
        task.wait(0.25)
    end
end)

-- Loop B: Unified world scanner every 0.9s
task.spawn(function()
    while true do
        updateColdestRoom()
        scanWorldSinglePass()
        if espOn or ghostOn or genEspOn or orbOn or slsEspOn then
            syncESP()
        end
        task.wait(0.9)
    end
end)

-- Loop C: Evidence Panel & AI Guesser every 0.7s
task.spawn(function()
    while true do
        updateEvidenceAndAI()
        task.wait(0.7)
    end
end)

-- Loop D: Hunt Detection & ESP label update every 0.35s
task.spawn(function()
    while true do
        -- Update tracked ESP labels
        if next(tracked) then
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
            for key, d in pairs(tracked) do
                if not d.part or not d.part.Parent then
                    pcall(function()
                        if d.hl then d.hl:Destroy() end
                        if d.bb then d.bb:Destroy() end
                    end)
                    tracked[key] = nil
                elseif d.isGhostKind and myPos then
                    local dist = (d.part.Position - myPos).Magnitude
                    local vel = d.part.AssemblyLinearVelocity.Magnitude
                    d.label.Text = string.format("%s | %d studs | Spd:%d", d.modelName, dist, vel)
                end
            end
        end

        -- Hunt Detection
        if huntOn then
            local state = getHuntState()
            local hunting = false
            if state ~= nil then
                hunting = state
            else
                local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
                if myPos then
                    for _, v in ipairs(cachedGhosts) do
                        local p = getPart(v)
                        if p and p.Transparency < 0.9 then
                            local dist = (p.Position - myPos).Magnitude
                            if dist <= 75 then
                                local vel = p.AssemblyLinearVelocity
                                local speed = vel.Magnitude
                                local dir = myPos - p.Position
                                if dir.Magnitude > 0.1 then dir = dir.Unit else dir = Vector3.new(0,0,0) end
                                if speed > 6 and vel:Dot(dir) > 3 then
                                    hunting = true
                                    if speed > 20 then revenantHint = true end
                                    break
                                end
                            end
                        end
                    end
                end
            end

            if hunting then
                lastSeenHunt = tick()
                if not huntActive then
                    huntActive = true
                    huntStart = tick()
                    huntCount = huntCount + 1
                    Banner.BackgroundColor3 = Color3.fromRGB(155, 15, 35)
                    BText.Text = "GHOST IS HUNTING"
                    BText.TextColor3 = Color3.new(1, 1, 1)
                    TimerLbl.Visible = true
                end
            elseif huntActive and tick() - lastSeenHunt > 3 then
                huntActive = false
                Banner.BackgroundColor3 = Color3.fromRGB(28, 18, 38)
                BText.Text = "No Hunt Detected"
                BText.TextColor3 = Color3.fromRGB(210, 200, 225)
                TimerLbl.Visible = false
                TimerLbl.Text = ""
            end

            if huntActive then
                TimerLbl.Text = string.format("Hunting: %.0fs", tick() - huntStart)
            end
        end

        task.wait(0.35)
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _, d in pairs(tracked) do
        pcall(function()
            if d.hl then d.hl:Destroy() end
            if d.bb then d.bb:Destroy() end
        end)
    end
    BG:Destroy()
    if EvGui then EvGui:Destroy() end
    Gui:Destroy()
end)
