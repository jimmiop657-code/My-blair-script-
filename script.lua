print("TAROT UI v49.0 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local player = Players.LocalPlayer

-- ==========================================
-- 1. BLAIR GHOST DATA (ORIGINAL + 1 NEW GHOST)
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
    ["New Ghost"] = {"EMF5","Writing","Freezing"},
}

local GHOST_TRAITS = {
    ["Banshee"] = "Targets one player / sings / freezing",
    ["Demon"] = "Aggressive hunts / early hunt",
    ["Faejkur"] = "Fast hunt / EMF burst / cold",
    ["Harrow"] = "Teleports / SLS shifts / orbs",
    ["Lament"] = "Orb heavy / spirit box response",
    ["Mare"] = "Turns off lights / darkness / cold",
    ["Nook"] = "Corner lurker / cold room / orbs",
    ["Poltergeist"] = "Throws multiple objects at once",
    ["Revenant"] = "Very fast during hunt, slow otherwise",
    ["Shade"] = "Shy / avoids players / calm room",
    ["Spirit"] = "Standard / responds to spirit box",
    ["Strigoi"] = "Water / UV / aggressive",
    ["Vuult"] = "Orb & SLS anomaly / EMF",
    ["Wraith"] = "Flies / teleports / no footsteps",
    ["Yama"] = "Light flickers / SLS / spirit box",
    ["Yurei"] = "High sanity drain / freezing / UV",
    ["ZoZo"] = "Spirit box signs / EMF / UV",
    ["Jiangshi"] = "Slow stalker / cold room / UV",
    ["Phantom"] = "Sanity drain / slow invisibility",
    ["Oni"] = "Active / throws props / visible hunts",
    ["Krasue"] = "Floating / cold / EMF activity",
    ["New Ghost"] = "New Blair entity - observe traits/evidence",
}

local GHOSTS = {
    "harbinger","clown","dreamlurker","ghost","martyr","cryptic",
    "smiley","harold","ikiryo","krasue","hunchback","gunch",
    "scarecrow","skull trooper","headless","evil santa",
    "krampus","huntress","newghost","new_ghost","unknownghost"
}

local CURSED_CLEAN_NAMES = {
    boobo = "Boo Boo Doll", booboo = "Boo Boo Doll", ["boo boo doll"] = "Boo Boo Doll", booboodoll = "Boo Boo Doll",
    fusebox = "Fuse Box", ["fuse box"] = "Fuse Box",
    spiritboard = "Spirit Board", ["spirit board"] = "Spirit Board", ouijaboard = "Spirit Board",
    tarotcard = "Tarot Card", tarotcards = "Tarot Card", ["tarot card"] = "Tarot Card", ["tarot cards"] = "Tarot Card",
    summoningcircle = "Summoning Circle", ["summoning circle"] = "Summoning Circle",
    musicbox = "Music Box", ["music box"] = "Music Box", musicboxx = "Music Box",
    altar = "Altar"
}

local evidenceState = {
    EMF5=false, Freezing=false, Writing=false, UV=false,
    GhostOrbs=false, SpiritBox=false, SLS=false, Water=false, Salt=false,
}
local manualEv = {}
local emfPartName = "N/A"
local slsPartName = "N/A"
local playerSanity = "N/A"
local flickerCount, objectThrowCount, huntCount, emfPeakCount = 0, 0, 0, 0
local singingDetected = false
local revenantHint = false
local detectedNewEntities = {}

local espOn, ghostOn, roomOn, orbOn, huntOn = false, false, false, false, false
local fullbrightOn, smoothCamOn, genEspOn, slsEspOn, emfEspOn = false, false, false, false, true
local infiniteStaminaOn, doubleStaminaOn, freePassOn = false, false, false
local evidenceOn = false

-- Unkillable Platform State (v49)
local platformY = 10
local triggerDistance = 45
local unkillableEnabled = false -- Main tab switch
local aiAutoTrigger = true      -- Top option in ^ settings
local platformManualOn = false  -- Manual / circle toggle
local autoLifted = false
local isPlatformLifted = false
local savedGroundCFrame = nil
local PlatformToggleCircle = nil
local PlatformToggleLabel = nil
local UnkSettingsFrame = nil
local UnkArrow = nil
local UnkSwitchBtn = nil
local UnkSwitchDot = nil
local UnkSwitchLbl = nil
local AIAutoBtn = nil
local UnkManualBtn = nil

local tracked = {}
local EvGui = nil
local curSpeed = 16
local coldestRoomName, coldestRoomTemp = "N/A", 10
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 10, nil
local huntStart, huntActive, lastSeenHunt = 0, false, 0

local cachedGhosts = {}
local cachedOrbs = {}
local cachedGenerators = {}
local cachedCursed = {}
local cachedSLSWriting = {}
local cachedEMFParts = {}
local lastObjectPositions = {}

for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence","TarotSanityPanel"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- ==========================================
-- 2. GAMEPASS HOOKS (Cameras & Sanity)
-- ==========================================
pcall(function()
    local hook = hookfunction or replaceclosure
    if hook then
        hook(MarketplaceService.UserOwnsGamePassAsync, function(self, uid, gpId)
            return true
        end)
    end
end)
pcall(function()
    local gpService = game:GetService("GamePassService")
    local hook = hookfunction or replaceclosure
    if gpService and gpService.PlayerHasGamePass and hook then
        hook(gpService.PlayerHasGamePass, function()
            return true
        end)
    end
end)

-- ==========================================
-- 3. HELPER FUNCTIONS
-- ==========================================
local function blacklisted(n)
    n = tostring(n):lower()
    return n:find("barrier",1,true) or n:find("node",1,true)
        or n:find("mesh",1,true) or n:find("spiritbox",1,true)
        or n:find("spirit box",1,true) or n:find("porcelain",1,true)
        or n:find("trigger",1,true) or n:find("sensor",1,true)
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
    if n == "ghost" or n == "ghost_entity" or n == "ghostmodel" or n == "blair_ghost" or n:find("apparition",1,true) or n:find("specter",1,true) then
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

