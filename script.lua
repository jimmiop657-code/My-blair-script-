print("Tarot Hub Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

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

-- LOADING 5s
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
TweenService:Create(LFill, TweenInfo.new(4.5), {Size = UDim2.new(1,0,1,0)}):Play()
task.wait(5.0)
L:Destroy()
print("Tarot Hub v13 Loaded")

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

-- UI
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,44,0,44)
Toggle.Position = UDim2.new(0,20,0,80)
Toggle.BackgroundColor3 = Color3.fromRGB(30,10,45)
Toggle.BackgroundTransparency = 0.08
Toggle.TextColor3 = Color3.fromRGB(230,100,255)
Toggle.Text = "-"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 26
Toggle.ZIndex = 5
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)
local TSt = Instance.new("UIStroke", Toggle)
TSt.Color = Color3.fromRGB(180,50,200)
TSt.Thickness = 1.5

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,350,0,430)
Main.Position = UDim2.new(0.5,-175,0.1,0)
Main.BackgroundColor3 = Color3.fromRGB(16,6,26)
Main.BackgroundTransparency = 0.15
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Main.ClipsDescendants = false
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,16)

local Shadow = Instance.new("Frame", Main)
Shadow.Size = UDim2.new(1,12,1,12)
Shadow.Position = UDim2.new(0,6,0,8)
Shadow.BackgroundColor3 = Color3.new(0,0,0)
Shadow.BackgroundTransparency = 0.55
Shadow.BorderSizePixel = 0
Shadow.ZIndex = 1
Instance.new("UICorner",Shadow).CornerRadius = UDim.new(0,16)

local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(200,50,150)
St.Thickness = 2.5
St.Transparency = 0.1
St.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

Main.Size = UDim2.new(0,0,0,0)
Main.BackgroundTransparency = 1
local openInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(Main, openInfo, {Size = UDim2.new(0,350,0,430), BackgroundTransparency = 0.15}):Play()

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
    b.Size = UDim2.new(0,64,1,0)
    b.Position = UDim2.new(0,x,0,0)
    b.BackgroundColor3 = Color3.fromRGB(50,18,72)
    b.BackgroundTransparency = 0.15
    b.TextColor3 = Color3.fromRGB(230,200,255)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
    local stroke = Instance.new("UIStroke", b)
    stroke.Color = Color3.fromRGB(150,60,200)
    stroke.Thickness = 1
    return b
end
local HomeTab = makeTab("Home",0)
local MainTab = makeTab("Main",66)
local EspTab  = makeTab("ESP",132)
local EvTab   = makeTab("Evid",198)
local MoreTab = makeTab("More",264)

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
RemoveBtn.BackgroundTransparency = 0.1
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
SpeedLabel.Size = UDim2.new(1,0,0,26)
SpeedLabel.Position = UDim2.new(0,0,0,4)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = Color3.fromRGB(230,200,255)
SpeedLabel.Text = "Speed: 16"
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextSize = 15
SpeedLabel.ZIndex = 4

local curSpeed = 16
local function applySpeed()
    SpeedLabel.Text = "Speed: " .. curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end
local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0,90,0,34)
MinusS.Position = UDim2.new(0,0,0,34)
MinusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 14
MinusS.ZIndex = 4
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)
MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,90,0,34)
PlusS.Position = UDim2.new(0,100,0,34)
PlusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 14
PlusS.ZIndex = 4
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(50, curSpeed + 10) applySpeed() end)
local ResLbl = Instance.new("TextLabel", MainP)
ResLbl.Size = UDim2.new(1,0,0,22)
ResLbl.Position = UDim2.new(0,0,0,85)
ResLbl.BackgroundTransparency = 1
ResLbl.TextColor3 = Color3.fromRGB(255,100,160)
ResLbl.Text = "Made by jimmiop - All Rights Reserved"
ResLbl.Font = Enum.Font.GothamBold
ResLbl.TextSize = 12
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
    b.BackgroundTransparency = 0.1
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    local stroke = Instance.new("UIStroke", b)
    stroke.Color = Color3.fromRGB(150,60,200)
    stroke.Thickness = 1
    return b
