print("TAROT UI v51.0 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local player = Players.LocalPlayer

-- ==========================================
-- 1. BLAIR GHOST DATA (ORIGINAL 21 GHOSTS)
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
}

local GHOST_MODELS = {
    "harbinger","clown","dreamlurker","ghost","martyr","cryptic",
    "smiley","harold","ikiryo","krasue","hunchback","gunch",
    "scarecrow","skull trooper","headless","evil santa",
    "krampus","huntress",
    "banshee","demon","faejkur","harrow","lament","mare",
    "nook","poltergeist","revenant","shade","spirit",
    "strigoi","vuult","wraith","yama","yurei","zozo",
    "jiangshi","phantom","oni"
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

-- ==========================================
-- 2. THEMES CONFIGURATION
-- ==========================================
local THEMES = {
    Default  = {bg=Color3.fromRGB(14,8,22),  header=Color3.fromRGB(20,10,32), sidebar=Color3.fromRGB(18,9,28), card=Color3.fromRGB(22,12,34), stroke=Color3.fromRGB(190,50,130), accent=Color3.fromRGB(235,60,145), text=Color3.fromRGB(245,235,255), sub=Color3.fromRGB(155,125,180), btn=Color3.fromRGB(55,22,85)},
    Neverlose= {bg=Color3.fromRGB(10,14,24), header=Color3.fromRGB(14,20,36), sidebar=Color3.fromRGB(12,18,32), card=Color3.fromRGB(18,26,44), stroke=Color3.fromRGB(45,140,255), accent=Color3.fromRGB(60,180,255), text=Color3.fromRGB(230,245,255), sub=Color3.fromRGB(120,150,185), btn=Color3.fromRGB(28,52,95)},
    Crimson  = {bg=Color3.fromRGB(22,6,10),  header=Color3.fromRGB(34,8,14),  sidebar=Color3.fromRGB(28,6,12),  card=Color3.fromRGB(36,10,16),  stroke=Color3.fromRGB(225,45,65),  accent=Color3.fromRGB(255,65,85),  text=Color3.fromRGB(255,235,238), sub=Color3.fromRGB(180,115,125), btn=Color3.fromRGB(85,18,28)},
    Midnight = {bg=Color3.fromRGB(8,10,26),  header=Color3.fromRGB(12,16,38), sidebar=Color3.fromRGB(10,14,34), card=Color3.fromRGB(16,22,48),  stroke=Color3.fromRGB(95,85,235),  accent=Color3.fromRGB(125,110,255), text=Color3.fromRGB(235,235,255), sub=Color3.fromRGB(130,135,185), btn=Color3.fromRGB(38,34,95)},
    Emerald  = {bg=Color3.fromRGB(6,18,14),  header=Color3.fromRGB(10,28,22), sidebar=Color3.fromRGB(8,24,18),  card=Color3.fromRGB(12,36,28),  stroke=Color3.fromRGB(40,190,125), accent=Color3.fromRGB(55,230,155), text=Color3.fromRGB(230,255,242), sub=Color3.fromRGB(120,175,150), btn=Color3.fromRGB(20,75,55)},
    Amethyst = {bg=Color3.fromRGB(18,8,28),  header=Color3.fromRGB(26,12,40), sidebar=Color3.fromRGB(22,10,34), card=Color3.fromRGB(28,14,44),  stroke=Color3.fromRGB(165,75,235), accent=Color3.fromRGB(195,100,255),text=Color3.fromRGB(245,235,255), sub=Color3.fromRGB(160,130,190), btn=Color3.fromRGB(68,28,105)},
    Obsidian = {bg=Color3.fromRGB(8,8,10),   header=Color3.fromRGB(14,14,18), sidebar=Color3.fromRGB(11,11,14), card=Color3.fromRGB(18,18,24),  stroke=Color3.fromRGB(145,150,165),accent=Color3.fromRGB(210,215,230),text=Color3.fromRGB(245,245,250), sub=Color3.fromRGB(130,135,150),btn=Color3.fromRGB(42,44,54)},
    Ocean    = {bg=Color3.fromRGB(6,16,24),  header=Color3.fromRGB(10,24,36), sidebar=Color3.fromRGB(8,20,30),  card=Color3.fromRGB(12,30,44),  stroke=Color3.fromRGB(35,165,205), accent=Color3.fromRGB(55,200,245), text=Color3.fromRGB(230,248,255), sub=Color3.fromRGB(120,160,180), btn=Color3.fromRGB(20,65,88)},
}
local currentThemeName = "Crimson"
local currentTheme = THEMES[currentThemeName]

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
local saltStepped = false
local currentLocation = "Outside"
local activityScore = 20

local espOn, ghostOn, roomOn, orbOn, huntOn = false, false, false, false, false
local fullbrightOn, smoothCamOn, genEspOn, slsEspOn, emfEspOn = false, false, false, false, true
local infiniteStaminaOn, doubleStaminaOn, freePassOn = false, false, false
local autoSpiritBoxOn = false
local evidenceOn = false

-- Timers for Smart Evidence Elimination
local uvTimer = 260
local orbTimer = 140
local slsTimer = 260
local writingTimer = 300
local writingBookInRoom = false
local lastTimerTick = tick()

-- Unkillable Platform
local platformY = 10
local triggerDistance = 45
local unkillableEnabled = false
local aiAutoTrigger = true
local platformManualOn = false
local autoLifted = false
local isPlatformLifted = false
local savedGroundCFrame = nil

-- Profiles
local profiles = {
    Default = {speed=16, unkillable=false, y=10, dist=45, theme="Default"},
    Fast = {speed=28, unkillable=true, y=15, dist=50, theme="Neverlose"},
}
local selectedProfile = "Default"
local autoLoadProfile = false

-- Theme registry
local themeElements = {
    frames = {}, headers = {}, sidebars = {}, cards = {}, strokes = {}, btns = {}, texts = {}, subs = {}, accents = {}
}
local function regFrame(f, isHeader, isSide, isCard)
    if isHeader then table.insert(themeElements.headers, f)
    elseif isSide then table.insert(themeElements.sidebars, f)
    elseif isCard then table.insert(themeElements.cards, f)
    else table.insert(themeElements.frames, f) end
end
local function regStroke(s) table.insert(themeElements.strokes, s) end
local function regBtn(b, isAccent) if isAccent then table.insert(themeElements.accents, b) else table.insert(themeElements.btns, b) end end
local function regText(t, isSub) if isSub then table.insert(themeElements.subs, t) else table.insert(themeElements.texts, t) end end

local function applyTheme(name)
    local th = THEMES[name]
    if not th then return end
    currentThemeName = name
    currentTheme = th
    local info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    for _, f in ipairs(themeElements.frames) do pcall(function() TweenService:Create(f, info, {BackgroundColor3 = th.bg}):Play() end) end
    for _, f in ipairs(themeElements.headers) do pcall(function() TweenService:Create(f, info, {BackgroundColor3 = th.header}):Play() end) end
    for _, f in ipairs(themeElements.sidebars) do pcall(function() TweenService:Create(f, info, {BackgroundColor3 = th.sidebar}):Play() end) end
    for _, f in ipairs(themeElements.cards) do pcall(function() TweenService:Create(f, info, {BackgroundColor3 = th.card}):Play() end) end
    for _, s in ipairs(themeElements.strokes) do pcall(function() TweenService:Create(s, info, {Color = th.stroke}):Play() end) end
    for _, b in ipairs(themeElements.btns) do pcall(function() TweenService:Create(b, info, {BackgroundColor3 = th.btn}):Play() end) end
    for _, b in ipairs(themeElements.accents) do pcall(function() TweenService:Create(b, info, {BackgroundColor3 = th.accent}):Play() end) end
    for _, t in ipairs(themeElements.texts) do pcall(function() TweenService:Create(t, info, {TextColor3 = th.text}):Play() end) end
    for _, t in ipairs(themeElements.subs) do pcall(function() TweenService:Create(t, info, {TextColor3 = th.sub}):Play() end) end
    if MainStroke then MainStroke.Color = th.stroke end
end

-- ==========================================
-- 3. GAMEPASS HOOKS & HELPERS
-- ==========================================
pcall(function()
    local hook = hookfunction or replaceclosure
    if hook then hook(MarketplaceService.UserOwnsGamePassAsync, function() return true end) end
end)
pcall(function()
    local gpService = game:GetService("GamePassService")
    local hook = hookfunction or replaceclosure
    if gpService and gpService.PlayerHasGamePass and hook then
        hook(gpService.PlayerHasGamePass, function() return true end)
    end
end)
pcall(function()
    local oldPrompt = MarketplaceService.PromptGamePassPurchase
    local hook = hookfunction or replaceclosure
    if hook and oldPrompt then
        hook(oldPrompt, function(self, pl, gpId)
            pcall(function() MarketplaceService.PromptGamePassPurchaseFinished:Fire(pl, gpId, true) end)
        end)
    end
end)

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
    if n:find("anomaly",1,true) or n:find("sls",1,true) or n:find("orb",1,true)
       or n:find("writing",1,true) or n:find("room",1,true) or n:find("camera",1,true) then
        return false
    end
    for _, k in ipairs(GHOST_MODELS) do
        if k ~= "ghost" and n:find(k,1,true) then return true end
    end
    if n == "ghost" or n == "ghost_entity" or n == "ghostmodel" or n == "blair_ghost"
       or n:find("apparition",1,true) or n:find("specter",1,true) then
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

local function isPlayerOrTarot(obj)
    if not obj then return false end
    if player.Character and (obj == player.Character or obj:IsDescendantOf(player.Character)) then return true end
    if obj:IsDescendantOf(game.CoreGui) then return true end
    return false
end

-- Forward declarations
local updateColdestRoom, clearRoomESP, applyCoolestRoomESP, syncESP, openEvidencePanel

-- Cleanup old GUIs
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence","TarotSanityPanel"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- ==========================================
-- 4. 10-SECOND LOADING SCREEN
-- ==========================================
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotHubLoader"
L.ResetOnSpawn = false
L.DisplayOrder = 200

local LF = Instance.new("Frame", L)
LF.Size = UDim2.new(0, 300, 0, 92)
LF.Position = UDim2.new(0.5, -150, 0.5, -46)
LF.BackgroundColor3 = Color3.fromRGB(14, 7, 22)
Instance.new("UICorner", LF).CornerRadius = UDim.new(0, 14)
local LSt = Instance.new("UIStroke", LF)
LSt.Color = Color3.fromRGB(215, 55, 145)
LSt.Thickness = 2

local LTitle = Instance.new("TextLabel", LF)
LTitle.Size = UDim2.new(1, 0, 0, 26)
LTitle.Position = UDim2.new(0, 0, 0, 8)
LTitle.BackgroundTransparency = 1
LTitle.TextColor3 = Color3.fromRGB(255, 190, 235)
LTitle.Text = "TAROT UI v51.0 Loading..."
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 16

local LSub = Instance.new("TextLabel", LF)
LSub.Size = UDim2.new(1, -20, 0, 16)
LSub.Position = UDim2.new(0, 10, 0, 33)
LSub.BackgroundTransparency = 1
LSub.TextColor3 = Color3.fromRGB(165, 140, 195)
LSub.Text = "Initializing modules... 0%"
LSub.Font = Enum.Font.Gotham
LSub.TextSize = 10

local LBg = Instance.new("Frame", LF)
LBg.Size = UDim2.new(0, 250, 0, 10)
LBg.Position = UDim2.new(0.5, -125, 0, 62)
LBg.BackgroundColor3 = Color3.fromRGB(42, 20, 64)
Instance.new("UICorner", LBg).CornerRadius = UDim.new(1, 0)

local LFill = Instance.new("Frame", LBg)
LFill.Size = UDim2.new(0, 0, 1, 0)
LFill.BackgroundColor3 = Color3.fromRGB(235, 60, 145)
Instance.new("UICorner", LFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(LFill, TweenInfo.new(9.6, Enum.EasingStyle.Linear), {Size = UDim2.new(1, 0, 1, 0)}):Play()

local loadSteps = {
    "Connecting to Blair Engine...",
    "Loading 6 Tabs & Theme Engine...",
    "Syncing Automations & Timers...",
    "Hooking Journal Cameras & Sanity...",
    "Optimizing Single-Pass Scanner...",
    "Finalizing Tarot UI v51.0..."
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
    if LF then TweenService:Create(LF, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play(); task.wait(0.25) end
    L:Destroy()
end)

-- ==========================================
-- 5. HUNT BANNER
-- ==========================================
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame", BG)
Banner.Size = UDim2.new(0, 280, 0, 34)
Banner.Position = UDim2.new(0.5, -140, 0, 8)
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
BText.TextSize = 12
local TimerLbl = Instance.new("TextLabel", BG)
TimerLbl.Size = UDim2.new(0, 200, 0, 18)
TimerLbl.Position = UDim2.new(0.5, -100, 0, 43)
TimerLbl.BackgroundTransparency = 1
TimerLbl.TextColor3 = Color3.fromRGB(255, 100, 130)
TimerLbl.Font = Enum.Font.GothamBold
TimerLbl.TextSize = 12
TimerLbl.Visible = false

-- ==========================================
-- 6. MAIN UI WINDOW (6 TABS + ICONS + THEMES)
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 20
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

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

local MAIN_DEFAULT_POS = UDim2.new(0.5, -210, 0.5, -165)
local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 420, 0, 330)
Main.Position = MAIN_DEFAULT_POS
Main.BackgroundColor3 = currentTheme.bg
Main.BackgroundTransparency = 0.02
Main.Active = false
Main.Visible = false
Main.ZIndex = 10
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
regFrame(Main, false, false, false)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = currentTheme.stroke
MainStroke.Thickness = 1.8
regStroke(MainStroke)

local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = currentTheme.header
Header.ZIndex = 11
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)
regFrame(Header, true, false, false)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0, 210, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = currentTheme.text
Title.Text = "TAROT UI  v51.0"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 12
regText(Title, false)

local SearchBox = Instance.new("TextBox", Header)
SearchBox.Size = UDim2.new(0, 120, 0, 24)
SearchBox.Position = UDim2.new(0, 220, 0, 7)
SearchBox.BackgroundColor3 = currentTheme.card
SearchBox.PlaceholderText = "Search..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 125, 170)
SearchBox.Text = ""
SearchBox.TextColor3 = currentTheme.text
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.ZIndex = 12
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)
regBtn(SearchBox, false)

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -58, 0, 6)
MinBtn.BackgroundColor3 = currentTheme.btn
MinBtn.Text = "-"
MinBtn.TextColor3 = currentTheme.text
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.ZIndex = 15
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)
regBtn(MinBtn, false)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -28, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 55)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 15
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local HeaderLine = Instance.new("Frame", Main)
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.Position = UDim2.new(0, 0, 0, 38)
HeaderLine.BackgroundColor3 = currentTheme.stroke
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 11