local function getCanonicalTarget(v)
    if not v then return nil end
    if v:IsA("Model") then return v end
    local p = v.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and (p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart", true)) then
            return p
        end
        p = p.Parent
    end
    return v
end

local function isPlayerOrTarot(obj)
    if not obj then return false end
    if player.Character and (obj == player.Character or obj:IsDescendantOf(player.Character)) then return true end
    if obj:IsDescendantOf(game.CoreGui) then return true end
    return false
end

-- ==========================================
-- 4. 10-SECOND LOADING SCREEN
-- ==========================================
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotHubLoader"
L.ResetOnSpawn = false
L.DisplayOrder = 200

local LF = Instance.new("Frame", L)
LF.Size = UDim2.new(0, 310, 0, 98)
LF.Position = UDim2.new(0.5, -155, 0.5, -49)
LF.BackgroundColor3 = Color3.fromRGB(14, 7, 22)
LF.BackgroundTransparency = 0.04
Instance.new("UICorner", LF).CornerRadius = UDim.new(0, 14)

local LSt = Instance.new("UIStroke", LF)
LSt.Color = Color3.fromRGB(215, 55, 145)
LSt.Thickness = 2

local LTitle = Instance.new("TextLabel", LF)
LTitle.Size = UDim2.new(1, 0, 0, 28)
LTitle.Position = UDim2.new(0, 0, 0, 10)
LTitle.BackgroundTransparency = 1
LTitle.TextColor3 = Color3.fromRGB(255, 190, 235)
LTitle.Text = "TAROT UI v49.0 Loading..."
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
LBg.Size = UDim2.new(0, 260, 0, 12)
LBg.Position = UDim2.new(0.5, -130, 0, 66)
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
    "Syncing v40 Writing & Freezing...",
    "Caching Blair Ghost Database...",
    "Hooking Gamepasses (Cameras & Sanity)...",
    "Setting Unkillable AI Platform (Y=10)...",
    "Finalizing Tarot UI v49.0..."
}
task.spawn(function()
    for i, step in ipairs(loadSteps) do
        LSub.Text = string.format("%s (%d%%)", step, math.floor((i / #loadSteps) * 95))
        task.wait(1.5)
    end
end)

task.spawn(function()
    task.wait(9.7)
    LSub.Text = "Ready! 100%"
    task.wait(0.3)
    if LF then
        TweenService:Create(LF, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
        task.wait(0.25)
    end
    L:Destroy()
end)

-- ==========================================
-- 5. HUNT BANNER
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
-- 6. BUILD MAIN UI
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 20
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Fixed T Toggle Button
local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0, 44, 0, 44)
Toggle.Position = UDim2.new(0, 20, 0, 80)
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

-- Floating Circle ON/OFF Logo (Visible ONLY when Unkillable switch is ON)
PlatformToggleCircle = Instance.new("TextButton", Gui)
PlatformToggleCircle.Size = UDim2.new(0, 54, 0, 54)
PlatformToggleCircle.Position = UDim2.new(0, 20, 0, 132)
PlatformToggleCircle.BackgroundColor3 = Color3.fromRGB(30, 14, 46)
PlatformToggleCircle.Text = ""
PlatformToggleCircle.AutoButtonColor = false
PlatformToggleCircle.Visible = false
PlatformToggleCircle.ZIndex = 100
Instance.new("UICorner", PlatformToggleCircle).CornerRadius = UDim.new(1, 0)
local PCStroke = Instance.new("UIStroke", PlatformToggleCircle)
PCStroke.Color = Color3.fromRGB(195, 50, 130)
PCStroke.Thickness = 2

PlatformToggleLabel = Instance.new("TextLabel", PlatformToggleCircle)
PlatformToggleLabel.Size = UDim2.new(1, 0, 1, 0)
PlatformToggleLabel.BackgroundTransparency = 1
PlatformToggleLabel.Text = "OFF"
PlatformToggleLabel.TextColor3 = Color3.fromRGB(220, 185, 240)
PlatformToggleLabel.Font = Enum.Font.GothamBold
PlatformToggleLabel.TextSize = 12
PlatformToggleLabel.ZIndex = 101

local MAIN_DEFAULT_POS = UDim2.new(0.5, -196, 0.5, -148)
local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 392, 0, 296)
Main.Position = MAIN_DEFAULT_POS
Main.BackgroundColor3 = Color3.fromRGB(14, 8, 22)
Main.BackgroundTransparency = 0.02
Main.Active = false
Main.Visible = false
Main.ZIndex = 10
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(190, 50, 130)
MainStroke.Thickness = 1.8

local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Color3.fromRGB(20, 10, 32)
Header.ZIndex = 11
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0, 185, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(248, 238, 255)
Title.Text = "TAROT UI  v49.0"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 12

local SearchBox = Instance.new("TextBox", Header)
SearchBox.Size = UDim2.new(0, 108, 0, 24)
SearchBox.Position = UDim2.new(0, 198, 0, 7)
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
MinBtn.ZIndex = 15
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -28, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 18, 36)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 110, 140)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 15
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local HeaderLine = Instance.new("Frame", Main)
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.Position = UDim2.new(0, 0, 0, 38)
HeaderLine.BackgroundColor3 = Color3.fromRGB(65, 28, 88)
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 11

local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0, 50, 1, -39)
Sidebar.Position = UDim2.new(0, 0, 0, 39)
Sidebar.BackgroundColor3 = Color3.fromRGB(18, 9, 28)
Sidebar.ZIndex = 15
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local SideLine = Instance.new("Frame", Main)
SideLine.Size = UDim2.new(0, 1, 1, -39)
SideLine.Position = UDim2.new(0, 50, 0, 39)
SideLine.BackgroundColor3 = Color3.fromRGB(55, 25, 78)
SideLine.BorderSizePixel = 0
SideLine.ZIndex = 11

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
    b.ZIndex = 20
    b.Active = true
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

    local ind = Instance.new("Frame", b)
    ind.Size = UDim2.new(0, 3, 0, 20)
    ind.Position = UDim2.new(0, -4, 0, 8)
    ind.BackgroundColor3 = Color3.fromRGB(245, 70, 135)
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.ZIndex = 21
    return b, ind
end

local HomeTab, HomeInd = makeSideBtn("⌂", 8)
local MainTab, MainInd = makeSideBtn("★", 50)
local EspTab,  EspInd  = makeSideBtn("◉", 92)
local EvTab,   EvInd   = makeSideBtn("✦", 134)
local MoreTab, MoreInd = makeSideBtn("◎", 176)

local function makeScrollPage(canvasHeight)
    local p = Instance.new("ScrollingFrame", Content)
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(190, 60, 140)
    p.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 450)
    p.AutomaticCanvasSize = Enum.AutomaticSize.None
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.ScrollingEnabled = true
    p.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    p.Visible = false
    p.Active = true
    p.ZIndex = 13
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
    lbl.ZIndex = 14
    return y + 20
end

