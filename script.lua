print("Tarot Hub Loaded")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local espOn, ghostOn, nvOn, speedOn, roomOn, orbOn, huntOn = false, false, false, false, false, false, true

local GHOSTS = {
    "harbinger", "clown", "dreamlurker", "ghost", "martyr", "cryptic",
    "cryptic nun", "smiley", "harold", "ikiryo", "krasue", "hunchback",
    "gunch", "scarecrow", "skull trooper", "headless", "evil santa",
    "krampus", "huntress"
}

local CURSED = {
    BooBooDoll=true, ["Boo Boo Doll"]=true, BooBoo=true,
    FuseBox=true, ["Fuse Box"]=true, Generator=true, Breaker=true,
    SpiritBoard=true, ["Spirit Board"]=true, Ouija=true,
    TarotCard=true, TarotCards=true, ["Tarot Card"]=true, ["Tarot Cards"]=true,
    SummoningCircle=true, ["Summoning Circle"]=true, Summoning=true, Altar=true
}

local function isGhost(name)
    local n = name:lower()
    for _, kw in ipairs(GHOSTS) do
        if n:find(kw, 1, true) then return true end
    end
    return false
end

for _, n in ipairs({"TarotHubUI", "TarotHubLoader", "TarotHuntBanner"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- LOADING
local Loader = Instance.new("ScreenGui", game.CoreGui)
Loader.Name = "TarotHubLoader"
Loader.ResetOnSpawn = false

local LF = Instance.new("Frame", Loader)
LF.Size = UDim2.new(0, 240, 0, 76)
LF.Position = UDim2.new(0.5, -120, 0.5, -38)
LF.BackgroundColor3 = Color3.fromRGB(22, 8, 32)
LF.BackgroundTransparency = 0.1
LF.BorderSizePixel = 0
Instance.new("UICorner", LF).CornerRadius = UDim.new(0, 12)

local LT = Instance.new("TextLabel", LF)
LT.Size = UDim2.new(1, 0, 0, 28)
LT.Position = UDim2.new(0, 0, 0, 8)
LT.BackgroundTransparency = 1
LT.TextColor3 = Color3.fromRGB(255, 180, 255)
LT.Text = "Tarot Hub Loading"
LT.Font = Enum.Font.GothamBold
LT.TextSize = 16

local LBg = Instance.new("Frame", LF)
LBg.Size = UDim2.new(0, 200, 0, 10)
LBg.Position = UDim2.new(0.5, -100, 0, 48)
LBg.BackgroundColor3 = Color3.fromRGB(55, 20, 70)
LBg.BorderSizePixel = 0
Instance.new("UICorner", LBg).CornerRadius = UDim.new(1, 0)

local LFill = Instance.new("Frame", LBg)
LFill.Size = UDim2.new(0, 0, 1, 0)
LFill.BackgroundColor3 = Color3.fromRGB(220, 60, 140)
LFill.BorderSizePixel = 0
Instance.new("UICorner", LFill).CornerRadius = UDim.new(1, 0)
TweenService:Create(LFill, TweenInfo.new(0.7), {Size = UDim2.new(1, 0, 1, 0)}):Play()
task.wait(0.75)
Loader:Destroy()

-- HUNT BANNER
local BGui = Instance.new("ScreenGui", game.CoreGui)
BGui.Name = "TarotHuntBanner"
BGui.ResetOnSpawn = false

local Banner = Instance.new("Frame", BGui)
Banner.Size = UDim2.new(0, 300, 0, 42)
Banner.Position = UDim2.new(0.5, -150, 0, 10)
Banner.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
Banner.BackgroundTransparency = 0.15
Banner.BorderSizePixel = 0
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0, 8)

local BText = Instance.new("TextLabel", Banner)
BText.Size = UDim2.new(1, 0, 1, 0)
BText.BackgroundTransparency = 1
BText.TextColor3 = Color3.fromRGB(80, 80, 80)
BText.Text = "No Hunt Detected"
BText.Font = Enum.Font.GothamBold
BText.TextSize = 15

local TimerLbl = Instance.new("TextLabel", BGui)
TimerLbl.Size = UDim2.new(0, 200, 0, 24)
TimerLbl.Position = UDim2.new(0.5, -100, 0, 54)
TimerLbl.BackgroundTransparency = 1
TimerLbl.TextColor3 = Color3.fromRGB(255, 100, 100)
TimerLbl.Text = ""
TimerLbl.Font = Enum.Font.GothamBold
TimerLbl.TextSize = 14

-- MAIN UI
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0, 44, 0, 44)
Toggle.Position = UDim2.new(0, 20, 0, 80)
Toggle.BackgroundColor3 = Color3.fromRGB(35, 12, 48)
Toggle.BackgroundTransparency = 0.1
Toggle.TextColor3 = Color3.fromRGB(230, 100, 255)
Toggle.Text = "-"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 26
Toggle.BorderSizePixel = 0
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(1, 0)

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 310, 0, 370)
Main.Position = UDim2.new(0.5, -155, 0.15, 0)
Main.BackgroundColor3 = Color3.fromRGB(18, 8, 28)
Main.BackgroundTransparency = 0.12
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(170, 40, 130)
St.Thickness = 1.5

