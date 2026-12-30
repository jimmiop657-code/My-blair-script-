print("Tarot UI v42 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- GHOST DATA (Same as v40/v41)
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
local slsDetectedPart = nil
local writingDetectedPart = nil

-- FIX: Strict blacklist so SLS/Writing/Orbs never show as "179 studs" Ghost
local function blacklisted(n)
    n = tostring(n):lower()
    return n:find("barrier",1,true) or n:find("node",1,true) or n:find("writing",1,true)
        or n:find("book",1,true) or n:find("ink",1,true) or n:find("scribble",1,true)
        or n:find("mesh",1,true) or n:find("spiritbox",1,true) or n:find("spirit box",1,true)
        or n:find("porcelain",1,true) or n:find("anomaly",1,true) or n:find("sls",1,true)
        or n:find("orb",1,true) or n:find("room",1,true) or n:find("sensor",1,true)
        or n:find("locator",1,true) or n:find("marker",1,true) or n:find("trigger",1,true)
        or n:find("event",1,true) or n:find("sound",1,true) or n:find("light",1,true)
end

local function isGhost(n)
    n = tostring(n):lower()
    if blacklisted(n) then return false end
    for _, k in ipairs(GHOSTS) do
        if n == k then return true end
        if k ~= "ghost" and n:find(k,1,true) then return true end
    end
    if n == "ghost" or n == "ghost_entity" or n == "ghostmodel" or n == "blair_ghost" then
        return true
    end
    return false
end

-- Cleanup old instances
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- States
local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn, fullbrightOn, emfEspOn, slsEspOn = false, false, false, false, false, false, false, false, false
local evidenceOn = false
local tracked, EvGui = {}, nil
local coldestRoomName, coldestRoomTemp = "", 10
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 10, nil
local huntStart, huntActive, lastHuntCheck, lastSeenHunt = 0, false, 0, 0
local lastLightFlickerCheck = 0
local lastObjectPositions = {}
local curSpeed = 16

-- LOADER
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotHubLoader"
L.ResetOnSpawn = false
local LF = Instance.new("Frame", L)
LF.Size = UDim2.new(0,260,0,80)
LF.Position = UDim2.new(0.5,-130,0.5,-40)
LF.BackgroundColor3 = Color3.fromRGB(16,8,24)
LF.BackgroundTransparency = 0.05
Instance.new("UICorner",LF).CornerRadius = UDim.new(0,12)
local LSt = Instance.new("UIStroke", LF)
LSt.Color = Color3.fromRGB(220,60,140)
LSt.Thickness = 2
local LT = Instance.new("TextLabel", LF)
LT.Size = UDim2.new(1,0,0,28)
LT.Position = UDim2.new(0,0,0,8)
LT.BackgroundTransparency = 1
LT.TextColor3 = Color3.fromRGB(255,180,230)
LT.Text = "TAROT UI Loading..."
LT.Font = Enum.Font.GothamBold
LT.TextSize = 16
local LBg = Instance.new("Frame", LF)
LBg.Size = UDim2.new(0,220,0,10)
LBg.Position = UDim2.new(0.5,-110,0,48)
LBg.BackgroundColor3 = Color3.fromRGB(45,20,65)
Instance.new("UICorner",LBg).CornerRadius = UDim.new(1,0)
local LFill = Instance.new("Frame", LBg)
LFill.Size = UDim2.new(0,0,1,0)
LFill.BackgroundColor3 = Color3.fromRGB(235,60,120)
Instance.new("UICorner",LFill).CornerRadius = UDim.new(1,0)
TweenService:Create(LFill, TweenInfo.new(2.5), {Size = UDim2.new(1,0,1,0)}):Play()
task.wait(2.8)
L:Destroy()

-- HUNT BANNER
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame", BG)
Banner.Size = UDim2.new(0,320,0,40)
Banner.Position = UDim2.new(0.5,-160,0,10)
Banner.BackgroundColor3 = Color3.fromRGB(28,18,38)
Banner.BackgroundTransparency = 0.08
Banner.Visible = false
Instance.new("UICorner",Banner).CornerRadius = UDim.new(0,8)
local BStroke = Instance.new("UIStroke", Banner)
BStroke.Color = Color3.fromRGB(220,50,90)
BStroke.Thickness = 2
local BText = Instance.new("TextLabel", Banner)
BText.Size = UDim2.new(1,0,1,0)
BText.BackgroundTransparency = 1
BText.TextColor3 = Color3.fromRGB(230,220,240)
BText.Text = "No Hunt Detected"
BText.Font = Enum.Font.GothamBold
BText.TextSize = 14
local TimerLbl = Instance.new("TextLabel", BG)
TimerLbl.Size = UDim2.new(0,220,0,24)
TimerLbl.Position = UDim2.new(0.5,-110,0,52)
TimerLbl.BackgroundTransparency = 1
TimerLbl.TextColor3 = Color3.fromRGB(255,100,130)
TimerLbl.Font = Enum.Font.GothamBold
TimerLbl.TextSize = 14
TimerLbl.Visible = false

-- ==========================================
-- HYPNOSIS BLAIR STYLE SIDEBAR UI (TAROT UI)
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,44,0,44)
Toggle.Position = UDim2.new(0,18,0,80)
Toggle.BackgroundColor3 = Color3.fromRGB(22,12,34)
Toggle.BackgroundTransparency = 0.05
Toggle.TextColor3 = Color3.fromRGB(235,90,160)
Toggle.Text = "T"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 22
Toggle.ZIndex = 5
local TStroke = Instance.new("UIStroke", Toggle)
TStroke.Color = Color3.fromRGB(190,55,130)
TStroke.Thickness = 1.8
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,430,0,400)
Main.Position = UDim2.new(0.5,-215,0.14,0)
Main.BackgroundColor3 = Color3.fromRGB(14,8,20)
Main.BackgroundTransparency = 0.03
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,12)

local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(170,45,120)
St.Thickness = 1.8

Main.Size = UDim2.new(0,0,0,0)
TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0,430,0,400)}):Play()