local function makeToggleRow(parent, text, y, callback, initialState)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, -8, 0, 34)
    row.Position = UDim2.new(0, 4, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
    row.Text = ""
    row.Active = true
    row.AutoButtonColor = false
    row.ZIndex = 14
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = Color3.fromRGB(48, 26, 70)
    stroke.Thickness = 1

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1, -96, 1, 0)
    txt.Position = UDim2.new(0, 10, 0, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(232, 220, 242)
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 15

    local statusLbl = Instance.new("TextLabel", row)
    statusLbl.Size = UDim2.new(0, 38, 1, 0)
    statusLbl.Position = UDim2.new(1, -50, 0, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(155, 130, 180)
    statusLbl.Text = "OFF"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 9
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 15

    local sw = Instance.new("Frame", row)
    sw.Size = UDim2.new(0, 30, 0, 15)
    sw.Position = UDim2.new(1, -36, 0, 9.5)
    sw.BackgroundColor3 = Color3.fromRGB(42, 24, 62)
    sw.ZIndex = 15
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local dot = Instance.new("Frame", sw)
    dot.Size = UDim2.new(0, 11, 0, 11)
    dot.Position = UDim2.new(0, 2, 0, 2)
    dot.BackgroundColor3 = Color3.fromRGB(140, 115, 165)
    dot.BorderSizePixel = 0
    dot.ZIndex = 16
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local state = initialState or false
    local function render(animate)
        local info = animate and TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or TweenInfo.new(0)
        TweenService:Create(sw, info, {BackgroundColor3 = state and Color3.fromRGB(195, 45, 125) or Color3.fromRGB(42, 24, 62)}):Play()
        TweenService:Create(dot, info, {
            Position = state and UDim2.new(1, -13, 0, 2) or UDim2.new(0, 2, 0, 2),
            BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(140, 115, 165)
        }):Play()
        statusLbl.Text = state and "ON" or "OFF"
        statusLbl.TextColor3 = state and Color3.fromRGB(255, 95, 155) or Color3.fromRGB(150, 125, 175)
    end
    render(false)

    local setState
    setState = function(v, anim)
        state = v
        render(anim)
        if callback then callback(state) end
    end

    row.MouseButton1Click:Connect(function()
        setState(not state, true)
    end)

    return row, y + 40, setState
end

-- ==========================================
-- 7. UNKILLABLE PLATFORM LOGIC (INSTANT UP, HOLD, SMOOTH DOWN)
-- ==========================================
local function updateCircleUI()
    if not PlatformToggleCircle then return end
    PlatformToggleCircle.Visible = unkillableEnabled
    local active = platformManualOn or autoLifted
    if active then
        PlatformToggleCircle.BackgroundColor3 = Color3.fromRGB(45, 140, 95)
        PCStroke.Color = Color3.fromRGB(100, 255, 170)
        PlatformToggleLabel.Text = "ON"
        PlatformToggleLabel.TextColor3 = Color3.fromRGB(235, 255, 240)
    else
        PlatformToggleCircle.BackgroundColor3 = Color3.fromRGB(30, 14, 46)
        PCStroke.Color = Color3.fromRGB(195, 50, 130)
        PlatformToggleLabel.Text = "OFF"
        PlatformToggleLabel.TextColor3 = Color3.fromRGB(220, 185, 240)
    end
    if UnkManualBtn then
        UnkManualBtn.Text = "Manual Platform: " .. (active and "ON" or "OFF")
        UnkManualBtn.BackgroundColor3 = active and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(55, 22, 85)
    end
end

local function liftPlatformInstant()
    if not unkillableEnabled then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end
    if not isPlatformLifted then
        savedGroundCFrame = hrp.CFrame
        isPlatformLifted = true
    end
    if h then h.PlatformStand = true end
    hrp.Anchored = true
    local targetPos = savedGroundCFrame.Position + Vector3.new(0, platformY, 0)
    hrp.CFrame = CFrame.new(targetPos, targetPos + savedGroundCFrame.LookVector * 5)
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    updateCircleUI()
end

local function lowerPlatformInstant()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    isPlatformLifted = false
    autoLifted = false
    platformManualOn = false
    if hrp then
        hrp.Anchored = false
        if savedGroundCFrame then
            hrp.CFrame = savedGroundCFrame
        end
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    end
    if h then h.PlatformStand = false end
    savedGroundCFrame = nil
    updateCircleUI()
end

local function lowerPlatformSmooth()
    if not isPlatformLifted then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then
        isPlatformLifted = false; autoLifted = false; updateCircleUI(); return
    end
    autoLifted = false
    updateCircleUI()

    task.spawn(function()
        local startCF = hrp.CFrame
        local endCF = savedGroundCFrame or (startCF - Vector3.new(0, platformY, 0))
        local steps = 12
        for i = 1, steps do
            if not hrp or not hrp.Parent or platformManualOn or autoLifted then break end
            local alpha = i / steps
            hrp.CFrame = startCF:Lerp(endCF, alpha)
            task.wait(0.06)
        end
        if hrp and hrp.Parent and not platformManualOn and not autoLifted then
            hrp.Anchored = false
            if h then h.PlatformStand = false end
            savedGroundCFrame = nil
            isPlatformLifted = false
        end
    end)
end

local function setManualPlatform(newOn)
    platformManualOn = newOn
    if newOn then
        liftPlatformInstant()
    else
        lowerPlatformInstant()
    end
end

PlatformToggleCircle.MouseButton1Click:Connect(function()
    if not unkillableEnabled then return end
    setManualPlatform(not platformManualOn)
end)

-- ==========================================
-- 8. JOURNAL CAMERAS & SANITY UNLOCK
-- ==========================================
local function buildTeamSanityString()
    local lines = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        local san = "N/A"
        for _, v in ipairs(pl:GetChildren()) do
            if (v:IsA("NumberValue") or v:IsA("IntValue")) and string.lower(v.Name):find("sanity",1,true) then
                san = tostring(math.floor(tonumber(v.Value) or 0)) .. "%"
            end
        end
        if san == "N/A" then
            local attr = pl:GetAttribute("Sanity")
            if attr then san = tostring(math.floor(tonumber(attr) or 0)) .. "%" end
        end
        table.insert(lines, pl.DisplayName .. ": " .. san)
    end
    return table.concat(lines, "\n")
end

local function applyJournalGamepassUnlock()
    if not freePassOn then return end
    pcall(function()
        player:SetAttribute("HasCameras", true)
        player:SetAttribute("OwnsCameras", true)
        player:SetAttribute("CamerasUnlocked", true)
        player:SetAttribute("HasSanityTracker", true)
        player:SetAttribute("HasSanity", true)
        player:SetAttribute("SanityUnlocked", true)
    end)
    for _, container in ipairs({player, ReplicatedStorage}) do
        for _, d in ipairs(container:GetDescendants()) do
            local n = string.lower(d.Name)
            if (n:find("camera",1,true) or n:find("sanity",1,true) or n:find("gamepass",1,true)) then
                pcall(function()
                    if d:IsA("BoolValue") then d.Value = true
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then d.Value = 1
                    elseif d:IsA("StringValue") then d.Value = "true" end
                end)
            end
        end
    end
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    local sanText = buildTeamSanityString()
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") or d:IsA("ImageButton") then
            local txt = d:IsA("TextButton") and string.lower(d.Text) or ""
            local n = string.lower(d.Name)
            if txt:find("purchase",1,true) or n:find("purchase",1,true) then
                pcall(function()
                    if d:IsA("TextButton") then
                        d.Text = "UNLOCKED (FREE)"
                        d.BackgroundColor3 = Color3.fromRGB(35, 140, 100)
                    end
                end)
            end
        elseif d:IsA("TextLabel") then
            local t = string.lower(d.Text)
            if t:find("see your whole team's sanity",1,true) then
                d.Text = "SANITY (UNLOCKED)\n" .. sanText
                d.TextColor3 = Color3.fromRGB(160, 255, 210)
                d.TextWrapped = true
            elseif t:find("watch every video camera",1,true) then
                d.Text = "CAMERAS UNLOCKED (FREE)\nAll team cameras accessible from Journal."
                d.TextColor3 = Color3.fromRGB(160, 255, 210)
                d.TextWrapped = true
            end
        end
    end
end

task.spawn(function()
    while true do
        if freePassOn then applyJournalGamepassUnlock() end
        task.wait(0.8)
    end
end)

-- ==========================================
-- 9. POPULATE TABS
-- ==========================================
-- 9.1 HOME
local HomeP = makeScrollPage(400)
local hy = makeSection(HomeP, "Session & Client", 4)

local execCard = Instance.new("Frame", HomeP)
execCard.Size = UDim2.new(1, -8, 0, 30)
execCard.Position = UDim2.new(0, 4, 0, hy)
execCard.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
execCard.ZIndex = 14
Instance.new("UICorner", execCard).CornerRadius = UDim.new(0, 8)
local execLbl = Instance.new("TextLabel", execCard)
execLbl.Size = UDim2.new(1, -14, 1, 0)
execLbl.Position = UDim2.new(0, 8, 0, 0)
execLbl.BackgroundTransparency = 1
execLbl.TextColor3 = Color3.fromRGB(225, 210, 245)
execLbl.Text = "Executor: Delta | Mobile | v49.0 | BLAIR + NEW"
execLbl.Font = Enum.Font.GothamBold
execLbl.TextSize = 10
execLbl.TextXAlignment = Enum.TextXAlignment.Left
execLbl.ZIndex = 15
hy = hy + 36

local ResetUIBtn = Instance.new("TextButton", HomeP)
ResetUIBtn.Size = UDim2.new(1, -8, 0, 30)
ResetUIBtn.Position = UDim2.new(0, 4, 0, hy)
ResetUIBtn.BackgroundColor3 = Color3.fromRGB(45, 22, 75)
ResetUIBtn.TextColor3 = Color3.fromRGB(235, 210, 255)
ResetUIBtn.Text = "Reset Evidence Panel Position"
ResetUIBtn.Font = Enum.Font.GothamBold
ResetUIBtn.TextSize = 11
ResetUIBtn.ZIndex = 15
ResetUIBtn.Active = true
Instance.new("UICorner", ResetUIBtn).CornerRadius = UDim.new(0, 8)
hy = hy + 36

hy = makeSection(HomeP, "Live Telemetry", hy)

local topPredLbl = Instance.new("TextLabel", HomeP)
topPredLbl.Size = UDim2.new(1, -8, 0, 30)
topPredLbl.Position = UDim2.new(0, 4, 0, hy)
topPredLbl.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
topPredLbl.TextColor3 = Color3.fromRGB(255, 190, 230)
topPredLbl.Text = "Top Predicted: Scanning..."
topPredLbl.Font = Enum.Font.GothamBold
topPredLbl.TextSize = 11
topPredLbl.TextXAlignment = Enum.TextXAlignment.Left
topPredLbl.ZIndex = 14
Instance.new("UICorner", topPredLbl).CornerRadius = UDim.new(0, 8)
hy = hy + 36

local huntStatLbl = Instance.new("TextLabel", HomeP)
huntStatLbl.Size = UDim2.new(1, -8, 0, 30)
huntStatLbl.Position = UDim2.new(0, 4, 0, hy)
huntStatLbl.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
huntStatLbl.TextColor3 = Color3.fromRGB(190, 235, 210)
huntStatLbl.Text = "Hunting Status: Calm (Safe)"
huntStatLbl.Font = Enum.Font.GothamBold
huntStatLbl.TextSize = 11
huntStatLbl.TextXAlignment = Enum.TextXAlignment.Left
huntStatLbl.ZIndex = 14
Instance.new("UICorner", huntStatLbl).CornerRadius = UDim.new(0, 8)
hy = hy + 40

local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1, -8, 0, 32)
RemoveBtn.Position = UDim2.new(0, 4, 0, hy)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 25, 55)
RemoveBtn.TextColor3 = Color3.new(1, 1, 1)
RemoveBtn.Text = "Unload / Remove Tarot UI"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 12
RemoveBtn.ZIndex = 15
RemoveBtn.Active = true
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 8)