end
local CursedBtn = makeEB("Cursed Items ESP: OFF",6,Color3.fromRGB(50,20,80))
local GhostBtn = makeEB("Ghost ESP: OFF",46,Color3.fromRGB(100,20,30))
local NVBtn = makeEB("Night Vision: OFF",86,Color3.fromRGB(45,20,75))
local HuntBtn = makeEB("Hunt Detect: OFF",126,Color3.fromRGB(50,20,80))
local RoomBtn = makeEB("Freezing Room ESP: OFF",166,Color3.fromRGB(45,20,75))
local OrbBtn = makeEB("Ghost Orb ESP: OFF",206,Color3.fromRGB(45,20,75))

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
EvidenceBtn.BackgroundTransparency = 0.1
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 14
EvidenceBtn.ZIndex = 4
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,8)

-- MORE TAB
local MoreP = Instance.new("Frame", Content)
MoreP.Size = UDim2.new(1,0,1,0)
MoreP.BackgroundTransparency = 1
MoreP.Visible = false
MoreP.ZIndex = 3

local DisturbedSaltLbl = Instance.new("TextLabel", MoreP)
DisturbedSaltLbl.Size = UDim2.new(1,0,0,24)
DisturbedSaltLbl.Position = UDim2.new(0,0,0,8)
DisturbedSaltLbl.BackgroundTransparency = 1
DisturbedSaltLbl.TextColor3 = Color3.fromRGB(230,200,255)
DisturbedSaltLbl.Text = "Disturbed Salt: NO"
DisturbedSaltLbl.Font = Enum.Font.GothamBold
DisturbedSaltLbl.TextSize = 14
DisturbedSaltLbl.ZIndex = 4

local SaltBtn = Instance.new("TextButton", MoreP)
SaltBtn.Size = UDim2.new(0,110,0,32)
SaltBtn.Position = UDim2.new(0,0,0,36)
SaltBtn.BackgroundColor3 = Color3.fromRGB(70,30,100)
SaltBtn.TextColor3 = Color3.new(1,1,1)
SaltBtn.Text = "Toggle Salt"
SaltBtn.Font = Enum.Font.GothamBold
SaltBtn.TextSize = 13
SaltBtn.ZIndex = 4
Instance.new("UICorner",SaltBtn).CornerRadius = UDim.new(0,6)

local WaterLbl = Instance.new("TextLabel", MoreP)
WaterLbl.Size = UDim2.new(1,0,0,24)
WaterLbl.Position = UDim2.new(0,0,0,76)
WaterLbl.BackgroundTransparency = 1
WaterLbl.TextColor3 = Color3.fromRGB(230,200,255)
WaterLbl.Text = "Water Sound: NO"
WaterLbl.Font = Enum.Font.GothamBold
WaterLbl.TextSize = 14
WaterLbl.ZIndex = 4

local WaterBtn = Instance.new("TextButton", MoreP)
WaterBtn.Size = UDim2.new(0,110,0,32)
WaterBtn.Position = UDim2.new(0,0,0,104)
WaterBtn.BackgroundColor3 = Color3.fromRGB(70,30,100)
WaterBtn.TextColor3 = Color3.new(1,1,1)
WaterBtn.Text = "Toggle Water"
WaterBtn.Font = Enum.Font.GothamBold
WaterBtn.TextSize = 13
WaterBtn.ZIndex = 4
Instance.new("UICorner",WaterBtn).CornerRadius = UDim.new(0,6)

local GuessLbl = Instance.new("TextLabel", MoreP)
GuessLbl.Size = UDim2.new(1,0,0,80)
GuessLbl.Position = UDim2.new(0,0,0,146)
GuessLbl.BackgroundTransparency = 1
GuessLbl.TextColor3 = Color3.fromRGB(255,120,200)
GuessLbl.Text = "Ghost Guess: N/A"
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 16
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.ZIndex = 4

local guessSalt = false
local guessWater = false

SaltBtn.MouseButton1Click:Connect(function()
    guessSalt = not guessSalt
    DisturbedSaltLbl.Text = "Disturbed Salt: " .. (guessSalt and "YES" or "NO")
    SaltBtn.BackgroundColor3 = guessSalt and Color3.fromRGB(35,140,100) or Color3.fromRGB(70,30,100)
end)
WaterBtn.MouseButton1Click:Connect(function()
    guessWater = not guessWater
    WaterLbl.Text = "Water Sound: " .. (guessWater and "YES" or "NO")
    WaterBtn.BackgroundColor3 = guessWater and Color3.fromRGB(35,140,100) or Color3.fromRGB(70,30,100)
end)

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
    if Main.Visible then
        Main.Size = UDim2.new(0,0,0,0)
        Main.BackgroundTransparency = 1
        TweenService:Create(Main, openInfo, {Size = UDim2.new(0,350,0,430), BackgroundTransparency = 0.15}):Play()
    end
