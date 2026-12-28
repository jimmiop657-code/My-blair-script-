print("Tarot X Hypnosis v27 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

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

local evidenceState = {
    EMF5=false, Freezing=false, Writing=false, UV=false,
    GhostOrbs=false, SpiritBox=false, SLS=false, Water=false, Salt=false,
}
local emfPartName = "N/A"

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

-- ===== 7 THEMES BASED ON TAROT CARD ART =====
local THEMES = {
    { name="Tarot Classic", bg=Color3.fromRGB(14,8,24), sidebar=Color3.fromRGB(22,12,38), btn=Color3.fromRGB(40,22,70), accent=Color3.fromRGB(255,210,80), stroke=Color3.fromRGB(170,90,255), text=Color3.fromRGB(245,235,255) },
    { name="Xmas Tarot", bg=Color3.fromRGB(35,6,8), sidebar=Color3.fromRGB(55,12,14), btn=Color3.fromRGB(90,20,20), accent=Color3.fromRGB(255,215,90), stroke=Color3.fromRGB(80,200,110), text=Color3.fromRGB(255,245,230) },
    { name="Naughty List", bg=Color3.fromRGB(18,4,28), sidebar=Color3.fromRGB(32,8,48), btn=Color3.fromRGB(70,20,110), accent=Color3.fromRGB(220,80,255), stroke=Color3.fromRGB(255,70,200), text=Color3.fromRGB(240,220,255) },
    { name="Demon Pink", bg=Color3.fromRGB(20,4,14), sidebar=Color3.fromRGB(40,8,26), btn=Color3.fromRGB(95,15,60), accent=Color3.fromRGB(255,60,160), stroke=Color3.fromRGB(255,100,180), text=Color3.fromRGB(255,230,245) },
    { name="Checker Void", bg=Color3.fromRGB(6,14,8), sidebar=Color3.fromRGB(12,28,16), btn=Color3.fromRGB(22,65,32), accent=Color3.fromRGB(110,255,120), stroke=Color3.fromRGB(50,220,90), text=Color3.fromRGB(230,255,235) },
    { name="Skull Ivory", bg=Color3.fromRGB(16,16,18), sidebar=Color3.fromRGB(28,28,32), btn=Color3.fromRGB(55,55,62), accent=Color3.fromRGB(240,230,190), stroke=Color3.fromRGB(200,190,160), text=Color3.fromRGB(250,248,240) },
    { name="Inferno Red", bg=Color3.fromRGB(28,2,2), sidebar=Color3.fromRGB(48,6,6), btn=Color3.fromRGB(100,12,12), accent=Color3.fromRGB(255,70,40), stroke=Color3.fromRGB(255,50,50), text=Color3.fromRGB(255,235,230) },
}
local currentTheme = 1

local function blacklisted(n)
    n = n:lower()
    return n:find("barrier",1,true) or n:find("node",1,true) or n:find("writingbook",1,true)
        or n:find("writing book",1,true) or n:find("mesh",1,true) or n:find("spiritbox",1,true)
        or n:find("spirit box",1,true) or n:find("ghostwriting",1,true)
        or n:find("porcelain",1,true)
end

local function isGhost(n)
    n = n:lower()
    for _, k in ipairs(GHOSTS) do
        if n:find(k,1,true) then return true end
    end
    return false
end

for _, n in ipairs({"TarotXHubUI","TarotXLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- LOADING
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotXLoader"
L.ResetOnSpawn = false
local LF = Instance.new("Frame", L)
LF.Size = UDim2.new(0,260,0,80)
LF.Position = UDim2.new(0.5,-130,0.5,-40)
LF.BackgroundColor3 = Color3.fromRGB(18,6,28)
LF.BackgroundTransparency = 0.08
Instance.new("UICorner",LF).CornerRadius = UDim.new(0,12)
local LSt = Instance.new("UIStroke", LF)
LSt.Color = Color3.fromRGB(200,60,180)
LSt.Thickness = 2
local LT = Instance.new("TextLabel", LF)
LT.Size = UDim2.new(1,0,0,28)
LT.Position = UDim2.new(0,0,0,8)
LT.BackgroundTransparency = 1
LT.TextColor3 = Color3.fromRGB(255,200,255)
LT.Text = "Tarot X Hypnosis Loading..."
LT.Font = Enum.Font.GothamBold
LT.TextSize = 15
local LBg = Instance.new("Frame", LF)
LBg.Size = UDim2.new(0,220,0,10)
LBg.Position = UDim2.new(0.5,-110,0,48)
LBg.BackgroundColor3 = Color3.fromRGB(55,20,70)
Instance.new("UICorner",LBg).CornerRadius = UDim.new(1,0)
local LFill = Instance.new("Frame", LBg)
LFill.Size = UDim2.new(0,0,1,0)
LFill.BackgroundColor3 = Color3.fromRGB(220,60,140)
Instance.new("UICorner",LFill).CornerRadius = UDim.new(1,0)
TweenService:Create(LFill, TweenInfo.new(2.8), {Size = UDim2.new(1,0,1,0)}):Play()
task.wait(3.2)
L:Destroy()

-- BANNER
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame", BG)
Banner.Size = UDim2.new(0,330,0,42)
Banner.Position = UDim2.new(0.5,-165,0,10)
Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
Banner.BackgroundTransparency = 0.12
Banner.Visible = false
Instance.new("UICorner",Banner).CornerRadius = UDim.new(0,8)
local BText = Instance.new("TextLabel", Banner)
BText.Size = UDim2.new(1,0,1,0)
BText.BackgroundTransparency = 1
BText.TextColor3 = Color3.fromRGB(80,80,80)
BText.Text = "No Hunt Detected"
BText.Font = Enum.Font.GothamBold
BText.TextSize = 15
local TimerLbl = Instance.new("TextLabel", BG)
TimerLbl.Size = UDim2.new(0,220,0,24)
TimerLbl.Position = UDim2.new(0.5,-110,0,54)
TimerLbl.BackgroundTransparency = 1
TimerLbl.TextColor3 = Color3.new(1,1,1)
TimerLbl.Font = Enum.Font.GothamBold
TimerLbl.TextSize = 14
TimerLbl.Visible = false

-- ===== HYPNOSIS STYLE UI (SIDEBAR + CONTENT) =====
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotXHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,40,0,40)
Toggle.Position = UDim2.new(0,16,0,70)
Toggle.BackgroundColor3 = Color3.fromRGB(30,12,48)
Toggle.BackgroundTransparency = 0.08
Toggle.TextColor3 = Color3.fromRGB(230,120,255)
Toggle.Text = "-"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 24
Toggle.ZIndex = 5
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)
local TSt = Instance.new("UIStroke", Toggle)
TSt.Color = Color3.fromRGB(180,70,220)
TSt.Thickness = 1.5

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,520,0,330)
Main.Position = UDim2.new(0.5,-260,0.25,0)
Main.BackgroundColor3 = THEMES[1].bg
Main.BackgroundTransparency = 0.08
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,12)