-- 9.2 MAIN TAB
local MainP = makeScrollPage(660)
local my = makeSection(MainP, "Movement & Player Modifiers", 4)

local SpeedRow = Instance.new("Frame", MainP)
SpeedRow.Size = UDim2.new(1, -8, 0, 30)
SpeedRow.Position = UDim2.new(0, 4, 0, my)
SpeedRow.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
SpeedRow.ZIndex = 14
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
speedLbl.ZIndex = 15
my = my + 36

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
MinusS.ZIndex = 15
MinusS.Active = true
Instance.new("UICorner", MinusS).CornerRadius = UDim.new(0, 6)

local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0, 86, 0, 26)
PlusS.Position = UDim2.new(0, 96, 0, my)
PlusS.BackgroundColor3 = Color3.fromRGB(62, 24, 92)
PlusS.TextColor3 = Color3.new(1, 1, 1)
PlusS.Text = "+10 Speed"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 11
PlusS.ZIndex = 15
PlusS.Active = true
Instance.new("UICorner", PlusS).CornerRadius = UDim.new(0, 6)

MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(60, curSpeed + 10) applySpeed() end)
my = my + 34

_, my = makeToggleRow(MainP, "Free Gamepasses (Journal Cameras & Sanity)", my, function(v)
    freePassOn = v
    if v then applyJournalGamepassUnlock() end
end)

_, my = makeToggleRow(MainP, "Infinite Stamina", my, function(v) infiniteStaminaOn = v end)
_, my = makeToggleRow(MainP, "Double Stamina", my, function(v) doubleStaminaOn = v end)

-- UNKILLABLE (PLATFORM) ROW: Standard switch + hidden ^ until ON
local UnkillableRow = Instance.new("Frame", MainP)
UnkillableRow.Size = UDim2.new(1, -8, 0, 34)
UnkillableRow.Position = UDim2.new(0, 4, 0, my)
UnkillableRow.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
UnkillableRow.ZIndex = 14
Instance.new("UICorner", UnkillableRow).CornerRadius = UDim.new(0, 8)
local UnkStroke = Instance.new("UIStroke", UnkillableRow)
UnkStroke.Color = Color3.fromRGB(48, 26, 70)
UnkStroke.Thickness = 1

local UnkTxt = Instance.new("TextLabel", UnkillableRow)
UnkTxt.Size = UDim2.new(1, -110, 1, 0)
UnkTxt.Position = UDim2.new(0, 10, 0, 0)
UnkTxt.BackgroundTransparency = 1
UnkTxt.TextColor3 = Color3.fromRGB(232, 220, 242)
UnkTxt.Text = "Unkillable (Platform)"
UnkTxt.Font = Enum.Font.GothamBold
UnkTxt.TextSize = 11
UnkTxt.TextXAlignment = Enum.TextXAlignment.Left
UnkTxt.ZIndex = 15

-- ^ button (hidden until Unkillable ON)
UnkArrow = Instance.new("TextButton", UnkillableRow)
UnkArrow.Size = UDim2.new(0, 24, 0, 22)
UnkArrow.Position = UDim2.new(1, -88, 0, 6)
UnkArrow.BackgroundColor3 = Color3.fromRGB(45, 22, 75)
UnkArrow.Text = "^"
UnkArrow.TextColor3 = Color3.fromRGB(240, 220, 255)
UnkArrow.Font = Enum.Font.GothamBold
UnkArrow.TextSize = 13
UnkArrow.ZIndex = 16
UnkArrow.Active = true
UnkArrow.Visible = false
Instance.new("UICorner", UnkArrow).CornerRadius = UDim.new(0, 5)

-- Standard Toggle Switch on Row (like other rows)
UnkSwitchBtn = Instance.new("TextButton", UnkillableRow)
UnkSwitchBtn.Size = UDim2.new(0, 30, 0, 15)
UnkSwitchBtn.Position = UDim2.new(1, -36, 0, 9.5)
UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(42, 24, 62)
UnkSwitchBtn.Text = ""
UnkSwitchBtn.AutoButtonColor = false
UnkSwitchBtn.ZIndex = 16
UnkSwitchBtn.Active = true
Instance.new("UICorner", UnkSwitchBtn).CornerRadius = UDim.new(1, 0)

UnkSwitchDot = Instance.new("Frame", UnkSwitchBtn)
UnkSwitchDot.Size = UDim2.new(0, 11, 0, 11)
UnkSwitchDot.Position = UDim2.new(0, 2, 0, 2)
UnkSwitchDot.BackgroundColor3 = Color3.fromRGB(140, 115, 165)
UnkSwitchDot.BorderSizePixel = 0
UnkSwitchDot.ZIndex = 17
Instance.new("UICorner", UnkSwitchDot).CornerRadius = UDim.new(1, 0)

UnkSwitchLbl = Instance.new("TextLabel", UnkillableRow)
UnkSwitchLbl.Size = UDim2.new(0, 38, 1, 0)
UnkSwitchLbl.Position = UDim2.new(1, -78, 0, 0)
UnkSwitchLbl.BackgroundTransparency = 1
UnkSwitchLbl.TextColor3 = Color3.fromRGB(150, 125, 175)
UnkSwitchLbl.Text = "OFF"
UnkSwitchLbl.Font = Enum.Font.GothamBold
UnkSwitchLbl.TextSize = 9
UnkSwitchLbl.TextXAlignment = Enum.TextXAlignment.Right
UnkSwitchLbl.ZIndex = 15

my = my + 38

-- Expandable Settings Panel (only when ^ clicked after Unkillable ON)
UnkSettingsFrame = Instance.new("Frame", MainP)
UnkSettingsFrame.Size = UDim2.new(1, -8, 0, 206)
UnkSettingsFrame.Position = UDim2.new(0, 4, 0, my)
UnkSettingsFrame.BackgroundColor3 = Color3.fromRGB(18, 9, 28)
UnkSettingsFrame.Visible = false
UnkSettingsFrame.ZIndex = 14
Instance.new("UICorner", UnkSettingsFrame).CornerRadius = UDim.new(0, 8)
local UnkSetStroke = Instance.new("UIStroke", UnkSettingsFrame)
UnkSetStroke.Color = Color3.fromRGB(95, 35, 135)
UnkSetStroke.Thickness = 1

-- TOP OPTION: AI Auto Trigger ON/OFF
AIAutoBtn = Instance.new("TextButton", UnkSettingsFrame)
AIAutoBtn.Size = UDim2.new(1, -16, 0, 28)
AIAutoBtn.Position = UDim2.new(0, 8, 0, 6)
AIAutoBtn.BackgroundColor3 = Color3.fromRGB(35, 140, 100)
AIAutoBtn.TextColor3 = Color3.fromRGB(240, 255, 245)
AIAutoBtn.Text = "AI Auto Trigger: ON"
AIAutoBtn.Font = Enum.Font.GothamBold
AIAutoBtn.TextSize = 11
AIAutoBtn.ZIndex = 15
AIAutoBtn.Active = true
Instance.new("UICorner", AIAutoBtn).CornerRadius = UDim.new(0, 6)

local YLbl = Instance.new("TextLabel", UnkSettingsFrame)
YLbl.Size = UDim2.new(1, -12, 0, 20)
YLbl.Position = UDim2.new(0, 8, 0, 40)
YLbl.BackgroundTransparency = 1
YLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
YLbl.Font = Enum.Font.GothamBold
YLbl.TextSize = 11
YLbl.TextXAlignment = Enum.TextXAlignment.Left
YLbl.ZIndex = 15

local YMinus = Instance.new("TextButton", UnkSettingsFrame)
YMinus.Size = UDim2.new(0, 70, 0, 24)
YMinus.Position = UDim2.new(0, 8, 0, 62)
YMinus.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
YMinus.Text = "-5 Y"
YMinus.TextColor3 = Color3.new(1,1,1)
YMinus.Font = Enum.Font.GothamBold
YMinus.TextSize = 11
YMinus.ZIndex = 15
YMinus.Active = true
Instance.new("UICorner", YMinus).CornerRadius = UDim.new(0, 5)