-- TOP BAR
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1,0,0,38)
Header.BackgroundColor3 = Color3.fromRGB(20,11,30)
Header.BackgroundTransparency = 0.05
Header.ZIndex = 3
Instance.new("UICorner",Header).CornerRadius = UDim.new(0,12)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0,240,1,0)
Title.Position = UDim2.new(0,14,0,0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(245,235,255)
Title.Text = "TAROT UI  v42.0"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 4

local SearchBox = Instance.new("TextBox", Header)
SearchBox.Size = UDim2.new(0,130,0,24)
SearchBox.Position = UDim2.new(0,255,0,7)
SearchBox.BackgroundColor3 = Color3.fromRGB(28,16,42)
SearchBox.PlaceholderText = "Search..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(140,120,160)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(230,220,240)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.ZIndex = 4
Instance.new("UICorner",SearchBox).CornerRadius = UDim.new(0,6)

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0,22,0,22)
MinBtn.Position = UDim2.new(1,-48,0,8)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(190,170,210)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.ZIndex = 4

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0,22,0,22)
CloseBtn.Position = UDim2.new(1,-24,0,8)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(230,80,110)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.ZIndex = 4

local HeaderLine = Instance.new("Frame", Main)
HeaderLine.Size = UDim2.new(1,0,0,1)
HeaderLine.Position = UDim2.new(0,0,0,38)
HeaderLine.BackgroundColor3 = Color3.fromRGB(65,30,85)
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 3

-- LEFT SIDEBAR (5 Icons like HYPNOSIS)
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0,52,1,-39)
Sidebar.Position = UDim2.new(0,0,0,39)
Sidebar.BackgroundColor3 = Color3.fromRGB(17,9,26)
Sidebar.BackgroundTransparency = 0.1
Sidebar.ZIndex = 3
Instance.new("UICorner",Sidebar).CornerRadius = UDim.new(0,10)

local SideLine = Instance.new("Frame", Main)
SideLine.Size = UDim2.new(0,1,1,-39)
SideLine.Position = UDim2.new(0,52,0,39)
SideLine.BackgroundColor3 = Color3.fromRGB(55,25,75)
SideLine.BorderSizePixel = 0
SideLine.ZIndex = 3

-- Content Container
local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1,-62,1,-46)
Content.Position = UDim2.new(0,58,0,44)
Content.BackgroundTransparency = 1
Content.ZIndex = 3

local function makeSideBtn(icon, y, tip)
    local b = Instance.new("TextButton", Sidebar)
    b.Size = UDim2.new(0,36,0,36)
    b.Position = UDim2.new(0,8,0,y)
    b.BackgroundColor3 = Color3.fromRGB(28,15,42)
    b.BackgroundTransparency = 0.3
    b.TextColor3 = Color3.fromRGB(210,180,235)
    b.Text = icon
    b.Font = Enum.Font.GothamBold
    b.TextSize = 17
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    local indicator = Instance.new("Frame", b)
    indicator.Name = "Ind"
    indicator.Size = UDim2.new(0,3,0,20)
    indicator.Position = UDim2.new(0,-5,0,8)
    indicator.BackgroundColor3 = Color3.fromRGB(240,70,130)
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.ZIndex = 5
    return b, indicator
end

local HomeTab, HomeInd = makeSideBtn("⌂", 12, "Home")
local MainTab, MainInd = makeSideBtn("★", 56, "Main")
local EspTab,  EspInd  = makeSideBtn("👁", 100, "ESP")
local EvTab,   EvInd   = makeSideBtn("⊕", 144, "Evidence")
local MoreTab, MoreInd = makeSideBtn("🌐", 188, "More / AI")

local function selectTab(tab)
    HomeTab.BackgroundColor3 = tab=="H" and Color3.fromRGB(55,22,78) or Color3.fromRGB(28,15,42)
    MainTab.BackgroundColor3 = tab=="M" and Color3.fromRGB(55,22,78) or Color3.fromRGB(28,15,42)
    EspTab.BackgroundColor3  = tab=="E" and Color3.fromRGB(55,22,78) or Color3.fromRGB(28,15,42)
    EvTab.BackgroundColor3   = tab=="V" and Color3.fromRGB(55,22,78) or Color3.fromRGB(28,15,42)
    MoreTab.BackgroundColor3 = tab=="More" and Color3.fromRGB(55,22,78) or Color3.fromRGB(28,15,42)
    HomeInd.Visible = tab=="H"
    MainInd.Visible = tab=="M"
    EspInd.Visible  = tab=="E"
    EvInd.Visible   = tab=="V"
    MoreInd.Visible = tab=="More"
end