-- Sidebar with 6 Icons matching Hypnosis
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0, 50, 1, -39)
Sidebar.Position = UDim2.new(0, 0, 0, 39)
Sidebar.BackgroundColor3 = currentTheme.sidebar
Sidebar.ZIndex = 15
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
regFrame(Sidebar, false, true, false)

local SideLine = Instance.new("Frame", Main)
SideLine.Size = UDim2.new(0, 1, 1, -39)
SideLine.Position = UDim2.new(0, 50, 0, 39)
SideLine.BackgroundColor3 = currentTheme.card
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
    b.BackgroundColor3 = currentTheme.card
    b.TextColor3 = currentTheme.text
    b.Text = icon
    b.Font = Enum.Font.GothamBold
    b.TextSize = 17
    b.ZIndex = 20
    b.Active = true
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    regBtn(b, false)

    local ind = Instance.new("Frame", b)
    ind.Size = UDim2.new(0, 3, 0, 20)
    ind.Position = UDim2.new(0, -4, 0, 8)
    ind.BackgroundColor3 = currentTheme.accent
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.ZIndex = 21
    return b, ind
end

-- 6 Tabs with their corresponding logos
local HomeTab, HomeInd = makeSideBtn("⌂", 4)   -- Home / Dashboard
local EspTab,  EspInd  = makeSideBtn("👁", 42)  -- Visuals & ESPs (Eye logo)
local MainTab, MainInd = makeSideBtn("★", 80)  -- Automations & Main (Star logo)
local EvTab,   EvInd   = makeSideBtn("⊕", 118) -- Evidence & Elimination (Crosshair logo)
local AITab,   AIInd   = makeSideBtn("◎", 156) -- AI Guesser (Globe/Target logo)
local SetTab,  SetInd  = makeSideBtn("⚙", 194) -- Profiles & Themes (Gear logo)

-- Auto-stacking ScrollingFrame using UIListLayout so hidden elements take 0 space (fixes Unkillable empty space!)
local function makeScrollPage()
    local p = Instance.new("ScrollingFrame", Content)
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = currentTheme.accent
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.ScrollingEnabled = true
    p.Visible = false
    p.Active = true
    p.ZIndex = 13

    local layout = Instance.new("UIListLayout", p)
    layout.Padding = UDim.new(0, 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    return p
end

-- Page Header with Logo Icon + Tab Title
local function makePageHeader(parent, iconText, titleText)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(1, -10, 0, 30)
    f.BackgroundColor3 = currentTheme.header
    f.ZIndex = 14
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 7)
    regFrame(f, true, false, false)

    local ic = Instance.new("TextLabel", f)
    ic.Size = UDim2.new(0, 28, 1, 0)
    ic.Position = UDim2.new(0, 6, 0, 0)
    ic.BackgroundTransparency = 1
    ic.Text = iconText
    ic.TextColor3 = currentTheme.accent
    ic.Font = Enum.Font.GothamBold
    ic.TextSize = 15
    ic.ZIndex = 15

    local tx = Instance.new("TextLabel", f)
    tx.Size = UDim2.new(1, -38, 1, 0)
    tx.Position = UDim2.new(0, 34, 0, 0)
    tx.BackgroundTransparency = 1
    tx.Text = string.upper(titleText)
    tx.TextColor3 = currentTheme.text
    tx.Font = Enum.Font.GothamBold
    tx.TextSize = 11
    tx.TextXAlignment = Enum.TextXAlignment.Left
    tx.ZIndex = 15
    regText(tx, false)
    return f
end

local function makeSection(parent, titleText)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1, -10, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = currentTheme.sub
    lbl.Text = string.upper(titleText)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 9
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 14
    regText(lbl, true)
    return lbl
end

