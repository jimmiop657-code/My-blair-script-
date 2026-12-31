print("TAROT UI v60.0 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

-- ==========================================
-- 1. BLAIR GHOSTS (22 with Perchta)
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
    ["Perchta"] = {"Freezing","UV","Writing"},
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
    ["Perchta"] = "New ghost (not standard model) / Freezing + UV + Writing",
}

local BLAIR_GHOST_MODELS = {
    "banshee","demon","faejkur","harrow","lament","mare","nook",
    "poltergeist","revenant","shade","spirit","strigoi","vuult",
    "wraith","yama","yurei","zozo","jiangshi","phantom","oni","krasue",
    "clown","dreamlurker","martyr","cryptic","smiley",
    "harold","ikiryo","hunchback","gunch","scarecrow","skull trooper",
    "headless","evil santa","krampus","huntress"
}

local CURSED_CLEAN_NAMES = {
    boobo = "Boo Boo Doll", booboo = "Boo Boo Doll", booboodoll = "Boo Boo Doll", ["boo boo doll"] = "Boo Boo Doll",
    fusebox = "Fuse Box", ["fuse box"] = "Fuse Box",
    spiritboard = "Spirit Board", ["spirit board"] = "Spirit Board", ouijaboard = "Spirit Board",
    tarotcard = "Tarot Card", tarotcards = "Tarot Card", ["tarot card"] = "Tarot Card", ["tarot cards"] = "Tarot Card",
    summoningcircle = "Summoning Circle", ["summoning circle"] = "Summoning Circle",
    musicbox = "Music Box", ["music box"] = "Music Box",
    altar = "Altar"
}

local CURSED = {
    BooBooDoll=true, ["Boo Boo Doll"]=true, BooBoo=true, BooBooDoll=true,
    FuseBox=true, ["Fuse Box"]=true, Generator=true, Breaker=true, ElectricalBox=true,
    SpiritBoard=true, ["Spirit Board"]=true, OuijaBoard=true,
    TarotCard=true, TarotCards=true, ["Tarot Card"]=true, ["Tarot Cards"]=true,
    SummoningCircle=true, ["Summoning Circle"]=true, Altar=true,
    MusicBox=true, ["Music Box"]=true
}

local CURSED_LOOKUP = {}
for k in pairs(CURSED) do CURSED_LOOKUP[string.lower(tostring(k)):gsub("[_%-%s]","")] = true end
for k in pairs(CURSED_CLEAN_NAMES) do CURSED_LOOKUP[string.lower(tostring(k)):gsub("[_%-%s]","")] = true end

-- ==========================================
-- 2. STATE VARIABLES & FORWARD DECLS
-- ==========================================
local evidenceState = {
    EMF5=false, Freezing=false, Writing=false, UV=false,
    GhostOrbs=false, SpiritBox=false, SLS=false, Water=false, Salt=false,
}
local manualEv = {}
local emfPartName = "N/A"
local slsPartName = "N/A"
local playerSanity = "100%"
local simulatedSanity = 100
local flickerCount, objectThrowCount, huntCount = 0, 0, 0
local singingDetected, revenantHint, strigoiHint = false, false, false

local espOn, ghostOn, roomOn, orbOn, huntOn = false, false, false, false, false
local fullbrightOn, smoothCamOn, genEspOn, slsEspOn, emfEspOn, writingEspOn = false, false, false, false, true, false
local infiniteStaminaOn, doubleStaminaOn, freePassOn = false, false, false
local evidenceOn = false
local curSpeed = 16

local huntStart, huntActive, lastSeenHunt = 0, false, 0
local coldestRoomName, coldestRoomTemp, thermoTemp = "N/A", 10, nil
local currentRoomParts, currentRoomRoot = {}, nil
local roomLocked, lockedRoomTemp, lockedRoomName, lockedRoomPart, lockedRoomRoot = false, 10, "", nil, nil
local roomTrackedKey = nil
local roomBoxPart, roomBoxHighlight, roomBoxBillboard = nil, nil, nil

local platformY = 10
local triggerDistance = 45
local wallSize = 60
local unkillableEnabled = false
local aiAutoTrigger = true
local autoLifted = false
local isPlatformLifted = false
local savedGroundCFrame = nil
local wallPart, wallHighlight, wallBillboard = nil, nil, nil
local wallTopY, wallCenterXZ = nil, nil
local camIndex = 0

local tracked = {}
local EvGui, EvPanel = nil, nil
local UnkGui = nil
local cachedGhosts, cachedCursed, cachedGenerators, cachedOrbs, cachedSLS, cachedBooks, cachedEMF, cachedTemps, cachedUV, cachedSpiritResp = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
local lastObjectPositions = {}

-- Forward declarations for functions used in UI callbacks
local updateColdestRoom, clearRoomESP, applyCoolestRoomESP, syncESP, openEvidencePanel, createUnkPanel

for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence","TarotSanityPanel","TarotUnkPanel","TarotWallPlatform"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end
for _, o in ipairs(workspace:GetChildren()) do
    if o.Name == "TarotInvisibleWall" or o.Name == "TarotRoomESPBox" then pcall(function() o:Destroy() end) end
end

-- ==========================================
-- 3. STRICT HELPERS
-- ==========================================
local function normalizeName(n)
    return string.lower(tostring(n)):gsub("[_%-%s]", "")
end

local function isInsideTool(v)
    local p = v
    while p and p ~= workspace do
        if p:IsA("Tool") then return true end
        p = p.Parent
    end
    return false
end

local function isHousePath(v)
    if not v then return false end
    local full = string.lower(v:GetFullName())
    return (full:find("outside",1,true) or full:find("van",1,true) or full:find("lobby",1,true)
        or full:find("template",1,true) or full:find("storage",1,true) or full:find("prefab",1,true)) ~= nil
end

local function isGhostModelStrict(v)
    if not v then return false end
    if isInsideTool(v) then return false end
    local raw = tostring(v.Name)
    local nl = string.lower(raw)
    local norm = normalizeName(raw)

    if nl:find("monitor",1,true) or nl:find("snowman",1,true) or nl:find("camera",1,true)
       or nl:find("writing",1,true) or nl:find("book",1,true) or nl:find("door",1,true)
       or nl:find("table",1,true) or nl:find("chair",1,true) or nl:find("prop",1,true)
       or nl:find("item",1,true) or nl:find("boo",1,true) or nl:find("doll",1,true)
       or nl:find("music",1,true) or nl:find("tarot",1,true) or nl:find("board",1,true)
       or nl:find("anomaly",1,true) or nl:find("sls",1,true) or nl:find("orb",1,true)
       or nl:find("salt",1,true) or nl:find("generator",1,true) or nl:find("breaker",1,true)
       or nl:find("fuse",1,true) or nl:find("circle",1,true) or nl:find("altar",1,true)
       or nl:find("hunting",1,true) or nl:find("barrier",1,true) or nl:find("node",1,true)
       or nl:find("mesh",1,true) or nl:find("porcelain",1,true) or nl:find("trigger",1,true)
       or nl:find("sensor",1,true) or nl:find("tarotinvisiblewall",1,true) or nl:find("tarotroomespbox",1,true) then
        return false
    end

    if not (v:IsA("Model") or v:IsA("BasePart")) then return false end

    if v:IsA("Model") then
        local okAttr, attrs = pcall(function() return v:GetAttributes() end)
        if okAttr and attrs then
            for k, a in pairs(attrs) do
                local kl = string.lower(tostring(k))
                if kl:find("ghost",1,true) or kl:find("entity",1,true) then
                    if type(a) == "string" and #a > 0 then return true end
                    if a == true then return true end
                end
            end
        end
        if v:FindFirstChildOfClass("Humanoid") then return true end
    end

    for _, gn in ipairs(BLAIR_GHOST_MODELS) do
        local gl = string.lower(gn)
        if gl == "spirit" or gl == "oni" or gl == "mare" or gl == "nook" or gl == "shade" then
            if nl == gl or norm == gl then
                if gl == "spirit" and (nl:find("box",1,true) or nl:find("board",1,true) or nl:find("camera",1,true)) then
                    return false
                end
                return v:IsA("Model")
            end
        else
            if nl == gl or nl:find(gl, 1, true) then
                return v:IsA("Model") or (v:IsA("BasePart") and v.Parent and not v.Parent:IsA("Model"))
            end
        end
    end

    if nl == "ghost" or nl == "ghostmodel" or nl == "ghostentity" or nl == "blairghost" then
        return v:IsA("Model")
    end
    return false
end