local function makeScrollPage()
    local p = Instance.new("ScrollingFrame", Content)
    p.Size = UDim2.new(1,0,1,0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(180,60,130)
    p.CanvasSize = UDim2.new(0,0,0,480)
    p.Visible = false
    p.ZIndex = 3
    return p
end

local function makeSection(parent, titleText, y)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1,-12,0,20)
    lbl.Position = UDim2.new(0,6,0,y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(150,120,175)
    lbl.Text = string.upper(titleText)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 4
    return y + 24
end

local function makeCardRow(parent, text, y, hasToggle, callback)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1,-12,0,36)
    row.Position = UDim2.new(0,6,0,y)
    row.BackgroundColor3 = Color3.fromRGB(22,12,34)
    row.BackgroundTransparency = 0.15
    row.ZIndex = 4
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = Color3.fromRGB(48,26,68)
    stroke.Thickness = 1

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1,-90,1,0)
    txt.Position = UDim2.new(0,12,0,0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(230,220,240)
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 12
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 5

    local statusLbl = Instance.new("TextLabel", row)
    statusLbl.Size = UDim2.new(0,44,1,0)
    statusLbl.Position = UDim2.new(1,-52,0,0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(160,130,185)
    statusLbl.Text = "NONE"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 5

    local swBtn = Instance.new("TextButton", row)
    swBtn.Size = UDim2.new(0,30,0,16)
    swBtn.Position = UDim2.new(1,-36,0,10)
    swBtn.BackgroundColor3 = Color3.fromRGB(42,24,60)
    swBtn.Text = ""
    swBtn.AutoButtonColor = false
    swBtn.ZIndex = 5
    Instance.new("UICorner",swBtn).CornerRadius = UDim.new(1,0)
    local dot = Instance.new("Frame", swBtn)
    dot.Size = UDim2.new(0,12,0,12)
    dot.Position = UDim2.new(0,2,0,2)
    dot.BackgroundColor3 = Color3.fromRGB(140,115,165)
    dot.BorderSizePixel = 0
    dot.ZIndex = 6
    Instance.new("UICorner",dot).CornerRadius = UDim.new(1,0)

    local state = false
    local function setState(v)
        state = v
        statusLbl.Text = v and "ACTIVE" or "NONE"
        statusLbl.TextColor3 = v and Color3.fromRGB(255,90,150) or Color3.fromRGB(150,125,175)
        swBtn.BackgroundColor3 = v and Color3.fromRGB(190,45,120) or Color3.fromRGB(42,24,60)
        dot.Position = v and UDim2.new(1,-14,0,2) or UDim2.new(0,2,0,2)
        dot.BackgroundColor3 = v and Color3.new(1,1,1) or Color3.fromRGB(140,115,165)
    end

    swBtn.MouseButton1Click:Connect(function()
        setState(not state)
        if callback then callback(state) end
    end)
    row.MouseButton1Click:Connect(function()
        if hasToggle then
            setState(not state)
            if callback then callback(state) end
        end
    end)

    return row, setState, statusLbl, y + 42
end

-- ==========================================
-- 1. HOME TAB (Dashboard & Status)
-- ==========================================
local HomeP = makeScrollPage()
HomeP.CanvasSize = UDim2.new(0,0,0,360)
local hy = makeSection(HomeP, "Session & Client", 6)
local hCard1 = Instance.new("Frame", HomeP)
hCard1.Size = UDim2.new(1,-12,0,34)
hCard1.Position = UDim2.new(0,6,0,hy)
hCard1.BackgroundColor3 = Color3.fromRGB(22,12,34)
hCard1.BackgroundTransparency = 0.15
hCard1.ZIndex = 4
Instance.new("UICorner",hCard1).CornerRadius = UDim.new(0,8)
local hLbl1 = Instance.new("TextLabel", hCard1)
hLbl1.Size = UDim2.new(1,-16,1,0)
hLbl1.Position = UDim2.new(0,10,0,0)
hLbl1.BackgroundTransparency = 1
hLbl1.TextColor3 = Color3.fromRGB(220,200,240)
hLbl1.Text = "🖥️ Executor: Delta | Platform: Mobile | v42.0"
hLbl1.Font = Enum.Font.GothamBold
hLbl1.TextSize = 11
hLbl1.TextXAlignment = Enum.TextXAlignment.Left
hLbl1.ZIndex = 5
hy = hy + 42

hy = makeSection(HomeP, "Live Telemetry", hy)
local topPredLbl = Instance.new("TextLabel", HomeP)
topPredLbl.Size = UDim2.new(1,-12,0,32)
topPredLbl.Position = UDim2.new(0,6,0,hy)
topPredLbl.BackgroundColor3 = Color3.fromRGB(22,12,34)
topPredLbl.BackgroundTransparency = 0.15
topPredLbl.TextColor3 = Color3.fromRGB(255,190,225)
topPredLbl.Text = "🎯 Top Predicted: Scanning..."
topPredLbl.Font = Enum.Font.GothamBold
topPredLbl.TextSize = 12
topPredLbl.TextXAlignment = Enum.TextXAlignment.Left
topPredLbl.ZIndex = 4
Instance.new("UICorner",topPredLbl).CornerRadius = UDim.new(0,8)
hy = hy + 38

local huntStatLbl = Instance.new("TextLabel", HomeP)
huntStatLbl.Size = UDim2.new(1,-12,0,32)
huntStatLbl.Position = UDim2.new(0,6,0,hy)
huntStatLbl.BackgroundColor3 = Color3.fromRGB(22,12,34)
huntStatLbl.BackgroundTransparency = 0.15
huntStatLbl.TextColor3 = Color3.fromRGB(190,230,210)
huntStatLbl.Text = "⚡ Hunting Status: Calm (Safe)"
huntStatLbl.Font = Enum.Font.GothamBold
huntStatLbl.TextSize = 12
huntStatLbl.TextXAlignment = Enum.TextXAlignment.Left
huntStatLbl.ZIndex = 4
Instance.new("UICorner",huntStatLbl).CornerRadius = UDim.new(0,8)
hy = hy + 42

local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1,-12,0,34)
RemoveBtn.Position = UDim2.new(0,6,0,hy)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(135,25,55)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Unload / Remove Tarot UI"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 12
RemoveBtn.ZIndex = 4
Instance.new("UICorner",RemoveBtn).CornerRadius = UDim.new(0,8)

-- ==========================================
-- 2. MAIN TAB (Gameplay & Modifiers)
-- ==========================================
local MainP = makeScrollPage()
MainP.CanvasSize = UDim2.new(0,0,0,420)
local my = makeSection(MainP, "Movement & Player Modifiers", 6)

local SpeedRow, _, _ = makeCardRow(MainP, "🏃 Speed Multiplier (" .. curSpeed .. ")", my, false)
my = my + 42

local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0,90,0,28)
MinusS.Position = UDim2.new(0,6,0,my)
MinusS.BackgroundColor3 = Color3.fromRGB(60,24,88)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10 Speed"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 12
MinusS.ZIndex = 4
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)

local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,90,0,28)
PlusS.Position = UDim2.new(0,102,0,my)
PlusS.BackgroundColor3 = Color3.fromRGB(60,24,88)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10 Speed"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 12
PlusS.ZIndex = 4
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)

local speedTxt = SpeedRow:FindFirstChildWhichIsA("TextLabel")
local function applySpeed()
    speedTxt.Text = "🏃 Speed Multiplier (" .. curSpeed .. ")"
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end
MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(60, curSpeed + 10) applySpeed() end)
my = my + 36

