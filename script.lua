print("Tarot Hub Script Loaded!")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local espEnabled = false
local nvEnabled = false
local speedEnabled = false
local ghostEspEnabled = false
local huntDetectEnabled = true
local roomEspEnabled = false
local orbEspEnabled = false

-- ===== GHOST NAMES (case-insensitive + partial match) =====
local GHOST_KEYWORDS = {
    "harbinger", "clown", "dreamlurker", "ghost", "martyr", "cryptic",
    "cryptic nun", "smiley", "harold", "ikiryo", "krasue", "hunchback",
    "gunch", "scarecrow", "skull trooper", "headless", "evil santa",
    "krampus", "huntress"
}

local function isGhostName(name)
    local n = name:lower()
    for _, kw in ipairs(GHOST_KEYWORDS) do
        if n:find(kw, 1, true) then
            return true
        end
    end
    return false
end

-- ===== CURSED ITEMS =====
local CURSED = {
    BooBooDoll = true, ["Boo Boo Doll"] = true, BooBoo = true,
    FuseBox = true, ["Fuse Box"] = true, Generator = true,
    Breaker = true, ["Breaker Box"] = true, ElectricalBox = true,
    SpiritBoard = true, ["Spirit Board"] = true, OuijaBoard = true, Ouija = true,
    TarotCard = true, TarotCards = true, ["Tarot Card"] = true, ["Tarot Cards"] = true, CardDeck = true,
    SummoningCircle = true, ["Summoning Circle"] = true, Summoning = true, Altar = true,
    CursedItem = true, ["Cursed Item"] = true
}

-- Clean old UI
for _, name in ipairs({"TarotHubUI", "TarotHubLoader", "TarotHuntBanner"}) do
    local old = game.CoreGui:FindFirstChild(name)
    if old then old:Destroy() end
end

-- ===== LOADING BAR =====
local LoaderGui = Instance.new("ScreenGui")
LoaderGui.Name = "TarotHubLoader"
LoaderGui.ResetOnSpawn = false
LoaderGui.Parent = game.CoreGui

local LFrame = Instance.new("Frame", LoaderGui)
LFrame.Size = UDim2.new(0, 240, 0, 76)
LFrame.Position = UDim2.new(0.5, -120, 0.5, -38)
LFrame.BackgroundColor3 = Color3.fromRGB(22, 8, 32)
LFrame.BackgroundTransparency = 0.1
LFrame.BorderSizePixel = 0
Instance.new("UICorner", LFrame).CornerRadius = UDim.new(0, 12)

local LTitle = Instance.new("TextLabel", LFrame)
LTitle.Size = UDim2.new(1, 0, 0, 28)
LTitle.Position = UDim2.new(0, 0, 0, 8)
LTitle.BackgroundTransparency = 1
LTitle.TextColor3 = Color3.fromRGB(255, 180, 255)
LTitle.Text = "Tarot Hub Loading"
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 16

local LBarBg = Instance.new("Frame", LFrame)
LBarBg.Size = UDim2.new(0, 200, 0, 10)
LBarBg.Position = UDim2.new(0.5, -100, 0, 48)
LBarBg.BackgroundColor3 = Color3.fromRGB(55, 20, 70)
LBarBg.BorderSizePixel = 0
Instance.new("UICorner", LBarBg).CornerRadius = UDim.new(1, 0)

local LBarFill = Instance.new("Frame", LBarBg)
LBarFill.Size = UDim2.new(0, 0, 1, 0)
LBarFill.BackgroundColor3 = Color3.fromRGB(220, 60, 140)
LBarFill.BorderSizePixel = 0
Instance.new("UICorner", LBarFill).CornerRadius = UDim.new(1, 0)

TweenService:Create(LBarFill, TweenInfo.new(0.7, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 1, 0)}):Play()
task.wait(0.75)
LoaderGui:Destroy()

-- ===== HUNT BANNER (White normally, Red during hunt) =====
local BannerGui = Instance.new("ScreenGui")
BannerGui.Name = "TarotHuntBanner"
BannerGui.ResetOnSpawn = false
BannerGui.Parent = game.CoreGui

local Banner = Instance.new("Frame", BannerGui)
Banner.Size = UDim2.new(0, 300, 0, 42)
Banner.Position = UDim2.new(0.5, -150, 0, 10)
Banner.BackgroundColor3 = Color3.fromRGB(240, 240, 240) -- White normal
Banner.BackgroundTransparency = 0.15
Banner.BorderSizePixel = 0
Banner.Visible = true
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0, 8)

