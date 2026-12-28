print("Tarot Hub Loading...")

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

for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- LOADING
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
LSt.Transparency = 0.2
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
TweenService:Create(LFill, TweenInfo.new(3.5), {Size = UDim2.new(1,0,1,0)}):Play()
task.wait(4.0)
L:Destroy()
print("Tarot Hub v27 Loaded")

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

-- UI (slightly smaller)
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,40,0,40)
Toggle.Position = UDim2.new(0,16,0,70)
Toggle.BackgroundColor3 = Color3.fromRGB(30,10,45)
Toggle.BackgroundTransparency = 0.08
Toggle.TextColor3 = Color3.fromRGB(230,100,255)
Toggle.Text = "-"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 24
Toggle.ZIndex = 5
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)
local TSt = Instance.new("UIStroke", Toggle)
TSt.Color = Color3.fromRGB(180,50,200)
TSt.Thickness = 1.5

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,340,0,440)
Main.Position = UDim2.new(0.5,-170,0.1,0)
Main.BackgroundColor3 = Color3.fromRGB(16,6,26)
Main.BackgroundTransparency = 0.15
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,14)

local Shadow = Instance.new("Frame", Main)
Shadow.Size = UDim2.new(1,10,1,10)
Shadow.Position = UDim2.new(0,5,0,7)
Shadow.BackgroundColor3 = Color3.new(0,0,0)
Shadow.BackgroundTransparency = 0.55
Shadow.BorderSizePixel = 0
Shadow.ZIndex = 1
Instance.new("UICorner",Shadow).CornerRadius = UDim.new(0,14)

local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(200,50,150)
St.Thickness = 2.2
St.Transparency = 0.1

Main.Size = UDim2.new(0,0,0,0)
local openInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(Main, openInfo, {Size = UDim2.new(0,340,0,440)}):Play()

local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1,0,0,42)
Header.BackgroundColor3 = Color3.fromRGB(35,10,50)
Header.BackgroundTransparency = 0.05
Header.ZIndex = 3
Instance.new("UICorner",Header).CornerRadius = UDim.new(0,14)

local Logo = Instance.new("ImageLabel", Header)
Logo.Size = UDim2.new(0,30,0,30)
Logo.Position = UDim2.new(0,10,0,6)
Logo.BackgroundTransparency = 1
Logo.Image = "rbxassetid://7733960981"
Logo.ScaleType = Enum.ScaleType.Fit
Logo.ZIndex = 4

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(1,-55,1,0)
Title.Position = UDim2.new(0,46,0,0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255,210,255)
Title.Text = "Tarot Hub"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 4

local TabBar = Instance.new("Frame", Main)
TabBar.Size = UDim2.new(1,-16,0,28)
TabBar.Position = UDim2.new(0,8,0,48)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 3

local function makeTab(txt,x)
    local b = Instance.new("TextButton", TabBar)
    b.Size = UDim2.new(0,62,1,0)
    b.Position = UDim2.new(0,x,0,0)
    b.BackgroundColor3 = Color3.fromRGB(50,18,72)
    b.BackgroundTransparency = 0.15
    b.TextColor3 = Color3.fromRGB(230,200,255)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
    return b
end
local HomeTab = makeTab("Home",0)
local MainTab = makeTab("Main",64)
local EspTab  = makeTab("ESP",128)
local EvTab   = makeTab("Evid",192)
local MoreTab = makeTab("More",256)

local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1,-16,1,-80)
Content.Position = UDim2.new(0,8,0,78)
Content.BackgroundTransparency = 1
Content.ZIndex = 3

-- HOME
local HomeP = Instance.new("Frame", Content)
HomeP.Size = UDim2.new(1,0,1,0)
HomeP.BackgroundTransparency = 1
local HT = Instance.new("TextLabel", HomeP)
HT.Size = UDim2.new(1,0,0,40)
HT.Position = UDim2.new(0,0,0,16)
HT.BackgroundTransparency = 1
HT.TextColor3 = Color3.fromRGB(255,80,140)
HT.Text = "Welcome to Tarot Hub"
HT.Font = Enum.Font.GothamBold
HT.TextSize = 17
local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1,0,0,34)
RemoveBtn.Position = UDim2.new(0,0,0,105)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140,30,50)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 13
Instance.new("UICorner",RemoveBtn).CornerRadius = UDim.new(0,8)