_, _, _, my = makeCardRow(MainP, "🌙 Night Vision", my, true, function(v)
    nvOn = v
    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end
    if v then
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"; cc.Brightness = 0.14
        Lighting.Brightness = 1.3
        Lighting.Ambient = Color3.fromRGB(145,145,165)
        Lighting.OutdoorAmbient = Color3.fromRGB(145,145,165)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
    end
end)

_, _, _, my = makeCardRow(MainP, "⚡ Hunt Detection & Alert", my, true, function(v)
    huntOn = v
    if not v then
        Banner.Visible = false; TimerLbl.Visible = false; huntActive = false
    else
        Banner.Visible = true; TimerLbl.Visible = false
        Banner.BackgroundColor3 = Color3.fromRGB(28,18,38)
        BText.Text = "No Hunt Detected"; BText.TextColor3 = Color3.fromRGB(210,200,225)
    end
end)

_, _, _, my = makeCardRow(MainP, "❄️ Freezing Room ESP", my, true, function(v)
    roomOn = v
    clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    if v then
        local p,t,n = updateColdestRoom()
        if p then addESP(p, string.format("%s | %.1f C", n, t), "room"); roomTrackedKey = p end
    end
end)

-- ==========================================
-- 3. ESP TAB (Visuals & ESPs)
-- ==========================================
local EspP = makeScrollPage()
EspP.CanvasSize = UDim2.new(0,0,0,420)
local ey = makeSection(EspP, "World & Atmosphere", 6)

_, _, _, ey = makeCardRow(EspP, "☀️ Fullbright", ey, true, function(v)
    fullbrightOn = v
    if v then
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(200,200,210)
        Lighting.OutdoorAmbient = Color3.fromRGB(200,200,210)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
    end
end)

_, _, _, ey = makeCardRow(EspP, "🎥 Smooth Camera", ey, true, function(v)
    if v then
        local cam = workspace.CurrentCamera
        if cam then cam.FieldOfView = 85 end
    else
        local cam = workspace.CurrentCamera
        if cam then cam.FieldOfView = 70 end
    end
end)

ey = makeSection(EspP, "Entity & Object ESPs", ey)

_, _, _, ey = makeCardRow(EspP, "👻 ESP Ghost", ey, true, function(v)
    ghostOn = v
    scanESP()
end)

_, _, _, ey = makeCardRow(EspP, "🟢 ESP Ghost Orbs", ey, true, function(v)
    orbOn = v
    if v then scanOrbs() end
end)

_, _, _, ey = makeCardRow(EspP, "🔮 ESP Cursed Items", ey, true, function(v)
    espOn = v
    scanESP()
end)

_, _, _, ey = makeCardRow(EspP, "📡 ESP SLS / Anomaly & Writing", ey, true, function(v)
    slsEspOn = v
    if v then scanSLSAndWritingESP() end
end)

-- ==========================================
-- 4. EVIDENCE TAB (Same as v40/v41)
-- ==========================================
local EvP = makeScrollPage()
EvP.CanvasSize = UDim2.new(0,0,0,300)
local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1,-12,0,38)
EvidenceBtn.Position = UDim2.new(0,6,0,12)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 13
EvidenceBtn.ZIndex = 4
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,8)

local EvHintLbl = Instance.new("TextLabel", EvP)
EvHintLbl.Size = UDim2.new(1,-12,0,90)
EvHintLbl.Position = UDim2.new(0,6,0,60)
EvHintLbl.BackgroundTransparency = 1
EvHintLbl.TextColor3 = Color3.fromRGB(190,165,215)
EvHintLbl.Text = "Auto Evidence Scanner Active:\n• Ghost Writing\n• SLS / Anomaly\n• EMF 5\n• Freezing / Spirit Box / UV / Orbs\nUse 'More' tab for manual toggles & AI Guesser."
EvHintLbl.Font = Enum.Font.Gotham
EvHintLbl.TextSize = 11
EvHintLbl.TextWrapped = true
EvHintLbl.TextXAlignment = Enum.TextXAlignment.Left
EvHintLbl.TextYAlignment = Enum.TextYAlignment.Top
EvHintLbl.ZIndex = 4

-- ==========================================
-- 5. MORE TAB (Evidence Toggles + AI Ghost Guesser)
-- ==========================================
local MoreP = makeScrollPage()
MoreP.CanvasSize = UDim2.new(0,0,0,640)

local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
local evButtons = {}
local yPos = 6
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", MoreP)
    btn.Size = UDim2.new(1,-12,0,26)
    btn.Position = UDim2.new(0,6,0,yPos)
    btn.BackgroundColor3 = Color3.fromRGB(28,15,44)
    btn.TextColor3 = Color3.fromRGB(225,210,240)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.ZIndex = 4
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,6)
    btn.MouseButton1Click:Connect(function()
        evidenceState[key] = not (evidenceState[key] or false)
        manualEv[key] = evidenceState[key]
        btn.Text = label .. ": " .. (evidenceState[key] and "YES" or "NO")
        btn.BackgroundColor3 = evidenceState[key] and Color3.fromRGB(35,140,100) or Color3.fromRGB(28,15,44)
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 30
end

local GuessLbl = Instance.new("TextLabel", MoreP)
GuessLbl.Size = UDim2.new(1,-12,0,240)
GuessLbl.Position = UDim2.new(0,6,0,yPos+6)
GuessLbl.BackgroundColor3 = Color3.fromRGB(20,11,32)
GuessLbl.BackgroundTransparency = 0.15
GuessLbl.TextColor3 = Color3.fromRGB(255,190,230)
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 4
Instance.new("UICorner",GuessLbl).CornerRadius = UDim.new(0,8)

local function show(p)
    HomeP.Visible = p=="H"
    MainP.Visible = p=="M"
    EspP.Visible  = p=="E"
    EvP.Visible   = p=="V"
    MoreP.Visible = p=="More"
    selectTab(p)
    if p=="H" then HomeP.CanvasPosition = Vector2.new(0,0) end
    if p=="M" then MainP.CanvasPosition = Vector2.new(0,0) end
    if p=="E" then EspP.CanvasPosition  = Vector2.new(0,0) end
    if p=="V" then EvP.CanvasPosition   = Vector2.new(0,0) end
    if p=="More" then MoreP.CanvasPosition = Vector2.new(0,0) end
end

HomeTab.MouseButton1Click:Connect(function() show("H") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
EvTab.MouseButton1Click:Connect(function() show("V") end)
MoreTab.MouseButton1Click:Connect(function() show("More") end)
show("H")

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- Search filter
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = SearchBox.Text:lower()
    for _, obj in ipairs(Content:GetDescendants()) do
        if obj:IsA("Frame") and obj.Parent and obj.Parent:IsA("ScrollingFrame") then
            local lbl = obj:FindFirstChildWhichIsA("TextLabel")
            if lbl then
                obj.Visible = (q == "" or lbl.Text:lower():find(q, 1, true) ~= nil)
            end
        end
    end
end)

-- ==========================================
-- CORE FUNCTIONS
-- ==========================================
local cachedGhosts = {}
local lastGhostCache = 0
local function updateGhostCache()
    local list = {}
    for _,v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) then
            table.insert(list, v)
        end
    end
    cachedGhosts = list