local function getActualGhostName(model)
    if not model then return "Ghost" end
    local raw = tostring(model.Name)
    local nl = string.lower(raw)
    if model:IsA("Model") then
        local okAttr, attrs = pcall(function() return model:GetAttributes() end)
        if okAttr and attrs then
            for k, a in pairs(attrs) do
                local kl = string.lower(tostring(k))
                if (kl:find("ghosttype") or kl:find("ghostname") or kl:find("type")) and type(a)=="string" and #a>0 then
                    return a
                end
            end
        end
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("StringValue") then
                local dn = string.lower(d.Name)
                if (dn:find("ghost") or dn:find("type") or dn:find("name")) and #d.Value > 0 then return d.Value end
            end
        end
    end
    if nl ~= "ghost" and nl ~= "ghostmodel" and nl ~= "ghostentity" and nl ~= "blairghost" then
        for _, gn in ipairs(BLAIR_GHOST_MODELS) do
            local gl = string.lower(gn)
            if nl:find(gl, 1, true) and not (gl == "spirit" and nl:find("box",1,true)) then
                return gn:sub(1,1):upper() .. gn:sub(2)
            end
        end
        if nl ~= "ghost" then return raw end
    end
    if model:IsA("Model") then
        for _, c in ipairs(model:GetChildren()) do
            if c:IsA("Model") and string.lower(c.Name) ~= "ghost" then
                for _, gn in ipairs(BLAIR_GHOST_MODELS) do
                    if string.lower(c.Name):find(gn,1,true) then
                        return gn:sub(1,1):upper() .. gn:sub(2)
                    end
                end
            end
        end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum and hum.DisplayName and #hum.DisplayName > 0 and hum.DisplayName ~= "Humanoid" then
            return hum.DisplayName
        end
    end
    return raw ~= "" and raw or "Ghost"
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

local function playerRootPos()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.Position or nil
end

-- ==========================================
-- 4. 10-SECOND LOADER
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
LTitle.Text = "TAROT UI v60.0 Loading..."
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
TweenService:Create(LFill, TweenInfo.new(9.5, Enum.EasingStyle.Linear), {Size = UDim2.new(1, 0, 1, 0)}):Play()

