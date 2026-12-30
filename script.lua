print("Tarot Hub Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
local manualEv = {}
local emfPartName = "N/A"
local playerSanity = "N/A"
local flickerCount, objectThrowCount, huntCount = 0, 0, 0
local singingDetected = false
local revenantHint = false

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

local function blacklisted(n)
    n = n:lower()
    return n:find("barrier",1,true) or n:find("node",1,true) or n:find("writingbook",1,true)
        or n:find("writing book",1,true) or n:find("mesh",1,true) or n:find("spiritbox",1,true)
        or n:find("spirit box",1,true) or n:find("porcelain",1,true)
end

local function isGhost(n)
    n = n:lower()
    for _, k in ipairs(GHOSTS) do
        if n:find(k,1,true) then return true end
    end
    return false
end

for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local evidenceOn = false
local tracked, EvGui = {}, nil
local coldestRoomName, coldestRoomTemp = "", 10
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 10, nil
local huntStart,huntActive,lastHuntCheck,lastSeenHunt = 0,false,0,0
local lastLightFlickerCheck = 0
local lastObjectPositions = {}
local curSpeed = 16

-- LOADING (10 seconds)
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotHubLoader"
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
LT.TextColor3 = Color3.fromRGB(255,180,255)
LT.Text = "Tarot Hub Loading..."
LT.Font = Enum.Font.GothamBold
LT.TextSize = 16
local LBg = Instance.new("Frame", LF)
LBg.Size = UDim2.new(0,220,0,10)
LBg.Position = UDim2.new(0.5,-110,0,48)
LBg.BackgroundColor3 = Color3.fromRGB(55,20,70)
Instance.new("UICorner",LBg).CornerRadius = UDim.new(1,0)
local LFill = Instance.new("Frame", LBg)
LFill.Size = UDim2.new(0,0,1,0)
LFill.BackgroundColor3 = Color3.fromRGB(220,60,140)
Instance.new("UICorner",LFill).CornerRadius = UDim.new(1,0)
TweenService:Create(LFill, TweenInfo.new(9.5), {Size = UDim2.new(1,0,1,0)}):Play()
task.wait(10.0)
L:Destroy()
print("Tarot Hub v41 Loaded")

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

-- UI (same v26/v40 layout)
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,44,0,44)
Toggle.Position = UDim2.new(0,20,0,80)
Toggle.BackgroundColor3 = Color3.fromRGB(30,10,45)
Toggle.BackgroundTransparency = 0.05
Toggle.TextColor3 = Color3.fromRGB(230,100,255)
Toggle.Text = "-"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 26
Toggle.ZIndex = 5
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,360,0,470)
Main.Position = UDim2.new(0.5,-180,0.08,0)
Main.BackgroundColor3 = Color3.fromRGB(16,6,26)
Main.BackgroundTransparency = 0.12
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,16)

local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(200,50,150)
St.Thickness = 2.5

Main.Size = UDim2.new(0,0,0,0)
local openInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(Main, openInfo, {Size = UDim2.new(0,360,0,470)}):Play()

local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1,0,0,46)
Header.BackgroundColor3 = Color3.fromRGB(35,10,50)
Header.BackgroundTransparency = 0.05
Header.ZIndex = 3
Instance.new("UICorner",Header).CornerRadius = UDim.new(0,16)

local Logo = Instance.new("ImageLabel", Header)
Logo.Size = UDim2.new(0,32,0,32)
Logo.Position = UDim2.new(0,10,0,7)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://7733960981"
Logo.ScaleType = Enum.ScaleType.Fit
Logo.ZIndex = 4

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(1,-60,1,0)
Title.Position = UDim2.new(0,50,0,0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255,210,255)
Title.Text = "Tarot Hub"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 4

local TabBar = Instance.new("Frame", Main)
TabBar.Size = UDim2.new(1,-20,0,30)
TabBar.Position = UDim2.new(0,10,0,52)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 3

local function makeTab(txt,x)
    local b = Instance.new("TextButton", TabBar)
    b.Size = UDim2.new(0,66,1,0)
    b.Position = UDim2.new(0,x,0,0)
    b.BackgroundColor3 = Color3.fromRGB(50,18,72)
    b.BackgroundTransparency = 0.1
    b.TextColor3 = Color3.fromRGB(235,215,255)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
    return b
end
local HomeTab = makeTab("Home",0)
local MainTab = makeTab("Main",68)
local EspTab  = makeTab("ESP",136)
local EvTab   = makeTab("Evid",204)
local MoreTab = makeTab("More",272)

local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1,-20,1,-86)
Content.Position = UDim2.new(0,10,0,84)
Content.BackgroundTransparency = 1
Content.ZIndex = 3