local Shadow = Instance.new("Frame", Main)
Shadow.Size = UDim2.new(1,10,1,10)
Shadow.Position = UDim2.new(0,5,0,7)
Shadow.BackgroundColor3 = Color3.new(0,0,0)
Shadow.BackgroundTransparency = 0.55
Shadow.BorderSizePixel = 0
Shadow.ZIndex = 1
Instance.new("UICorner",Shadow).CornerRadius = UDim.new(0,12)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = THEMES[1].stroke
MainStroke.Thickness = 2
MainStroke.Transparency = 0.15

Main.Size = UDim2.new(0,0,0,0)
local openInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(Main, openInfo, {Size = UDim2.new(0,520,0,330)}):Play()

-- SIDEBAR
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0,110,1,0)
Sidebar.BackgroundColor3 = THEMES[1].sidebar
Sidebar.BackgroundTransparency = 0.05
Sidebar.BorderSizePixel = 0
Instance.new("UICorner",Sidebar).CornerRadius = UDim.new(0,12)

local Logo = Instance.new("ImageLabel", Sidebar)
Logo.Size = UDim2.new(0,42,0,42)
Logo.Position = UDim2.new(0,34,0,12)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://7733960981" -- You can replace with your uploaded eyeball tarot card image ID
Logo.ScaleType = Enum.ScaleType.Fit