end)

local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local evidenceOn = false
local tracked, EvGui = {}, nil
local coldestRoomName, coldestRoomTemp = "", 0
local roomTrackedKey = nil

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
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,60,60) or kind=="room" and Color3.fromRGB(100,230,255) or kind=="orb" and Color3.fromRGB(100,255,180) or Color3.fromRGB(255,80,140)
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

local function findColdest()
    local bestT,bestP,bestN = math.huge,nil,""
    for _,v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Name:lower():find("temp") then
            local val = tonumber(v.Value)
            if val and val < bestT and val >= -10 then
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
    return bestP,bestT,bestN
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
    HuntBtn.BackgroundColor3 = huntOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    if not huntOn then
        Banner.Visible = false
        TimerLbl.Visible = false
    else
        Banner.Visible = true
        TimerLbl.Visible = true
        Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
        BText.Text = "No Hunt Detected"
        BText.TextColor3 = Color3.fromRGB(80,80,80)
    end
end)
RoomBtn.MouseButton1Click:Connect(function()
    roomOn = not roomOn
    RoomBtn.Text = roomOn and "Freezing Room ESP: ON" or "Freezing Room ESP: OFF"
    RoomBtn.BackgroundColor3 = roomOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(45,20,75)
    clearRoomESP()
    if roomOn then
        local p,t,n = findColdest()
        if p then
            coldestRoomName, coldestRoomTemp = n, t
            addESP(p,string.format("%s | %.1f C",n,t),"room")
            roomTrackedKey = p
        end
    end
end)
OrbBtn.MouseButton1Click:Connect(function()
    orbOn = not orbOn
    OrbBtn.Text = orbOn and "Ghost Orb ESP: ON" or "Ghost Orb ESP: OFF"
    OrbBtn.BackgroundColor3 = orbOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(45,20,75)
    if orbOn then scanOrbs() end
end)

-- Evidence detection
local function detectEvidence()
    local hasWriting, hasSLS, hasUV, hasOrb, hasSpiritBox, hasWater = false,false,false,false,false,false
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("writingbook",1,true) or nl:find("writing book",1,true) then hasWriting = true end
        if nl:find("sls",1,true) or nl:find("anomaly",1,true) then hasSLS = true end
        if nl:find("uv",1,true) then hasUV = true end
        if nl=="ghostorb" or nl=="ghost orb" then hasOrb = true end
        if nl:find("spiritbox",1,true) or nl:find("spirit box",1,true) then hasSpiritBox = true end
    end
    for _,s in ipairs(game:GetDescendants()) do
        if s:IsA("Sound") and s.IsPlaying then
            local sn = s.Name:lower()
            if sn:find("water",1,true) or sn:find("sink",1,true) or sn:find("tap",1,true) or sn:find("faucet",1,true) then
                hasWater = true
                break
            end
        end
    end
    return hasWriting, hasSLS, hasUV, hasOrb, hasSpiritBox, hasWater
end

local function updateEvidence()
    if not evidenceOn or not EvGui then return end
    local f = EvGui:FindFirstChild("Panel")
    if not f then return end
    local hasWriting, hasSLS, hasUV, hasOrb, hasSpiritBox, hasWater = detectEvidence()
    local texts = {
        string.format("Freezing: %s | %.1f C", coldestRoomName ~= "" and coldestRoomName or "N/A", coldestRoomTemp),
        "Ghost Writing: " .. (hasWriting and "YES" or "NO"),
        "SLS/Anomaly: " .. (hasSLS and "YES" or "NO"),
        "UV: " .. (hasUV and "YES" or "NO"),
        "Ghost Orb: " .. (hasOrb and "YES" or "NO"),
        "Spirit Box: " .. (hasSpiritBox and "YES" or "NO"),
        "Sanity: " .. tostring(player:GetAttribute("Sanity") or "N/A")
    }
    for i, txt in ipairs(texts) do
        local l = f:FindFirstChild("Line"..i)
        if l then l.Text = txt end
    end