-- HOME
local HomeP = Instance.new("Frame", Content)
HomeP.Size = UDim2.new(1,0,1,0)
HomeP.BackgroundTransparency = 1
HomeP.ZIndex = 3
local HT = Instance.new("TextLabel", HomeP)
HT.Size = UDim2.new(1,0,0,45)
HT.Position = UDim2.new(0,0,0,20)
HT.BackgroundTransparency = 1
HT.TextColor3 = Color3.fromRGB(255,80,140)
HT.Text = "Welcome to Tarot Hub"
HT.Font = Enum.Font.GothamBold
HT.TextSize = 19
HT.ZIndex = 4
local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1,0,0,36)
RemoveBtn.Position = UDim2.new(0,0,0,120)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140,30,50)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 14
RemoveBtn.ZIndex = 4
Instance.new("UICorner",RemoveBtn).CornerRadius = UDim.new(0,8)

-- MAIN
local MainP = Instance.new("Frame", Content)
MainP.Size = UDim2.new(1,0,1,0)
MainP.BackgroundTransparency = 1
MainP.Visible = false
MainP.ZIndex = 3
local SpeedLabel = Instance.new("TextLabel", MainP)
SpeedLabel.Size = UDim2.new(1,0,0,22)
SpeedLabel.Position = UDim2.new(0,0,0,2)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = Color3.fromRGB(230,200,255)
SpeedLabel.Text = "Speed: 16"
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextSize = 14
SpeedLabel.ZIndex = 4

local function applySpeed()
    SpeedLabel.Text = "Speed: " .. curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end
local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0,90,0,32)
MinusS.Position = UDim2.new(0,0,0,28)
MinusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 14
MinusS.ZIndex = 4
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)
MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,90,0,32)
PlusS.Position = UDim2.new(0,100,0,28)
PlusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 14
PlusS.ZIndex = 4
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(50, curSpeed + 10) applySpeed() end)

local function makeMainBtn(txt,y,col)
    local b = Instance.new("TextButton", MainP)
    b.Size = UDim2.new(1,0,0,34)
    b.Position = UDim2.new(0,0,0,y)
    b.BackgroundColor3 = col
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    return b
end
local NVBtn = makeMainBtn("Night Vision: OFF", 68, Color3.fromRGB(45,20,75))
local HuntBtn = makeMainBtn("Hunt Detect: OFF", 106, Color3.fromRGB(50,20,80))
local RoomBtn = makeMainBtn("Freezing Room ESP: OFF", 144, Color3.fromRGB(45,20,75))
local ResLbl = Instance.new("TextLabel", MainP)
ResLbl.Size = UDim2.new(1,0,0,20)
ResLbl.Position = UDim2.new(0,0,0,185)
ResLbl.BackgroundTransparency = 1
ResLbl.TextColor3 = Color3.fromRGB(255,100,160)
ResLbl.Text = "Made by jimmiop - All Rights Reserved"
ResLbl.Font = Enum.Font.GothamBold
ResLbl.TextSize = 11
ResLbl.ZIndex = 4

-- ESP
local EspP = Instance.new("Frame", Content)
EspP.Size = UDim2.new(1,0,1,0)
EspP.BackgroundTransparency = 1
EspP.Visible = false
EspP.ZIndex = 3
local function makeEB(txt,y,col)
    local b = Instance.new("TextButton", EspP)
    b.Size = UDim2.new(1,0,0,36)
    b.Position = UDim2.new(0,0,0,y)
    b.BackgroundColor3 = col
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    return b
end
local CursedBtn = makeEB("Cursed Items ESP: OFF",6,Color3.fromRGB(50,20,80))
local GhostBtn = makeEB("Ghost ESP: OFF",46,Color3.fromRGB(100,20,30))
local OrbBtn = makeEB("Ghost Orb ESP: OFF",86,Color3.fromRGB(45,20,75))

-- EVIDENCE
local EvP = Instance.new("Frame", Content)
EvP.Size = UDim2.new(1,0,1,0)
EvP.BackgroundTransparency = 1
EvP.Visible = false
EvP.ZIndex = 3
local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1,0,0,40)
EvidenceBtn.Position = UDim2.new(0,0,0,10)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 14
EvidenceBtn.ZIndex = 4
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,8)