local Title = Instance.new("TextLabel", Sidebar)
Title.Size = UDim2.new(1,0,0,32)
Title.Position = UDim2.new(0,0,0,58)
Title.BackgroundTransparency = 1
Title.TextColor3 = THEMES[1].text
Title.Text = "Tarot X\nHypnosis"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12

local tabNames = {"Home","Main","ESP","Evid","More","Theme"}
local tabBtns = {}
local activeTab = "Home"
local tabY = 96

for _, tname in ipairs(tabNames) do
    local b = Instance.new("TextButton", Sidebar)
    b.Size = UDim2.new(1,-12,0,30)
    b.Position = UDim2.new(0,6,0,tabY)
    b.BackgroundColor3 = THEMES[1].btn
    b.BackgroundTransparency = 0.15
    b.TextColor3 = THEMES[1].text
    b.Text = tname
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.BorderSizePixel = 0
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
    tabBtns[tname] = b
    tabY = tabY + 36
end

-- CONTENT AREA
local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1,-120,1,-16)
Content.Position = UDim2.new(0,116,0,8)
Content.BackgroundColor3 = THEMES[1].sidebar
Content.BackgroundTransparency = 0.25
Instance.new("UICorner",Content).CornerRadius = UDim.new(0,8)

local pages = {}
local function makePage(name)
    local p = Instance.new("Frame", Content)
    p.Size = UDim2.new(1,0,1,0)
    p.BackgroundTransparency = 1
    p.Visible = (name=="Home")
    pages[name] = p
    return p
end

-- HOME
local HomeP = makePage("Home")
local HT = Instance.new("TextLabel", HomeP)
HT.Size = UDim2.new(1,-16,0,40)
HT.Position = UDim2.new(0,8,0,14)
HT.BackgroundTransparency = 1
HT.TextColor3 = THEMES[1].accent
HT.Text = "Tarot X Hypnosis"
HT.Font = Enum.Font.GothamBold
HT.TextSize = 18
local HI = Instance.new("TextLabel", HomeP)
HI.Size = UDim2.new(1,-16,0,30)
HI.Position = UDim2.new(0,8,0,54)
HI.BackgroundTransparency = 1
HI.TextColor3 = THEMES[1].text
HI.Text = "Blair Helper Hub • Theme based on Tarot Cards"
HI.Font = Enum.Font.Gotham
HI.TextSize = 11
local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(0,150,0,30)
RemoveBtn.Position = UDim2.new(0,8,0,100)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140,30,50)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Remove / Unload"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 12
Instance.new("UICorner",RemoveBtn).CornerRadius = UDim.new(0,6)

-- MAIN
local MainP = makePage("Main")
local SpeedLabel = Instance.new("TextLabel", MainP)
SpeedLabel.Size = UDim2.new(1,-16,0,22)
SpeedLabel.Position = UDim2.new(0,8,0,6)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = THEMES[1].text
SpeedLabel.Text = "Speed: 16"
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextSize = 13

local curSpeed = 16
local function applySpeed()
    SpeedLabel.Text = "Speed: " .. curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end
local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0,70,0,28)
MinusS.Position = UDim2.new(0,8,0,32)
MinusS.BackgroundColor3 = THEMES[1].btn
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 12
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)
MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,70,0,28)
PlusS.Position = UDim2.new(0,84,0,32)
PlusS.BackgroundColor3 = THEMES[1].btn
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 12
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(50, curSpeed + 10) applySpeed() end)

local function makeMainBtn(txt,y,col)
    local b = Instance.new("TextButton", MainP)
    b.Size = UDim2.new(1,-16,0,30)
    b.Position = UDim2.new(0,8,0,y)
    b.BackgroundColor3 = col
    b.BackgroundTransparency = 0.1
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
    return b
end

local NVBtn = makeMainBtn("Night Vision: OFF", 66, THEMES[1].btn)
local HuntBtn = makeMainBtn("Hunt Detect: OFF", 100, THEMES[1].btn)
local RoomBtn = makeMainBtn("Freezing Room ESP: OFF", 134, THEMES[1].btn)