-- Compact Toggle Row
local function makeToggleRow(parent, text, callback, initialState)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, -10, 0, 32)
    row.BackgroundColor3 = currentTheme.card
    row.Text = ""
    row.Active = true
    row.AutoButtonColor = false
    row.ZIndex = 14
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
    regFrame(row, false, false, true)

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1, -92, 1, 0)
    txt.Position = UDim2.new(0, 10, 0, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = currentTheme.text
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 15
    regText(txt, false)

    local statusLbl = Instance.new("TextLabel", row)
    statusLbl.Size = UDim2.new(0, 36, 1, 0)
    statusLbl.Position = UDim2.new(1, -48, 0, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = currentTheme.sub
    statusLbl.Text = "NONE"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 9
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 15

    local sw = Instance.new("Frame", row)
    sw.Size = UDim2.new(0, 30, 0, 15)
    sw.Position = UDim2.new(1, -36, 0, 8.5)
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
        local info = animate and TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or TweenInfo.new(0)
        TweenService:Create(sw, info, {BackgroundColor3 = state and currentTheme.accent or Color3.fromRGB(42, 24, 62)}):Play()
        TweenService:Create(dot, info, {
            Position = state and UDim2.new(1, -13, 0, 2) or UDim2.new(0, 2, 0, 2),
            BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(140, 115, 165)
        }):Play()
        statusLbl.Text = state and "ACTIVE" or "NONE"
        statusLbl.TextColor3 = state and currentTheme.accent or currentTheme.sub
    end
    render(false)

    row.MouseButton1Click:Connect(function()
        state = not state
        render(true)
        if callback then callback(state) end
    end)
    return row, function() return state end
end

-- Action Row (like Collect BooBooDoll, Take Photos, Unblock, Remove, Ask)
local function makeActionRow(parent, text, btnText, callback)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -10, 0, 32)
    row.BackgroundColor3 = currentTheme.card
    row.ZIndex = 14
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
    regFrame(row, false, false, true)

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1, -96, 1, 0)
    txt.Position = UDim2.new(0, 10, 0, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = currentTheme.text
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 15
    regText(txt, false)

    local statusLbl = Instance.new("TextLabel", row)
    statusLbl.Size = UDim2.new(0, 36, 1, 0)
    statusLbl.Position = UDim2.new(1, -84, 0, 0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = currentTheme.sub
    statusLbl.Text = "NONE"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 9
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 15

    local actBtn = Instance.new("TextButton", row)
    actBtn.Size = UDim2.new(0, 62, 0, 22)
    actBtn.Position = UDim2.new(1, -68, 0, 5)
    actBtn.BackgroundColor3 = currentTheme.btn
    actBtn.TextColor3 = currentTheme.text
    actBtn.Text = btnText
    actBtn.Font = Enum.Font.GothamBold
    actBtn.TextSize = 9
    actBtn.ZIndex = 16
    actBtn.Active = true
    Instance.new("UICorner", actBtn).CornerRadius = UDim.new(0, 5)
    regBtn(actBtn, false)

    actBtn.MouseButton1Click:Connect(function()
        statusLbl.Text = "DONE"
        statusLbl.TextColor3 = currentTheme.accent
        if callback then callback() end
    end)
    return row, statusLbl, actBtn
end

-- Info Card Row (for Monitoring / Telemetry / Probabilities)
local function makeInfoRow(parent, text)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -10, 0, 26)
    row.BackgroundColor3 = currentTheme.card
    row.ZIndex = 14
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
    regFrame(row, false, false, true)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -14, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = currentTheme.text
    lbl.Text = text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15
    regText(lbl, false)
    return lbl
end

-- ==========================================
-- 7. UNKILLABLE PLATFORM LOGIC
-- ==========================================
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
        if savedGroundCFrame then hrp.CFrame = savedGroundCFrame end
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    end
    if h then h.PlatformStand = false end
    savedGroundCFrame = nil
end

local function lowerPlatformSmooth()
    if not isPlatformLifted then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then isPlatformLifted = false; autoLifted = false; return end
    autoLifted = false
    task.spawn(function()
        local startCF = hrp.CFrame
        local endCF = savedGroundCFrame or (startCF - Vector3.new(0, platformY, 0))
        local steps = 10
        for i = 1, steps do
            if not hrp or not hrp.Parent or platformManualOn or autoLifted then break end
            hrp.CFrame = startCF:Lerp(endCF, i / steps)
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

-- ==========================================
-- 8. SANITY, CAMERAS & SPECIAL AUTOMATIONS
-- ==========================================
local function readPlayerSanityReal(pl)
    for k, v in pairs(pl:GetAttributes()) do
        local kl = string.lower(tostring(k))
        if kl:find("sanity",1,true) and type(v) == "number" then
            if v > 0 and v <= 1 then return math.floor(v * 100) .. "%" end
            if v > 1 then return math.floor(v) .. "%" end
        end
    end
    local candidates = {}
    local function collect(container)
        if not container then return end
        for _, d in ipairs(container:GetDescendants()) do
            local dn = string.lower(tostring(d.Name))
            if dn:find("sanity",1,true) then
                if d:IsA("NumberValue") or d:IsA("IntValue") then
                    local val = tonumber(d.Value)
                    if val then table.insert(candidates, val) end
                elseif d:IsA("StringValue") then
                    local val = tonumber(tostring(d.Value):match("[-+]?%d+%.?%d*"))
                    if val then table.insert(candidates, val) end
                end
            end
        end
    end
    collect(pl)
    if pl.Character then collect(pl.Character) end
    for _, d in ipairs(workspace:GetChildren()) do
        local dn = string.lower(tostring(d.Name))
        if dn:find("sanity",1,true) then
            if d:IsA("NumberValue") or d:IsA("IntValue") then
                local val = tonumber(d.Value)
                if val then table.insert(candidates, val) end
            end
        end
    end
    for _, c in ipairs(candidates) do
        if c > 1 and c <= 100 then return tostring(math.floor(c)) .. "%" end
    end
    for _, c in ipairs(candidates) do
        if c > 0 and c <= 1 and math.abs(c - 1) > 0.001 then return tostring(math.floor(c * 100)) .. "%" end
    end
    if #candidates > 0 then
        local c = candidates[#candidates]
        if c == 1 then return "100%" else return tostring(math.floor(c)) .. "%" end
    end
    return "?"
end

local function buildTeamSanityString()
    local lines = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        table.insert(lines, pl.DisplayName .. ": " .. readPlayerSanityReal(pl))
    end
    return table.concat(lines, "\n")
end

local function applyJournalGamepassUnlock()
    if not freePassOn then return end
    pcall(function()
        for _, attr in ipairs({"HasCameras","OwnsCameras","CamerasUnlocked","CameraAccess","HasCameraPass",
                               "HasSanityTracker","HasSanity","SanityUnlocked","SanityAccess","HasSanityPass"}) do
            player:SetAttribute(attr, true)
        end
    end)
    for _, container in ipairs({player, ReplicatedStorage}) do
        for _, d in ipairs(container:GetDescendants()) do
            local n = string.lower(tostring(d.Name))
            if n:find("camera",1,true) or n:find("sanity",1,true) or n:find("gamepass",1,true) or n:find("pass",1,true) then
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
                        d.Text = "ACCESS UNLOCKED"
                        d.BackgroundColor3 = Color3.fromRGB(35, 140, 100)
                        d.Active = true
                    end
                end)
            end
        elseif d:IsA("TextLabel") then
            local t = string.lower(d.Text)
            if t:find("see your whole team's sanity",1,true) then
                d.Text = "TEAM SANITY (LIVE):\n" .. sanText
                d.TextColor3 = Color3.fromRGB(160, 255, 210)
                d.TextWrapped = true
            elseif t:find("watch every video camera",1,true) then
                d.Text = "CAMERAS ACCESS ENABLED\nTeam camera feed available in Journal."
                d.TextColor3 = Color3.fromRGB(160, 255, 210)
                d.TextWrapped = true
            end
        end
    end
end

-- Automation Actions (from screenshot 1)
local function collectBooBooDoll()
    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = string.lower(tostring(v.Name))
        if nl:find("booboo",1,true) or nl:find("boo boo",1,true) then
            local p = getPart(v)
            if p then
                if myPos then p.CFrame = CFrame.new(myPos + Vector3.new(0, 2, 0)) end
                for _, d in ipairs(v:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then pcall(function() d:FireServer() end) end
                    if d:IsA("ClickDetector") then pcall(function() fireclickdetector(d) end) end
                end
                for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
                    if r:IsA("RemoteEvent") and (string.lower(r.Name):find("collect",1,true) or string.lower(r.Name):find("interact",1,true)) then
                        pcall(function() r:FireServer(v) end)
                    end
                end
                break
            end
        end
    end
end

local function takeAutoPhotos()
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and string.lower(tool.Name):find("photo",1,true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then pcall(function() d:FireServer() end) end
                end
            end
        end
    end
    for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
        if r:IsA("RemoteEvent") and (string.lower(r.Name):find("photo",1,true) or string.lower(r.Name):find("capture",1,true)) then
            pcall(function() r:FireServer() end)
        end
    end
end

local function unblockHidingSpots()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = string.lower(tostring(v.Name))
        if nl:find("hiding",1,true) or nl:find("locker",1,true) or nl:find("closet",1,true) or nl:find("wardrobe",1,true) then
            pcall(function()
                if v:IsA("BasePart") then
                    v.CanCollide = false
                    v.Transparency = 0.5
                end
                for k, _ in pairs(v:GetAttributes()) do
                    local kl = string.lower(tostring(k))
                    if kl:find("block",1,true) or kl:find("locked",1,true) or kl:find("broken",1,true) then
                        pcall(function() v:SetAttribute(k, false) end)
                    end
                end
            end)
        end
    end
end

local function removeAllDoors()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = string.lower(tostring(v.Name))
        if nl == "door" or nl:find("door",1,true) then
            if not nl:find("doorframe",1,true) and v:IsA("BasePart") then
                pcall(function()
                    v.Transparency = 1
                    v.CanCollide = false
                end)
            end
        end
    end
end

local function askSpiritBox()
    for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
        if r:IsA("RemoteEvent") and (string.lower(r.Name):find("spirit",1,true) or string.lower(r.Name):find("ask",1,true)) then
            pcall(function() r:FireServer("ask") end)
        end
    end
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and string.lower(tool.Name):find("spirit",1,true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextButton") then pcall(function() d:Fire("MouseButton1Click") end) end
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        if freePassOn then applyJournalGamepassUnlock() end
        task.wait(1.2)
    end
end)

-- ==========================================
-- 9. POPULATE 6 TABS
-- ==========================================
-- 9.1 TAB 1: HOME (Dashboard & Status)
local HomeP = makeScrollPage()
makePageHeader(HomeP, "⌂", "Dashboard & Status")
makeSection(HomeP, "Session & Client")
local execLbl = makeInfoRow(HomeP, "Executor: Delta | Platform: Mobile | v51.0")
makeSection(HomeP, "Live Telemetry")
local topPredLbl = makeInfoRow(HomeP, "Top Predicted: Scanning...")
local huntStatLbl = makeInfoRow(HomeP, "Hunting Status: Calm (Safe)")
local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1, -10, 0, 30)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 25, 55)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Unload / Remove Tarot UI"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 11
RemoveBtn.ZIndex = 15
RemoveBtn.Active = true
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 7)

-- 9.2 TAB 2: VISUALS & ESPs (Eye Logo)
local EspP = makeScrollPage()
makePageHeader(EspP, "👁", "Visuals & ESPs")
makeSection(EspP, "World & Atmosphere")
makeToggleRow(EspP, "Fullbright", function(v)
    fullbrightOn = v
    Lighting.Brightness = v and 2 or 1
    Lighting.Ambient = v and Color3.fromRGB(200,200,210) or Color3.fromRGB(70,70,70)
    Lighting.OutdoorAmbient = v and Color3.fromRGB(200,200,210) or Color3.fromRGB(70,70,70)
end)
makeToggleRow(EspP, "Smooth Camera", function(v)
    smoothCamOn = v
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = v and 85 or 70 end
end)
makeToggleRow(EspP, "Hunting Alert", function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)
makeToggleRow(EspP, "Evidences UI Overlay (Compact Movable)", function(v)
    evidenceOn = v
    if v then openEvidencePanel() else if EvGui then EvGui:Destroy() EvGui = nil end end
end)
makeSection(EspP, "Entity & Object ESPs")
makeToggleRow(EspP, "ESP Ghost (Name + Studs + Speed)", function(v) ghostOn = v; syncESP() end)
makeToggleRow(EspP, "ESP Coolest Room", function(v)
    roomOn = v
    if not v then clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    else updateColdestRoom(); applyCoolestRoomESP() end
end)
makeToggleRow(EspP, "ESP Cursed Items", function(v) espOn = v; syncESP() end)
makeToggleRow(EspP, "ESP Generator / Breaker", function(v) genEspOn = v; syncESP() end)
makeToggleRow(EspP, "ESP Ghost Orbs", function(v) orbOn = v; syncESP() end)
makeToggleRow(EspP, "ESP SLS / Anomaly", function(v) slsEspOn = v; syncESP() end)
makeToggleRow(EspP, "ESP EMF 5 Part", function(v) emfEspOn = v; syncESP() end)
makeToggleRow(EspP, "ESP Writing Book", function(v) slsEspOn = v; syncESP() end)

-- 9.3 TAB 3: MAIN & AUTOMATIONS (Star Logo)
local MainP = makeScrollPage()
makePageHeader(MainP, "★", "Main & Automations")

makeSection(MainP, "Movement & Player Modifiers")
local SpeedRow = Instance.new("Frame", MainP)
SpeedRow.Size = UDim2.new(1, -10, 0, 30)
SpeedRow.BackgroundColor3 = currentTheme.card
SpeedRow.ZIndex = 14
Instance.new("UICorner", SpeedRow).CornerRadius = UDim.new(0, 7)
regFrame(SpeedRow, false, false, true)
local speedLbl = Instance.new("TextLabel", SpeedRow)
speedLbl.Size = UDim2.new(1, -14, 1, 0)
speedLbl.Position = UDim2.new(0, 8, 0, 0)
speedLbl.BackgroundTransparency = 1
speedLbl.TextColor3 = currentTheme.text
speedLbl.Text = "Speed Multiplier: 16"
speedLbl.Font = Enum.Font.GothamBold
speedLbl.TextSize = 11
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.ZIndex = 15
regText(speedLbl, false)

local SpeedBtnRow = Instance.new("Frame", MainP)
SpeedBtnRow.Size = UDim2.new(1, -10, 0, 24)
SpeedBtnRow.BackgroundTransparency = 1
SpeedBtnRow.ZIndex = 14
local MinusS = Instance.new("TextButton", SpeedBtnRow)
MinusS.Size = UDim2.new(0, 80, 0, 24)
MinusS.Position = UDim2.new(0, 0, 0, 0)
MinusS.BackgroundColor3 = currentTheme.btn
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10 Speed"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 10
MinusS.ZIndex = 15
MinusS.Active = true
Instance.new("UICorner", MinusS).CornerRadius = UDim.new(0, 5)
regBtn(MinusS, false)

local PlusS = Instance.new("TextButton", SpeedBtnRow)
PlusS.Size = UDim2.new(0, 80, 0, 24)
PlusS.Position = UDim2.new(0, 86, 0, 0)
PlusS.BackgroundColor3 = currentTheme.btn
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10 Speed"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 10
PlusS.ZIndex = 15
PlusS.Active = true
Instance.new("UICorner", PlusS).CornerRadius = UDim.new(0, 5)
regBtn(PlusS, false)

local function applySpeed()
    speedLbl.Text = "Speed Multiplier: " .. curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end
MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(60, curSpeed + 10) applySpeed() end)