local BannerText = Instance.new("TextLabel", Banner)
BannerText.Size = UDim2.new(1, 0, 1, 0)
BannerText.BackgroundTransparency = 1
BannerText.TextColor3 = Color3.fromRGB(80, 80, 80) -- Dark gray normal
BannerText.Text = "No Hunt Detected"
BannerText.Font = Enum.Font.GothamBold
BannerText.TextSize = 15

local HuntTimerLabel = Instance.new("TextLabel", BannerGui)
HuntTimerLabel.Size = UDim2.new(0, 200, 0, 24)
HuntTimerLabel.Position = UDim2.new(0.5, -100, 0, 54)
HuntTimerLabel.BackgroundTransparency = 1
HuntTimerLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
HuntTimerLabel.Text = ""
HuntTimerLabel.Font = Enum.Font.GothamBold
HuntTimerLabel.TextSize = 14

-- ===== MAIN UI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TarotHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0, 44, 0, 44)
ToggleBtn.Position = UDim2.new(0, 20, 0, 80)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 12, 48)
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.TextColor3 = Color3.fromRGB(230, 100, 255)
ToggleBtn.Text = "-"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 26
ToggleBtn.BorderSizePixel = 0
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 310, 0, 370)
MainFrame.Position = UDim2.new(0.5, -155, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 8, 28)
MainFrame.BackgroundTransparency = 0.12
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(170, 40, 130)
Stroke.Thickness = 1.5

MainFrame.Size = UDim2.new(0, 0, 0, 0)
TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0, 310, 0, 370)
}):Play()

local Header = Instance.new("Frame", MainFrame)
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

local TabBar = Instance.new("Frame", MainFrame)
TabBar.Size = UDim2.new(1, -20, 0, 32)
TabBar.Position = UDim2.new(0, 10, 0, 50)
TabBar.BackgroundTransparency = 1

local function makeTab(name, x)
    local b = Instance.new("TextButton", TabBar)
    b.Size = UDim2.new(0, 92, 1, 0)
    b.Position = UDim2.new(0, x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(55, 18, 75)
    b.TextColor3 = Color3.fromRGB(230, 200, 255)
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local HomeTab = makeTab("Home", 0)
local MainTab = makeTab("Main", 95)
local EspTab  = makeTab("ESP", 190)

local Content = Instance.new("Frame", MainFrame)
Content.Size = UDim2.new(1, -20, 1, -92)
Content.Position = UDim2.new(0, 10, 0, 88)
Content.BackgroundTransparency = 1

-- HOME
local HomePage = Instance.new("Frame", Content)
HomePage.Size = UDim2.new(1, 0, 1, 0)
HomePage.BackgroundTransparency = 1

local HTitle = Instance.new("TextLabel", HomePage)
HTitle.Size = UDim2.new(1, 0, 0, 50)
HTitle.Position = UDim2.new(0, 0, 0, 25)
HTitle.BackgroundTransparency = 1
HTitle.TextColor3 = Color3.fromRGB(255, 80, 140)
HTitle.Text = "Welcome to Tarot Hub"
HTitle.Font = Enum.Font.GothamBold
HTitle.TextSize = 19

local HInfo = Instance.new("TextLabel", HomePage)
HInfo.Size = UDim2.new(1, 0, 0, 50)
HInfo.Position = UDim2.new(0, 0, 0, 80)
HInfo.BackgroundTransparency = 1
HInfo.TextColor3 = Color3.fromRGB(200, 180, 220)
HInfo.Text = "Select a tab above to begin."
HInfo.Font = Enum.Font.Gotham
HInfo.TextSize = 14

local RemoveBtn = Instance.new("TextButton", HomePage)
RemoveBtn.Size = UDim2.new(1, 0, 0, 40)
RemoveBtn.Position = UDim2.new(0, 0, 0, 145)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 50)
RemoveBtn.TextColor3 = Color3.new(1, 1, 1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 14
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0, 8)

-- MAIN
local MainPage = Instance.new("Frame", Content)
MainPage.Size = UDim2.new(1, 0, 1, 0)
MainPage.BackgroundTransparency = 1
MainPage.Visible = false

local SpeedBtn = Instance.new("TextButton", MainPage)
SpeedBtn.Size = UDim2.new(1, 0, 0, 46)
SpeedBtn.Position = UDim2.new(0, 0, 0, 20)
SpeedBtn.BackgroundColor3 = Color3.fromRGB(85, 25, 110)
SpeedBtn.TextColor3 = Color3.new(1, 1, 1)
SpeedBtn.Text = "Speed Boost: OFF"
SpeedBtn.Font = Enum.Font.GothamBold
SpeedBtn.TextSize = 16
Instance.new("UICorner", SpeedBtn).CornerRadius = UDim.new(0, 8)