local ResLbl = Instance.new("TextLabel", MainP)
ResLbl.Size = UDim2.new(1,-16,0,20)
ResLbl.Position = UDim2.new(0,8,0,170)
ResLbl.BackgroundTransparency = 1
ResLbl.TextColor3 = THEMES[1].accent
ResLbl.Text = "Made by jimmiop • Tarot X Hypnosis"
ResLbl.Font = Enum.Font.GothamBold
ResLbl.TextSize = 10

-- ESP
local EspP = makePage("ESP")
local CursedBtn = Instance.new("TextButton", EspP)
CursedBtn.Size = UDim2.new(1,-16,0,32)
CursedBtn.Position = UDim2.new(0,8,0,10)
CursedBtn.BackgroundColor3 = THEMES[1].btn
CursedBtn.TextColor3 = Color3.new(1,1,1)
CursedBtn.Text = "Cursed Items ESP: OFF"
CursedBtn.Font = Enum.Font.GothamBold
CursedBtn.TextSize = 12
Instance.new("UICorner",CursedBtn).CornerRadius = UDim.new(0,6)

local GhostBtn = Instance.new("TextButton", EspP)
GhostBtn.Size = UDim2.new(1,-16,0,32)
GhostBtn.Position = UDim2.new(0,8,0,48)
GhostBtn.BackgroundColor3 = THEMES[1].btn
GhostBtn.TextColor3 = Color3.new(1,1,1)
GhostBtn.Text = "Ghost ESP: OFF"
GhostBtn.Font = Enum.Font.GothamBold
GhostBtn.TextSize = 12
Instance.new("UICorner",GhostBtn).CornerRadius = UDim.new(0,6)

local OrbBtn = Instance.new("TextButton", EspP)
OrbBtn.Size = UDim2.new(1,-16,0,32)
OrbBtn.Position = UDim2.new(0,8,0,86)
OrbBtn.BackgroundColor3 = THEMES[1].btn
OrbBtn.TextColor3 = Color3.new(1,1,1)
OrbBtn.Text = "Ghost Orb ESP: OFF"
OrbBtn.Font = Enum.Font.GothamBold
OrbBtn.TextSize = 12
Instance.new("UICorner",OrbBtn).CornerRadius = UDim.new(0,6)

-- EVIDENCE PAGE
local EvP = makePage("Evid")
local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1,-16,0,32)
EvidenceBtn.Position = UDim2.new(0,8,0,10)
EvidenceBtn.BackgroundColor3 = THEMES[1].btn
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 12
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,6)

-- MORE PAGE
local MoreP = makePage("More")
local moreScroll = Instance.new("ScrollingFrame", MoreP)
moreScroll.Size = UDim2.new(1,-8,1,-8)
moreScroll.Position = UDim2.new(0,4,0,4)
moreScroll.BackgroundTransparency = 1
moreScroll.ScrollBarThickness = 3
moreScroll.CanvasSize = UDim2.new(0,0,0,360)

local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
local evButtons = {}
local yPos = 4
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", moreScroll)
    btn.Size = UDim2.new(1,-8,0,26)
    btn.Position = UDim2.new(0,4,0,yPos)
    btn.BackgroundColor3 = THEMES[1].btn
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,5)
    btn.MouseButton1Click:Connect(function()
        evidenceState[key] = not (evidenceState[key] or false)
        btn.Text = label .. ": " .. (evidenceState[key] and "YES" or "NO")
        btn.BackgroundColor3 = evidenceState[key] and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 30
end

local GuessLbl = Instance.new("TextLabel", moreScroll)
GuessLbl.Size = UDim2.new(1,-8,0,120)
GuessLbl.Position = UDim2.new(0,4,0,yPos)
GuessLbl.BackgroundTransparency = 1
GuessLbl.TextColor3 = THEMES[1].accent
GuessLbl.Text = "Smart Helper: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top

-- THEME PAGE
local ThemeP = makePage("Theme")
local themeScroll = Instance.new("ScrollingFrame", ThemeP)
themeScroll.Size = UDim2.new(1,-8,1,-8)
themeScroll.Position = UDim2.new(0,4,0,4)
themeScroll.BackgroundTransparency = 1
themeScroll.ScrollBarThickness = 3
themeScroll.CanvasSize = UDim2.new(0,0,0,260)

local themeBtns = {}
local function applyTheme(idx)
    currentTheme = idx
    local T = THEMES[idx]
    Main.BackgroundColor3 = T.bg
    Sidebar.BackgroundColor3 = T.sidebar
    Content.BackgroundColor3 = T.sidebar
    MainStroke.Color = T.stroke
    Title.TextColor3 = T.text
    HT.TextColor3 = T.accent
    HI.TextColor3 = T.text
    SpeedLabel.TextColor3 = T.text
    ResLbl.TextColor3 = T.accent
    GuessLbl.TextColor3 = T.accent
    for _, b in pairs(tabBtns) do
        b.BackgroundColor3 = T.btn
        b.TextColor3 = T.text
    end
    for _, b in pairs(themeBtns) do b.BackgroundColor3 = T.btn; b.TextColor3 = T.text end
    for _, d in pairs(evButtons) do
        if not evidenceState[d.label] then
            d.btn.BackgroundColor3 = T.btn
        end
    end
end

local ty = 4
for i, T in ipairs(THEMES) do
    local b = Instance.new("TextButton", themeScroll)
    b.Size = UDim2.new(1,-8,0,26)
    b.Position = UDim2.new(0,4,0,ty)
    b.BackgroundColor3 = T.btn
    b.TextColor3 = T.text
    b.Text = "Theme "..i..": "..T.name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,5)
    b.MouseButton1Click:Connect(function() applyTheme(i) end)
    themeBtns[i] = b
    ty = ty + 30