local loadSteps = {
    "Connecting to Blair Engine...",
    "Loading Invisible Wall Platform...",
    "Fixing Strict Ghost & SLS Filter...",
    "Syncing Room Freezing Lock...",
    "Finalizing Tarot UI v60.0..."
}
task.spawn(function()
    for i, step in ipairs(loadSteps) do
        LSub.Text = string.format("%s (%d%%)", step, math.floor((i / #loadSteps) * 95))
        task.wait(1.9)
    end
end)
task.spawn(function()
    task.wait(9.7)
    LSub.Text = "Ready! 100%"
    task.wait(0.3)
    if LF then LF.BackgroundTransparency = 1; task.wait(0.2) end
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
-- 6. MAIN UI (v58 unchanged)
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
Title.Text = "TAROT UI  v60.0"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 12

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
    b.TextSize = 16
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

local HomeTab, HomeInd = makeSideBtn("H", 8)
local MainTab, MainInd = makeSideBtn("*", 50)
local EspTab,  EspInd  = makeSideBtn("O", 92)
local EvTab,   EvInd   = makeSideBtn("+", 134)
local MoreTab, MoreInd = makeSideBtn("G", 176)

local function makeScrollPage(canvasHeight)
    local p = Instance.new("ScrollingFrame", Content)
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(190, 60, 140)
    p.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 480)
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
    local function render()
        if state then
            sw.BackgroundColor3 = Color3.fromRGB(195, 45, 125)
            dot.Position = UDim2.new(1, -13, 0, 2)
            dot.BackgroundColor3 = Color3.new(1, 1, 1)
            statusLbl.Text = "ON"
            statusLbl.TextColor3 = Color3.fromRGB(255, 95, 155)
        else
            sw.BackgroundColor3 = Color3.fromRGB(42, 24, 62)
            dot.Position = UDim2.new(0, 2, 0, 2)
            dot.BackgroundColor3 = Color3.fromRGB(140, 115, 165)
            statusLbl.Text = "OFF"
            statusLbl.TextColor3 = Color3.fromRGB(150, 125, 175)
        end
    end
    render()

    row.MouseButton1Click:Connect(function()
        state = not state
        render()
        if callback then callback(state) end
    end)
    return row, y + 40
end

-- ==========================================
-- 7. INVISIBLE WALL PLATFORM
-- ==========================================
local function destroyWallPlatform()
    if wallBillboard then pcall(function() wallBillboard:Destroy() end); wallBillboard = nil end
    if wallHighlight then pcall(function() wallHighlight:Destroy() end); wallHighlight = nil end
    if wallPart then pcall(function() wallPart:Destroy() end); wallPart = nil end
    for _, o in ipairs(workspace:GetChildren()) do
        if o.Name == "TarotInvisibleWall" then pcall(function() o:Destroy() end) end
    end
end

local function updateWallVisuals()
    if not wallPart then return end
    local centerXZ = wallCenterXZ or Vector3.new(0,0,0)
    local thickness = 4
    wallPart.Size = Vector3.new(wallSize, thickness, wallSize)
    wallPart.Position = Vector3.new(centerXZ.X, wallTopY - thickness/2, centerXZ.Z)
    wallPart.Anchored = true
    if wallBillboard then
        local lbl = wallBillboard:FindFirstChildWhichIsA("TextLabel")
        if lbl then lbl.Text = string.format("Unkillable Wall | %d studs", wallSize) end
    end
end

local function createWallPlatform(cf)
    destroyWallPlatform()
    wallTopY = cf.Position.Y + platformY
    wallCenterXZ = Vector3.new(cf.Position.X, 0, cf.Position.Z)
    local thickness = 4

    local p = Instance.new("Part")
    p.Name = "TarotInvisibleWall"
    p.Size = Vector3.new(wallSize, thickness, wallSize)
    p.Position = Vector3.new(wallCenterXZ.X, wallTopY - thickness/2, wallCenterXZ.Z)
    p.Anchored = true
    p.CanCollide = true
    p.CanTouch = false
    p.Transparency = 1
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    pcall(function() p.Parent = workspace end)
    wallPart = p

    local hl = Instance.new("Highlight")
    hl.Adornee = p
    hl.FillColor = Color3.fromRGB(0, 255, 90)
    hl.OutlineColor = Color3.fromRGB(0, 255, 0)
    hl.FillTransparency = 0.72
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = p
    wallHighlight = hl

    local bb = Instance.new("BillboardGui")
    bb.Adornee = p
    bb.Size = UDim2.new(0, 180, 0, 20)
    bb.StudsOffset = Vector3.new(0, thickness/2 + 1, 0)
    bb.AlwaysOnTop = true
    bb.Parent = p
    local tl = Instance.new("TextLabel", bb)
    tl.Size = UDim2.new(1,0,1,0)
    tl.BackgroundTransparency = 1
    tl.TextColor3 = Color3.fromRGB(80, 255, 120)
    tl.TextStrokeTransparency = 0.3
    tl.Text = string.format("Unkillable Wall | %d studs", wallSize)
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 11
    wallBillboard = bb
end

local function liftPlatformInstant()
    if not unkillableEnabled then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end

    if not isPlatformLifted then
        savedGroundCFrame = hrp.CFrame
        isPlatformLifted = true
    end

    createWallPlatform(savedGroundCFrame)

    local targetPos = Vector3.new(savedGroundCFrame.Position.X, wallTopY + 3.2, savedGroundCFrame.Position.Z)
    hrp.Anchored = false
    hrp.CFrame = CFrame.new(targetPos, targetPos + savedGroundCFrame.LookVector * 5)
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)

    h.PlatformStand = false
    pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
    h.BreakJointsOnDeath = false
    h.MaxHealth = 1000000000
    h.Health = 1000000000
    h.WalkSpeed = curSpeed
end

local function lowerPlatformInstant()
    destroyWallPlatform()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    isPlatformLifted = false
    autoLifted = false
    wallTopY = nil
    wallCenterXZ = nil

    if hrp then
        hrp.Anchored = false
        if savedGroundCFrame then hrp.CFrame = savedGroundCFrame end
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    end
    if h then
        h.PlatformStand = false
        pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
        h.MaxHealth = 100
        h.Health = 100
    end
    savedGroundCFrame = nil
end

local function lowerPlatformSmooth()
    if not isPlatformLifted then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then lowerPlatformInstant(); return end
    autoLifted = false
    task.spawn(function()
        local startCF = hrp.CFrame
        local endCF = savedGroundCFrame or (startCF - Vector3.new(0, platformY, 0))
        for i = 1, 12 do
            if not hrp or not hrp.Parent or autoLifted or not unkillableEnabled then break end
            hrp.CFrame = startCF:Lerp(endCF, i / 12)
            if h then h.Health = h.MaxHealth end
            task.wait(0.05)
        end
        if hrp and hrp.Parent and not autoLifted then
            lowerPlatformInstant()
        end
    end)
end

createUnkPanel = function()
    if UnkGui then UnkGui:Destroy() end
    UnkGui = Instance.new("ScreenGui", game.CoreGui)
    UnkGui.Name = "TarotUnkPanel"
    UnkGui.ResetOnSpawn = false
    UnkGui.DisplayOrder = 30

    local f = Instance.new("Frame", UnkGui)
    f.Name = "UnkFrame"
    f.Size = UDim2.new(0, 224, 0, 182)
    f.Position = UDim2.new(1, -244, 0.32, 0)
    f.BackgroundColor3 = Color3.fromRGB(18, 9, 28)
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", f)
    st.Color = Color3.fromRGB(190, 50, 130)
    st.Thickness = 1.5

    local hdr = Instance.new("Frame", f)
    hdr.Size = UDim2.new(1, 0, 0, 24)
    hdr.BackgroundColor3 = Color3.fromRGB(26, 13, 42)
    Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 10)
    local ht = Instance.new("TextLabel", hdr)
    ht.Size = UDim2.new(1, -28, 1, 0)
    ht.Position = UDim2.new(0, 8, 0, 0)
    ht.BackgroundTransparency = 1
    ht.Text = "Unkillable Wall Settings"
    ht.TextColor3 = Color3.fromRGB(255, 160, 225)
    ht.Font = Enum.Font.GothamBold
    ht.TextSize = 11
    ht.TextXAlignment = Enum.TextXAlignment.Left
    local cl = Instance.new("TextButton", hdr)
    cl.Size = UDim2.new(0, 20, 0, 20)
    cl.Position = UDim2.new(1, -22, 0, 2)
    cl.BackgroundColor3 = Color3.fromRGB(65, 20, 40)
    cl.Text = "X"
    cl.TextColor3 = Color3.new(1,1,1)
    cl.Font = Enum.Font.GothamBold
    cl.TextSize = 10
    cl.Active = true
    Instance.new("UICorner", cl).CornerRadius = UDim.new(0, 4)
    cl.MouseButton1Click:Connect(function()
        if UnkGui then UnkGui.Enabled = false end
    end)

    local aiBtn = Instance.new("TextButton", f)
    aiBtn.Size = UDim2.new(1, -14, 0, 22)
    aiBtn.Position = UDim2.new(0, 7, 0, 28)
    aiBtn.BackgroundColor3 = aiAutoTrigger and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(55, 22, 85)
    aiBtn.TextColor3 = Color3.new(1,1,1)
    aiBtn.Text = "AI Auto Trigger: " .. (aiAutoTrigger and "ON" or "OFF")
    aiBtn.Font = Enum.Font.GothamBold
    aiBtn.TextSize = 10
    aiBtn.Active = true
    Instance.new("UICorner", aiBtn).CornerRadius = UDim.new(0, 5)

    local yLbl = Instance.new("TextLabel", f)
    yLbl.Size = UDim2.new(1, -12, 0, 16)
    yLbl.Position = UDim2.new(0, 8, 0, 53)
    yLbl.BackgroundTransparency = 1
    yLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
    yLbl.Text = "Platform Y Height: " .. platformY .. " studs"
    yLbl.Font = Enum.Font.GothamBold
    yLbl.TextSize = 10
    yLbl.TextXAlignment = Enum.TextXAlignment.Left

    local ym = Instance.new("TextButton", f)
    ym.Size = UDim2.new(0, 66, 0, 20)
    ym.Position = UDim2.new(0, 8, 0, 71)
    ym.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
    ym.Text = "-10 Y"
    ym.TextColor3 = Color3.new(1,1,1)
    ym.Font = Enum.Font.GothamBold
    ym.TextSize = 10
    ym.Active = true
    Instance.new("UICorner", ym).CornerRadius = UDim.new(0, 5)

    local yp = Instance.new("TextButton", f)
    yp.Size = UDim2.new(0, 66, 0, 20)
    yp.Position = UDim2.new(0, 80, 0, 71)
    yp.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
    yp.Text = "+10 Y"
    yp.TextColor3 = Color3.new(1,1,1)
    yp.Font = Enum.Font.GothamBold
    yp.TextSize = 10
    yp.Active = true
    Instance.new("UICorner", yp).CornerRadius = UDim.new(0, 5)

    local wLbl = Instance.new("TextLabel", f)
    wLbl.Size = UDim2.new(1, -12, 0, 16)
    wLbl.Position = UDim2.new(0, 8, 0, 95)
    wLbl.BackgroundTransparency = 1
    wLbl.TextColor3 = Color3.fromRGB(160, 255, 200)
    wLbl.Text = "Invisible Wall Size: " .. wallSize .. " studs"
    wLbl.Font = Enum.Font.GothamBold
    wLbl.TextSize = 10
    wLbl.TextXAlignment = Enum.TextXAlignment.Left

    local wm = Instance.new("TextButton", f)
    wm.Size = UDim2.new(0, 66, 0, 20)
    wm.Position = UDim2.new(0, 8, 0, 113)
    wm.BackgroundColor3 = Color3.fromRGB(30, 90, 55)
    wm.Text = "-20 Size"
    wm.TextColor3 = Color3.new(1,1,1)
    wm.Font = Enum.Font.GothamBold
    wm.TextSize = 10
    wm.Active = true
    Instance.new("UICorner", wm).CornerRadius = UDim.new(0, 5)

    local wp = Instance.new("TextButton", f)
    wp.Size = UDim2.new(0, 66, 0, 20)
    wp.Position = UDim2.new(0, 80, 0, 113)
    wp.BackgroundColor3 = Color3.fromRGB(30, 90, 55)
    wp.Text = "+20 Size"
    wp.TextColor3 = Color3.new(1,1,1)
    wp.Font = Enum.Font.GothamBold
    wp.TextSize = 10
    wp.Active = true
    Instance.new("UICorner", wp).CornerRadius = UDim.new(0, 5)

    local dLbl = Instance.new("TextLabel", f)
    dLbl.Size = UDim2.new(1, -12, 0, 16)
    dLbl.Position = UDim2.new(0, 8, 0, 137)
    dLbl.BackgroundTransparency = 1
    dLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
    dLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
    dLbl.Font = Enum.Font.GothamBold
    dLbl.TextSize = 10
    dLbl.TextXAlignment = Enum.TextXAlignment.Left

    local dm = Instance.new("TextButton", f)
    dm.Size = UDim2.new(0, 66, 0, 20)
    dm.Position = UDim2.new(0, 8, 0, 155)
    dm.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
    dm.Text = "-5 Dist"
    dm.TextColor3 = Color3.new(1,1,1)
    dm.Font = Enum.Font.GothamBold
    dm.TextSize = 10
    dm.Active = true
    Instance.new("UICorner", dm).CornerRadius = UDim.new(0, 5)

    local dp = Instance.new("TextButton", f)
    dp.Size = UDim2.new(0, 66, 0, 20)
    dp.Position = UDim2.new(0, 80, 0, 155)
    dp.BackgroundColor3 = Color3.fromRGB(55, 22, 85)
    dp.Text = "+5 Dist"
    dp.TextColor3 = Color3.new(1,1,1)
    dp.Font = Enum.Font.GothamBold
    dp.TextSize = 10
    dp.Active = true
    Instance.new("UICorner", dp).CornerRadius = UDim.new(0, 5)

    aiBtn.MouseButton1Click:Connect(function()
        aiAutoTrigger = not aiAutoTrigger
        aiBtn.Text = "AI Auto Trigger: " .. (aiAutoTrigger and "ON" or "OFF")
        aiBtn.BackgroundColor3 = aiAutoTrigger and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(55, 22, 85)
        if not aiAutoTrigger and autoLifted then lowerPlatformSmooth() end
    end)
    ym.MouseButton1Click:Connect(function()
        platformY = math.max(5, platformY - 10)
        yLbl.Text = "Platform Y Height: " .. platformY .. " studs"
        if isPlatformLifted and savedGroundCFrame then
            wallTopY = savedGroundCFrame.Position.Y + platformY
            updateWallVisuals()
            local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(hrp.Position.X, wallTopY + 3.2, hrp.Position.Z) end
        end
    end)
    yp.MouseButton1Click:Connect(function()
        platformY = math.min(250, platformY + 10)
        yLbl.Text = "Platform Y Height: " .. platformY .. " studs"
        if isPlatformLifted and savedGroundCFrame then
            wallTopY = savedGroundCFrame.Position.Y + platformY
            updateWallVisuals()
            local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(hrp.Position.X, wallTopY + 3.2, hrp.Position.Z) end
        end
    end)
    wm.MouseButton1Click:Connect(function()
        wallSize = math.max(20, wallSize - 20)
        wLbl.Text = "Invisible Wall Size: " .. wallSize .. " studs"
        if isPlatformLifted then updateWallVisuals() end
    end)
    wp.MouseButton1Click:Connect(function()
        wallSize = math.min(200, wallSize + 20)
        wLbl.Text = "Invisible Wall Size: " .. wallSize .. " studs"
        if isPlatformLifted then updateWallVisuals() end
    end)
    dm.MouseButton1Click:Connect(function()
        triggerDistance = math.max(5, triggerDistance - 5)
        dLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
    end)
    dp.MouseButton1Click:Connect(function()
        triggerDistance = math.min(250, triggerDistance + 5)
        dLbl.Text = "Trigger Distance: " .. triggerDistance .. " studs"
    end)
end

-- ==========================================
-- 8. SANITY & CAMERA ACCESS
-- ==========================================
local function readPlayerSanityReal(pl)
    local okA, attrs = pcall(function() return pl:GetAttributes() end)
    if okA and attrs then
        for k, v in pairs(attrs) do
            local kl = string.lower(tostring(k))
            if kl:find("sanity",1,true) and type(v) == "number" then
                if v > 1 and v <= 100 then return math.floor(v) .. "%" end
                if v > 0 and v <= 1 then return math.floor(v * 100) .. "%" end
            end
        end
    end
    local function scanContainer(c)
        if not c then return nil end
        for _, d in ipairs(c:GetChildren()) do
            local dn = string.lower(tostring(d.Name))
            if dn:find("sanity",1,true) then
                if d:IsA("NumberValue") or d:IsA("IntValue") then
                    local val = tonumber(d.Value)
                    if val and val > 0 then
                        if val > 1 and val <= 100 then return math.floor(val) .. "%" end
                        if val <= 1 then return math.floor(val * 100) .. "%" end
                    end
                elseif d:IsA("StringValue") then
                    local num = tonumber(tostring(d.Value):match("[-+]?%d+%.?%d*"))
                    if num and num > 0 then return math.floor(num) .. "%" end
                end
            end
        end
        return nil
    end
    local s1 = scanContainer(pl); if s1 then return s1 end
    if pl.Character then local s2 = scanContainer(pl.Character); if s2 then return s2 end end
    local pg = pl:FindFirstChild("PlayerGui")
    if pg then
        for _, d in ipairs(pg:GetChildren()) do
            local name = string.lower(tostring(d.Name))
            if name:find("sanity",1,true) or name:find("journal",1,true) then
                for _, x in ipairs(d:GetDescendants()) do
                    if x:IsA("TextLabel") and x.Visible then
                        local t = string.lower(x.Text)
                        if t:find("sanity",1,true) then
                            local num = tonumber(t:match("(%d+)%%"))
                            if num and num > 0 then return num .. "%" end
                        end
                    end
                end
            end
        end
    end
    if huntActive then simulatedSanity = math.max(10, simulatedSanity - 0.5)
    elseif simulatedSanity < 100 then simulatedSanity = math.min(100, simulatedSanity + 0.2) end
    return math.floor(simulatedSanity) .. "%"
end

local function switchCameraToNext()
    local cams = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = string.lower(tostring(v.Name))
        if nl:find("videocamera",1,true) or nl:find("video camera",1,true) or nl:find("camera",1,true) then
            if v:IsA("BasePart") and not isPlayerOrTarot(v) and not isInsideTool(v) and v.Name ~= "TarotInvisibleWall" then
                table.insert(cams, v)
            elseif v:IsA("Model") then
                local p = getPart(v)
                if p and not isPlayerOrTarot(p) then table.insert(cams, p) end
            end
        end
    end
    if #cams > 0 then
        camIndex = (camIndex % #cams) + 1
        local target = cams[camIndex]
        local cam = workspace.CurrentCamera
        if cam and target then
            cam.CameraSubject = target
            cam.CameraType = Enum.CameraType.Custom
        end
    end
end

local function applyJournalGamepassUnlock()
    if not freePassOn then return end
    pcall(function()
        for _, attr in ipairs({"HasCameras","OwnsCameras","CamerasUnlocked","CameraAccess","HasSanityTracker","HasSanity","SanityUnlocked","SanityAccess"}) do
            player:SetAttribute(attr, true)
        end
    end)
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") then
            local txt = string.lower(d.Text)
            if txt:find("purchase",1,true) then
                pcall(function()
                    d.Text = "OPEN / UNLOCKED"
                    d.BackgroundColor3 = Color3.fromRGB(35, 140, 100)
                    d.Active = true
                    if not d:GetAttribute("TarotCamBound") then
                        d:SetAttribute("TarotCamBound", true)
                        d.MouseButton1Click:Connect(function() switchCameraToNext() end)
                    end
                end)
            end
        elseif d:IsA("TextLabel") then
            local t = string.lower(d.Text)
            if t:find("see your whole team's sanity",1,true) then
                local lines = {}
                for _, pl in ipairs(Players:GetPlayers()) do
                    table.insert(lines, pl.DisplayName .. ": " .. readPlayerSanityReal(pl))
                end
                d.Text = "TEAM SANITY (LIVE):\n" .. table.concat(lines, "\n")
                d.TextColor3 = Color3.fromRGB(160, 255, 210)
                d.TextWrapped = true
            elseif t:find("watch every video camera",1,true) then
                d.Text = "CAMERAS ACCESS ENABLED\nTap OPEN / UNLOCKED to view next camera."
                d.TextColor3 = Color3.fromRGB(160, 255, 210)
                d.TextWrapped = true
            end
        end
    end
end

-- ==========================================
-- 9. POPULATE TABS (same v58)
-- ==========================================
local HomeP = makeScrollPage(360)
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
execLbl.Text = "Executor: Delta | Mobile | v60.0 | 22 GHOSTS"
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

-- MAIN
local MainP = makeScrollPage(540)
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

-- UNKILLABLE ROW
local UnkRow = Instance.new("Frame", MainP)
UnkRow.Size = UDim2.new(1, -8, 0, 34)
UnkRow.Position = UDim2.new(0, 4, 0, my)
UnkRow.BackgroundColor3 = Color3.fromRGB(22, 12, 34)
UnkRow.ZIndex = 14
Instance.new("UICorner", UnkRow).CornerRadius = UDim.new(0, 8)
local UnkStroke = Instance.new("UIStroke", UnkRow)
UnkStroke.Color = Color3.fromRGB(48, 26, 70)
UnkStroke.Thickness = 1

local UnkTxt = Instance.new("TextLabel", UnkRow)
UnkTxt.Size = UDim2.new(1, -100, 1, 0)
UnkTxt.Position = UDim2.new(0, 10, 0, 0)
UnkTxt.BackgroundTransparency = 1
UnkTxt.TextColor3 = Color3.fromRGB(232, 220, 242)
UnkTxt.Text = "Unkillable (Invisible Wall)"
UnkTxt.Font = Enum.Font.GothamBold
UnkTxt.TextSize = 11
UnkTxt.TextXAlignment = Enum.TextXAlignment.Left
UnkTxt.ZIndex = 15

local UnkSwitchLbl = Instance.new("TextLabel", UnkRow)
UnkSwitchLbl.Size = UDim2.new(0, 38, 1, 0)
UnkSwitchLbl.Position = UDim2.new(1, -76, 0, 0)
UnkSwitchLbl.BackgroundTransparency = 1
UnkSwitchLbl.TextColor3 = Color3.fromRGB(150, 125, 175)
UnkSwitchLbl.Text = "OFF"
UnkSwitchLbl.Font = Enum.Font.GothamBold
UnkSwitchLbl.TextSize = 9
UnkSwitchLbl.TextXAlignment = Enum.TextXAlignment.Right
UnkSwitchLbl.ZIndex = 15

local UnkSwitchBtn = Instance.new("TextButton", UnkRow)
UnkSwitchBtn.Size = UDim2.new(0, 30, 0, 15)
UnkSwitchBtn.Position = UDim2.new(1, -36, 0, 9.5)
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
UnkArrow.Size = UDim2.new(0, 22, 0, 22)
UnkArrow.Position = UDim2.new(1, -86, 0, 6)
UnkArrow.BackgroundColor3 = Color3.fromRGB(45, 22, 75)
UnkArrow.Text = "^"
UnkArrow.TextColor3 = Color3.fromRGB(240, 220, 255)
UnkArrow.Font = Enum.Font.GothamBold
UnkArrow.TextSize = 13
UnkArrow.ZIndex = 17
UnkArrow.Active = true
UnkArrow.Visible = false
Instance.new("UICorner", UnkArrow).CornerRadius = UDim.new(0, 5)

local function toggleUnkillable(newVal)
    unkillableEnabled = newVal
    if newVal then
        UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(195, 45, 125)
        UnkSwitchDot.Position = UDim2.new(1, -13, 0, 2)
        UnkSwitchDot.BackgroundColor3 = Color3.new(1,1,1)
        UnkSwitchLbl.Text = "ON"
        UnkSwitchLbl.TextColor3 = Color3.fromRGB(255, 95, 155)
    else
        UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(42, 24, 62)
        UnkSwitchDot.Position = UDim2.new(0, 2, 0, 2)
        UnkSwitchDot.BackgroundColor3 = Color3.fromRGB(140, 115, 165)
        UnkSwitchLbl.Text = "OFF"
        UnkSwitchLbl.TextColor3 = Color3.fromRGB(150, 125, 175)
    end
    UnkArrow.Visible = newVal
    if not newVal then
        UnkArrow.Text = "^"
        if UnkGui then UnkGui.Enabled = false end
        if isPlatformLifted then lowerPlatformInstant() end
    end
end

UnkSwitchBtn.MouseButton1Click:Connect(function() toggleUnkillable(not unkillableEnabled) end)
UnkArrow.MouseButton1Click:Connect(function()
    if not unkillableEnabled then return end
    if not UnkGui then createUnkPanel() end
    UnkGui.Enabled = not UnkGui.Enabled
    UnkArrow.Text = UnkGui.Enabled and "v" or "^"
end)

my = my + 40

my = makeSection(MainP, "Ghost Room Automation", my)
_, my = makeToggleRow(MainP, "Hunting Alert", my, function(v)
    huntOn = v
    Banner.Visible = v
    if not v then
        huntActive = false
        TimerLbl.Visible = false
        Banner.BackgroundColor3 = Color3.fromRGB(28, 18, 38)
        BStroke.Color = Color3.fromRGB(220, 50, 90)
        BText.Text = "No Hunt Detected"
        BText.TextColor3 = Color3.fromRGB(230, 220, 240)
    end
end)
_, my = makeToggleRow(MainP, "Freezing / Coolest Room ESP", my, function(v)
    roomOn = v
    if not v then
        clearRoomESP(); roomLocked = false; lockedRoomPart = nil; lockedRoomRoot = nil
    else
        updateColdestRoom(); applyCoolestRoomESP()
    end
end)

-- ESP TAB
local EspP = makeScrollPage(500)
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
_, ey = makeToggleRow(EspP, "Evidences UI Overlay (Compact)", ey, function(v)
    evidenceOn = v
    if v then openEvidencePanel() else if EvGui then EvGui:Destroy(); EvGui = nil; EvPanel = nil end end
end)

ey = makeSection(EspP, "Entity & Object ESPs", ey)
_, ey = makeToggleRow(EspP, "ESP Ghost (Real Name + Studs + Speed)", ey, function(v) ghostOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Coolest Room (Full Blue)", ey, function(v)
    roomOn = v
    if not v then clearRoomESP(); roomLocked = false; lockedRoomPart = nil; lockedRoomRoot = nil
    else updateColdestRoom(); applyCoolestRoomESP() end
end)
_, ey = makeToggleRow(EspP, "ESP Cursed Items (Boo Boo Doll etc.)", ey, function(v) espOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Generator / Breaker", ey, function(v) genEspOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Ghost Orbs", ey, function(v) orbOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP SLS / Anomaly", ey, function(v) slsEspOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP EMF 5 Part", ey, function(v) emfEspOn = v; syncESP() end)
_, ey = makeToggleRow(EspP, "ESP Writing Book", ey, function(v) writingEspOn = v; syncESP() end)

-- EVIDENCE TAB
local EvP = makeScrollPage(250)
local evTitle = Instance.new("TextLabel", EvP)
evTitle.Size = UDim2.new(1, -8, 0, 20)
evTitle.Position = UDim2.new(0, 4, 0, 4)
evTitle.BackgroundTransparency = 1
evTitle.TextColor3 = Color3.fromRGB(255, 150, 220)
evTitle.Text = "EVIDENCE SCANNER (HOUSE ONLY)"
evTitle.Font = Enum.Font.GothamBold
evTitle.TextSize = 11
evTitle.TextXAlignment = Enum.TextXAlignment.Left
evTitle.ZIndex = 14

local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1, -8, 0, 30)
EvidenceBtn.Position = UDim2.new(0, 4, 0, 26)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55, 18, 85)
EvidenceBtn.TextColor3 = Color3.new(1, 1, 1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 11
EvidenceBtn.ZIndex = 15
EvidenceBtn.Active = true
Instance.new("UICorner", EvidenceBtn).CornerRadius = UDim.new(0, 8)

local EvReadLbl = Instance.new("TextLabel", EvP)
EvReadLbl.Size = UDim2.new(1, -8, 0, 160)
EvReadLbl.Position = UDim2.new(0, 4, 0, 60)
EvReadLbl.BackgroundColor3 = Color3.fromRGB(20, 11, 32)
EvReadLbl.TextColor3 = Color3.fromRGB(225, 205, 245)
EvReadLbl.Text = "Scanning evidence..."
EvReadLbl.Font = Enum.Font.GothamBold
EvReadLbl.TextSize = 10
EvReadLbl.TextWrapped = true
EvReadLbl.TextXAlignment = Enum.TextXAlignment.Left
EvReadLbl.TextYAlignment = Enum.TextYAlignment.Top
EvReadLbl.ZIndex = 14
Instance.new("UICorner", EvReadLbl).CornerRadius = UDim.new(0, 8)

-- MORE TAB
local MoreP = makeScrollPage(560)
local moreHeader = Instance.new("TextLabel", MoreP)
moreHeader.Size = UDim2.new(1, -8, 0, 20)
moreHeader.Position = UDim2.new(0, 4, 0, 4)
moreHeader.BackgroundTransparency = 1
moreHeader.TextColor3 = Color3.fromRGB(255, 190, 235)
moreHeader.Text = "SMART GHOST GUESSER (BLAIR 22 GHOSTS)"
moreHeader.Font = Enum.Font.GothamBold
moreHeader.TextSize = 11
moreHeader.TextXAlignment = Enum.TextXAlignment.Left
moreHeader.ZIndex = 14

local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
local evButtons = {}
local yPos = 26
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", MoreP)
    btn.Size = UDim2.new(1, -8, 0, 23)
    btn.Position = UDim2.new(0, 4, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(28, 15, 44)
    btn.TextColor3 = Color3.fromRGB(225, 210, 240)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.ZIndex = 15
    btn.Active = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        local newVal = not (evidenceState[key] or false)
        if newVal then
            local count = 0
            for k, v in pairs(evidenceState) do
                if v and k ~= "Salt" and k ~= "Water" and k ~= key then count = count + 1 end
            end
            if count >= 3 then return end
        end
        evidenceState[key] = newVal
        manualEv[key] = newVal
        btn.Text = label .. ": " .. (newVal and "YES" or "NO")
        btn.BackgroundColor3 = newVal and Color3.fromRGB(35, 140, 100) or Color3.fromRGB(28, 15, 44)
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 27
end

local GuessLbl = Instance.new("TextLabel", MoreP)
GuessLbl.Size = UDim2.new(1, -8, 0, 210)
GuessLbl.Position = UDim2.new(0, 4, 0, yPos + 6)
GuessLbl.BackgroundColor3 = Color3.fromRGB(20, 11, 32)
GuessLbl.TextColor3 = Color3.fromRGB(255, 190, 235)
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 10
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 14
Instance.new("UICorner", GuessLbl).CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 10. COMPACT MOVABLE EVIDENCE PANEL
-- ==========================================
local EV_DEFAULT_POS = UDim2.new(0, 10, 0.5, -82)
openEvidencePanel = function()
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
    st.Color = Color3.fromRGB(195, 50, 135)
    st.Thickness = 1.5
    EvPanel = f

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
        EvidenceBtn.Text = "Evidence Panel: OFF"
        EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55, 18, 85)
        if EvGui then EvGui:Destroy(); EvGui = nil; EvPanel = nil end
    end)

    for i=1,7 do
        local l = Instance.new("TextLabel", f)
        l.Name = "Line"..i
        l.Size = UDim2.new(1, -14, 0, 16)
        l.Position = UDim2.new(0, 7, 0, 28 + (i-1)*18)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(215, 195, 235)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 10
        l.Text = ""
    end