-- MAIN
local MainP = Instance.new("Frame", Content)
MainP.Size = UDim2.new(1,0,1,0)
MainP.BackgroundTransparency = 1
MainP.Visible = false
local SpeedLabel = Instance.new("TextLabel", MainP)
SpeedLabel.Size = UDim2.new(1,0,0,20)
SpeedLabel.Position = UDim2.new(0,0,0,2)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = Color3.fromRGB(230,200,255)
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
MinusS.Size = UDim2.new(0,85,0,30)
MinusS.Position = UDim2.new(0,0,0,26)
MinusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 13
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)
MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,85,0,30)
PlusS.Position = UDim2.new(0,95,0,26)
PlusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 13
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(50, curSpeed + 10) applySpeed() end)

local function makeMainBtn(txt,y,col)
    local b = Instance.new("TextButton", MainP)
    b.Size = UDim2.new(1,0,0,32)
    b.Position = UDim2.new(0,0,0,y)
    b.BackgroundColor3 = col
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    return b
end
local NVBtn = makeMainBtn("Night Vision: OFF", 62, Color3.fromRGB(45,20,75))
local HuntBtn = makeMainBtn("Hunt Detect: OFF", 98, Color3.fromRGB(50,20,80))
local RoomBtn = makeMainBtn("Freezing Room ESP: OFF", 134, Color3.fromRGB(45,20,75))
local ResLbl = Instance.new("TextLabel", MainP)
ResLbl.Size = UDim2.new(1,0,0,18)
ResLbl.Position = UDim2.new(0,0,0,172)
ResLbl.BackgroundTransparency = 1
ResLbl.TextColor3 = Color3.fromRGB(255,100,160)
ResLbl.Text = "Made by jimmiop - All Rights Reserved"
ResLbl.Font = Enum.Font.GothamBold
ResLbl.TextSize = 10

-- ESP
local EspP = Instance.new("Frame", Content)
EspP.Size = UDim2.new(1,0,1,0)
EspP.BackgroundTransparency = 1
EspP.Visible = false
local function makeEB(txt,y,col)
    local b = Instance.new("TextButton", EspP)
    b.Size = UDim2.new(1,0,0,34)
    b.Position = UDim2.new(0,0,0,y)
    b.BackgroundColor3 = col
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    return b
end
local CursedBtn = makeEB("Cursed Items ESP: OFF",4,Color3.fromRGB(50,20,80))
local GhostBtn = makeEB("Ghost ESP: OFF",42,Color3.fromRGB(100,20,30))
local OrbBtn = makeEB("Ghost Orb ESP: OFF",80,Color3.fromRGB(45,20,75))

-- EVIDENCE
local EvP = Instance.new("Frame", Content)
EvP.Size = UDim2.new(1,0,1,0)
EvP.BackgroundTransparency = 1
EvP.Visible = false
local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1,0,0,38)
EvidenceBtn.Position = UDim2.new(0,0,0,8)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 13
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,8)