end

-- TAB SWITCHING
local function switchTab(name)
    activeTab = name
    for k, p in pairs(pages) do p.Visible = (k == name) end
end
for name, btn in pairs(tabBtns) do
    btn.MouseButton1Click:Connect(function() switchTab(name) end)
end
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Toggle.Text = Main.Visible and "-" or "+"
end)

local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local evidenceOn = false
local tracked, EvGui = {}, nil
local coldestRoomName, coldestRoomTemp = "", 100
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName = ""
local lockedRoomTemp = 100
local lockedRoomPart = nil

local function getPart(v)
    if v:IsA("BasePart") and v.Position.Magnitude>0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart",true)
        if p and p.Position.Magnitude>0 then return p end
    end
    return nil
end

local function addESP(part,label,kind,fullModel)
    local key = fullModel or part
    if tracked[key] or not part:IsDescendantOf(workspace) then return end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Adornee = fullModel or part
        if kind=="ghost" then hl.FillColor=Color3.fromRGB(255,0,0) hl.OutlineColor=Color3.fromRGB(255,60,60)
        elseif kind=="room" then hl.FillColor=Color3.fromRGB(0,200,255) hl.OutlineColor=Color3.fromRGB(150,240,255)
        elseif kind=="orb" then hl.FillColor=Color3.fromRGB(0,255,150) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="emf" then hl.FillColor=Color3.fromRGB(255,200,0) hl.OutlineColor=Color3.new(1,1,1)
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
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,60,60) or kind=="room" and Color3.fromRGB(100,230,255) or kind=="orb" and Color3.fromRGB(100,255,180) or kind=="emf" and Color3.fromRGB(255,220,80) or Color3.fromRGB(255,80,140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        tracked[key] = {hl=hl,bb=bb,part=part,label=t}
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
        for _,v in ipairs(workspace:GetDescendants()) do
            if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
                local p = getPart(v)
                if p then addESP(p, v.Name, "ghost", v) end
            end
        end
    end
end

local function readThermometer()
    local temp = nil
    local char = player.Character
    if char then
        for _,tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                local tn = tool.Name:lower()
                if tn:find("thermo",1,true) then
                    for _,d in ipairs(tool:GetDescendants()) do
                        if d:IsA("TextLabel") then
                            local num = tonumber(d.Text:match("[-+]?%d+%.?%d*"))
                            if num then temp = num break end
                        end
                    end
                end
            end
        end
    end
    return temp
end

local function findHouseColdest()
    local bestT,bestP,bestN = 100,nil,""
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local vn = v.Name:lower()
            if vn:find("temp") or vn:find("thermo") then
                local val = tonumber(v.Value)
                if val and val < bestT and val >= -30 then
                    local par = v.Parent
                    local full = par and par:GetFullName() or ""
                    local low = full:lower()
                    if not low:find("outside") and not low:find("van") and not low:find("lobby") then
                        local p = par and getPart(par)
                        if p then bestT,bestP,bestN = val,p,par.Name end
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
    local houseT, houseP, houseN = findHouseColdest()
    if thermo and thermo <= 0 then
        if not roomLocked or thermo < lockedRoomTemp - 0.5 then
            roomLocked = true
            lockedRoomTemp = thermo
            lockedRoomName = houseN ~= "" and houseN or "Ghost Room"
            lockedRoomPart = houseP
            coldestRoomName = lockedRoomName
            coldestRoomTemp = lockedRoomTemp
        end
    elseif houseT and houseT <= 0 then
        if not roomLocked or houseT < lockedRoomTemp - 0.5 then
            roomLocked = true
            lockedRoomTemp = houseT
            lockedRoomPart = houseP
            lockedRoomName = houseN
            coldestRoomName = lockedRoomName
            coldestRoomTemp = lockedRoomTemp
        end
    else
        if roomLocked then
            coldestRoomName = lockedRoomName
            coldestRoomTemp = lockedRoomTemp
        elseif thermo and houseT then
            if thermo < houseT then
                coldestRoomTemp = thermo
                coldestRoomName = houseN ~= "" and houseN or "Current"
                lockedRoomPart = houseP
            else
                coldestRoomTemp = houseT
                coldestRoomName = houseN
                lockedRoomPart = houseP
            end
        elseif thermo then
            coldestRoomTemp = thermo
            coldestRoomName = "Thermometer"
        elseif houseP then
            coldestRoomTemp = houseT
            coldestRoomName = houseN
            lockedRoomPart = houseP
        else
            coldestRoomTemp = thermo or 5.4
            coldestRoomName = "N/A"
        end
    end
    return lockedRoomPart or houseP, coldestRoomTemp, coldestRoomName
end

local function scanEMF()
    local bestVal, bestPart, bestRoom = 0, nil, "N/A"
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local vn = v.Name:lower()
            if vn:find("emf") then
                local val = tonumber(v.Value) or 0
                if val > bestVal then bestVal = val; bestPart = v.Parent and getPart(v.Parent); bestRoom = v.Parent and v.Parent.Name or "N/A" end
            end
        end
    end
    if bestVal >= 5 then
        evidenceState.EMF5 = true; emfPartName = bestRoom
        if bestPart then addESP(bestPart, "EMF 5 | "..bestRoom, "emf") end
    end
    return bestVal, bestRoom
end

local function scanOrbs()
    if not orbOn then return end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl=="ghostorb" or nl=="ghost orb" then
            local p=getPart(v) if p then addESP(p,"ORB DETECTED","orb") end
        end
    end
end

CursedBtn.MouseButton1Click:Connect(function()
    espOn = not espOn
    CursedBtn.Text = espOn and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    CursedBtn.BackgroundColor3 = espOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    scanESP()
end)
GhostBtn.MouseButton1Click:Connect(function()
    ghostOn = not ghostOn
    GhostBtn.Text = ghostOn and "Ghost ESP: ON" or "Ghost ESP: OFF"
    GhostBtn.BackgroundColor3 = ghostOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    scanESP()
end)
NVBtn.MouseButton1Click:Connect(function()
    nvOn = not nvOn
    NVBtn.Text = nvOn and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = nvOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end
    if nvOn then
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"
        cc.Brightness = 0.12
        Lighting.Brightness = 1.25
        Lighting.Ambient = Color3.fromRGB(140,140,160)
        Lighting.OutdoorAmbient = Color3.fromRGB(140,140,160)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70)
    end
end)
HuntBtn.MouseButton1Click:Connect(function()
    huntOn = not huntOn
    HuntBtn.Text = huntOn and "Hunt Detect: ON" or "Hunt Detect: OFF"
    HuntBtn.BackgroundColor3 = huntOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    if not huntOn then
        Banner.Visible = false
        TimerLbl.Visible = false
    else
        Banner.Visible = true
        TimerLbl.Visible = false
        Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
        BText.Text = "No Hunt Detected"
        BText.TextColor3 = Color3.fromRGB(80,80,80)
    end
end)
RoomBtn.MouseButton1Click:Connect(function()
    roomOn = not roomOn
    RoomBtn.Text = roomOn and "Freezing Room ESP: ON" or "Freezing Room ESP: OFF"
    RoomBtn.BackgroundColor3 = roomOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    clearRoomESP()
    roomLocked = false; lockedRoomPart = nil
    if roomOn then
        local p,t,n = updateColdestRoom()
        if p then addESP(p, string.format("%s | %.1f C", n, t), "room"); roomTrackedKey = p end
    end
end)
OrbBtn.MouseButton1Click:Connect(function()
    orbOn = not orbOn
    OrbBtn.Text = orbOn and "Ghost Orb ESP: ON" or "Ghost Orb ESP: OFF"
    OrbBtn.BackgroundColor3 = orbOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    if orbOn then scanOrbs() end
end)