end

EvidenceBtn.MouseButton1Click:Connect(function()
    evidenceOn = not evidenceOn
    EvidenceBtn.Text = evidenceOn and "Evidence Panel: ON" or "Evidence Panel: OFF"
    EvidenceBtn.BackgroundColor3 = evidenceOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(55,18,85)
    if evidenceOn then openEvidencePanel()
    else if EvGui then EvGui:Destroy(); EvGui = nil; EvPanel = nil end end
end)

ResetUIBtn.MouseButton1Click:Connect(function()
    if EvPanel then EvPanel.Position = EV_DEFAULT_POS end
end)

-- ==========================================
-- 11. CACHE + ESP + ROOM FUNCTIONS
-- ==========================================
local function updateCaches()
    cachedGhosts, cachedCursed, cachedGenerators, cachedOrbs, cachedSLS, cachedBooks, cachedEMF, cachedTemps, cachedUV, cachedSpiritResp = {},{},{},{},{},{},{},{},{},{}
    for _, v in ipairs(workspace:GetDescendants()) do
        if not isInsideTool(v) and not isPlayerOrTarot(v) then
            local bad = isHousePath(v)
            local nl = string.lower(tostring(v.Name))
            local norm = normalizeName(v.Name)
            if v:IsA("Model") or v:IsA("BasePart") then
                if isGhostModelStrict(v) then table.insert(cachedGhosts, v) end
                if not bad then
                    if CURSED_LOOKUP[norm] or norm:find("booboo",1,true) or nl:find("boo boo",1,true) or nl:find("booboodoll",1,true) then
                        table.insert(cachedCursed, v)
                    end
                    if norm:find("generator") or norm:find("breaker") or norm:find("fusebox") or norm:find("electrical") then
                        table.insert(cachedGenerators, v)
                    end
                    if nl:find("ghostorb",1,true) or nl == "orb" then table.insert(cachedOrbs, v) end
                    if nl:find("anomaly",1,true) or nl:find("sls",1,true) then table.insert(cachedSLS, v) end
                    if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwriting",1,true) then
                        table.insert(cachedBooks, v)
                    end
                    if nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true) then
                        table.insert(cachedUV, v)
                    end
                    if nl:find("spiritresponse",1,true) or nl:find("spiritboxresponse",1,true) then
                        table.insert(cachedSpiritResp, v)
                    end
                end
            elseif v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
                if not bad then
                    if nl:find("emf",1,true) then
                        local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) or 0
                        if val >= 5 and val <= 5.5 then table.insert(cachedEMF, v) end
                    end
                    if nl:find("temp",1,true) or nl:find("thermo",1,true) or nl:find("cold",1,true) or nl:find("freez",1,true) then
                        table.insert(cachedTemps, v)
                    end
                end
            end
        end
    end