local YPlus = Instance.new("TextButton", UnkSettingsFrame)
YPlus.Size = UDim2.new(0, 70, 0, 24)
YPlus.Position = UDim2.new(0, 84, 0, 62)
YPlus.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
YPlus.Text = "+5 Y"
YPlus.TextColor3 = Color3.new(1,1,1)
YPlus.Font = Enum.Font.GothamBold
YPlus.TextSize = 11
YPlus.ZIndex = 15
YPlus.Active = true
Instance.new("UICorner", YPlus).CornerRadius = UDim.new(0, 5)

local DistLbl = Instance.new("TextLabel", UnkSettingsFrame)
DistLbl.Size = UDim2.new(1, -12, 0, 20)
DistLbl.Position = UDim2.new(0, 8, 0, 90)
DistLbl.BackgroundTransparency = 1
DistLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
DistLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
DistLbl.Font = Enum.Font.GothamBold
DistLbl.TextSize = 11
DistLbl.TextXAlignment = Enum.TextXAlignment.Left
DistLbl.ZIndex = 15

local DistMinus = Instance.new("TextButton", UnkSettingsFrame)
DistMinus.Size = UDim2.new(0, 70, 0, 24)
DistMinus.Position = UDim2.new(0, 8, 0, 112)
DistMinus.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
DistMinus.Text = "-5 Dist"
DistMinus.TextColor3 = Color3.new(1,1,1)
DistMinus.Font = Enum.Font.GothamBold
DistMinus.TextSize = 11
DistMinus.ZIndex = 15
DistMinus.Active = true
Instance.new("UICorner", DistMinus).CornerRadius = UDim.new(0, 5)

local DistPlus = Instance.new("TextButton", UnkSettingsFrame)
DistPlus.Size = UDim2.new(0, 70, 0, 24)
DistPlus.Position = UDim2.new(0, 84, 0, 112)
DistPlus.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
DistPlus.Text = "+5 Dist"
DistPlus.TextColor3 = Color3.new(1,1,1)
DistPlus.Font = Enum.Font.GothamBold
DistPlus.TextSize = 11
DistPlus.ZIndex = 15
DistPlus.Active = true
Instance.new("UICorner", DistPlus).CornerRadius = UDim.new(0, 5)

UnkManualBtn = Instance.new("TextButton", UnkSettingsFrame)
UnkManualBtn.Size = UDim2.new(1, -16, 0, 28)
UnkManualBtn.Position = UDim2.new(0, 8, 0, 144)
UnkManualBtn.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
UnkManualBtn.TextColor3 = Color3.new(1,1,1)
UnkManualBtn.Text = "Manual Platform: OFF"
UnkManualBtn.Font = Enum.Font.GothamBold
UnkManualBtn.TextSize = 11
UnkManualBtn.ZIndex = 15
UnkManualBtn.Active = true
Instance.new("UICorner", UnkManualBtn).CornerRadius = UDim.new(0, 6)

local UnkNote = Instance.new("TextLabel", UnkSettingsFrame)
UnkNote.Size = UDim2.new(1, -16, 0, 24)
UnkNote.Position = UDim2.new(0, 8, 0, 176)
UnkNote.BackgroundTransparency = 1
UnkNote.TextColor3 = Color3.fromRGB(165, 140, 190)
UnkNote.Text = "AI Auto: lifts instantly to Y on ghost trigger, stays until hunt ends, then lowers."
UnkNote.Font = Enum.Font.Gotham
UnkNote.TextSize = 9
UnkNote.TextWrapped = true
UnkNote.TextXAlignment = Enum.TextXAlignment.Left
UnkNote.ZIndex = 15

-- Unkillable Switch Handler
local function toggleUnkillable(newVal)
    unkillableEnabled = newVal
    local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(UnkSwitchBtn, info, {BackgroundColor3 = newVal and Color3.fromRGB(195, 45, 125) or Color3.fromRGB(42, 24, 62)}):Play()
    TweenService:Create(UnkSwitchDot, info, {
        Position = newVal and UDim2.new(1, -13, 0, 2) or UDim2.new(0, 2, 0, 2),
        BackgroundColor3 = newVal and Color3.new(1,1,1) or Color3.fromRGB(140, 115, 165)
    }):Play()
    UnkSwitchLbl.Text = newVal and "ON" or "OFF"
    UnkSwitchLbl.TextColor3 = newVal and Color3.fromRGB(255, 95, 155) or Color3.fromRGB(150, 125, 175)

    -- ^ button visible ONLY when Unkillable is ON
    UnkArrow.Visible = newVal
    if not newVal then
        UnkArrow.Text = "^"
        UnkSettingsFrame.Visible = false
        platformManualOn = false
        if isPlatformLifted then
            lowerPlatformInstant()
        end
    end
    updateCircleUI()
end

UnkSwitchBtn.MouseButton1Click:Connect(function()
    toggleUnkillable(not unkillableEnabled)
end)

UnkArrow.MouseButton1Click:Connect(function()
    if not unkillableEnabled then return end
    UnkSettingsFrame.Visible = not UnkSettingsFrame.Visible
    UnkArrow.Text = UnkSettingsFrame.Visible and "v" or "^"
end)

AIAutoBtn.MouseButton1Click:Connect(function()
    aiAutoTrigger = not aiAutoTrigger
    AIAutoBtn.Text = "AI Auto Trigger: " .. (aiAutoTrigger and "ON" or "OFF")
    AIAutoBtn.BackgroundColor3 = aiAutoTrigger and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(55, 22, 85)
    if not aiAutoTrigger and autoLifted then
        lowerPlatformSmooth()
    end
end)

YMinus.MouseButton1Click:Connect(function()
    platformY = math.max(5, platformY - 5)
    YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
    if isPlatformLifted and savedGroundCFrame then
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(savedGroundCFrame.Position + Vector3.new(0, platformY, 0))
        end
    end
end)
YPlus.MouseButton1Click:Connect(function()
    platformY = math.min(250, platformY + 5)
    YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
    if isPlatformLifted and savedGroundCFrame then
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(savedGroundCFrame.Position + Vector3.new(0, platformY, 0))
        end
    end
end)
DistMinus.MouseButton1Click:Connect(function()
    triggerDistance = math.max(5, triggerDistance - 5)
    DistLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
end)
DistPlus.MouseButton1Click:Connect(function()
    triggerDistance = math.min(250, triggerDistance + 5)
    DistLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
end)
UnkManualBtn.MouseButton1Click:Connect(function()
    if not unkillableEnabled then return end
    setManualPlatform(not platformManualOn)
end)

my = my + 212

my = makeSection(MainP, "Ghost Room Automation", my)
_, my = makeToggleRow(MainP, "Hunting Alert", my, function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)
_, my = makeToggleRow(MainP, "Freezing / Coolest Room ESP", my, function(v)
    roomOn = v
    if not v then
        clearRoomESP()
        roomLocked = false; lockedRoomPart = nil
    else
        updateColdestRoom()
        applyCoolestRoomESP()
    end
end)