-- MORE
local MoreP = Instance.new("Frame", Content)
MoreP.Size = UDim2.new(1,0,1,0)
MoreP.BackgroundTransparency = 1
MoreP.Visible = false
MoreP.ZIndex = 3
local moreScroll = Instance.new("ScrollingFrame", MoreP)
moreScroll.Size = UDim2.new(1,0,1,0)
moreScroll.BackgroundTransparency = 1
moreScroll.ScrollBarThickness = 4
moreScroll.CanvasSize = UDim2.new(0,0,0,640)
moreScroll.ZIndex = 3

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
    btn.Size = UDim2.new(1,-8,0,28)
    btn.Position = UDim2.new(0,4,0,yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50,20,80)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.ZIndex = 4
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,6)
    btn.MouseButton1Click:Connect(function()
        evidenceState[key] = not (evidenceState[key] or false)
        manualEv[key] = evidenceState[key]
        btn.Text = label .. ": " .. (evidenceState[key] and "YES" or "NO")
        btn.BackgroundColor3 = evidenceState[key] and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 32
end

local GuessLbl = Instance.new("TextLabel", moreScroll)
GuessLbl.Size = UDim2.new(1,-8,0,220)
GuessLbl.Position = UDim2.new(0,4,0,yPos)
GuessLbl.BackgroundTransparency = 1
GuessLbl.TextColor3 = Color3.fromRGB(255,190,235)
GuessLbl.Text = "Smart Helper: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 4

local function show(p)
    HomeP.Visible = p=="H"
    MainP.Visible = p=="M"
    EspP.Visible = p=="E"
    EvP.Visible = p=="V"
    MoreP.Visible = p=="More"
end
HomeTab.MouseButton1Click:Connect(function() show("H") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
EvTab.MouseButton1Click:Connect(function() show("V") end)
MoreTab.MouseButton1Click:Connect(function() show("More") end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Toggle.Text = Main.Visible and "-" or "+"
end)

-- Cached ghost models for perf
local cachedGhosts = {}
local lastGhostCache = 0
local function updateGhostCache()
    local list = {}
    for _,v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
            table.insert(list, v)
        end
    end
    cachedGhosts = list
end

local function getPart(v)
    if v:IsA("BasePart") and v.Position.Magnitude>0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart",true)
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

local function hasUVEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true) then return true end
    end
    return false
end

local function hasWritingEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwritingbook",1,true) or nl=="ghostwriting" or nl=="writing" then
            for k, a in pairs(v:GetAttributes()) do
                local kl = tostring(k):lower()
                if (kl:find("written") or kl:find("ink") or kl:find("scribble")) and a == true then return true end
            end
            for _,d in ipairs(v:GetDescendants()) do
                local dn = d.Name:lower()
                if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) then return true end
                if d:IsA("Decal") or d:IsA("Texture") then
                    if dn:find("ink",1,true) or dn:find("write",1,true) or dn:find("scribble",1,true) then return true end
                end
            end
        end
    end
    return false
end

local function hasSpiritBoxEvidence()
    local char = player.Character
    local myPos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
    for _,s in ipairs(workspace:GetDescendants()) do
        if s:IsA("Sound") and s.IsPlaying then
            local sn = s.Name:lower()
            if sn:find("whisper",1,true) or sn:find("spirit",1,true) or sn:find("voice",1,true) or sn:find("response",1,true) then
                local part = s.Parent
                if part and part:IsA("BasePart") and myPos then
                    if (part.Position - myPos).Magnitude < 60 then return true end
                else return true end
            end
        end
    end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("spiritresponse",1,true) or nl:find("spiritboxresponse",1,true) then return true end
    end
    return false
end