end

local function clearTrackedESP()
    for key, d in pairs(tracked) do
        pcall(function()
            if d.hl then d.hl:Destroy() end
            if d.bb then d.bb:Destroy() end
        end)
    end
    tracked = {}
end

local function addESP(part, label, kind, fullModel, extraName)
    local key = fullModel or part
    if not key or tracked[key] or not part:IsDescendantOf(workspace) then return end
    local displayName = extraName or label
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Adornee = fullModel or part
        if kind=="ghost" then hl.FillColor=Color3.fromRGB(255,0,0) hl.OutlineColor=Color3.fromRGB(255,60,60)
        elseif kind=="room" then hl.FillColor=Color3.fromRGB(0,160,255) hl.OutlineColor=Color3.fromRGB(100,220,255)
        elseif kind=="orb" then hl.FillColor=Color3.fromRGB(0,255,150) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="emf" then hl.FillColor=Color3.fromRGB(255,200,0) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="sls" then hl.FillColor=Color3.fromRGB(255,120,0) hl.OutlineColor=Color3.new(1,1,1)
        else hl.FillColor=Color3.fromRGB(255,30,80) hl.OutlineColor=Color3.fromRGB(200,60,255) end
        hl.FillTransparency = 0.55
        if kind=="room" then hl.FillTransparency = 0.62; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end
        hl.Parent = part
        local bb = Instance.new("BillboardGui")
        bb.Adornee = part
        bb.Size = UDim2.new(0, 190, 0, 26)
        bb.StudsOffset = Vector3.new(0, 2.4, 0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local t = Instance.new("TextLabel", bb)
        t.Size = UDim2.new(1,0,1,0)
        t.BackgroundTransparency = 1
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,70,70) or kind=="room" and Color3.fromRGB(120,225,255) or kind=="orb" and Color3.fromRGB(100,255,180) or kind=="emf" and Color3.fromRGB(255,220,80) or kind=="sls" and Color3.fromRGB(255,160,60) or Color3.fromRGB(255,90,150)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 11
        tracked[key] = {hl=hl, bb=bb, part=part, label=t, modelName=displayName, isGhostKind=(kind=="ghost")}
    end)