end

local function getPart(v)
    if v:IsA("BasePart") and v.Position.Magnitude > 0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart",true)
        if p and p.Position.Magnitude > 0 then return p end
    end
    return nil
end

local function addESP(part, label, kind, fullModel)
    local key = fullModel or part
    if tracked[key] or not part:IsDescendantOf(workspace) then return end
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
        bb.Size = UDim2.new(0,180,0,28)
        bb.StudsOffset = Vector3.new(0,2.5,0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local t = Instance.new("TextLabel", bb)
        t.Size = UDim2.new(1,0,1,0)
        t.BackgroundTransparency = 1
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,60,60) or kind=="room" and Color3.fromRGB(100,230,255) or kind=="orb" and Color3.fromRGB(100,255,180) or kind=="emf" and Color3.fromRGB(255,220,80) or kind=="sls" and Color3.fromRGB(220,130,255) or kind=="writing" and Color3.fromRGB(255,190,80) or Color3.fromRGB(255,80,140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        tracked[key] = {hl=hl,bb=bb,part=part,label=t, modelName=(fullModel and fullModel.Name) or part.Name, isGhostKind=(kind=="ghost")}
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

local function scanESP()
    if espOn then
        for _,v in ipairs(workspace:GetDescendants()) do
            if CURSED[v.Name] and not blacklisted(v.Name) then
                local p = getPart(v)
                if p then addESP(p, v.Name, "cursed", v) end
            end
        end
    end
    if ghostOn then
        for _,v in ipairs(cachedGhosts) do
            local p = getPart(v)
            if p then addESP(p, v.Name, "ghost", v) end
        end
    end
end

-- FIX: Dedicated SLS & Writing Scanner + ESP
function scanSLSAndWritingESP()
    if not slsEspOn then return end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("anomaly",1,true) or nl:find("slsanomaly",1,true) or nl == "sls" then
            local p = getPart(v)
            if p then addESP(p, "SLS / Anomaly", "sls", v) end
        end
        if nl:find("writing",1,true) or nl:find("writingbook",1,true) or nl:find("writing book",1,true) then
            local p = getPart(v)
            if p then addESP(p, "Writing Book", "writing", v) end
        end
    end
end

local function readThermometer()
    local temp = nil
    local char = player.Character
    if char then
        for _,tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("thermo",1,true) then
                for _,d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") then
                        local num = tonumber(d.Text:match("[-+]?%d+%.?%d*"))
                        if num then temp = num break end
                    elseif d:IsA("StringValue") or d:IsA("NumberValue") then
                        local num = tonumber(d.Value)
                        if num then temp = num break end
                    end
                end
            end
        end
    end
    return temp
end

local function findHouseColdest()
    local bestT,bestP,bestN = nil,nil,""
    for _,v in ipairs(workspace:GetDescendants()) do
        local vn = v.Name:lower()
        local val = nil
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            if vn:find("temp") or vn:find("thermo") or vn:find("cold") or vn:find("freez") then
                val = tonumber(v.Value)
            end
        elseif v:IsA("StringValue") then
            if vn:find("temp") or vn:find("thermo") or vn:find("cold") then
                val = tonumber(v.Value:match("[-+]?%d+%.?%d*"))
            end
        end
        if not val then
            for k, a in pairs(v:GetAttributes()) do
                local kl = tostring(k):lower()
                if (kl:find("temp") or kl:find("cold") or kl:find("freez")) and type(a) == "number" then
                    val = a
                end
            end
        end
        if val and val < 100 and val >= -30 then
            local par = v:IsA("BasePart") and v or v.Parent
            local full = par and par:GetFullName() or ""
            local low = full:lower()
            if not low:find("outside") and not low:find("van") and not low:find("lobby") then
                local p = par and getPart(par)
                if p then
                    if bestT == nil or val < bestT then
                        bestT,bestP,bestN = val,p,par.Name
                    end
                end
            end
        end
    end
    return bestP,bestT,bestN
end

local function updateColdestRoom()
    local thermo = readThermometer()
    thermoTemp = thermo
    local houseP, houseT, houseN = findHouseColdest()
    if thermo and thermo <= 0 then
        if not roomLocked or thermo < lockedRoomTemp - 0.3 then
            roomLocked = true; lockedRoomTemp = thermo
            lockedRoomName = (houseN ~= "" and houseN) or "Ghost Room"
            lockedRoomPart = houseP
        end
    elseif houseT and houseT <= 0 then
        if not roomLocked or houseT < lockedRoomTemp - 0.3 then
            roomLocked = true; lockedRoomTemp = houseT
            lockedRoomName = houseN; lockedRoomPart = houseP
        end
    end
    if roomLocked then
        coldestRoomName = lockedRoomName; coldestRoomTemp = lockedRoomTemp
        return lockedRoomPart or houseP, coldestRoomTemp, coldestRoomName
    end
    if thermo and houseT then
        if thermo < houseT then
            coldestRoomTemp = thermo; coldestRoomName = (houseN ~= "" and houseN) or "Thermometer"
            lockedRoomPart = houseP
        else
            coldestRoomTemp = houseT; coldestRoomName = houseN; lockedRoomPart = houseP
        end
    elseif thermo then
        coldestRoomTemp = thermo; coldestRoomName = (houseN ~= "" and houseN) or "Thermometer"
    elseif houseT then
        coldestRoomTemp = houseT; coldestRoomName = houseN; lockedRoomPart = houseP
    else
        coldestRoomTemp = 10.0; coldestRoomName = "N/A"
    end
    return lockedRoomPart or houseP, coldestRoomTemp, coldestRoomName
end

local function scanEMF()
    local bestVal, bestPart, bestRoom = 0, nil, "N/A"
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
            local vn = v.Name:lower()
            if vn:find("emf") then
                local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) or 0
                if val > bestVal and val <= 5.5 then
                    bestVal = val
                    bestPart = v.Parent and getPart(v.Parent)
                    bestRoom = v.Parent and v.Parent.Name or "N/A"
                end
            end
        end
    end
    local char = player.Character
    if char then
        for _,tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("emf",1,true) then
                for _,d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") then
                        local val = tonumber(d.Text:match("%d+%.?%d*"))
                        if val and val > bestVal and val <= 5.5 then
                            bestVal = val
                            bestRoom = (coldestRoomName ~= "" and coldestRoomName) or "EMF Reader"
                        end
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then
                        local val = tonumber(d.Value)
                        if val and val > bestVal and val <= 5.5 then
                            bestVal = val
                            bestRoom = (coldestRoomName ~= "" and coldestRoomName) or "EMF Reader"
                        end
                    end
                end
            end
        end
    end
    if bestVal >= 5 then
        if manualEv.EMF5 ~= false then evidenceState.EMF5 = true end
        emfPartName = bestRoom
        emfPeakCount = emfPeakCount + 1
        if bestPart and emfEspOn then addESP(bestPart, "EMF 5 | "..bestRoom, "emf") end
    end
    return bestVal, bestRoom