makeToggleRow(MainP, "Free Gamepasses (Journal Cameras & Sanity)", function(v)
    freePassOn = v
    if v then applyJournalGamepassUnlock() end
end)
makeToggleRow(MainP, "Infinite Stamina", function(v) infiniteStaminaOn = v end)
makeToggleRow(MainP, "Double Stamina", function(v) doubleStaminaOn = v end)

-- UNKILLABLE ROW (Auto-collapsing, zero empty space when OFF)
local UnkRow = Instance.new("Frame", MainP)
UnkRow.Size = UDim2.new(1, -10, 0, 32)
UnkRow.BackgroundColor3 = currentTheme.card
UnkRow.ZIndex = 14
Instance.new("UICorner", UnkRow).CornerRadius = UDim.new(0, 7)
regFrame(UnkRow, false, false, true)

local UnkTxt = Instance.new("TextLabel", UnkRow)
UnkTxt.Size = UDim2.new(1, -100, 1, 0)
UnkTxt.Position = UDim2.new(0, 10, 0, 0)
UnkTxt.BackgroundTransparency = 1
UnkTxt.TextColor3 = currentTheme.text
UnkTxt.Text = "Unkillable (Platform)"
UnkTxt.Font = Enum.Font.GothamBold
UnkTxt.TextSize = 11
UnkTxt.TextXAlignment = Enum.TextXAlignment.Left
UnkTxt.ZIndex = 15
regText(UnkTxt, false)

local UnkSwitchLbl = Instance.new("TextLabel", UnkRow)
UnkSwitchLbl.Size = UDim2.new(0, 36, 1, 0)
UnkSwitchLbl.Position = UDim2.new(1, -74, 0, 0)
UnkSwitchLbl.BackgroundTransparency = 1
UnkSwitchLbl.TextColor3 = currentTheme.sub
UnkSwitchLbl.Text = "NONE"
UnkSwitchLbl.Font = Enum.Font.GothamBold
UnkSwitchLbl.TextSize = 9
UnkSwitchLbl.TextXAlignment = Enum.TextXAlignment.Right
UnkSwitchLbl.ZIndex = 15

local UnkSwitchBtn = Instance.new("TextButton", UnkRow)
UnkSwitchBtn.Size = UDim2.new(0, 30, 0, 15)
UnkSwitchBtn.Position = UDim2.new(1, -36, 0, 8.5)
UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(42, 24, 62)
UnkSwitchBtn.Text = ""
UnkSwitchBtn.AutoButtonColor = false
UnkSwitchBtn.ZIndex = 16
UnkSwitchBtn.Active = true
Instance.new("UICorner", UnkSwitchBtn).CornerRadius = UDim.new(1, 0)

local UnkSwitchDot = Instance.new("Frame", UnkSwitchBtn)
UnkSwitchDot.Size = UDim2.new(0, 11, 0, 11)
UnkSwitchDot.Position = UDim2.new(0, 2, 0, 2)
UnkSwitchDot.BackgroundColor3 = Color3.fromRGB(140, 115, 165)
UnkSwitchDot.BorderSizePixel = 0
UnkSwitchDot.ZIndex = 17
Instance.new("UICorner", UnkSwitchDot).CornerRadius = UDim.new(1, 0)