local Header = Instance.new("Frame", Main)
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

local TabBar = Instance.new("Frame", Main)
TabBar.Size = UDim2.new(1, -20, 0, 32)
TabBar.Position = UDim2.new(0, 10, 0, 50)
TabBar.BackgroundTransparency = 1

local function makeTab(txt, x)
    local b = Instance.new("TextButton", TabBar)
    b.Size = UDim2.new(0, 92, 1, 0)
    b.Position = UDim2.new(0, x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(55, 18, 75)
    b.TextColor3 = Color3.fromRGB(230, 200, 255)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end
local HomeTab = makeTab("Home", 0)
local MainTab = makeTab("Main", 95)
local EspTab = makeTab("ESP", 190)

local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1, -20, 1, -92)
Content.Position = UDim2.new(0, 10, 0, 88)
Content.BackgroundTransparency = 1

local HomeP = Instance.new("Frame", Content)
HomeP.Size = UDim2.new(1, 0, 1, 0)
HomeP.BackgroundTransparency = 1

local HT = Instance.new("TextLabel", HomeP)
HT.Size = UDim2.new(1, 0, 0, 50)
HT.Position = UDim2.new(0, 0, 0, 25)
HT.BackgroundTransparency = 1
HT.TextColor3 = Color3.fromRGB(255, 80, 140)
HT.Text = "Welcome to Tarot Hub"
HT.Font = Enum.Font.GothamBold
HT.TextSize = 19

local HI = Instance.new("TextLabel", HomeP)
HI.Size = UDim2.new(1, 0, 0, 40)
HI.Position = UDim2.new(0, 0, 0, 80)
HI.BackgroundTransparency = 1
HI.TextColor3 = Color3.fromRGB(200, 180, 220)
HI.Text = "Select a tab above."
HI.Font = Enum.Font.Gotham
HI.TextSize = 14

local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1, 0, 0, 40)
RemoveBtn.Position = UDim2.new(0, 0, 0, 145)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 50)
RemoveBtn.TextColor3 = Color3.new(1, 1, 1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 14
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 8)

local MainP = Instance.new("Frame", Content)
MainP.Size = UDim2.new(1, 0, 1, 0)
MainP.BackgroundTransparency = 1
MainP.Visible = false

local SpeedBtn = Instance.new("TextButton", MainP)
SpeedBtn.Size = UDim2.new(1, 0, 0, 46)
SpeedBtn.Position = UDim2.new(0, 0, 0, 20)
SpeedBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
SpeedBtn.TextColor3 = Color3.new(1, 1, 1)
SpeedBtn.Text = "Speed Boost: OFF"
SpeedBtn.Font = Enum.Font.GothamBold
SpeedBtn.TextSize = 16
Instance.new("UICorner", SpeedBtn).CornerRadius = UDim.new(0, 8)

local ResLbl = Instance.new("TextLabel", MainP)
ResLbl.Size = UDim2.new(1, 0, 0, 24)
ResLbl.Position = UDim2.new(0, 0, 0, 90)
ResLbl.BackgroundTransparency = 1
ResLbl.TextColor3 = Color3.fromRGB(255, 100, 160)
ResLbl.Text = "Made by jimmiop - All Rights Reserved"
ResLbl.Font = Enum.Font.GothamBold
ResLbl.TextSize = 12

local EspP = Instance.new("Frame", Content)
EspP.Size = UDim2.new(1, 0, 1, 0)
EspP.BackgroundTransparency = 1
EspP.Visible = false