local ResLabel = Instance.new("TextLabel", MainPage)
ResLabel.Size = UDim2.new(1, 0, 0, 24)
ResLabel.Position = UDim2.new(0, 0, 0, 90)
ResLabel.BackgroundTransparency = 1
ResLabel.TextColor3 = Color3.fromRGB(255, 100, 160)
ResLabel.Text = "Made by jimmiop • All Rights Reserved"
ResLabel.Font = Enum.Font.GothamBold
ResLabel.TextSize = 12

-- ESP PAGE
local EspPage = Instance.new("Frame", Content)
EspPage.Size = UDim2.new(1, 0, 1, 0)
EspPage.BackgroundTransparency = 1
EspPage.Visible = false

local function makeEspBtn(text, y, color)
    local b = Instance.new("TextButton", EspPage)
    b.Size = UDim2.new(1, 0, 0, 36)
    b.Position = UDim2.new(0, 0, 0, y)
    b.BackgroundColor3 = color or Color3.fromRGB(85, 25, 110)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local EspBtn = makeEspBtn("Cursed Items ESP: OFF", 6, Color3.fromRGB(85, 25, 110))
local GhostEspBtn = makeEspBtn("Ghost ESP: OFF", 46, Color3.fromRGB(120, 20, 40))
local NVBtn = makeEspBtn("Night Vision: OFF", 86, Color3.fromRGB(60, 30, 90))
local HuntBtn = makeEspBtn("Hunt Detect: ON", 126, Color3.fromRGB(85, 25, 110))
local RoomEspBtn = makeEspBtn("Freezing Room ESP: OFF", 166, Color3.fromRGB(60, 30, 90))
local OrbEspBtn = makeEspBtn("Ghost Orb ESP: OFF", 206, Color3.fromRGB(60, 30, 90))

local EspNote = Instance.new("TextLabel", EspPage)
EspNote.Size = UDim2.new(1, 0, 0, 30)
EspNote.Position = UDim2.new(0, 0, 0, 245)
EspNote.BackgroundTransparency = 1
EspNote.TextColor3 = Color3.fromRGB(180, 160, 200)
EspNote.Text = "ESP + Ghost + Freezing Room + Orb"
EspNote.Font = Enum.Font.Gotham
EspNote.TextSize = 12

local function showPage(p)
    HomePage.Visible = (p == "Home")
    MainPage.Visible = (p == "Main")
    EspPage.Visible  = (p == "ESP")
end
HomeTab.MouseButton1Click:Connect(function() showPage("Home") end)
MainTab.MouseButton1Click:Connect(function() showPage("Main") end)
EspTab.MouseButton1Click:Connect(function() showPage("ESP") end)

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    ToggleBtn.Text = MainFrame.Visible and "-" or "+"
end)

-- SPEED BOOST
SpeedBtn.MouseButton1Click:Connect(function()
    speedEnabled = not speedEnabled
    SpeedBtn.Text = speedEnabled and "Speed Boost: ON" or "Speed Boost: OFF"
    SpeedBtn.BackgroundColor3 = speedEnabled and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = speedEnabled and 24 or 16 end
    end
end)

-- NIGHT VISION
local function setNV(on)
    nvEnabled = on
    NVBtn.Text = on and "Night Vision: ON" or "Night Vision: OFF"
    NVBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)

    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end

    if on then
        local cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "TarotNV"
        cc.Brightness = 0.12
        cc.Contrast = 0.05
        cc.Saturation = 0.0
        cc.Parent = Lighting
        Lighting.Brightness = 1.25
        Lighting.Ambient = Color3.fromRGB(140, 140, 160)
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 160)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
    end
end
NVBtn.MouseButton1Click:Connect(function() setNV(not nvEnabled) end)

-- ===== ESP LOGIC =====
local tracked = {}
local espConn = nil

local function clearESP()
    for part, data in pairs(tracked) do
        pcall(function()
            if data.hl then data.hl:Destroy() end
            if data.bb then data.bb:Destroy() end
        end)
    end
    tracked = {}
end

local function getRealPart(v)
    if v:IsA("BasePart") then
        if v.Position.Magnitude > 0 then return v end
    elseif v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
        if p and p.Position.Magnitude > 0 then return p end
    elseif v:IsA("Tool") or v:IsA("Folder") then
        local p = v:FindFirstChildWhichIsA("BasePart", true)
        if p and p.Position.Magnitude > 0 then return p end
    end
    return nil
end