end

local function updateGuess()
    local hasWriting, hasSLS, hasUV, hasOrb, hasSpiritBox, hasWater = detectEvidence()
    local salt = guessSalt
    local water = guessWater or hasWater
    if water then WaterLbl.Text = "Water Sound: YES"
    else WaterLbl.Text = "Water Sound: NO" end

    local guess = "Unknown"
    local reasons = {}

    if water then
        guess = "Strigoi"
        table.insert(reasons, "Water sound detected")
    elseif not salt and hasWriting then
        guess = "Wraith"
        table.insert(reasons, "Disturbed Salt: NO + Ghost Writing")
    elseif hasUV and hasWriting and hasSLS then
        guess = "Cryptic Nun"
        table.insert(reasons, "UV + Ghost Writing + SLS")
    elseif hasSpiritBox and hasWriting then
        guess = "Krampus"
        table.insert(reasons, "Spirit Box + Ghost Writing")
    elseif hasOrb and hasUV then
        guess = "Smiley"
        table.insert(reasons, "Ghost Orb + UV")
    elseif hasSLS and hasSpiritBox then
        guess = "Harold"
        table.insert(reasons, "SLS + Spirit Box")
    elseif hasUV then
        guess = "Cryptic"
        table.insert(reasons, "UV")
    elseif hasWriting then
        guess = "Hunchback"
        table.insert(reasons, "Ghost Writing")
    elseif hasSLS then
        guess = "Scarecrow"
        table.insert(reasons, "SLS")
    elseif hasOrb then
        guess = "Dreamlurker"
        table.insert(reasons, "Ghost Orb")
    elseif hasSpiritBox then
        guess = "Ikiryo"
        table.insert(reasons, "Spirit Box")
    elseif salt then
        guess = "Martyr"
        table.insert(reasons, "Disturbed Salt: YES")
    end

    GuessLbl.Text = "Ghost Guess: " .. guess .. "\nReasons: " .. (#reasons > 0 and table.concat(reasons, ", ") or "Not enough evidence")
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
        local f = Instance.new("Frame", EvGui)
        f.Name = "Panel"
        f.Size = UDim2.new(0,250,0,280)
        f.Position = UDim2.new(0.5,-125,0.5,-140)
        f.BackgroundColor3 = Color3.fromRGB(18,6,28)
        f.BackgroundTransparency = 0.1
        f.Active = true
        f.Draggable = true
        Instance.new("UICorner",f).CornerRadius = UDim.new(0,12)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,26)
        tt.Position = UDim2.new(0,0,0,6)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255,150,255)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 16
        local y = 38
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-16,0,22)
            l.Position = UDim2.new(0,8,0,y)
            l.BackgroundTransparency = 1
            l.TextColor3 = Color3.fromRGB(210,190,230)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Font = Enum.Font.Gotham
            l.TextSize = 13
            y = y + 26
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
        if tick()-lastHuntCheck > 1.5 then
            lastHuntCheck = tick()
            local foundGhost = false
            for _,v in ipairs(workspace:GetDescendants()) do
                if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
                    foundGhost = true break
                end
            end
            local soundHunt = false
            for _,v in ipairs(game:GetDescendants()) do
                if v:IsA("Sound") and v.IsPlaying then
                    local nl = v.Name:lower()
                    if nl:find("dub") or nl:find("heart") or nl:find("hunt") then soundHunt = true break end
                end
            end
            if foundGhost or soundHunt then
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
        if huntActive then
            TimerLbl.Text = string.format("Hunting: %.0fs",tick()-huntStart)
        end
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
    if roomOn and tick()%3<0.05 then
        local p,t,n = findColdest()
        if p then
            coldestRoomName, coldestRoomTemp = n, t
            if roomTrackedKey ~= p then
                clearRoomESP()
                addESP(p,string.format("%s | %.1f C",n,t),"room")
                roomTrackedKey = p
            end
        end
    end
    if evidenceOn and tick()%1<0.05 then updateEvidence() end
    if tick()%1<0.05 then updateGuess() end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _,d in pairs(tracked) do
        pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end)
    end
    BG:Destroy()
    if EvGui then EvGui:Destroy() end
    Gui:Destroy()
end)