local function makeBtn(txt, y, col)
    local b = Instance.new("TextButton", EspP)
    b.Size = UDim2.new(1, 0, 0, 36)
    b.Position = UDim2.new(0, 0, 0, y)
    b.BackgroundColor3 = col or Color3.fromRGB(85, 25, 110)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local CursedBtn = makeBtn("Cursed Items ESP: OFF", 6, Color3.fromRGB(85, 25, 110))
local GhostBtn = makeBtn("Ghost ESP: OFF", 46, Color3.fromRGB(120, 20, 40))
local NVBtn = makeBtn("Night Vision: OFF", 86, Color3.fromRGB(60, 30, 90))
local HuntBtn = makeBtn("Hunt Detect: ON", 126, Color3.fromRGB(85, 25, 110))
local RoomBtn = makeBtn("Freezing Room ESP: OFF", 166, Color3.fromRGB(60, 30, 90))
local OrbBtn = makeBtn("Ghost Orb ESP: OFF", 206, Color3.fromRGB(60, 30, 90))

local function show(p)
    HomeP.Visible = (p == "H")
    MainP.Visible = (p == "M")
    EspP.Visible = (p == "E")
end
HomeTab.MouseButton1Click:Connect(function() show("H") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    Toggle.Text = Main.Visible and "-" or "+"
end)

SpeedBtn.MouseButton1Click:Connect(function()
    speedOn = not speedOn
    SpeedBtn.Text = speedOn and "Speed Boost: ON" or "Speed Boost: OFF"
    SpeedBtn.BackgroundColor3 = speedOn and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = speedOn and 24 or 16 end
end)

local function setNV(on)
    nvOn = on
    NVBtn.Text = on and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)
    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end
    if on then
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"
        cc.Brightness = 0.12
        cc.Contrast = 0.05
        cc.Saturation = 0
        Lighting.Brightness = 1.25
        Lighting.Ambient = Color3.fromRGB(140, 140, 160)
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end
NVBtn.MouseButton1Click:Connect(function() setNV(not nvOn) end)

local tracked = {}
local function clearTracked()
    for p, d in pairs(tracked) do
        pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end)
    end
    tracked = {}
end

local function getPart(v)
    if v:IsA("BasePart") and v.Position.Magnitude > 0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
        if p and p.Position.Magnitude > 0 then return p end
    end
    return nil
end

local function addESP(part, label, kind)
    if tracked[part] or not part:IsDescendantOf(workspace) then return end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Adornee = part
        if kind == "ghost" then
            hl.FillColor = Color3.fromRGB(255, 0, 0)
            hl.OutlineColor = Color3.fromRGB(255, 60, 60)
        elseif kind == "room" then
            hl.FillColor = Color3.fromRGB(0, 200, 255)
            hl.OutlineColor = Color3.fromRGB(150, 240, 255)
        elseif kind == "orb" then
            hl.FillColor = Color3.fromRGB(0, 255, 150)
            hl.OutlineColor = Color3.new(1, 1, 1)
        else
            hl.FillColor = Color3.fromRGB(255, 30, 80)
            hl.OutlineColor = Color3.fromRGB(200, 60, 255)
        end
        hl.FillTransparency = 0.55
        hl.Parent = part

        local bb = Instance.new("BillboardGui")
        bb.Adornee = part
        bb.Size = UDim2.new(0, 160, 0, 26)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Parent = part

        local t = Instance.new("TextLabel", bb)
        t.Size = UDim2.new(1, 0, 1, 0)
        t.BackgroundTransparency = 1
        t.TextColor3 = kind == "ghost" and Color3.fromRGB(255, 60, 60)
            or kind == "room" and Color3.fromRGB(100, 230, 255)
            or kind == "orb" and Color3.fromRGB(100, 255, 180)
            or Color3.fromRGB(255, 80, 140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        tracked[part] = {hl = hl, bb = bb}
    end)
end

local function scanESP()
    if espOn then
        for _, v in ipairs(workspace:GetDescendants()) do
            if CURSED[v.Name] then
                local p = getPart(v)
                if p then addESP(p, v.Name, "cursed") end
            end
        end
    end
    if ghostOn then
        for _, v in ipairs(workspace:GetDescendants()) do
            if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) then
                local p = getPart(v)
                if p then addESP(p, v.Name, "ghost") end
            end
        end
    end
end