end

local function scanOrbs()
    if not orbOn then return end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl=="ghostorb" or nl=="ghost orb" or nl=="orb" then
            local p=getPart(v) if p then addESP(p,"ORB DETECTED","orb") end
        end
    end
end

-- FIX v40+ Writing detection (supports spaces & attributes & decals)
local function hasWritingEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("writing",1,true) or nl:find("writingbook",1,true) or nl:find("writing book",1,true)
           or nl:find("ghostwriting",1,true) or nl=="writing" or nl:find("scribble",1,true) then
            writingDetectedPart = writingDetectedPart or getPart(v) or v.Parent
            for k, a in pairs(v:GetAttributes()) do
                local kl = tostring(k):lower()
                if (kl:find("written") or kl:find("ink") or kl:find("scribble") or kl:find("sign") or kl:find("active")) and (a == true or (type(a)=="number" and a>0)) then
                    return true
                end
            end
            for _,d in ipairs(v:GetDescendants()) do
                local dn = tostring(d.Name):lower()
                if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) then
                    return true
                end
                if d:IsA("Decal") or d:IsA("Texture") then
                    if dn:find("ink",1,true) or dn:find("write",1,true) or dn:find("scribble",1,true) then return true end
                end
                if d:IsA("BasePart") and d.Transparency < 0.8 and (dn:find("ink",1,true) or dn:find("text",1,true) or dn:find("write",1,true)) then
                    return true
                end
            end
        end
    end
    return false
end

-- FIX v40+ SLS detection (transient safe + tool/attribute/object)
local function hasSLSEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" or nl:find("anomaly",1,true) or nl:find("sls",1,true) then
            if not blacklisted(nl) or nl:find("anomaly",1,true) or nl:find("sls",1,true) then
                slsDetectedPart = getPart(v) or v.Parent
                for k, a in pairs(v:GetAttributes()) do
                    local kl = tostring(k):lower()
                    if (kl:find("active") or kl:find("anomaly") or kl:find("sls") or kl:find("detect") or kl:find("trigger")) and a == true then
                        return true
                    end
                end
                if v:IsA("BasePart") and v.Transparency < 0.95 then return true end
                if v:IsA("Model") or v:IsA("Folder") or v:IsA("BillboardGui") then return true end
            end
        end
    end
    -- Check held/equipped SLS tool or PlayerGui text
    local char = player.Character
    if char then
        for _,tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("sls",1,true) then
                for _,d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") and (d.Text:lower():find("anomaly",1,true) or d.Text:lower():find("detected",1,true) or d.Text:lower():find("signal",1,true)) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function hasUVEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true) then return true end
    end
    return false
end

local function hasSpiritBoxEvidence()
    local char = player.Character
    local myPos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
    for _,s in ipairs(workspace:GetDescendants()) do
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
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("spiritresponse",1,true) or nl:find("spiritboxresponse",1,true) then return true end
    end
    return false
end

local function readSanity()
    for _,v in ipairs(player:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
            local n = tostring(v.Name):lower()
            if n:find("sanity",1,true) then return tostring(v.Value) end
        end
    end
    local san = player:GetAttribute("Sanity")
    if san then return tostring(san) end
    return "N/A"
end

local function detectEvidenceStrict()
    local result = {EMF5=false, Writing=false, UV=false, SLS=false, GhostOrbs=false, SpiritBox=false, Water=false, Freezing=false}
    result.Writing = hasWritingEvidence()
    result.UV = hasUVEvidence()
    result.SpiritBox = hasSpiritBoxEvidence()
    result.SLS = hasSLSEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name)
        if nl == "Anomaly" or nl == "SLSAnomaly" or nl == "SLS" then result.SLS = true end
        if nl == "GhostOrb" or nl == "Orb" then result.GhostOrbs = true end
    end
    local emfVal = scanEMF(); if emfVal >= 5 then result.EMF5 = true end
    if roomLocked or (thermoTemp and thermoTemp <= 0) or coldestRoomTemp <= 0 then result.Freezing = true end
    return result