-- 9.3 ESP
local EspP = makeScrollPage(580)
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
_, ey = makeToggleRow(EspP, "Evidences UI Overlay (Movable)", ey, function(v)
    evidenceOn = v
    if v then
        openEvidencePanel()
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

ey = makeSection(EspP, "Entity & Object ESPs", ey)
_, ey = makeToggleRow(EspP, "ESP Ghost (Blair + New)", ey, function(v) ghostOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Coolest Room", ey, function(v)
    roomOn = v
    if not v then
        clearRoomESP()
        roomLocked = false; lockedRoomPart = nil
    else
        updateColdestRoom()
        applyCoolestRoomESP()
    end
end)
_, ey = makeToggleRow(EspP, "ESP Cursed Items", ey, function(v) espOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Generator / Breaker", ey, function(v) genEspOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Ghost Orbs", ey, function(v) orbOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP SLS & Writing Book", ey, function(v) slsEspOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP EMF 5 Location", ey, function(v) emfEspOn = v; syncESP() end)

-- 9.4 EVIDENCE TAB
local EvP = makeScrollPage(320)
local evTitle = Instance.new("TextLabel", EvP)
evTitle.Size = UDim2.new(1, -8, 0, 22)
evTitle.Position = UDim2.new(0, 4, 0, 4)
evTitle.BackgroundTransparency = 1
evTitle.TextColor3 = Color3.fromRGB(255, 150, 220)
evTitle.Text = "EVIDENCE SCANNER (MAX 3)"
evTitle.Font = Enum.Font.GothamBold
evTitle.TextSize = 12
evTitle.TextXAlignment = Enum.TextXAlignment.Left
evTitle.ZIndex = 14

local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1, -8, 0, 34)
EvidenceBtn.Position = UDim2.new(0, 4, 0, 30)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55, 18, 85)
EvidenceBtn.TextColor3 = Color3.new(1, 1, 1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 12
EvidenceBtn.ZIndex = 15
EvidenceBtn.Active = true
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
EvReadLbl.ZIndex = 14
Instance.new("UICorner", EvReadLbl).CornerRadius = UDim.new(0, 8)

-- 9.5 MORE TAB
local MoreP = makeScrollPage(620)
local moreHeader = Instance.new("TextLabel", MoreP)
moreHeader.Size = UDim2.new(1, -8, 0, 22)
moreHeader.Position = UDim2.new(0, 4, 0, 4)
moreHeader.BackgroundTransparency = 1
moreHeader.TextColor3 = Color3.fromRGB(255, 190, 235)
moreHeader.Text = "SMART GHOST GUESSER (BLAIR + NEW)"
moreHeader.Font = Enum.Font.GothamBold
moreHeader.TextSize = 12
moreHeader.TextXAlignment = Enum.TextXAlignment.Left
moreHeader.ZIndex = 14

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
    btn.ZIndex = 15
    btn.Active = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        local newVal = not (evidenceState[key] or false)
        if newVal then
            local count = 0
            for k, v in pairs(evidenceState) do
                if v and k ~= "Salt" and k ~= key then count = count + 1 end
            end
            if count >= 3 then return end
        end
        evidenceState[key] = newVal
        manualEv[key] = newVal
        btn.Text = label .. ": " .. (newVal and "YES" or "NO")
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = newVal and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(28, 15, 44)
        }):Play()
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 28
end

local GuessLbl = Instance.new("TextLabel", MoreP)
GuessLbl.Size = UDim2.new(1, -8, 0, 215)
GuessLbl.Position = UDim2.new(0, 4, 0, yPos + 6)
GuessLbl.BackgroundColor3 = Color3.fromRGB(20, 11, 32)
GuessLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 14
Instance.new("UICorner", GuessLbl).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 10. EVIDENCE PANEL (v40 EXACT STYLE, MOVABLE)
-- ==========================================
local EV_DEFAULT_POS = UDim2.new(0.5, -125, 0.5, -140)

function openEvidencePanel()
    if EvGui then EvGui:Destroy() end
    EvGui = Instance.new("ScreenGui", game.CoreGui)
    EvGui.Name = "TarotEvidence"
    EvGui.ResetOnSpawn = false
    EvGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    EvGui.DisplayOrder = 40

    -- v40 exact movable frame
    local f = Instance.new("Frame", EvGui)
    f.Name = "Panel"
    f.Size = UDim2.new(0, 250, 0, 280)
    f.Position = EV_DEFAULT_POS
    f.BackgroundColor3 = Color3.fromRGB(18, 6, 28)
    f.BackgroundTransparency = 0.1
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", f)
    st.Color = Color3.fromRGB(195, 50, 135)
    st.Thickness = 1.6

    local tt = Instance.new("TextLabel", f)
    tt.Size = UDim2.new(1, 0, 0, 26)
    tt.Position = UDim2.new(0, 0, 0, 6)
    tt.BackgroundTransparency = 1
    tt.TextColor3 = Color3.fromRGB(255, 150, 255)
    tt.Text = "Evidence Panel"
    tt.Font = Enum.Font.GothamBold
    tt.TextSize = 16

    local closeBtn = Instance.new("TextButton", f)
    closeBtn.Size = UDim2.new(0, 22, 0, 22)
    closeBtn.Position = UDim2.new(1, -26, 0, 6)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60, 18, 36)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 11
    closeBtn.ZIndex = 5
    closeBtn.Active = true
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
    closeBtn.MouseButton1Click:Connect(function()
        evidenceOn = false
        EvidenceBtn.Text = "Evidence Panel: OFF"
        EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55, 18, 85)
        if EvGui then EvGui:Destroy(); EvGui = nil end
    end)

    for i = 1, 7 do
        local l = Instance.new("TextLabel", f)
        l.Name = "Line" .. i
        l.Size = UDim2.new(1, -16, 0, 22)
        l.Position = UDim2.new(0, 8, 0, 38 + (i - 1) * 26)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(210, 190, 230)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 13
    end
end

-- ==========================================
-- 11. TAB SWITCHING & CONTROLS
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

task.spawn(function()
    task.wait(10.0)
    Main.Visible = true
    Toggle.Visible = true
    Main.Position = MAIN_DEFAULT_POS
    Main.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(Main, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 392, 0, 296)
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
        TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 392, 0, 296)
        }):Play()
    end
end)

ResetUIBtn.MouseButton1Click:Connect(function()
    Main.Position = MAIN_DEFAULT_POS
    Main.Visible = true
    if EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then f.Position = EV_DEFAULT_POS end
    end
end)

-- ==========================================
-- 12. ESP HELPERS
-- ==========================================
local function addESP(part, label, kind, fullModel)
    if not part or not part:IsDescendantOf(workspace) then return end
    if isPlayerOrTarot(part) then return end
    local target = fullModel or part
    local key = tostring(target)
    if tracked[key] then
        if tracked[key].label and tracked[key].label.Text ~= label then
            tracked[key].label.Text = label
        end
        return
    end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Adornee = target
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
        bb.Size = UDim2.new(0, 170, 0, 24)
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
        tracked[key] = {hl=hl, bb=bb, part=part, label=t, modelName=(fullModel and fullModel.Name) or part.Name, isGhostKind=(kind=="ghost"), kind=kind}
    end)
end

function clearRoomESP()
    if roomTrackedKey and tracked[roomTrackedKey] then
        pcall(function()
            if tracked[roomTrackedKey].hl then tracked[roomTrackedKey].hl:Destroy() end
            if tracked[roomTrackedKey].bb then tracked[roomTrackedKey].bb:Destroy() end
        end)
        tracked[roomTrackedKey] = nil
        roomTrackedKey = nil
    end
end

function applyCoolestRoomESP()
    if not roomOn then return end
    updateColdestRoom()
    local target = lockedRoomPart
    if target and (not target:IsDescendantOf(workspace) or isPlayerOrTarot(target)) then
        target = nil
    end
    if target then
        local key = tostring(target)
        local label = string.format("Coolest: %s (%.1f C)", coldestRoomName, coldestRoomTemp)
        if roomTrackedKey ~= key then
            clearRoomESP()
            addESP(target, label, "room")
            roomTrackedKey = key
        elseif tracked[key] and tracked[key].label then
            tracked[key].label.Text = label
        end
    else
        clearRoomESP()
    end
end

function syncESP()
    if espOn then
        for _, v in ipairs(cachedCursed) do
            local p = getPart(v)
            if p then
                local cleanName = CURSED_CLEAN_NAMES[tostring(v.Name):lower()] or v.Name
                addESP(p, cleanName, "cursed", v)
            end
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
    if emfEspOn then
        for _, item in ipairs(cachedEMFParts) do
            local p = getPart(item.obj)
            if p then addESP(p, item.tag, "emf", item.obj) end
        end
    end
end