local function readSanity()
    for _,v in ipairs(player:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") or v:IsA("StringValue") then
            local n = v.Name:lower()
            if n:find("sanity",1,true) then return tostring(v.Value) end
        end
    end
    local san = player:GetAttribute("Sanity")
    if san then return tostring(san) end
    return "N/A"
end

CursedBtn.MouseButton1Click:Connect(function()
    espOn = not espOn
    CursedBtn.Text = espOn and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    CursedBtn.BackgroundColor3 = espOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    scanESP()
end)
GhostBtn.MouseButton1Click:Connect(function()
    ghostOn = not ghostOn
    GhostBtn.Text = ghostOn and "Ghost ESP: ON" or "Ghost ESP: OFF"
    GhostBtn.BackgroundColor3 = ghostOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(100,20,30)
    scanESP()
end)
NVBtn.MouseButton1Click:Connect(function()
    nvOn = not nvOn
    NVBtn.Text = nvOn and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = nvOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(45,20,75)
    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end
    if nvOn then
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"; cc.Brightness = 0.12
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
    HuntBtn.BackgroundColor3 = huntOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    if not huntOn then
        Banner.Visible = false; TimerLbl.Visible = false; huntActive = false
    else
        Banner.Visible = true; TimerLbl.Visible = false
        Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
        BText.Text = "No Hunt Detected"; BText.TextColor3 = Color3.fromRGB(80,80,80)
    end
end)
RoomBtn.MouseButton1Click:Connect(function()
    roomOn = not roomOn
    RoomBtn.Text = roomOn and "Freezing Room ESP: ON" or "Freezing Room ESP: OFF"
    RoomBtn.BackgroundColor3 = roomOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(45,20,75)
    clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    if roomOn then
        local p,t,n = updateColdestRoom()
        if p then addESP(p, string.format("%s | %.1f C", n, t), "room"); roomTrackedKey = p end
    end
end)
OrbBtn.MouseButton1Click:Connect(function()
    orbOn = not orbOn
    OrbBtn.Text = orbOn and "Ghost Orb ESP: ON" or "Ghost Orb ESP: OFF"
    OrbBtn.BackgroundColor3 = orbOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(45,20,75)
    if orbOn then scanOrbs() end
end)

local function detectEvidenceStrict()
    local result = {EMF5=false, Writing=false, UV=false, SLS=false, GhostOrbs=false, SpiritBox=false, Water=false, Freezing=false}
    result.Writing = hasWritingEvidence()
    result.UV = hasUVEvidence()
    result.SpiritBox = hasSpiritBoxEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name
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
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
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
    if #confirmed == 0 then
        GuessLbl.Text = "Smart Helper: Scanning...\nSanity: "..playerSanity.."\n"..special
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
    text = text .. "EMF Part: "..emfPartName.." | Sanity: "..playerSanity.."\n"
    text = text .. "Possible: "..(#top>0 and table.concat(top,", ") or "None yet").."\n"
    if special ~= "" then text = text .. special end
    text = text .. "You decide the final ghost."
    GuessLbl.Text = text
end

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
        f.Size = UDim2.new(0,250,0,280)
        f.Position = UDim2.new(0.5,-125,0.5,-140)
        f.BackgroundColor3 = Color3.fromRGB(18,6,28)
        f.BackgroundTransparency = 0.1
        f.Active = true; f.Draggable = true
        Instance.new("UICorner",f).CornerRadius = UDim.new(0,12)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,26)
        tt.Position = UDim2.new(0,0,0,6)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255,150,255)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 16
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-16,0,22)
            l.Position = UDim2.new(0,8,0,38+(i-1)*26)
            l.BackgroundTransparency = 1
            l.TextColor3 = Color3.fromRGB(210,190,230)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Font = Enum.Font.Gotham
            l.TextSize = 13
        end
        updateEvidence()
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

-- HUNT DETECTION: only real visible chase / hunt state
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
                    local sn = s.Name:lower()
                    if sn:find("hunt",1,true) or sn:find("heartbeat",1,true) or sn:find("dub",1,true) or sn:find("chase",1,true) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end

    -- Ghost cache update every 1.5s
    if tick() - lastGhostCache > 1.5 then
        lastGhostCache = tick()
        updateGhostCache()
    end

    -- Light/object/sing detection every 1.5s
    if tick() - lastLightFlickerCheck > 1.5 then
        lastLightFlickerCheck = tick()
        for _,s in ipairs(workspace:GetDescendants()) do
            if s:IsA("Sound") and s.IsPlaying then
                local sn = s.Name:lower()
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

    -- Hunt detection every 0.8s
    if huntOn and tick() - lastHuntCheck > 0.8 then
        lastHuntCheck = tick()
        local state = getHuntState()
        local hunting = false
        if state ~= nil then
            hunting = state
        else
            local chase, speed = isVisibleGhostChasing(65)
            if chase then hunting = true; if speed > 20 then revenantHint = true end end
            if not hunting and huntSoundPlaying() then
                -- require visible ghost within 85 to avoid ambient sound false positives
                if isVisibleGhostChasing(85) then hunting = true end
            end
        end
        if hunting then
            lastSeenHunt = tick()
            if not huntActive then
                huntActive = true; huntStart = tick(); huntCount = huntCount + 1
                Banner.BackgroundColor3 = Color3.fromRGB(180,10,30)
                BText.Text = "GHOST IS HUNTING"
                BText.TextColor3 = Color3.new(1,1,1)
                TimerLbl.Visible = true
            end
        elseif huntActive and tick() - lastSeenHunt > 3 then
            huntActive = false
            Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
            BText.Text = "No Hunt Detected"
            BText.TextColor3 = Color3.fromRGB(80,80,80)
            TimerLbl.Visible = false; TimerLbl.Text = ""
        end
        if huntActive then TimerLbl.Text = string.format("Hunting: %.0fs", tick() - huntStart) end
    end

    -- ESP update every 2s
    if (espOn or ghostOn) and tick() % 2 < 0.05 then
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

    if orbOn and tick() % 2 < 0.05 then scanOrbs() end

    -- Coldest room update ALWAYS every 1.5s (so Freezing works even when Room ESP off)
    if tick() % 1.5 < 0.05 then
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

    if tick() % 1.5 < 0.05 then
        updateEvidence()
        updateSmartHelper()
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _,d in pairs(tracked) do pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end) end
    BG:Destroy(); if EvGui then EvGui:Destroy() end; Gui:Destroy()
end)