local UnkArrow = Instance.new("TextButton", UnkRow)
UnkArrow.Size = UDim2.new(0, 22, 0, 20)
UnkArrow.Position = UDim2.new(1, -84, 0, 6)
UnkArrow.BackgroundColor3 = currentTheme.btn
UnkArrow.Text = "^"
UnkArrow.TextColor3 = currentTheme.text
UnkArrow.Font = Enum.Font.GothamBold
UnkArrow.TextSize = 12
UnkArrow.ZIndex = 17
UnkArrow.Active = true
UnkArrow.Visible = false
Instance.new("UICorner", UnkArrow).CornerRadius = UDim.new(0, 5)
regBtn(UnkArrow, false)

local UnkSettingsFrame = Instance.new("Frame", MainP)
UnkSettingsFrame.Size = UDim2.new(1, -10, 0, 186)
UnkSettingsFrame.BackgroundColor3 = currentTheme.header
UnkSettingsFrame.Visible = false
UnkSettingsFrame.ZIndex = 14
Instance.new("UICorner", UnkSettingsFrame).CornerRadius = UDim.new(0, 8)
regFrame(UnkSettingsFrame, true, false, false)
local UnkSetStroke = Instance.new("UIStroke", UnkSettingsFrame)
UnkSetStroke.Color = currentTheme.stroke
UnkSetStroke.Thickness = 1

local AIAutoBtn = Instance.new("TextButton", UnkSettingsFrame)
AIAutoBtn.Size = UDim2.new(1, -14, 0, 24)
AIAutoBtn.Position = UDim2.new(0, 7, 0, 6)
AIAutoBtn.BackgroundColor3 = currentTheme.btn
AIAutoBtn.TextColor3 = currentTheme.text
AIAutoBtn.Text = "AI Auto Trigger: ON"
AIAutoBtn.Font = Enum.Font.GothamBold
AIAutoBtn.TextSize = 10
AIAutoBtn.ZIndex = 15
AIAutoBtn.Active = true
Instance.new("UICorner", AIAutoBtn).CornerRadius = UDim.new(0, 5)
regBtn(AIAutoBtn, false)

local YLbl = Instance.new("TextLabel", UnkSettingsFrame)
YLbl.Size = UDim2.new(1, -12, 0, 18)
YLbl.Position = UDim2.new(0, 8, 0, 34)
YLbl.BackgroundTransparency = 1
YLbl.TextColor3 = currentTheme.text
YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
YLbl.Font = Enum.Font.GothamBold
YLbl.TextSize = 10
YLbl.TextXAlignment = Enum.TextXAlignment.Left
YLbl.ZIndex = 15
regText(YLbl, false)

local YMinus = Instance.new("TextButton", UnkSettingsFrame)
YMinus.Size = UDim2.new(0, 64, 0, 22)
YMinus.Position = UDim2.new(0, 8, 0, 54)
YMinus.BackgroundColor3 = currentTheme.btn
YMinus.Text = "-5 Y"
YMinus.TextColor3 = Color3.new(1,1,1)
YMinus.Font = Enum.Font.GothamBold
YMinus.TextSize = 10
YMinus.ZIndex = 15
YMinus.Active = true
Instance.new("UICorner", YMinus).CornerRadius = UDim.new(0, 5)
regBtn(YMinus, false)

local YPlus = Instance.new("TextButton", UnkSettingsFrame)
YPlus.Size = UDim2.new(0, 64, 0, 22)
YPlus.Position = UDim2.new(0, 78, 0, 54)
YPlus.BackgroundColor3 = currentTheme.btn
YPlus.Text = "+5 Y"
YPlus.TextColor3 = Color3.new(1,1,1)
YPlus.Font = Enum.Font.GothamBold
YPlus.TextSize = 10
YPlus.ZIndex = 15
YPlus.Active = true
Instance.new("UICorner", YPlus).CornerRadius = UDim.new(0, 5)
regBtn(YPlus, false)

local DistLbl = Instance.new("TextLabel", UnkSettingsFrame)
DistLbl.Size = UDim2.new(1, -12, 0, 18)
DistLbl.Position = UDim2.new(0, 8, 0, 80)
DistLbl.BackgroundTransparency = 1
DistLbl.TextColor3 = currentTheme.text
DistLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
DistLbl.Font = Enum.Font.GothamBold
DistLbl.TextSize = 10
DistLbl.TextXAlignment = Enum.TextXAlignment.Left
DistLbl.ZIndex = 15
regText(DistLbl, false)

local DistMinus = Instance.new("TextButton", UnkSettingsFrame)
DistMinus.Size = UDim2.new(0, 64, 0, 22)
DistMinus.Position = UDim2.new(0, 8, 0, 100)
DistMinus.BackgroundColor3 = currentTheme.btn
DistMinus.Text = "-5 Dist"
DistMinus.TextColor3 = Color3.new(1,1,1)
DistMinus.Font = Enum.Font.GothamBold
DistMinus.TextSize = 10
DistMinus.ZIndex = 15
DistMinus.Active = true
Instance.new("UICorner", DistMinus).CornerRadius = UDim.new(0, 5)
regBtn(DistMinus, false)

local DistPlus = Instance.new("TextButton", UnkSettingsFrame)
DistPlus.Size = UDim2.new(0, 64, 0, 22)
DistPlus.Position = UDim2.new(0, 78, 0, 100)
DistPlus.BackgroundColor3 = currentTheme.btn
DistPlus.Text = "+5 Dist"
DistPlus.TextColor3 = Color3.new(1,1,1)
DistPlus.Font = Enum.Font.GothamBold
DistPlus.TextSize = 10
DistPlus.ZIndex = 15
DistPlus.Active = true
Instance.new("UICorner", DistPlus).CornerRadius = UDim.new(0, 5)
regBtn(DistPlus, false)

local UnkManualBtn = Instance.new("TextButton", UnkSettingsFrame)
UnkManualBtn.Size = UDim2.new(1, -14, 0, 24)
UnkManualBtn.Position = UDim2.new(0, 7, 0, 128)
UnkManualBtn.BackgroundColor3 = currentTheme.btn
UnkManualBtn.TextColor3 = Color3.new(1,1,1)
UnkManualBtn.Text = "Manual Platform: OFF"
UnkManualBtn.Font = Enum.Font.GothamBold
UnkManualBtn.TextSize = 10
UnkManualBtn.ZIndex = 15
UnkManualBtn.Active = true
Instance.new("UICorner", UnkManualBtn).CornerRadius = UDim.new(0, 5)
regBtn(UnkManualBtn, false)

local UnkNote = Instance.new("TextLabel", UnkSettingsFrame)
UnkNote.Size = UDim2.new(1, -14, 0, 26)
UnkNote.Position = UDim2.new(0, 7, 0, 156)
UnkNote.BackgroundTransparency = 1
UnkNote.TextColor3 = currentTheme.sub
UnkNote.Text = "AI Auto lifts instantly to Y on ghost trigger, stays until hunt ends, then lowers smoothly."
UnkNote.Font = Enum.Font.Gotham
UnkNote.TextSize = 9
UnkNote.TextWrapped = true
UnkNote.TextXAlignment = Enum.TextXAlignment.Left
UnkNote.ZIndex = 15
regText(UnkNote, true)

local function toggleUnkillable(newVal)
    unkillableEnabled = newVal
    local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    TweenService:Create(UnkSwitchBtn, info, {BackgroundColor3 = newVal and currentTheme.accent or Color3.fromRGB(42, 24, 62)}):Play()
    TweenService:Create(UnkSwitchDot, info, {
        Position = newVal and UDim2.new(1, -13, 0, 2) or UDim2.new(0, 2, 0, 2),
        BackgroundColor3 = newVal and Color3.new(1,1,1) or Color3.fromRGB(140, 115, 165)
    }):Play()
    UnkSwitchLbl.Text = newVal and "ACTIVE" or "NONE"
    UnkSwitchLbl.TextColor3 = newVal and currentTheme.accent or currentTheme.sub
    UnkArrow.Visible = newVal
    if not newVal then
        UnkArrow.Text = "^"
        UnkSettingsFrame.Visible = false
        platformManualOn = false
        UnkManualBtn.Text = "Manual Platform: OFF"
        if isPlatformLifted then lowerPlatformInstant() end
    end
end

UnkSwitchBtn.MouseButton1Click:Connect(function() toggleUnkillable(not unkillableEnabled) end)
UnkArrow.MouseButton1Click:Connect(function()
    if not unkillableEnabled then return end
    UnkSettingsFrame.Visible = not UnkSettingsFrame.Visible
    UnkArrow.Text = UnkSettingsFrame.Visible and "v" or "^"
end)
AIAutoBtn.MouseButton1Click:Connect(function()
    aiAutoTrigger = not aiAutoTrigger
    AIAutoBtn.Text = "AI Auto Trigger: " .. (aiAutoTrigger and "ON" or "OFF")
    if not aiAutoTrigger and autoLifted then lowerPlatformSmooth() end
end)
YMinus.MouseButton1Click:Connect(function()
    platformY = math.max(5, platformY - 5)
    YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
    if isPlatformLifted and savedGroundCFrame then
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(savedGroundCFrame.Position + Vector3.new(0, platformY, 0)) end
    end
end)
YPlus.MouseButton1Click:Connect(function()
    platformY = math.min(250, platformY + 5)
    YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
    if isPlatformLifted and savedGroundCFrame then
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(savedGroundCFrame.Position + Vector3.new(0, platformY, 0)) end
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
    platformManualOn = not platformManualOn
    UnkManualBtn.Text = "Manual Platform: " .. (platformManualOn and "ON" or "OFF")
    if platformManualOn then liftPlatformInstant() else lowerPlatformInstant() end
end)