-- ==========================================
-- 13. v40 SYNCED WRITING, SLS, FREEZING
-- ==========================================
local function readSanity()
    for _, v in ipairs(player:GetChildren()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            if tostring(v.Name):lower():find("sanity", 1, true) then return tostring(v.Value) end
        end
    end
    local san = player:GetAttribute("Sanity")
    if san then return tostring(san) end
    local char = player.Character
    if char then
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("NumberValue") or v:IsA("IntValue") then
                if tostring(v.Name):lower():find("sanity", 1, true) then return tostring(v.Value) end
            end
        end
    end
    return "N/A"
end

local function readThermometer()
    local temp = nil
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tostring(tool.Name):lower():find("thermo", 1, true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") then
                        local num = tonumber(d.Text:match("[-+]?%d+%.?%d*"))
                        if num then temp = num break end
                    elseif d:IsA("StringValue") or d:IsA("NumberValue") then
                        local num = tonumber(d.Value) or tonumber(tostring(d.Value):match("[-+]?%d+%.?%d*"))
                        if num then temp = num break end
                    end
                end
            end
        end
    end
    return temp
end

local function findHouseColdest()
    local bestT, bestP, bestN = nil, nil, ""
    for _, v in ipairs(workspace:GetDescendants()) do
        if not isPlayerOrTarot(v) then
            local vn = tostring(v.Name):lower()
            local val = nil
            if v:IsA("NumberValue") or v:IsA("IntValue") then
                if vn:find("temp") or vn:find("thermo") or vn:find("cold") or vn:find("freez") then
                    val = tonumber(v.Value)
                end
            elseif v:IsA("StringValue") then
                if vn:find("temp") or vn:find("thermo") or vn:find("cold") then
                    val = tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*"))
                end
            end
            if not val then
                for k, a in pairs(v:GetAttributes()) do
                    local kl = string.lower(tostring(k))
                    if (kl:find("temp") or kl:find("cold") or kl:find("freez")) and type(a) == "number" then
                        val = a
                    end
                end
            end
            if val and val < 100 and val >= -30 then
                local par = v:IsA("BasePart") and v or v.Parent
                local full = par and par:GetFullName() or ""
                local low = string.lower(full)
                if not low:find("outside") and not low:find("van") and not low:find("lobby") and not isPlayerOrTarot(par) then
                    local p = par and getPart(par)
                    if p and not isPlayerOrTarot(p) then
                        if bestT == nil or val < bestT then
                            bestT, bestP, bestN = val, p, par.Name
                        end
                    end
                end
            end
        end
    end
    return bestP, bestT, bestN
end

function updateColdestRoom()
    local thermo = readThermometer()
    thermoTemp = thermo
    local houseP, houseT, houseN = findHouseColdest()

    if thermo and thermo <= 0 then
        if not roomLocked or thermo < lockedRoomTemp - 0.3 then
            roomLocked = true
            lockedRoomTemp = thermo
            lockedRoomName = (houseN ~= "" and houseN) or "Ghost Room"
            lockedRoomPart = houseP
        end
    elseif houseT and houseT <= 0 then
        if not roomLocked or houseT < lockedRoomTemp - 0.3 then
            roomLocked = true
            lockedRoomTemp = houseT
            lockedRoomName = houseN ~= "" and houseN or "Ghost Room"
            lockedRoomPart = houseP
        end
    end

    if roomLocked then
        coldestRoomName = lockedRoomName
        coldestRoomTemp = lockedRoomTemp
        return
    end

    if houseP and houseT then
        coldestRoomTemp = houseT
        coldestRoomName = houseN
        lockedRoomPart = houseP
    elseif thermo then
        coldestRoomTemp = thermo
        coldestRoomName = "Thermometer"
        lockedRoomPart = nil
    else
        coldestRoomTemp = 10.0
        coldestRoomName = "N/A"
        lockedRoomPart = nil
    end
end

-- v40 EXACT GHOST WRITING CHECK
local function hasWritingEvidence()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwritingbook",1,true) or nl=="ghostwriting" or nl=="writing" then
            local attrs = v:GetAttributes()
            for k, a in pairs(attrs) do
                local kl = tostring(k):lower()
                if (kl:find("written") or kl:find("ink") or kl:find("scribble")) and a == true then
                    return true
                end
            end
            for _, d in ipairs(v:GetDescendants()) do
                local dn = tostring(d.Name):lower()
                if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) then
                    return true
                end
                if d:IsA("Decal") or d:IsA("Texture") then
                    if dn:find("ink",1,true) or dn:find("write",1,true) or dn:find("scribble",1,true) then return true end
                end
            end
        end
    end
    return false
end

-- v40 EXACT SLS CHECK
local function hasSLSEvidence()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" then
            return true, getPart(v)
        end
    end
    return false, nil
end

local function hasUVEvidence()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true) then return true end
    end
    return false
end

local function hasSpiritBoxEvidence()
    local char = player.Character
    local myPos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
    for _, s in ipairs(workspace:GetDescendants()) do
        if s:IsA("Sound") and s.IsPlaying then
            local sn = tostring(s.Name):lower()
            if sn:find("whisper",1,true) or sn:find("spirit",1,true) or sn:find("voice",1,true) or sn:find("response",1,true) then
                local part = s.Parent
                if part and part:IsA("BasePart") and myPos then
                    if (part.Position - myPos).Magnitude < 60 then return true end
                else return true end
            end
        end
    end
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("spiritresponse",1,true) or nl:find("spiritboxresponse",1,true) then return true end
    end
    return false
end