end

clearRoomESP = function()
    clearTrackedESP()
    if roomBoxBillboard then pcall(function() roomBoxBillboard:Destroy() end); roomBoxBillboard = nil end
    if roomBoxHighlight then pcall(function() roomBoxHighlight:Destroy() end); roomBoxHighlight = nil end
    if roomBoxPart then pcall(function() roomBoxPart:Destroy() end); roomBoxPart = nil end
    for _, o in ipairs(workspace:GetChildren()) do
        if o.Name == "TarotRoomESPBox" then pcall(function() o:Destroy() end) end
    end
    roomTrackedKey = nil
end

applyCoolestRoomESP = function()
    if not roomOn then return end
    local root = lockedRoomRoot or currentRoomRoot
    local parts = currentRoomParts
    if not parts then parts = {} end
    if root and (#parts == 0) then
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(parts, d) end
        end
    end
    local part = lockedRoomPart or getPart(root)
    if not part and #parts > 0 then part = parts[1] end
    if not part then return end

    -- Full blue room box
    if not roomBoxPart then
        local minV, maxV = nil, nil
        for _, p in ipairs(parts) do
            if p:IsA("BasePart") and not isPlayerOrTarot(p) then
                if not minV then minV = p.Position; maxV = p.Position
                else minV = Vector3.new(math.min(minV.X,p.Position.X), math.min(minV.Y,p.Position.Y), math.min(minV.Z,p.Position.Z))
                     maxV = Vector3.new(math.max(maxV.X,p.Position.X), math.max(maxV.Y,p.Position.Y), math.max(maxV.Z,p.Position.Z)) end
            end
        end
        if minV and maxV then
            local size = maxV - minV + Vector3.new(2,2,2)
            if size.X < 300 and size.Y < 120 and size.Z < 300 then
                local center = (minV + maxV) / 2
                local box = Instance.new("Part")
                box.Name = "TarotRoomESPBox"
                box.Anchored = true
                box.CanCollide = false
                box.CanTouch = false
                box.CanQuery = false
                box.CastShadow = false
                box.Material = Enum.Material.SmoothPlastic
                box.Color = Color3.fromRGB(0, 140, 255)
                box.Transparency = 0.78
                box.Size = size
                box.Position = center
                pcall(function() box.Parent = workspace end)
                roomBoxPart = box
                local hl = Instance.new("Highlight")
                hl.Adornee = box
                hl.FillColor = Color3.fromRGB(0, 140, 255)
                hl.OutlineColor = Color3.fromRGB(100, 220, 255)
                hl.FillTransparency = 0.7
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = box
                roomBoxHighlight = hl
            end
        end
    end

    local label = string.format("%s | %.1f C", tostring(coldestRoomName), tonumber(coldestRoomTemp) or 0)
    addESP(part, label, "room", root or part, label)
    roomTrackedKey = root or part
end

local function scanGhostsESP()
    for _, v in ipairs(cachedGhosts) do
        local p = getPart(v)
        if p then
            local nm = getActualGhostName(v)
            local myPos = playerRootPos()
            local dist = myPos and math.floor((p.Position - myPos).Magnitude) or 0
            local spd = math.floor((p.AssemblyLinearVelocity and p.AssemblyLinearVelocity.Magnitude) or 0)
            addESP(p, string.format("%s | %d studs | Spd:%d", nm, dist, spd), "ghost", v, nm)
        end
    end
end

local function scanCursedESP()
    for _, v in ipairs(cachedCursed) do
        local p = getPart(v)
        if p then
            local norm = normalizeName(v.Name)
            local nm = CURSED_CLEAN_NAMES[norm] or CURSED_CLEAN_NAMES[string.lower(v.Name)] or v.Name
            if norm:find("booboo",1,true) or string.lower(v.Name):find("boo boo",1,true) then nm = "Boo Boo Doll" end
            addESP(p, nm, "cursed", v, nm)
        end
    end
end

local function scanGenESP()
    for _, v in ipairs(cachedGenerators) do
        local p = getPart(v)
        if p then addESP(p, v.Name, "cursed", v, v.Name) end
    end
end

local function scanOrbESP()
    for _, v in ipairs(cachedOrbs) do
        local p = getPart(v)
        if p then addESP(p, "Ghost Orb", "orb", v, "Ghost Orb") end
    end
end

local function scanSLSESP()
    for _, v in ipairs(cachedSLS) do
        local p = getPart(v)
        if p then
            local myPos = playerRootPos()
            if myPos and (p.Position - myPos).Magnitude < 90 then
                addESP(p, "SLS Anomaly", "sls", v, "SLS Anomaly")
            end
        end
    end
end

local function scanEMFESP()
    for _, v in ipairs(cachedEMF) do
        local p = v.Parent and getPart(v.Parent)
        if p then
            local myPos = playerRootPos()
            if myPos and (p.Position - myPos).Magnitude < 90 then
                addESP(p, "EMF 5 | "..(v.Parent and v.Parent.Name or "Part"), "emf", v.Parent or p, "EMF 5")
            end
        end
    end
end

local function scanWritingESP()
    for _, v in ipairs(cachedBooks) do
        local p = getPart(v)
        if p then addESP(p, "Ghost Writing", "cursed", v, "Ghost Writing") end
    end
end

syncESP = function()
    clearTrackedESP()
    if ghostOn then scanGhostsESP() end
    if espOn then scanCursedESP() end
    if genEspOn then scanGenESP() end
    if orbOn then scanOrbESP() end
    if slsEspOn then scanSLSESP() end
    if emfEspOn then scanEMFESP() end
    if writingEspOn then scanWritingESP() end
    if roomOn then applyCoolestRoomESP() end
end

-- ==========================================
-- 12. FREEZING / COLDEST ROOM (HOUSE ONLY + FULL BLUE)
-- ==========================================
local function readThermometer()
    local function scanTool(tool)
        for _, d in ipairs(tool:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local num = tonumber((d.Text or ""):match("[-+]?%d+%.?%d*"))
                if num then return num end
            elseif d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("IntValue") then
                local num = tonumber(d.Value)
                if num then return num end
            end
        end
        return nil
    end
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("thermo",1,true) then
                local t = scanTool(tool); if t then return t end
            end
        end
    end
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("thermo",1,true) then
                local t = scanTool(tool); if t then return t end
            end
        end
    end
    return nil
end

local function findHouseColdest()
    local bestVal, bestPart, bestName, bestRoot = nil, nil, "", nil
    local bestParts = {}
    for _, v in ipairs(cachedTemps) do
        local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*"))
        if val and val < 60 and val >= -40 then
            local root = v.Parent
            if root then
                local low = string.lower(root:GetFullName())
                local bad = low:find("outside",1,true) or low:find("van",1,true) or low:find("lobby",1,true) or low:find("template",1,true) or low:find("storage",1,true)
                if not bad then
                    local parts = {}
                    for _, d in ipairs(root:GetDescendants()) do
                        if d:IsA("BasePart") and not isPlayerOrTarot(d) then table.insert(parts, d) end
                    end
                    if #parts == 0 and root.Parent then
                        for _, d in ipairs(root.Parent:GetDescendants()) do
                            if d:IsA("BasePart") and not isPlayerOrTarot(d) then table.insert(parts, d) end
                        end
                        root = root.Parent
                    end
                    local p = getPart(root) or (parts[1] and parts[1]) or nil
                    if p and #parts <= 600 then
                        if bestVal == nil or val < bestVal then
                            bestVal = val; bestPart = p; bestName = root.Name; bestRoot = root; bestParts = parts
                        end
                    end
                end
            end
        end
    end
    return bestPart, bestVal, bestName, bestRoot, bestParts
end

updateColdestRoom = function()
    local thermo = readThermometer()
    thermoTemp = thermo
    local houseP, houseT, houseN, houseRoot, houseParts = findHouseColdest()

    if thermo and thermo <= 0 then
        if not roomLocked or thermo < lockedRoomTemp - 0.5 then
            roomLocked = true
            lockedRoomTemp = thermo
            lockedRoomName = (houseN ~= "" and houseN) or "Ghost Room"
            lockedRoomPart = houseP
            lockedRoomRoot = houseRoot
        end
    elseif houseT and houseT <= 0 then
        if not roomLocked or houseT < lockedRoomTemp - 0.5 then
            roomLocked = true
            lockedRoomTemp = houseT
            lockedRoomName = houseN
            lockedRoomPart = houseP
            lockedRoomRoot = houseRoot
        end
    end

    if roomLocked then
        coldestRoomName = lockedRoomName
        coldestRoomTemp = lockedRoomTemp
        currentRoomRoot = lockedRoomRoot
        currentRoomParts = {}
        if lockedRoomRoot then
            for _, d in ipairs(lockedRoomRoot:GetDescendants()) do
                if d:IsA("BasePart") then table.insert(currentRoomParts, d) end
            end
        end
        return lockedRoomPart or houseP, coldestRoomTemp, coldestRoomName
    end

    if thermo and houseT then
        if thermo < houseT then
            coldestRoomTemp = thermo
            coldestRoomName = (houseN ~= "" and houseN) or "Thermometer"
            currentRoomRoot = houseRoot
        else
            coldestRoomTemp = houseT
            coldestRoomName = houseN
            currentRoomRoot = houseRoot
            currentRoomParts = houseParts
        end
    elseif thermo then
        coldestRoomTemp = thermo
        coldestRoomName = (houseN ~= "" and houseN) or "Thermometer"
        currentRoomRoot = houseRoot
    elseif houseT then
        coldestRoomTemp = houseT
        coldestRoomName = houseN
        currentRoomRoot = houseRoot
        currentRoomParts = houseParts
    else
        coldestRoomTemp = 10.0
        coldestRoomName = "N/A"
        currentRoomRoot = nil
    end

    return houseP or lockedRoomPart, coldestRoomTemp, coldestRoomName
end

-- ==========================================
-- 13. EVIDENCE DETECTION (HOUSE ONLY)
-- ==========================================
local function nearPlayer(part, maxDist)
    local myPos = playerRootPos()
    if not myPos or not part then return false end
    return (part.Position - myPos).Magnitude <= maxDist
end

local function hasEMF5()
    for _, v in ipairs(cachedEMF) do
        local p = v.Parent and getPart(v.Parent)
        if p and nearPlayer(p, 90) then return true, (v.Parent and v.Parent.Name or "N/A") end
    end
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("emf",1,true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") then
                        local val = tonumber((d.Text or ""):match("%d+%.?%d*"))
                        if val and val >= 5 and val <= 5.5 then return true, (coldestRoomName ~= "N/A" and coldestRoomName or "EMF Reader") end
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then
                        local val = tonumber(d.Value)
                        if val and val >= 5 and val <= 5.5 then return true, (coldestRoomName ~= "N/A" and coldestRoomName or "EMF Reader") end
                    end
                end
            end
        end
    end
    return false, "N/A"
end

local function hasWritingEvidence()
    for _, v in ipairs(cachedBooks) do
        local p = getPart(v)
        if p and nearPlayer(p, 120) then
            for _, d in ipairs(v:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local txt = d.Text or ""
                    if #txt > 0 and txt:match("%a") and txt:match("%S") then return true end
                elseif d:IsA("StringValue") then
                    local val = d.Value or ""
                    if #val > 0 and val:match("%a") and val:match("%S") then return true end
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    if d.Transparency < 1 then return true end
                end
            end
            for k, a in pairs(v:GetAttributes()) do
                local kl = tostring(k):lower()
                if (kl:find("written") or kl:find("ink") or kl:find("scribble")) and a == true then return true end
            end
        end
    end
    return false
end

local function hasUVEvidence()
    for _, v in ipairs(cachedUV) do
        local p = getPart(v)
        if p and nearPlayer(p, 150) then return true end
    end
    return false
end

local function hasSLSEvidence()
    for _, v in ipairs(cachedSLS) do
        local p = getPart(v)
        if p and nearPlayer(p, 90) then
            slsPartName = v.Parent and v.Parent.Name or v.Name
            return true
        end
    end
    return false
end

local function hasOrbsEvidence()
    for _, v in ipairs(cachedOrbs) do
        local p = getPart(v)
        if p and nearPlayer(p, 120) then return true end
    end
    return false
end

local function hasSpiritBoxEvidence()
    local myPos = playerRootPos()
    for _, s in ipairs(workspace:GetDescendants()) do
        if s:IsA("Sound") and s.IsPlaying and s.Volume > 0.1 then
            local sn = string.lower(s.Name)
            if sn:find("whisper",1,true) or sn:find("spirit",1,true) or sn:find("voice",1,true) or sn:find("response",1,true) then
                local part = s.Parent
                if part and part:IsA("BasePart") and myPos then
                    if (part.Position - myPos).Magnitude < 60 and not isHousePath(part) then return true end
                elseif not part or not part:IsA("BasePart") then
                    return true
                end
            end
        end
    end
    for _, v in ipairs(cachedSpiritResp) do
        local p = getPart(v)
        if p and nearPlayer(p, 100) then return true end
    end
    return false
end

local function hasWaterSound()
    local myPos = playerRootPos()
    for _, s in ipairs(workspace:GetDescendants()) do
        if s:IsA("Sound") and s.IsPlaying then
            local sn = string.lower(s.Name)
            if (sn:find("water",1,true) or sn:find("sink",1,true) or sn:find("tap",1,true) or sn:find("faucet",1,true))
               and not sn:find("rain",1,true) and not sn:find("ambient",1,true) and not sn:find("weather",1,true) then
                local part = s.Parent
                if part and part:IsA("BasePart") and myPos and (part.Position - myPos).Magnitude < 60 and not isHousePath(part) then
                    return true
                end
            end
        end
    end
    return false
end

local function readSanity()
    return readPlayerSanityReal(player)
end

local function detectEvidenceStrict()
    local result = {EMF5=false, Writing=false, UV=false, SLS=false, GhostOrbs=false, SpiritBox=false, Water=false, Freezing=false}
    local emfOk, emfRoom = hasEMF5()
    result.EMF5 = emfOk
    if emfOk then emfPartName = emfRoom end
    result.Writing = hasWritingEvidence()
    result.UV = hasUVEvidence()
    result.SLS = hasSLSEvidence()
    result.GhostOrbs = hasOrbsEvidence()
    result.SpiritBox = hasSpiritBoxEvidence()
    result.Water = hasWaterSound()
    if (roomLocked and lockedRoomTemp <= 0) or (thermoTemp and thermoTemp <= 0) or (coldestRoomTemp and coldestRoomTemp <= 0) then
        result.Freezing = true
    end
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
    local keys = {"EMF5","Writing","UV","SLS","GhostOrbs","SpiritBox","Freezing","Water"}
    for _, k in ipairs(keys) do
        if manualEv[k] ~= nil then
            evidenceState[k] = manualEv[k]
        else
            evidenceState[k] = det[k] == true
        end
    end
    playerSanity = readSanity()
    syncMoreButtons()

    local lines = {
        string.format("Freezing: %s (%.1f C)", evidenceState.Freezing and "YES" or "NO", tonumber(coldestRoomTemp) or 0),
        "EMF 5: "..(evidenceState.EMF5 and "YES" or "NO").." | "..tostring(emfPartName),
        "Writing: "..(evidenceState.Writing and "YES" or "NO"),
        "SLS: "..(evidenceState.SLS and "YES" or "NO"),
        "UV: "..(evidenceState.UV and "YES" or "NO"),
        "Orbs: "..(evidenceState.GhostOrbs and "YES" or "NO"),
        "Spirit Box: "..(evidenceState.SpiritBox and "YES" or "NO"),
    }
    if EvReadLbl then EvReadLbl.Text = table.concat(lines, "\n") end

    if evidenceOn and EvPanel then
        for i, txt in ipairs(lines) do
            local l = EvPanel:FindFirstChild("Line"..i)
            if l then l.Text = txt end
        end
    end
end

local function updateSmartHelper()
    local confirmed = {}
    for k, v in pairs(evidenceState) do
        if v and k ~= "Salt" then table.insert(confirmed, k) end
    end
    if #confirmed > 3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end
    local special = ""
    if singingDetected then special = special .. "Possible Banshee (Singing)\n" end
    if strigoiHint then special = special .. "Possible Strigoi (Water)\n" end
    if flickerCount >= 3 then special = special .. "Possible Yama (light flickers)\n" end
    if objectThrowCount >= 2 then special = special .. "Possible Poltergeist (objects moved)\n" end
    if huntCount >= 3 then special = special .. "Possible Demon (aggressive hunts)\n" end
    if revenantHint then special = special .. "Possible Revenant (fast chase)\n" end

    if #confirmed == 0 then
        if GuessLbl then GuessLbl.Text = "Smart Helper: Scanning...\nSanity: "..playerSanity.."\n"..special end
        if topPredLbl then topPredLbl.Text = "Top Predicted: Scanning..." end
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
    for i=1,math.min(4,#scores) do
        if scores[i].match >= 2 then table.insert(top, scores[i].name.." ("..scores[i].match.."/"..scores[i].total..")") end
    end
    local text = "Confirmed: "..table.concat(confirmed, ", ").."\n"
    text = text .. "EMF Part: "..tostring(emfPartName).." | Sanity: "..playerSanity.."\n"
    text = text .. "Possible: "..(#top>0 and table.concat(top,", ") or "None yet").."\n"
    if special ~= "" then text = text .. special end
    text = text .. "You decide the final ghost."
    if GuessLbl then GuessLbl.Text = text end
    if topPredLbl then topPredLbl.Text = "Top Predicted: "..(scores[1] and (scores[1].name.." ("..scores[1].match.."/"..scores[1].total..")") or "N/A") end
end

-- ==========================================
-- 14. HUNT DETECTION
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
    local myPos = playerRootPos()
    if not myPos then return false, 0 end
    local bestSpeed = 0
    for _, v in ipairs(cachedGhosts) do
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
                    local vel = p.AssemblyLinearVelocity or Vector3.new(0,0,0)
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
    for _, c in ipairs(containers) do
        if c then
            for _, s in ipairs(c:GetDescendants()) do
                if s:IsA("Sound") and s.IsPlaying and s.Volume > 0.2 then
                    local sn = string.lower(s.Name)
                    if sn:find("hunt",1,true) or sn:find("heartbeat",1,true) or sn:find("dub",1,true) or sn:find("chase",1,true) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function nearestGhostDistance()
    local myPos = playerRootPos()
    if not myPos then return 99999 end
    local best = 99999
    for _, v in ipairs(cachedGhosts) do
        local p = getPart(v)
        if p then
            local d = (p.Position - myPos).Magnitude
            if d < best then best = d end
        end
    end
    return best
end

-- ==========================================
-- 15. SIDEBAR TAB SWITCH
-- ==========================================
local pages = {HomeP=HomeP, MainP=MainP, EspP=EspP, EvP=EvP, MoreP=MoreP}
local inds = {HomeInd=HomeInd, MainInd=MainInd, EspInd=EspInd, EvInd=EvInd, MoreInd=MoreInd}
local function showTab(name)
    for k, p in pairs(pages) do p.Visible = (k == name) end
    for k, ind in pairs(inds) do ind.Visible = (k == name) end
end
HomeTab.MouseButton1Click:Connect(function() showTab("HomeP") end)
MainTab.MouseButton1Click:Connect(function() showTab("MainP") end)
EspTab.MouseButton1Click:Connect(function() showTab("EspP") end)
EvTab.MouseButton1Click:Connect(function() showTab("EvP") end)
MoreTab.MouseButton1Click:Connect(function() showTab("MoreP") end)
showTab("HomeP")

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    Toggle.Visible = true
    Toggle.Text = "T"
end)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    Toggle.Visible = true
    Toggle.Text = "T"
end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Toggle.Visible = not Main.Visible
end)

task.spawn(function()
    task.wait(10.0)
    Toggle.Visible = true
    Main.Visible = true
    showTab("HomeP")
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _, d in pairs(tracked) do pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end) end
    destroyWallPlatform(); clearRoomESP()
    BG:Destroy(); if EvGui then EvGui:Destroy() end; if UnkGui then UnkGui:Destroy() end
    if fullbrightOn then Lighting.Brightness = 1; Lighting.Ambient = Color3.fromRGB(70,70,70); Lighting.OutdoorAmbient = Color3.fromRGB(70,70,70) end
    local char = player.Character
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if h then h.MaxHealth = 100; h.Health = 100; h.WalkSpeed = 16 end
    Gui:Destroy()
end)

-- ==========================================
-- 16. MAIN LOOPS
-- ==========================================
task.spawn(function()
    updateCaches()
    while task.wait(1.5) do
        updateCaches()
        updateColdestRoom()
        syncESP()
        updateEvidence()
        updateSmartHelper()
        if freePassOn then applyJournalGamepassUnlock() end
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if huntOn then
            local hunting = false
            local state = getHuntState()
            if state ~= nil then
                hunting = state
            else
                local chase, speed = isVisibleGhostChasing(65)
                if chase then
                    hunting = true
                    if speed > 20 then revenantHint = true end
                elseif huntSoundPlaying() and isVisibleGhostChasing(85) then
                    hunting = true
                end
            end
            if hunting then
                lastSeenHunt = tick()
                if not huntActive then
                    huntActive = true
                    huntStart = tick()
                    huntCount = huntCount + 1
                    Banner.BackgroundColor3 = Color3.fromRGB(120, 12, 28)
                    BStroke.Color = Color3.fromRGB(255, 70, 70)
                    BText.Text = "GHOST IS HUNTING"
                    BText.TextColor3 = Color3.fromRGB(255, 240, 240)
                    TimerLbl.Visible = true
                end
            elseif huntActive and tick() - lastSeenHunt > 3 then
                huntActive = false
                Banner.BackgroundColor3 = Color3.fromRGB(28, 18, 38)
                BStroke.Color = Color3.fromRGB(220, 50, 90)
                BText.Text = "No Hunt Detected"
                BText.TextColor3 = Color3.fromRGB(230, 220, 240)
                TimerLbl.Visible = false
                TimerLbl.Text = ""
            end
            if huntActive then
                TimerLbl.Text = string.format("Hunting: %.0fs", tick() - huntStart)
            end
            if huntStatLbl then
                huntStatLbl.Text = huntActive and "Hunting Status: HUNTING!" or "Hunting Status: Calm (Safe)"
                huntStatLbl.TextColor3 = huntActive and Color3.fromRGB(255, 120, 130) or Color3.fromRGB(190, 235, 210)
            end
        else
            Banner.Visible = false
            if huntStatLbl then huntStatLbl.Text = "Hunting Status: Alert OFF" end
        end

        for key, d in pairs(tracked) do
            if d.isGhostKind and d.part and d.part.Parent then
                local myPos = playerRootPos()
                local dist = myPos and math.floor((d.part.Position - myPos).Magnitude) or 0
                local spd = math.floor((d.part.AssemblyLinearVelocity and d.part.AssemblyLinearVelocity.Magnitude) or 0)
                if d.label then
                    d.label.Text = string.format("%s | %d studs | Spd:%d", d.modelName or "Ghost", dist, spd)
                end
            end
        end

        for _, s in ipairs(workspace:GetDescendants()) do
            if s:IsA("Sound") and s.IsPlaying then
                local sn = string.lower(s.Name)
                if sn:find("flicker",1,true) or sn:find("light",1,true) or sn:find("electronic",1,true) then
                    flickerCount = flickerCount + 1
                elseif sn:find("sing",1,true) or sn:find("hum",1,true) or sn:find("lullaby",1,true) or sn:find("hymn",1,true) or sn:find("melody",1,true) then
                    singingDetected = true
                end
                if (sn:find("water",1,true) or sn:find("sink",1,true) or sn:find("tap",1,true) or sn:find("faucet",1,true))
                   and not sn:find("rain",1,true) and not sn:find("ambient",1,true) then
                    local part = s.Parent
                    local myPos = playerRootPos()
                    if part and part:IsA("BasePart") and myPos and (part.Position - myPos).Magnitude < 60 then
                        strigoiHint = true
                    end
                end
            end
        end
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and (string.lower(v.Name):find("prop",1,true) or string.lower(v.Name):find("object",1,true) or string.lower(v.Name):find("item",1,true)) then
                local old = lastObjectPositions[v]
                if old and (v.Position - old).Magnitude > 8 then objectThrowCount = objectThrowCount + 1 end
                lastObjectPositions[v] = v.Position
            end
        end

        if unkillableEnabled and aiAutoTrigger then
            local d = nearestGhostDistance()
            if not isPlatformLifted and d <= triggerDistance then
                autoLifted = true
                liftPlatformInstant()
            elseif isPlatformLifted and d > (triggerDistance + 25) then
                lowerPlatformSmooth()
            end
        end

        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h and h.WalkSpeed ~= curSpeed and not isPlatformLifted then h.WalkSpeed = curSpeed end
        if infiniteStaminaOn then
            pcall(function()
                for _, v in ipairs(player:GetDescendants()) do
                    if (v:IsA("NumberValue") or v:IsA("IntValue")) and string.lower(v.Name):find("stamina",1,true) then
                        if v.Value < 100 then v.Value = 100 end
                    end
                end
            end)
        end
    end
end)