end

local function syncMoreButtons()
    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label .. ": " .. (on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35,140,100) or Color3.fromRGB(28,15,44)
    end
end

local function updateEvidence()
    local det = detectEvidenceStrict()
    if det.EMF5 and manualEv.EMF5 ~= false then evidenceState.EMF5 = true end
    if det.Writing and manualEv.Writing ~= false then evidenceState.Writing = true end
    if det.UV and manualEv.UV ~= false then evidenceState.UV = true end
    if det.SLS and manualEv.SLS ~= false then evidenceState.SLS = true end
    if det.GhostOrbs and manualEv.GhostOrbs ~= false then evidenceState.GhostOrbs = true end
    if det.SpiritBox and manualEv.SpiritBox ~= false then evidenceState.SpiritBox = true end
    if det.Freezing and manualEv.Freezing ~= false then evidenceState.Freezing = true end
    playerSanity = readSanity()
    syncMoreButtons()
    if slsEspOn then scanSLSAndWritingESP() end
    if evidenceOn and EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then
            local safeTemp = (coldestRoomTemp and coldestRoomTemp < 100) and coldestRoomTemp or 0
            local texts = {
                "Freezing: "..(evidenceState.Freezing and "YES" or "NO")..string.format(" (%.1f C)", safeTemp),
                "EMF 5: "..(evidenceState.EMF5 and "YES" or "NO").." | "..emfPartName,
                "Writing: "..(evidenceState.Writing and "YES" or "NO"),
                "SLS: "..(evidenceState.SLS and "YES" or "NO"),
                "UV: "..(evidenceState.UV and "YES" or "NO"),
                "Orbs: "..(evidenceState.GhostOrbs and "YES" or "NO"),
                "Spirit Box: "..(evidenceState.SpiritBox and "YES" or "NO"),
            }
            for i, txt in ipairs(texts) do
                local l = f:FindFirstChild("Line"..i); if l then l.Text = txt end
            end
        end
    end
end

local function updateSmartHelper()
    local confirmed = {}
    for k, v in pairs(evidenceState) do if v then table.insert(confirmed, k) end end
    if #confirmed > 3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end
    local special = ""
    if singingDetected then special = special .. "Possible Banshee (Singing)\n" end
    if flickerCount >= 3 then special = special .. "Possible Yama (light flickers)\n" end
    if objectThrowCount >= 2 then special = special .. "Possible Poltergeist (objects moved)\n" end
    if huntCount >= 3 then special = special .. "Possible Demon (aggressive hunts)\n" end
    if revenantHint then special = special .. "Possible Revenant (fast chase)\n" end

    local topName, topConf = "Scanning...", 0
    local scores = {}
    if #confirmed > 0 then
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
        table.sort(scores, function(a,b)
            if a.match ~= b.match then return a.match > b.match end
            return a.mismatch < b.mismatch
        end)
        if scores[1] then
            topName = scores[1].name .. " (" .. scores[1].match .. "/" .. scores[1].total .. ")"
            topConf = math.floor((scores[1].match / math.max(1, scores[1].total)) * 100)
        end
    end

    topPredLbl.Text = "🎯 Top Predicted: " .. topName
    huntStatLbl.Text = huntActive and "⚡ Hunting Status: HUNTING!" or "⚡ Hunting Status: Calm (Safe)"
    huntStatLbl.TextColor3 = huntActive and Color3.fromRGB(255,80,100) or Color3.fromRGB(190,230,210)

    local top = {}
    for i=1,math.min(4,#scores) do
        if scores[i].match >= 2 then table.insert(top, scores[i].name.." ("..scores[i].match.."/"..scores[i].total..")") end
    end
    local text = "🧠 Top: " .. topName .. "\n"
    text = text .. "📊 Confidence: " .. topConf .. "%\n"
    text = text .. "🧪 Evidence: " .. #confirmed .. "/3 confirmed (" .. table.concat(confirmed, ", ") .. ")\n"
    text = text .. "📈 Activity: " .. (flickerCount + objectThrowCount) .. " | EMF/min: " .. emfPeakCount .. " | Sanity: " .. playerSanity .. "\n"
    text = text .. "⚡ Hunts: " .. huntCount .. "\n"
    text = text .. "👻 Possible: " .. (#top>0 and table.concat(top,", ") or "None yet") .. "\n"
    if special ~= "" then text = text .. special end
    GuessLbl.Text = text
end

-- Evidence Panel Button
EvidenceBtn.MouseButton1Click:Connect(function()
    evidenceOn = not evidenceOn
    EvidenceBtn.Text = evidenceOn and "Evidence Panel: ON" or "Evidence Panel: OFF"
    EvidenceBtn.BackgroundColor3 = evidenceOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(55,18,85)
    if evidenceOn then
        if EvGui then EvGui:Destroy() end
        EvGui = Instance.new("ScreenGui", game.CoreGui)
        EvGui.Name = "TarotEvidence"
        EvGui.ResetOnSpawn = false
        EvGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        local f = Instance.new("Frame", EvGui)
        f.Name = "Panel"
        f.Size = UDim2.new(0,250,0,260)
        f.Position = UDim2.new(0.5,-125,0.5,-130)
        f.BackgroundColor3 = Color3.fromRGB(18,9,28)
        f.BackgroundTransparency = 0.08
        f.Active = true; f.Draggable = true
        Instance.new("UICorner",f).CornerRadius = UDim.new(0,12)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,26)
        tt.Position = UDim2.new(0,0,0,6)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255,140,210)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 16
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-16,0,22)
            l.Position = UDim2.new(0,8,0,38+(i-1)*26)
            l.BackgroundTransparency = 1
            l.TextColor3 = Color3.fromRGB(215,195,235)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Font = Enum.Font.Gotham
            l.TextSize = 13
        end
        updateEvidence()
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