-- Screenshot 1 Automations
makeSection(MainP, "Map & Hiding Automations")
makeActionRow(MainP, "Collect BooBooDoll", "COLLECT", collectBooBooDoll)
makeActionRow(MainP, "Take Auto Photos (might break game) +", "CAPTURE", takeAutoPhotos)
makeActionRow(MainP, "Unblock All Hiding Spots", "UNBLOCK", unblockHidingSpots)
makeActionRow(MainP, "Remove All Doors", "REMOVE", removeAllDoors)

makeSection(MainP, "Spirit Box Interaction")
makeToggleRow(MainP, "Auto Spirit Box (in ghost room)", function(v) autoSpiritBoxOn = v end)
makeActionRow(MainP, "Ask Spirit Box (Manual)", "ASK", askSpiritBox)

makeSection(MainP, "Ghost Room Automation")
makeToggleRow(MainP, "Hunting Alert", function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)
makeToggleRow(MainP, "Freezing / Coolest Room ESP", function(v)
    roomOn = v
    if not v then clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    else updateColdestRoom(); applyCoolestRoomESP() end
end)

-- 9.4 TAB 4: EVIDENCE & ELIMINATION (Crosshair Logo)
local EvP = makeScrollPage()
makePageHeader(EvP, "⊕", "Evidence & Elimination")

makeInfoRow(EvP, "● Salt not stepped yet")
local saltMonitorLbl = EvP:FindFirstChildWhichIsA("Frame")
-- We'll update last card's label; store reference cleanly:
local saltRowLbl = makeInfoRow(EvP, "● Salt not stepped yet")

makeSection(EvP, "Smart Evidence Elimination")
local freezeMonLbl = makeInfoRow(EvP, "❄️ Freezing: Monitoring...")
local uvMonLbl     = makeInfoRow(EvP, "✋ Ultraviolet: Monitoring (260s remaining)")
local orbMonLbl    = makeInfoRow(EvP, "🔮 Ghost Orbs: Monitoring (140s remaining)")
local writeMonLbl  = makeInfoRow(EvP, "📖 Ghost Writing: Place book in coolest room to start 5m timer")
local slsMonLbl    = makeInfoRow(EvP, "📡 SLS: Monitoring (260s remaining)")

makeSection(EvP, "Match Timers Control")
makeActionRow(EvP, "Reset Timers for New Match", "RESET", function()
    uvTimer = 260; orbTimer = 140; slsTimer = 260; writingTimer = 300
    saltStepped = false
end)

-- 9.5 TAB 5: AI GUESSER (Globe/Target Logo)
local AIP = makeScrollPage()
makePageHeader(AIP, "◎", "Smart Ghost Guesser")

local telemetryPredLbl = makeInfoRow(AIP, "📊 Activity: 20 | EMF/min: 0.00 | Outside")
local telemetrySanLbl  = makeInfoRow(AIP, "🧠 Sanity: ?")
local telemetryHuntLbl = makeInfoRow(AIP, "⚡ Hunts: 0 | H/R: waiting")
local telemetryActLbl  = makeInfoRow(AIP, "🔎 Low activity")

makeSection(AIP, "Ghost Candidate Probabilities")
local probRows = {}
for _, gName in ipairs({"Banshee","Demon","Faejkur","Harrow","Lament","Mare","Nook","Poltergeist","Revenant","Shade","Spirit"}) do
    probRows[gName] = makeInfoRow(AIP, gName .. ": 12% (Scanning)")
end

makeSection(AIP, "Manual Evidence Toggles")
local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
local evButtons = {}
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", AIP)
    btn.Size = UDim2.new(1, -10, 0, 23)
    btn.BackgroundColor3 = currentTheme.card
    btn.TextColor3 = currentTheme.text
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.ZIndex = 15
    btn.Active = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    regFrame(btn, false, false, true)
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
        btn.BackgroundColor3 = newVal and Color3.fromRGB(35, 140, 100) or currentTheme.card
    end)
    evButtons[key] = {btn=btn, label=label}
end

local GuessLbl = Instance.new("TextLabel", AIP)
GuessLbl.Size = UDim2.new(1, -10, 0, 120)
GuessLbl.BackgroundColor3 = currentTheme.card
GuessLbl.TextColor3 = currentTheme.accent
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 10
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 14
Instance.new("UICorner", GuessLbl).CornerRadius = UDim.new(0, 8)
regFrame(GuessLbl, false, false, true)

-- 9.6 TAB 6: PROFILES & THEMES (Gear Logo - Screenshots 4 & 5)
local SetP = makeScrollPage()
makePageHeader(SetP, "⚙", "Profiles & UI Themes")

makeSection(SetP, "Profile Management")
local profLbl = makeInfoRow(SetP, "Select Profile: " .. selectedProfile)
makeActionRow(SetP, "Load Selected Profile", "LOAD", function()
    local pr = profiles[selectedProfile]
    if pr then
        curSpeed = pr.speed or 16
        platformY = pr.y or 10
        triggerDistance = pr.dist or 45
        if pr.theme then applyTheme(pr.theme) end
        applySpeed()
        YLbl.Text = "Platform Y Height: " .. platformY .. " studs"
        DistLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
    end
end)
makeActionRow(SetP, "Save Current Settings to Selected", "SAVE TO SELECTED", function()
    profiles[selectedProfile] = {
        speed = curSpeed,
        unkillable = unkillableEnabled,
        y = platformY,
        dist = triggerDistance,
        theme = currentThemeName
    }
end)
makeActionRow(SetP, "Delete Selected Profile", "DELETE", function()
    if selectedProfile ~= "Default" then
        profiles[selectedProfile] = nil
        selectedProfile = "Default"
        profLbl.Text = "Select Profile: Default"
    end
end)
makeToggleRow(SetP, "Auto Load Selected Profile", function(v) autoLoadProfile = v end)

makeSection(SetP, "UI Customization & Themes")
local themeLbl = makeInfoRow(SetP, "UI Theme: " .. currentThemeName)
local themeList = {"Default","Neverlose","Crimson","Midnight","Emerald","Amethyst","Obsidian","Ocean"}
for _, tName in ipairs(themeList) do
    local tBtn = Instance.new("TextButton", SetP)
    tBtn.Size = UDim2.new(1, -10, 0, 24)
    tBtn.BackgroundColor3 = THEMES[tName].stroke
    tBtn.TextColor3 = Color3.new(1,1,1)
    tBtn.Text = "Theme: " .. tName
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 10
    tBtn.ZIndex = 15
    tBtn.Active = true
    Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)
    tBtn.MouseButton1Click:Connect(function()
        applyTheme(tName)
        themeLbl.Text = "UI Theme: " .. tName
    end)
end

-- ==========================================
-- 10. COMPACT MOVABLE EVIDENCE PANEL
-- ==========================================
local EV_DEFAULT_POS = UDim2.new(0, 10, 0.5, -82)
function openEvidencePanel()
    if EvGui then EvGui:Destroy() end
    EvGui = Instance.new("ScreenGui", game.CoreGui)
    EvGui.Name = "TarotEvidence"
    EvGui.ResetOnSpawn = false
    EvGui.DisplayOrder = 40

    local f = Instance.new("Frame", EvGui)
    f.Name = "Panel"
    f.Size = UDim2.new(0, 176, 0, 168)
    f.Position = EV_DEFAULT_POS
    f.BackgroundColor3 = Color3.fromRGB(18, 6, 28)
    f.BackgroundTransparency = 0.08
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", f)
    st.Color = currentTheme.stroke
    st.Thickness = 1.5

    local tt = Instance.new("TextLabel", f)
    tt.Size = UDim2.new(1, -28, 0, 22)
    tt.Position = UDim2.new(0, 8, 0, 4)
    tt.BackgroundTransparency = 1
    tt.TextColor3 = Color3.fromRGB(255, 150, 255)
    tt.Text = "Evidence Panel"
    tt.Font = Enum.Font.GothamBold
    tt.TextSize = 12
    tt.TextXAlignment = Enum.TextXAlignment.Left

    local closeBtn = Instance.new("TextButton", f)
    closeBtn.Size = UDim2.new(0, 18, 0, 18)
    closeBtn.Position = UDim2.new(1, -22, 0, 4)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60, 18, 36)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 10
    closeBtn.ZIndex = 5
    closeBtn.Active = true
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)
    closeBtn.MouseButton1Click:Connect(function()
        evidenceOn = false
        if EvGui then EvGui:Destroy(); EvGui = nil end
    end)

    for i = 1, 7 do
        local l = Instance.new("TextLabel", f)
        l.Name = "Line" .. i
        l.Size = UDim2.new(1, -12, 0, 18)
        l.Position = UDim2.new(0, 6, 0, 26 + (i - 1) * 19)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(215, 195, 235)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 10
    end
end

-- ==========================================
-- 11. TAB SWITCHING & CONTROLS
-- ==========================================
local pages = { H=HomeP, E=EspP, M=MainP, V=EvP, AI=AIP, Set=SetP }
local function show(p)
    for k, page in pairs(pages) do
        page.Visible = (k == p)
        if k == p then page.CanvasPosition = Vector2.new(0, 0) end
    end
    local tabs = {
        H = {HomeTab, HomeInd}, E = {EspTab, EspInd}, M = {MainTab, MainInd},
        V = {EvTab, EvInd}, AI = {AITab, AIInd}, Set = {SetTab, SetInd}
    }
    for k, pair in pairs(tabs) do
        local active = (k == p)
        pair[2].Visible = active
        TweenService:Create(pair[1], TweenInfo.new(0.12), {
            BackgroundColor3 = active and currentTheme.btn or currentTheme.card
        }):Play()
    end