CursedBtn.MouseButton1Click:Connect(function()
    espOn = not espOn
    CursedBtn.Text = espOn and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    CursedBtn.BackgroundColor3 = espOn and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)
    scanESP()
end)

GhostBtn.MouseButton1Click:Connect(function()
    ghostOn = not ghostOn
    GhostBtn.Text = ghostOn and "Ghost ESP: ON" or "Ghost ESP: OFF"
    GhostBtn.BackgroundColor3 = ghostOn and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(120, 20, 40)
    scanESP()
end)

-- FREEZING ROOM
local function findColdest()
    local bestT, bestP, bestN = math.huge, nil, ""
    for _, v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Name:lower():find("temp") then
            local val = tonumber(v.Value)
            if val and val < bestT then
                local p = v.Parent and getPart(v.Parent)
                if p then
                    bestT, bestP, bestN = val, p, v.Parent.Name
                end
            end
        end
        if v:IsA("BasePart") then
            for k, val in pairs(v:GetAttributes()) do
                if k:lower():find("temp") and type(val) == "number" and val < bestT then
                    bestT, bestP, bestN = val, v, v.Name
                end
            end
        end
    end
    return bestP, bestT, bestN
end

RoomBtn.MouseButton1Click:Connect(function()
    roomOn = not roomOn
    RoomBtn.Text = roomOn and "Freezing Room ESP: ON" or "Freezing Room ESP: OFF"
    RoomBtn.BackgroundColor3 = roomOn and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)
    if roomOn then
        local p, t, n = findColdest()
        if p then addESP(p, string.format("%s | %.1f C", n, t), "room") end
    end
end)

-- ORB
local function scanOrbs()
    if not orbOn then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        local n = v.Name:lower()
        if n:find("orb") or n:find("spirit") then
            local p = getPart(v)
            if p then addESP(p, "ORB DETECTED", "orb") end
        end
    end
end
OrbBtn.MouseButton1Click:Connect(function()
    orbOn = not orbOn
    OrbBtn.Text = orbOn and "Ghost Orb ESP: ON" or "Ghost Orb ESP: OFF"
    OrbBtn.BackgroundColor3 = orbOn and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)
    if orbOn then scanOrbs() end
end)

-- HUNT DETECT
local huntStart, huntActive, lastSound = 0, false, 0
local function huntUI(on)
    if on then
        Banner.BackgroundColor3 = Color3.fromRGB(180, 10, 30)
        BText.Text = "GHOST IS HUNTING"
        BText.TextColor3 = Color3.new(1, 1, 1)
    else
        Banner.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
        BText.Text = "No Hunt Detected"
        BText.TextColor3 = Color3.fromRGB(80, 80, 80)
        TimerLbl.Text = ""
    end
end

local function startHunt()
    if not huntOn or huntActive then return end
    huntActive = true
    huntStart = tick()
    huntUI(true)
end

local function stopHunt()
    huntActive = false
    huntUI(false)
end

HuntBtn.MouseButton1Click:Connect(function()
    huntOn = not huntOn
    HuntBtn.Text = huntOn and "Hunt Detect: ON" or "Hunt Detect: OFF"
    HuntBtn.BackgroundColor3 = huntOn and Color3.fromRGB(85, 25, 110) or Color3.fromRGB(60, 30, 90)
    if not huntOn then stopHunt() end
end)

RunService.Heartbeat:Connect(function()
    if huntOn then
        if huntActive then
            TimerLbl.Text = string.format("Hunting: %.0fs", tick() - huntStart)
            if tick() - lastSound > 4 then stopHunt() end
        end
        for _, v in ipairs(workspace:GetDescendants()) do
            if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) then
                startHunt()
                break
            end
        end
        for _, v in ipairs(game:GetDescendants()) do
            if v:IsA("Sound") and v.IsPlaying then
                local n = v.Name:lower()
                if n:find("dub") or n:find("heart") or n:find("hunt") then
                    lastSound = tick()
                    startHunt()
                    break
                end
            end
        end
    end

    if (espOn or ghostOn) and tick() % 2 < 0.05 then
        for p, d in pairs(tracked) do
            if not p or not p.Parent then
                pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end)
                tracked[p] = nil
            end
        end
        scanESP()
    end
    if orbOn and tick() % 1 < 0.05 then scanOrbs() end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    clearTracked()
    BGui:Destroy()
    Gui:Destroy()
end)