-- ==========================================
-- HUNT DETECTION (v41 + v40 sync)
-- ==========================================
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

local function isVisibleGhostChasing(maxDist)
    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
    if not myPos then return false, 0 end
    local bestSpeed = 0
    for _,v in ipairs(cachedGhosts) do
        local p = getPart(v)
        if p then
            local visible = p.Transparency < 0.9
            if v:IsA("Model") then
                local main = v.PrimaryPart or v:FindFirstChild("HumanoidRootPart")
                if main then visible = main.Transparency < 0.9 end
            end
            if visible then
                local dist = (p.Position - myPos).Magnitude
                if dist <= maxDist then
                    local vel = p.AssemblyLinearVelocity
                    local speed = vel.Magnitude
                    local dir = (myPos - p.Position)
                    if dir.Magnitude > 0.1 then dir = dir.Unit else dir = Vector3.new(0,0,0) end
                    local toward = vel:Dot(dir)
                    if speed > 6 and toward > 3 then
                        if speed > bestSpeed then bestSpeed = speed end
                        return true, speed
                    end
                end
            end
        end
    end
    return false, bestSpeed
end

local function huntSoundPlaying()
    local containers = {workspace, player:FindFirstChild("PlayerGui"), player.Character}
    for _,c in ipairs(containers) do
        if c then
            for _,s in ipairs(c:GetDescendants()) do
                if s:IsA("Sound") and s.IsPlaying and s.Volume > 0.2 then
                    local sn = tostring(s.Name):lower()
                    if sn:find("hunt",1,true) or sn:find("heartbeat",1,true) or sn:find("dub",1,true) or sn:find("chase",1,true) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

-- ==========================================
-- MAIN HEARTBEAT LOOP
-- ==========================================
RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end

    -- Ghost cache update every 1.2s
    if tick() - lastGhostCache > 1.2 then
        lastGhostCache = tick()
        updateGhostCache()
    end

    -- Light/object/sing detection every 1.2s
    if tick() - lastLightFlickerCheck > 1.2 then
        lastLightFlickerCheck = tick()
        for _,s in ipairs(workspace:GetDescendants()) do
            if s:IsA("Sound") and s.IsPlaying then
                local sn = tostring(s.Name):lower()
                if sn:find("flicker",1,true) or sn:find("light",1,true) or sn:find("electronic",1,true) then
                    flickerCount = flickerCount + 1
                elseif sn:find("sing",1,true) or sn:find("hum",1,true) or sn:find("lullaby",1,true) or sn:find("hymn",1,true) or sn:find("melody",1,true) then
                    singingDetected = true
                end
            end
        end
        for _,v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and (v.Name:lower():find("prop") or v.Name:lower():find("object") or v.Name:lower():find("item")) then
                local old = lastObjectPositions[v]
                if old and (v.Position - old).Magnitude > 8 then
                    objectThrowCount = objectThrowCount + 1
                end
                lastObjectPositions[v] = v.Position
            end
        end
    end

    -- Hunt detection every 0.5s
    if huntOn and tick() - lastHuntCheck > 0.5 then
        lastHuntCheck = tick()
        local state = getHuntState()
        local hunting = false
        if state ~= nil then
            hunting = state
        else
            local chase, speed = isVisibleGhostChasing(75)
            if chase then hunting = true; if speed > 20 then revenantHint = true end end
            if not hunting and huntSoundPlaying() then
                local chase2 = isVisibleGhostChasing(95)
                if chase2 then hunting = true end
            end
        end
        if hunting then
            lastSeenHunt = tick()
            if not huntActive then
                huntActive = true; huntStart = tick(); huntCount = huntCount + 1
                Banner.BackgroundColor3 = Color3.fromRGB(150,15,35)
                BText.Text = "GHOST IS HUNTING"
                BText.TextColor3 = Color3.new(1,1,1)
                TimerLbl.Visible = true
            end
        elseif huntActive and tick() - lastSeenHunt > 3 then
            huntActive = false
            Banner.BackgroundColor3 = Color3.fromRGB(28,18,38)
            BText.Text = "No Hunt Detected"
            BText.TextColor3 = Color3.fromRGB(210,200,225)
            TimerLbl.Visible = false; TimerLbl.Text = ""
        end
        if huntActive then TimerLbl.Text = string.format("Hunting: %.0fs", tick() - huntStart) end
    end

    -- ESP update every 1.5s
    if (espOn or ghostOn) and tick() % 1.5 < 0.05 then
        for key,d in pairs(tracked) do
            if not d.part or not d.part.Parent then
                pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end)
                tracked[key] = nil
            else
                if d.isGhostKind then
                    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
                    local dist = myPos and (d.part.Position - myPos).Magnitude or 0
                    local vel = d.part.AssemblyLinearVelocity.Magnitude
                    d.label.Text = string.format("%s | %d studs | Spd:%d", d.modelName, dist, vel)
                end
            end
        end
        scanESP()
    end

    if orbOn and tick() % 1.5 < 0.05 then scanOrbs() end

    -- Coldest room update every 1.2s
    if tick() % 1.2 < 0.05 then
        local p,t,n = updateColdestRoom()
        if roomOn and p then
            if roomTrackedKey ~= p then
                clearRoomESP()
                addESP(p, string.format("%s | %.1f C", n, t), "room")
                roomTrackedKey = p
            else
                if tracked[p] and tracked[p].label then tracked[p].label.Text = string.format("%s | %.1f C", n, t) end
            end
        end
    end

    -- FIX: Fast Evidence / Writing / SLS scan every 0.25s so transient SLS & Writing never miss!
    if tick() % 0.25 < 0.04 then
        updateEvidence()
        updateSmartHelper()
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _,d in pairs(tracked) do
        pcall(function()
            if d.hl then d.hl:Destroy() end
            if d.bb then d.bb:Destroy() end
        end)
    end
    BG:Destroy()
    if EvGui then EvGui:Destroy() end
    Gui:Destroy()
end)