-- MORE
local MoreP = Instance.new("Frame", Content)
MoreP.Size = UDim2.new(1,0,1,0)
MoreP.BackgroundTransparency = 1
MoreP.Visible = false
local moreScroll = Instance.new("ScrollingFrame", MoreP)
moreScroll.Size = UDim2.new(1,0,1,0)
moreScroll.BackgroundTransparency = 1
moreScroll.ScrollBarThickness = 3
moreScroll.CanvasSize = UDim2.new(0,0,0,560)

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
    btn.BackgroundColor3 = Color3.fromRGB(50,20,80)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,6)
    btn.MouseButton1Click:Connect(function()
        evidenceState[key] = not (evidenceState[key] or false)
        btn.Text = label .. ": " .. (evidenceState[key] and "YES" or "NO")
        btn.BackgroundColor3 = evidenceState[key] and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 30
end

local GuessLbl = Instance.new("TextLabel", moreScroll)
GuessLbl.Size = UDim2.new(1,-8,0,160)
GuessLbl.Position = UDim2.new(0,4,0,yPos)
GuessLbl.BackgroundTransparency = 1
GuessLbl.TextColor3 = Color3.fromRGB(255,170,220)
GuessLbl.Text = "Smart Helper: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top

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

local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local evidenceOn = false
local tracked, EvGui = {}, nil
local coldestRoomName, coldestRoomTemp = "", 100
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 100, nil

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
        bb.Size = UDim2.new(0,170,0,26)
        bb.StudsOffset = Vector3.new(0,2.3,0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local t = Instance.new("TextLabel", bb)
        t.Size = UDim2.new(1,0,1,0)
        t.BackgroundTransparency = 1
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,60,60) or kind=="room" and Color3.fromRGB(100,230,255) or kind=="orb" and Color3.fromRGB(100,255,180) or kind=="emf" and Color3.fromRGB(255,220,80) or Color3.fromRGB(255,80,140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 11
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
            roomLocked = true; lockedRoomTemp = thermo
            lockedRoomName = houseN ~= "" and houseN or "Ghost Room"
            lockedRoomPart = houseP
            coldestRoomName = lockedRoomName; coldestRoomTemp = lockedRoomTemp
        end
    elseif houseT and houseT <= 0 then
        if not roomLocked or houseT < lockedRoomTemp - 0.5 then
            roomLocked = true; lockedRoomTemp = houseT
            lockedRoomPart = houseP; lockedRoomName = houseN
            coldestRoomName = lockedRoomName; coldestRoomTemp = lockedRoomTemp
        end
    else
        if roomLocked then
            coldestRoomName = lockedRoomName; coldestRoomTemp = lockedRoomTemp
        elseif thermo and houseT then
            if thermo < houseT then
                coldestRoomTemp = thermo; coldestRoomName = houseN ~= "" and houseN or "Current"
                lockedRoomPart = houseP
            else
                coldestRoomTemp = houseT; coldestRoomName = houseN; lockedRoomPart = houseP
            end
        elseif thermo then
            coldestRoomTemp = thermo; coldestRoomName = "Thermometer"
        elseif houseP then
            coldestRoomTemp = houseT; coldestRoomName = houseN; lockedRoomPart = houseP
        else
            coldestRoomTemp = thermo or 5.4; coldestRoomName = "N/A"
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

-- ===== FIXED GHOST WRITING DETECTION =====
local function hasWritingEvidence()
    local found = false
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        local isBook = nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwritingbook",1,true) or nl == "ghostwriting" or nl == "writing"
        if isBook then
            -- Check inside the book for text/ink (TextLabel, SurfaceGui, Decal, or Attribute/StringValue with text)
            for _,d in ipairs(v:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    if #d.Text > 0 and d.Text:match("%a") then found = true break end
                elseif d:IsA("StringValue") then
                    if #d.Value > 0 and d.Value:match("%a") then found = true break end
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    -- black ink written texture present
                    found = true break
                end
            end
            if found then break end
        end
    end
    return found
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
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name
        if nl == "UVPrint" or nl == "Fingerprint" or nl == "Handprint" or nl == "Footprint" then result.UV = true end
        if nl == "Anomaly" or nl == "SLSAnomaly" or nl == "SLS" then result.SLS = true end
        if nl == "GhostOrb" or nl == "Orb" then result.GhostOrbs = true end
        if nl == "SpiritResponse" or nl == "SpiritBoxResponse" then result.SpiritBox = true end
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
    if det.EMF5 then evidenceState.EMF5 = true end
    if det.Writing then evidenceState.Writing = true end
    if det.UV then evidenceState.UV = true end
    if det.SLS then evidenceState.SLS = true end
    if det.GhostOrbs then evidenceState.GhostOrbs = true end
    if det.SpiritBox then evidenceState.SpiritBox = true end
    if det.Freezing then evidenceState.Freezing = true end
    syncMoreButtons()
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
    if #confirmed == 0 then GuessLbl.Text = "Smart Helper: Scanning...\nNo evidences confirmed yet." return end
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
    local text = "Confirmed: "..table.concat(confirmed, ", ").."\nEMF Part: "..emfPartName.."\nPossible: "..(#top>0 and table.concat(top,", ") or "None yet").."\nYou decide the final ghost."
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
        -- Smaller compact panel
        local f = Instance.new("Frame", EvGui)
        f.Name = "Panel"
        f.Size = UDim2.new(0,220,0,230)
        f.Position = UDim2.new(0.5,-110,0.5,-115)
        f.BackgroundColor3 = Color3.fromRGB(18,6,28)
        f.BackgroundTransparency = 0.08
        f.Active = true; f.Draggable = true
        Instance.new("UICorner",f).CornerRadius = UDim.new(0,10)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,22)
        tt.Position = UDim2.new(0,0,0,5)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255,150,255)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 14
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-14,0,20)
            l.Position = UDim2.new(0,7,0,28+(i-1)*24)
            l.BackgroundTransparency = 1
            l.TextColor3 = Color3.fromRGB(210,190,230)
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
                    huntActive = true; huntStart = tick()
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
                TimerLbl.Visible = false; TimerLbl.Text = ""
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