local function updateEvidenceAndAI()
    playerSanity = readSanity()
    local confirmed = {}
    local order = {"EMF5","Freezing","Writing","UV","GhostOrbs","SpiritBox","SLS","Water"}
    for _, k in ipairs(order) do
        if evidenceState[k] then table.insert(confirmed, k) end
    end
    if #confirmed > 3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end

    local scores = {}
    for ghostName, ghostEvidences in pairs(GHOST_DATA) do
        local matchCount, mismatchCount = 0, 0
        for _, ev in ipairs(ghostEvidences) do
            if evidenceState[ev] then matchCount = matchCount + 1 else mismatchCount = mismatchCount + 1 end
        end
        for ev, isOn in pairs(evidenceState) do
            if isOn and ev ~= "Salt" then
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

    local topName, topConf, topTrait = "Scanning...", 0, ""
    if #confirmed > 0 and scores[1] then
        topName = scores[1].name .. " (" .. scores[1].match .. "/" .. scores[1].total .. ")"
        topConf = math.floor((scores[1].match / math.max(1, scores[1].total)) * 100)
        topTrait = GHOST_TRAITS[scores[1].name] or ""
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
        "SLS: " .. (evidenceState.SLS and "YES" or "NO") .. " | " .. slsPartName,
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
    if singingDetected then special = special .. "Trait: Singing (Banshee)\n" end
    if flickerCount >= 3 then special = special .. "Trait: Light Flickers (Yama)\n" end
    if objectThrowCount >= 2 then special = special .. "Trait: Throws Objects (Poltergeist)\n" end
    if huntCount >= 3 then special = special .. "Trait: Aggressive Hunts (Demon)\n" end
    if revenantHint then special = special .. "Trait: Fast Chase (Revenant)\n" end
    if next(detectedNewEntities) then
        local names = {}
        for k in pairs(detectedNewEntities) do table.insert(names, k) end
        special = special .. "New Entity Detected: " .. table.concat(names, ", ") .. "\n"
    end

    local top = {}
    for i = 1, math.min(5, #scores) do
        if #confirmed == 0 or scores[i].match >= 1 then
            local traitShort = GHOST_TRAITS[scores[i].name] or ""
            if #traitShort > 26 then traitShort = traitShort:sub(1, 26) .. "..." end
            table.insert(top, string.format("%d. %s (%d/%d) - %s", i, scores[i].name, scores[i].match, scores[i].total, traitShort))
        end
    end

    GuessLbl.Text =
        "Top: " .. topName .. " | Conf: " .. topConf .. "%\n" ..
        "Trait: " .. topTrait .. "\n" ..
        "Evidence: " .. #confirmed .. "/3 confirmed\n" ..
        "EMF Loc: " .. emfPartName .. " | SLS: " .. slsPartName .. "\n" ..
        "Sanity: " .. playerSanity .. " | Hunts: " .. huntCount .. "\n" ..
        "Top 5 Guesses:\n" .. (#top > 0 and table.concat(top, "\n") or "Waiting...") .. "\n" ..
        special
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
-- 14. SINGLE-PASS WORLD SCANNER
-- ==========================================
local function scanWorldSinglePass()
    local ghosts, orbs, gens, cursed, slswriting, emfParts = {}, {}, {}, {}, {}, {}
    local seenCursedModels = {}
    local seenWritingModels = {}
    local uvFound = hasUVEvidence()
    local spiritFound = hasSpiritBoxEvidence()
    local writingFound = hasWritingEvidence()
    local slsFound, slsPartRaw = hasSLSEvidence()
    local emfFound = false
    local orbFound = false
    local bestEMF, bestEMFRoom, bestEMFPart = 0, "N/A", nil
    local bestSLSName, bestSLSPart = "N/A", slsPartRaw
    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position

    for _, v in ipairs(workspace:GetDescendants()) do
        if not isPlayerOrTarot(v) then
            local name = v.Name
            local nl = string.lower(name)

            if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(nl) then
                if v:IsA("Model") or not v.Parent:IsA("Model") then
                    table.insert(ghosts, v)
                    if not GHOST_DATA[name] and not GHOST_DATA[nl:sub(1,1):upper()..nl:sub(2)] then
                        detectedNewEntities[name] = true
                    end
                end
            end

            local cleanCursed = CURSED_CLEAN_NAMES[nl]
            if cleanCursed and not blacklisted(nl) then
                local modelKey = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                if not seenCursedModels[modelKey] then
                    seenCursedModels[modelKey] = true
                    table.insert(cursed, modelKey)
                end
            elseif nl:find("generator",1,true) or nl:find("breaker",1,true) or nl:find("fusebox",1,true) or nl:find("fuse box",1,true) then
                table.insert(gens, v)
            end

            if nl == "ghostorb" or nl == "ghost orb" or nl == "orb" then
                table.insert(orbs, v)
                orbFound = true
            end

            if slsFound and (nl == "anomaly" or nl == "slsanomaly" or nl == "sls") then
                local p = getPart(v)
                if p and not isPlayerOrTarot(p) then
                    bestSLSPart = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                    if myPos then
                        bestSLSName = string.format("%s (%d studs)", (p.Parent and p.Parent.Name) or "Room", math.floor((p.Position - myPos).Magnitude))
                    else
                        bestSLSName = (p.Parent and p.Parent.Name) or "Detected"
                    end
                end
            end

            if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwriting",1,true) then
                local modelKey = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                if not seenWritingModels[modelKey] then
                    seenWritingModels[modelKey] = true
                    table.insert(slswriting, {obj=modelKey, tag="Writing Book", kind="writing"})
                end
            end

            if v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
                if nl:find("emf",1,true) then
                    local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) or 0
                    if val > bestEMF and val <= 5.5 then
                        bestEMF = val
                        bestEMFRoom = v.Parent and v.Parent.Name or "EMF Source"
                        bestEMFPart = (v.Parent and getCanonicalTarget(v.Parent)) or nil
                    end
                end
            end

            if v:IsA("Sound") and v.IsPlaying then
                if nl:find("flicker",1,true) or nl:find("light",1,true) or nl:find("electronic",1,true) then
                    flickerCount = flickerCount + 1
                elseif nl:find("sing",1,true) or nl:find("hum",1,true) or nl:find("lullaby",1,true) or nl:find("hymn",1,true) then
                    singingDetected = true
                end
            end

            if v:IsA("BasePart") and (nl:find("prop",1,true) or nl:find("object",1,true) or nl:find("item",1,true)) then
                local old = lastObjectPositions[v]
                if old and (v.Position - old).Magnitude > 8 then
                    objectThrowCount = objectThrowCount + 1
                end
                lastObjectPositions[v] = v.Position
            end
        end
    end

    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and string.lower(tool.Name):find("emf", 1, true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") then
                        local val = tonumber(d.Text:match("%d+%.?%d*"))
                        if val and val > bestEMF and val <= 5.5 then
                            bestEMF = val
                            bestEMFRoom = "Held EMF (" .. tool.Name .. ")"
                            bestEMFPart = getCanonicalTarget(tool)
                        end
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then
                        local val = tonumber(d.Value)
                        if val and val > bestEMF and val <= 5.5 then
                            bestEMF = val
                            bestEMFRoom = "Held EMF (" .. tool.Name .. ")"
                            bestEMFPart = getCanonicalTarget(tool)
                        end
                    end
                end
            end
        end
    end

    if bestEMF >= 5 then
        emfFound = true
        emfPartName = bestEMFRoom
        emfPeakCount = emfPeakCount + 1
        if bestEMFPart then
            local p = getPart(bestEMFPart)
            local distStr = (myPos and p) and string.format("(%d studs)", math.floor((p.Position - myPos).Magnitude)) or ""
            table.insert(emfParts, {obj=bestEMFPart, tag="EMF 5 | "..emfPartName.." "..distStr})
        end
    end

    if slsFound and bestSLSPart and not isPlayerOrTarot(bestSLSPart) then
        table.insert(slswriting, {obj=bestSLSPart, tag="SLS ACTIVE | "..bestSLSName, kind="sls"})
    end
    slsPartName = bestSLSName

    cachedGhosts = ghosts
    cachedOrbs = orbs
    cachedGenerators = gens
    cachedCursed = cursed
    cachedSLSWriting = slswriting
    cachedEMFParts = emfParts

    local function autoSet(key, detected)
        if detected and manualEv[key] ~= false then
            local currentCount = 0
            for k, v in pairs(evidenceState) do
                if v and k ~= "Salt" and k ~= key then currentCount = currentCount + 1 end
            end
            if currentCount < 3 then
                evidenceState[key] = true
            end
        end
    end

    autoSet("EMF5", emfFound)
    autoSet("Writing", writingFound)
    autoSet("SLS", slsFound)
    autoSet("UV", uvFound)
    autoSet("SpiritBox", spiritFound)
    autoSet("GhostOrbs", orbFound)

    local realFreezing = false
    if thermoTemp ~= nil then
        if thermoTemp <= 0 then realFreezing = true end
    elseif roomLocked or (coldestRoomTemp and coldestRoomTemp <= 0) then
        realFreezing = true
    end
    autoSet("Freezing", realFreezing)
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
-- 15. OPTIMIZED THREADED LOOPS
-- ==========================================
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
        end
        task.wait(0.25)
    end
end)

task.spawn(function()
    while true do
        updateColdestRoom()
        scanWorldSinglePass()
        if roomOn then applyCoolestRoomESP() end
        if espOn or ghostOn or genEspOn or orbOn or slsEspOn or emfEspOn then
            syncESP()
        end
        task.wait(0.8)
    end
end)

task.spawn(function()
    while true do
        updateEvidenceAndAI()
        task.wait(0.7)
    end
end)

task.spawn(function()
    while true do
        if next(tracked) then
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
            for key, d in pairs(tracked) do
                if not d.part or not d.part.Parent then
                    pcall(function()
                        if d.hl then d.hl:Destroy() end
                        if d.bb then d.bb:Destroy() end
                    end)
                    tracked[key] = nil
                elseif myPos then
                    local p = getPart(d.part)
                    if p then
                        local dist = math.floor((p.Position - myPos).Magnitude)
                        if d.isGhostKind then
                            local vel = math.floor(p.AssemblyLinearVelocity.Magnitude)
                            d.label.Text = string.format("%s | %d studs | Spd:%d", d.modelName, dist, vel)
                        elseif d.kind == "sls" or d.kind == "emf" then
                            d.label.Text = d.label.Text:gsub("%d+ studs", dist .. " studs")
                        end
                    end
                end
            end
        end

        if huntOn or (unkillableEnabled and aiAutoTrigger) then
            local state = getHuntState()
            local hunting = false
            local ghostNearTrigger = false
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position

            if state ~= nil then
                hunting = state
            else
                if myPos then
                    for _, v in ipairs(cachedGhosts) do
                        local p = getPart(v)
                        if p and p.Transparency < 0.9 then
                            local dist = (p.Position - myPos).Magnitude
                            local vel = p.AssemblyLinearVelocity
                            local speed = vel.Magnitude
                            local dir = myPos - p.Position
                            if dir.Magnitude > 0.1 then dir = dir.Unit else dir = Vector3.new(0,0,0) end
                            if dist <= 75 and speed > 6 and vel:Dot(dir) > 3 then
                                hunting = true
                                if speed > 20 then revenantHint = true end
                            end
                            if dist <= triggerDistance and (speed > 4 or state == true) then
                                ghostNearTrigger = true
                            end
                        end
                    end
                end
            end

            if huntOn then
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

            -- AI Auto Unkillable (lifts instantly, holds until hunt/trigger ends, then smooth descent)
            if unkillableEnabled and aiAutoTrigger and not platformManualOn then
                if (hunting or ghostNearTrigger) then
                    lastSeenHunt = tick()
                    if not autoLifted and not isPlatformLifted then
                        autoLifted = true
                        liftPlatformInstant()
                    end
                elseif autoLifted and not hunting and not ghostNearTrigger and tick() - lastSeenHunt > 2.5 then
                    lowerPlatformSmooth()
                end
            end
        end

        task.wait(0.35)
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    if isPlatformLifted then lowerPlatformInstant() end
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