end

HomeTab.MouseButton1Click:Connect(function() show("H") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EvTab.MouseButton1Click:Connect(function() show("V") end)
AITab.MouseButton1Click:Connect(function() show("AI") end)
SetTab.MouseButton1Click:Connect(function() show("Set") end)
show("H")

task.spawn(function()
    task.wait(10.0)
    Main.Visible = true
    Toggle.Visible = true
    Main.Position = MAIN_DEFAULT_POS
    Main.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 420, 0, 330)
    }):Play()
    if autoLoadProfile and profiles[selectedProfile] then
        local pr = profiles[selectedProfile]
        if pr.theme then applyTheme(pr.theme) end
    end
end)

MinBtn.MouseButton1Click:Connect(function() Main.Visible = false; Toggle.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false; Toggle.Visible = true end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    if Main.Visible then
        Main.Size = UDim2.new(0, 390, 0, 300)
        TweenService:Create(Main, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 420, 0, 330)
        }):Play()
    end
end)

-- ==========================================
-- 12. ESP HELPERS
-- ==========================================
local tracked = {}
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
        bb.Size = UDim2.new(0, 170, 0, 22)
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
        t.TextSize = 10
        tracked[key] = {hl=hl, bb=bb, part=part, label=t, modelName=(fullModel and fullModel.Name) or part.Name, isGhostKind=(kind=="ghost"), kind=kind}
    end)
end

local roomTrackedKey = nil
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

local coldestRoomName, coldestRoomTemp, thermoTemp, roomLocked, lockedRoomTemp, lockedRoomName, lockedRoomPart = "N/A", 10, nil, false, 10, "", nil

function applyCoolestRoomESP()
    if not roomOn then return end
    local target = lockedRoomPart
    if target and (not target:IsDescendantOf(workspace) or isPlayerOrTarot(target)) then target = nil end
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

local cachedGhosts, cachedOrbs, cachedGenerators, cachedCursed, cachedSLS, cachedWritingBooks, cachedEMFParts = {}, {}, {}, {}, {}, {}, {}
local lastObjectPositions = {}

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
        for _, v in ipairs(cachedSLS) do
            local p = getPart(v)
            if p then addESP(p, "SLS / Anomaly", "sls", v) end
        end
        for _, v in ipairs(cachedWritingBooks) do
            local p = getPart(v)
            if p then addESP(p, "Writing Book", "writing", v) end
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
-- 13. SINGLE-PASS WORLD SCANNER
-- ==========================================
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