local function addESP(part, label, kind)
    if tracked[part] then return end
    if not part:IsDescendantOf(workspace) then return end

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
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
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

        local txt = Instance.new("TextLabel", bb)
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        if kind == "ghost" then
            txt.TextColor3 = Color3.fromRGB(255, 60, 60)
        elseif kind == "room" then
            txt.TextColor3 = Color3.fromRGB(100, 230, 255)
        elseif kind == "orb" then
            txt.TextColor3 = Color3.fromRGB(100, 255, 180)
        else
            txt.TextColor3 = Color3.fromRGB(255, 80, 140)
        end
        txt.TextStrokeTransparency = 0
        txt.Text = label
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 12

        tracked[part] = {hl = hl, bb = bb}
    end)
end

local function scanESP()
    -- Cursed items
    if espEnabled then
        for _, v in ipairs(workspace:GetDescendants()) do
            if CURSED[v.Name] then
                local part = getRealPart(v)
                if part then addESP(part, v.Name, "cursed") end
            end
        end
    end
    -- Ghosts (partial match)
    if ghostEspEnabled then
        for _, v in ipairs(workspace:GetDescendants()) do
            if (v:IsA("Model") or v:IsA("BasePart")) and isGhostName(v.Name) then
                local part = getRealPart(v)
                if part then addESP(part, v.Name, "ghost") end
            end
        end
    end
end

local function setESP(on)
    espEnabled = on
    EspBtn.Text = on and "Cursed Items ESP: ON" or "Cursed Items ESP: OFF"
    EspBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(85, 25, 110)
    scanESP()
end

local function setGhostESP(on)
    ghostEspEnabled = on
    GhostEspBtn.Text = on and "Ghost ESP: ON" or "Ghost ESP: OFF"
    GhostEspBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(120, 20, 40)
    scanESP()
end

EspBtn.MouseButton1Click:Connect(function() setESP(not espEnabled) end)
GhostEspBtn.MouseButton1Click:Connect(function() setGhostESP(not ghostEspEnabled) end)

-- ===== FREEZING ROOM ESP (Lowest Temperature) =====
local roomESP = {}

local function clearRoomESP()
    for part, data in pairs(roomESP) do
        pcall(function()
            if data.hl then data.hl:Destroy() end
            if data.bb then data.bb:Destroy() end
        end)
    end
    roomESP = {}
end

local function scanTemperatures()
    local lowestTemp = math.huge
    local lowestPart = nil
    local lowestName = ""

    -- Scan NumberValues / IntValues named temperature or temp
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local n = v.Name:lower()
            if n:find("temp") then
                local val = tonumber(v.Value)
                if val and val < lowestTemp then
                    local part = v.Parent and getRealPart(v.Parent)
                    if part then
                        lowestTemp = val
                        lowestPart = part
                        lowestName = v.Parent.Name
                    end
                end
            end
        end
    end

    -- Also check Attributes on parts
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local attrs = v:GetAttributes()
            for k, val in pairs(attrs) do
                if k:lower():find("temp") and type(val) == "number" then
                    if val < lowestTemp then
                        lowestTemp = val
                        lowestPart = v
                        lowestName = v.Name
                    end
                end
            end
        end
    end

    return lowestPart, lowestTemp, lowestName
end

local function setRoomESP(on)
    roomEspEnabled = on
    RoomEspBtn.Text = on and "Freezing Room ESP: ON" or "Freezing Room ESP: OFF"
    RoomEspBtn.BackgroundColor3 = on and Color3.fromRGB(40, 160, 110) or Color3.fromRGB(60, 30, 90)
    clearRoomESP()
    if on then
        local part, temp, name = scanTemperatures()
        if part and temp < math.huge then
            addESP(part, string.format("%s | %.1f°C", name, temp), "room")
        end
    end
end
RoomEspBtn.MouseButton1Click:Connect(function() setRoomESP(not roomEspEnabled) end)

-- ===== GHOST ORB ESP =====
local orbTracked = {}
local function clearOrbESP()
    for part, data in pairs(orbTracked) do
        pcall(function()
            if data.hl then data.hl:Destroy() end
            if data.bb then data.bb:Destroy() end
        end)
    end
    orbTracked = {}
end

local function scanOrbs()
    if not orbEspEnabled then return end
    for _, v in ipairs(workspace:GetDescendants()) do
        local n = v.Name:lower()
        if n:find("orb") or n:find("spirit") then
            local part = getRealPart(v)
            if part and not orbTracked[part] then
                pcall(function()
                    local hl = Instance.new("Highlight")
                    hl.Adornee = part
                    hl.FillColor = Color3.fromRGB(0, 255, 150)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.5
                    hl.Parent = part

                    local bb = Instance.new("BillboardGui")
                    bb.Adornee = part
                    bb.Size = UDim2.new(0, 140, 0, 24)
                    bb.StudsOffset = Vector3.new(0, 1.5, 0)
                    bb.AlwaysOnTo