local function detectEvidenceStrict()
    local result = {EMF5=false, Writing=false, UV=false, SLS=false, GhostOrbs=false, SpiritBox=false, Water=false, Freezing=false}
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name
        if nl == "GhostWriting" or nl == "Writing" then result.Writing = true end
        if nl == "UVPrint" or nl == "Fingerprint" or nl == "Handprint" or nl == "Footprint" then result.UV = true end
        if nl == "Anomaly" or nl == "SLSAnomaly" or nl == "SLS" then result.SLS = true end
        if nl == "GhostOrb" or nl == "Orb" then result.GhostOrbs = true end
        if nl == "SpiritResponse" or nl == "SpiritBoxResponse" then result.SpiritBox = true end
    end
    local emfVal = scanEMF(); if emfVal >= 5 then result.EMF5 = true end
    if roomLocked or (thermoTemp and thermoTemp <= 0) or coldestRoomTemp <= 0 then result.Freezing = true end
    return result
end

local function updateEvidence()
    local det = detectEvidenceStrict()
    if det.EMF5 then evidenceState.EMF5 = true end
    if det.Writing then evidenceState.Writing = true end
    if det.UV then evidenceState.UV = true end
    if det.SLS then evidenceState.SLS = true end
    if det.GhostOrbs then evidenceState.GhostOrbs = true end
    if det.SpiritBox then evidenceState.SpiritBox = true end
    if det.Freezing then evidenceState.Freezing = true end
    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label .. ": " .. (on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    end
    if evidenceOn and EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then
            local texts = {
                "Freezing: "..(evidenceState.Freezing and "YES" or "NO")..string.format(" (%.1f C)", coldestRoomTemp),
                "EMF 5: "..(evidenceState.EMF5 and "YES" or "NO").." | "..emfPartName,
                "Writing: "..(evidenceState.Writing and "YES" or "NO"),
                "SLS: "..(evidenceState.SLS and "YES" or "NO"),
                "UV: "..(evidenceState.UV and "YES" or "NO"),
                "Orbs: "..(evidenceState.GhostOrbs and "YES" or "NO"),
                "Spirit: "..(evidenceState.SpiritBox and "YES" or "NO"),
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
    if #confirmed == 0 then
        GuessLbl.Text = "Smart Helper: Scanning...\nNo evidences confirmed yet."
        return
    end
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
    table.sort(scores, function(a,b)
        if a.match ~= b.match then return a.match > b.match end
        return a.mismatch < b.mismatch
    end)
    local top = {}
    for i=1,math.min(3,#scores) do
        if scores[i].match >= 2 then table.insert(top, scores[i].name.." ("..scores[i].match.."/"..scores[i].total..")") end
    end
    local text = "Confirmed: "..table.concat(confirmed, ", ").."\nPossible: "..(#top>0 and table.concat(top,", ") or "None yet").."\nEMF Part: "..emfPartName
    GuessLbl.Text = text
end

EvidenceBtn.MouseButton1Click:Connect(function()
    evidenceOn = not evidenceOn
    EvidenceBtn.Text = evidenceOn and "Evidence Panel: ON" or "Evidence Panel: OFF"
    EvidenceBtn.BackgroundColor3 = evidenceOn and Color3.fromRGB(35,140,100) or THEMES[currentTheme].btn
    if evidenceOn then
        if EvGui then EvGui:Destroy() end
        EvGui = Instance.new("ScreenGui", game.CoreGui)
        EvGui.Name = "TarotEvidence"
        EvGui.ResetOnSpawn = false
        local f = Instance.new("Frame", EvGui)
        f.Name = "Panel"
        f.Size = UDim2.new(0,240,0,270)
        f.Position = UDim2.new(0.5,-120,0.5,-135)
        f.BackgroundColor3 = THEMES[currentTheme].sidebar
        f.BackgroundTransparency = 0.1
        f.Active = true; f.Draggable = true
        Instance.new("UICorner",f).CornerRadius = UDim.new(0,10)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,24)
        tt.Position = UDim2.new(0,0,0,6)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = THEMES[currentTheme].accent
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 15
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-16,0,22)
            l.Position = UDim2.new(0,8,0,30+(i-1)*24)
            l.BackgroundTransparency = 1
            l.TextColor3 = THEMES[currentTheme].text
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Font = Enum.Font.Gotham
            l.TextSize = 12
        end
        updateEvidence()
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

local huntStart,huntActive,lastHuntCheck,lastSeenHunt = 0,false,0,0

RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end

    if huntOn then
        if tick()-lastHuntCheck > 0.5 then
            lastHuntCheck = tick()
            local soundHunt = false
            for _,v in ipairs(game:GetDescendants()) do
                if v:IsA("Sound") and v.IsPlaying then
                    local nl = v.Name:lower()
                    if nl:find("dub",1,true) or nl:find("heart",1,true) or nl:find("hunt",1,true) then soundHunt = true break end
                end
            end
            local activeGhost = false
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
            for _,v in ipairs(workspace:GetDescendants()) do
                if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
                    local p = getPart(v)
                    if p and myPos then
                        local isVisible = true
                        if v:IsA("Model") then
                            for _,d in ipairs(v:GetDescendants()) do if d:IsA("BasePart") and d.Transparency >= 0.9 then isVisible = false end end
                        elseif v:IsA("BasePart") and v.Transparency >= 0.9 then isVisible = false end
                        if isVisible then
                            local dist = (p.Position - myPos).Magnitude
                            local vel = p.AssemblyLinearVelocity.Magnitude
                            if dist < 45 or (dist < 70 and vel > 6) then activeGhost = true break end
                        end
                    end
                end
            end
            if soundHunt or activeGhost then
                lastSeenHunt = tick()
                if not huntActive then
                    huntActive = true
                    huntStart = tick()
                    Banner.BackgroundColor3 = Color3.fromRGB(180,10,30)
                    BText.Text = "GHOST IS HUNTING"
                    BText.TextColor3 = Color3.new(1,1,1)
                    TimerLbl.Visible = true
                end
            elseif huntActive and tick()-lastSeenHunt > 3 then
                huntActive = false
                Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
                BText.Text = "No Hunt Detected"
                BText.TextColor3 = Color3.fromRGB(80,80,80)
                TimerLbl.Visible = false
                TimerLbl.Text = ""
            end
        end
        if huntActive then TimerLbl.Text = string.format("Hunting: %.0fs",tick()-huntStart) end
    end

    if (espOn or ghostOn) and tick()%1<0.05 then
        for key,d in pairs(tracked) do
            if not d.part or not d.part.Parent then
                pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end)
                tracked[key] = nil
            else
                if d.label and isGhost(d.part.Name) then
                    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
                    local dist = myPos and (d.part.Position - myPos).Magnitude or 0
                    local vel = d.part.AssemblyLinearVelocity.Magnitude
                    d.label.Text = string.format("%s | %d studs | Spd:%d", d.part.Name, dist, vel)
                end
            end
        end
        scanESP()
    end
    if orbOn and tick()%2<0.05 then scanOrbs() end
    if roomOn and tick()%1<0.05 then
        local p,t,n = updateColdestRoom()
        if p then
            if roomTrackedKey ~= p then
                clearRoomESP()
                addESP(p,string.format("%s | %.1f C",n,t),"room")
                roomTrackedKey = p
            else
                if tracked[p] and tracked[p].label then tracked[p].label.Text = string.format("%s | %.1f C", n, t) end
            end
        end
    end
    if tick()%0.5<0.05 then updateEvidence(); updateSmartHelper() end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _,d in pairs(tracked) do pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end) end
    BG:Destroy(); if EvGui then EvGui:Destroy() end; Gui:Destroy()
end)