local function scanEverything()
    local ghosts, orbs, gens, cursed, slsList, writingBooks, emfParts = {}, {}, {}, {}, {}, {}, {}
    local seenCursed, seenWriting = {}, {}
    local writingFound, slsFound, uvFound, spiritFound, emfFound, orbFound = false, false, false, false, false, false
    local bestEMF, bestEMFRoom, bestEMFPart = 0, "N/A", nil
    local bestSLSPart, bestSLSName = nil, "N/A"
    local bestT, bestRoomPart, bestRoomName = nil, nil, ""
    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position

    for _, v in ipairs(workspace:GetDescendants()) do
        if not isPlayerOrTarot(v) then
            local name = v.Name
            local nl = string.lower(name)

            if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(nl) then
                if v:IsA("Model") or not v.Parent:IsA("Model") then
                    table.insert(ghosts, v)
                end
            end

            local cleanCursed = CURSED_CLEAN_NAMES[nl]
            if cleanCursed and not blacklisted(nl) then
                local mk = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                if not seenCursed[mk] then seenCursed[mk] = true; table.insert(cursed, mk) end
            elseif nl:find("generator",1,true) or nl:find("breaker",1,true) or nl:find("fusebox",1,true) or nl:find("fuse box",1,true) then
                table.insert(gens, v)
            end

            if nl == "ghostorb" or nl == "ghost orb" or nl == "ghost_orb" then
                table.insert(orbs, v)
                orbFound = true
                orbTimer = 0
            end

            if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" then
                local p = getPart(v)
                local activeAttr = false
                for k, a in pairs(v:GetAttributes()) do
                    local kl = string.lower(tostring(k))
                    if (kl:find("active") or kl:find("anomaly") or kl:find("sls") or kl:find("detect")) and a == true then activeAttr = true end
                end
                if activeAttr or (p and p.Transparency < 0.95) then
                    slsFound = true
                    slsTimer = 0
                    bestSLSPart = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                    table.insert(slsList, bestSLSPart)
                    if p and myPos then
                        bestSLSName = string.format("%s (%d studs)", (p.Parent and p.Parent.Name) or "Room", math.floor((p.Position - myPos).Magnitude))
                    else bestSLSName = "Detected" end
                end
            end

            if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwriting",1,true) or nl == "writing" then
                local mk = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                if not seenWriting[mk] then seenWriting[mk] = true; table.insert(writingBooks, mk) end
                for k, a in pairs(v:GetAttributes()) do
                    local kl = string.lower(tostring(k))
                    if (kl:find("written") or kl:find("ink") or kl:find("scribble") or kl:find("signed") or kl:find("haswriting")) and a == true then
                        writingFound = true; writingTimer = 0
                    end
                end
                for _, d in ipairs(v:GetDescendants()) do
                    local dn = string.lower(tostring(d.Name))
                    if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) or dn:find("signature",1,true) then
                        if (d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture")) and d.Transparency >= 0.95 then
                            -- hidden
                        else
                            writingFound = true; writingTimer = 0
                        end
                    end
                end
            end

            if not uvFound and (nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true)) then
                uvFound = true; uvTimer = 0
            end

            if v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
                if nl:find("emf",1,true) then
                    local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) or 0
                    if val > bestEMF and val <= 5.5 then
                        bestEMF = val; bestEMFRoom = v.Parent and v.Parent.Name or "EMF Source"; bestEMFPart = v.Parent
                    end
                end
            end

            -- Salt monitor
            if nl:find("salt",1,true) then
                for k, a in pairs(v:GetAttributes()) do
                    local kl = string.lower(tostring(k))
                    if (kl:find("step",1,true) or kl:find("disturb",1,true) or kl:find("active",1,true)) and a == true then
                        saltStepped = true
                    end
                end
            end

            local valT = nil
            if v:IsA("NumberValue") or v:IsA("IntValue") then
                if nl:find("temp") or nl:find("thermo") or nl:find("cold") or nl:find("freez") then valT = tonumber(v.Value) end
            elseif v:IsA("StringValue") then
                if nl:find("temp") or nl:find("cold") then valT = tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) end
            end
            if not valT then
                for k, a in pairs(v:GetAttributes()) do
                    local kl = string.lower(tostring(k))
                    if (kl:find("temp") or kl:find("cold") or kl:find("freez")) and type(a) == "number" then valT = a end
                end
            end
            if valT and valT < 100 and valT >= -30 then
                local par = v:IsA("BasePart") and v or v.Parent
                local low = par and string.lower(par:GetFullName()) or ""
                if not low:find("outside") and not low:find("van") and not low:find("lobby") and not isPlayerOrTarot(par) then
                    local p = par and getPart(par)
                    if p and not isPlayerOrTarot(p) then
                        if bestT == nil or valT < bestT then bestT, bestRoomPart, bestRoomName = valT, p, par.Name end
                    end
                end
            end

            if v:IsA("Sound") and v.IsPlaying then
                if nl:find("whisper",1,true) or nl:find("spirit",1,true) or nl:find("voice",1,true) or nl:find("response",1,true) then
                    local part = v.Parent
                    if part and part:IsA("BasePart") and myPos then
                        if (part.Position - myPos).Magnitude < 60 then spiritFound = true end
                    else spiritFound = true end
                elseif nl:find("flicker",1,true) or nl:find("light",1,true) or nl:find("electronic",1,true) then
                    flickerCount = flickerCount + 1
                    activityScore = math.min(100, activityScore + 2)
                elseif nl:find("sing",1,true) or nl:find("hum",1,true) or nl:find("lullaby",1,true) or nl:find("hymn",1,true) then
                    singingDetected = true
                end
            end

            if v:IsA("BasePart") and (nl:find("prop",1,true) or nl:find("object",1,true) or nl:find("item",1,true)) then
                local old = lastObjectPositions[v]
                if old and (v.Position - old).Magnitude > 8 then
                    objectThrowCount = objectThrowCount + 1
                    activityScore = math.min(100, activityScore + 5)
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
                        if val and val > bestEMF and val <= 5.5 then bestEMF = val; bestEMFRoom = "Held EMF"; bestEMFPart = tool end
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then
                        local val = tonumber(d.Value)
                        if val and val > bestEMF and val <= 5.5 then bestEMF = val; bestEMFRoom = "Held EMF"; bestEMFPart = tool end
                    end
                end
            end
        end
    end

    if bestEMF >= 5 then
        emfFound = true; emfPartName = bestEMFRoom; emfPeakCount = emfPeakCount + 1
        if bestEMFPart then
            local p = getPart(bestEMFPart)
            local distStr = (myPos and p) and string.format("(%d studs)", math.floor((p.Position - myPos).Magnitude)) or ""
            table.insert(emfParts, {obj=bestEMFPart, tag="EMF 5 | "..emfPartName.." "..distStr})
        end
    end

    local thermo = readThermometer()
    thermoTemp = thermo

    if thermo and thermo <= 0 then
        if not roomLocked or thermo < lockedRoomTemp - 0.3 then
            roomLocked = true; lockedRoomTemp = thermo
            lockedRoomName = (bestRoomName ~= "" and bestRoomName) or "Ghost Room"
            lockedRoomPart = bestRoomPart
        end
    elseif bestT and bestT <= 0 then
        if not roomLocked or bestT < lockedRoomTemp - 0.3 then
            roomLocked = true; lockedRoomTemp = bestT
            lockedRoomName = bestRoomName ~= "" and bestRoomName or "Ghost Room"
            lockedRoomPart = bestRoomPart
        end
    end

    if roomLocked then
        coldestRoomName = lockedRoomName; coldestRoomTemp = lockedRoomTemp
    elseif bestRoomPart and bestT then
        coldestRoomTemp = bestT; coldestRoomName = bestRoomName; lockedRoomPart = bestRoomPart
    elseif thermo then
        coldestRoomTemp = thermo; coldestRoomName = "Thermometer"; lockedRoomPart = nil
    else
        coldestRoomTemp = 10.0; coldestRoomName = "N/A"; lockedRoomPart = nil
    end

    currentLocation = (myPos and myPos.Y < 5) and "Outside" or (coldestRoomName ~= "N/A" and coldestRoomName or "Inside")
    if thermo and thermo <= 0 then activityScore = math.min(100, activityScore + 3) end

    cachedGhosts = ghosts; cachedOrbs = orbs; cachedGenerators = gens; cachedCursed = cursed
    cachedSLS = slsList; cachedWritingBooks = writingBooks; cachedEMFParts = emfParts
    slsPartName = bestSLSName

    if manualEv.EMF5 ~= false then evidenceState.EMF5 = emfFound end
    if manualEv.Writing ~= false then evidenceState.Writing = writingFound end
    if manualEv.SLS ~= false then evidenceState.SLS = slsFound end
    if manualEv.UV ~= false then evidenceState.UV = uvFound end
    if manualEv.SpiritBox ~= false then evidenceState.SpiritBox = spiritFound end
    if manualEv.GhostOrbs ~= false then evidenceState.GhostOrbs = orbFound end
    if manualEv.Salt ~= false then evidenceState.Salt = saltStepped end

    local realFreezing = false
    if thermoTemp ~= nil then
        if thermoTemp <= 0 then realFreezing = true end
    elseif coldestRoomTemp and coldestRoomTemp <= 0 then realFreezing = true end
    if manualEv.Freezing ~= false then evidenceState.Freezing = realFreezing end

    -- Auto Spirit Box in ghost room
    if autoSpiritBoxOn and (roomLocked or (thermo and thermo <= 0)) then
        askSpiritBox()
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
-- 14. UI & AI UPDATE
-- ==========================================
local function updateUI()
    playerSanity = readPlayerSanityReal(player)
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
        local prob = math.max(2, math.floor(((matchCount * 2 + 1) / (math.max(1, #ghostEvidences) + mismatchCount)) * 35))
        if #confirmed == 0 then prob = 12 end
        table.insert(scores, {name=ghostName, match=matchCount, mismatch=mismatchCount, total=#ghostEvidences, prob=math.min(99, prob)})
    end
    table.sort(scores, function(a, b)
        if a.match ~= b.match then return a.match > b.match end
        return a.mismatch < b.mismatch
    end)

    local topName, topConf, topTrait = "Scanning...", 12, ""
    if #confirmed > 0 and scores[1] then
        topName = scores[1].name .. " (" .. scores[1].match .. "/" .. scores[1].total .. ")"
        topConf = scores[1].prob
        topTrait = GHOST_TRAITS[scores[1].name] or ""
    end

    topPredLbl.Text = "Top Predicted: " .. topName
    huntStatLbl.Text = huntActive and "Hunting Status: HUNTING!" or "Hunting Status: Calm (Safe)"
    huntStatLbl.TextColor3 = huntActive and Color3.fromRGB(255, 90, 110) or Color3.fromRGB(190, 235, 210)

    -- Tab 4 Monitoring labels
    saltRowLbl.Text = saltStepped and "● Salt stepped / disturbed!" or "● Salt not stepped yet"
    local fTxt = (thermoTemp and thermoTemp <= 0 or evidenceState.Freezing) and "DETECTED (Freezing!)" or "Monitoring..."
    freezeMonLbl.Text = "❄️ Freezing: " .. fTxt
    uvMonLbl.Text = "✋ Ultraviolet: " .. (evidenceState.UV and "DETECTED" or ("Monitoring (" .. math.max(0, math.floor(uvTimer)) .. "s remaining)"))
    orbMonLbl.Text = "🔮 Ghost Orbs: " .. (evidenceState.GhostOrbs and "DETECTED" or ("Monitoring (" .. math.max(0, math.floor(orbTimer)) .. "s remaining)"))
    writeMonLbl.Text = evidenceState.Writing and "📖 Ghost Writing: DETECTED" or "📖 Ghost Writing: Place book in coolest room to start 5m timer"
    slsMonLbl.Text = "📡 SLS: " .. (evidenceState.SLS and "DETECTED" or ("Monitoring (" .. math.max(0, math.floor(slsTimer)) .. "s remaining)"))

    -- Tab 5 AI Telemetry & Probabilities
    telemetryPredLbl.Text = string.format("📊 Activity: %d | EMF/min: %.2f | %s", activityScore, emfPeakCount / 60, currentLocation)
    telemetrySanLbl.Text = "🧠 Sanity: " .. playerSanity
    telemetryHuntLbl.Text = string.format("⚡ Hunts: %d | H/R: %s", huntCount, huntActive and "hunting" or "waiting")
    telemetryActLbl.Text = activityScore < 30 and "🔎 Low activity" or (activityScore < 70 and "🔎 Medium activity" or "🔎 High activity")

    for _, gName in ipairs({"Banshee","Demon","Faejkur","Harrow","Lament","Mare","Nook","Poltergeist","Revenant","Shade","Spirit"}) do
        if probRows[gName] then
            local foundScore = nil
            for _, s in ipairs(scores) do if s.name == gName then foundScore = s; break end end
            local pr = foundScore and foundScore.prob or 12
            local tag = (#confirmed > 0 and pr >= 60) and ("🔥 Likely (" .. pr .. "%)") or ("(" .. pr .. "%)")
            probRows[gName].Text = string.format("%s: %s - %s", gName, tag, GHOST_TRAITS[gName] or "")
        end
    end

    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label .. ": " .. (on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35, 140, 100) or currentTheme.card
    end

    local displayTemp = thermoTemp or coldestRoomTemp or 0
    local lines = {
        "Freezing: " .. (evidenceState.Freezing and "YES" or "NO") .. string.format(" (%.1f C)", displayTemp),
        "EMF 5: " .. (evidenceState.EMF5 and "YES" or "NO") .. " | " .. emfPartName,
        "Writing: " .. (evidenceState.Writing and "YES" or "NO"),
        "SLS: " .. (evidenceState.SLS and "YES" or "NO") .. " | " .. slsPartName,
        "UV: " .. (evidenceState.UV and "YES" or "NO"),
        "Orbs: " .. (evidenceState.GhostOrbs and "YES" or "NO"),
        "Spirit Box: " .. (evidenceState.SpiritBox and "YES" or "NO"),
    }
    if evidenceOn and EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then
            for i, txt in ipairs(lines) do
                local l = f:FindFirstChild("Line" .. i)
                if l then l.Text = txt end
            end
        end
    end

    local top = {}
    for i = 1, math.min(5, #scores) do
        if #confirmed == 0 or scores[i].match >= 1 then
            table.insert(top, string.format("%d. %s (%d/%d) - %s", i, scores[i].name, scores[i].match, scores[i].total, GHOST_TRAITS[scores[i].name] or ""))
        end
    end
    GuessLbl.Text =
        "Top: " .. topName .. " | Conf: " .. topConf .. "%\n" ..
        "Trait: " .. topTrait .. "\n" ..
        "Evidence: " .. #confirmed .. "/3 confirmed\n" ..
        "Top 5 Guesses:\n" .. (#top > 0 and table.concat(top, "\n") or "Waiting...")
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
        local dt = tick() - lastTimerTick
        lastTimerTick = tick()
        if not evidenceState.UV and uvTimer > 0 then uvTimer = math.max(0, uvTimer - dt) end
        if not evidenceState.GhostOrbs and orbTimer > 0 then orbTimer = math.max(0, orbTimer - dt) end
        if not evidenceState.SLS and slsTimer > 0 then slsTimer = math.max(0, slsTimer - dt) end
        if not evidenceState.Writing and writingTimer > 0 then writingTimer = math.max(0, writingTimer - dt) end

        scanEverything()
        if roomOn then applyCoolestRoomESP() end
        if espOn or ghostOn or genEspOn or orbOn or slsEspOn or emfEspOn then syncESP() end
        task.wait(0.75)
    end
end)

task.spawn(function()
    while true do
        updateUI()
        task.wait(0.75)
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
                        huntActive = true; huntStart = tick(); huntCount = huntCount + 1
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
                if huntActive then TimerLbl.Text = string.format("Hunting: %.0fs", tick() - huntStart) end
            end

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
        task.wait(0.4)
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

-- Apply initial Crimson theme
applyTheme(currentThemeName)
