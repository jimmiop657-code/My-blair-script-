print("TAROT UI v46.2 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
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
local infiniteStaminaOn, doubleStaminaOn, freePassOn, unkillableOn = false, false, false, false
local evidenceOn = false

local tracked = {}
local EvGui = nil
local SanityGui = nil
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
-- 2. REUSABLE INDEPENDENT DRAG SYSTEM (FUTURE SAFE)
-- ==========================================
local function makeDraggable(targetFrame, dragArea)
    local dragState = nil
    dragArea.Active = true

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if input.Target and (input.Target:IsA("TextButton") or input.Target:IsA("TextBox")) then
                return
            end
            local abs = targetFrame.AbsolutePosition
            dragState = {
                input = input,
                startAbs = abs,
                startMouse = input.Position
            }
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragState or dragState.input ~= input then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local pos = input.Position
        if pos.X <= 1 and pos.Y <= 1 then return end

        local delta = pos - dragState.startMouse
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 400)
        local fw = targetFrame.AbsoluteSize.X
        if fw <= 0 then fw = 200 end

        local newX = math.clamp(dragState.startAbs.X + delta.X, -fw + 70, vp.X - 70)
        local newY = math.clamp(dragState.startAbs.Y + delta.Y, 0, math.max(0, vp.Y - 40))

        targetFrame.Position = UDim2.new(0, newX, 0, newY)
    end)

    UserInputService.InputEnded:Connect(function(input)
        if dragState and dragState.input == input then
            dragState = nil
        end
    end)

    UserInputService.WindowFocusReleased:Connect(function()
        dragState = nil
    end)
end

-- Draggable Floating Button (Delta Logo style: Tap = action, Drag = move)
local function makeDraggableButton(btn, onClick)
    local dragState = nil
    local moved = false
    btn.AutoButtonColor = false

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            moved = false
            dragState = {
                input = input,
                startAbs = btn.AbsolutePosition,
                startMouse = input.Position
            }
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragState or dragState.input ~= input then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local pos = input.Position
        if pos.X <= 1 and pos.Y <= 1 then return end

        local delta = pos - dragState.startMouse
        if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
            moved = true
        end
        if moved then
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 400)
            local bw = btn.AbsoluteSize.X > 0 and btn.AbsoluteSize.X or 44
            local bh = btn.AbsoluteSize.Y > 0 and btn.AbsoluteSize.Y or 44
            local newX = math.clamp(dragState.startAbs.X + delta.X, 0, math.max(0, vp.X - bw))
            local newY = math.clamp(dragState.startAbs.Y + delta.Y, 0, math.max(0, vp.Y - bh))
            btn.Position = UDim2.new(0, newX, 0, newY)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if dragState and dragState.input == input then
            if not moved and onClick then
                onClick()
            end
            dragState = nil
        end
    end)

    UserInputService.WindowFocusReleased:Connect(function()
        dragState = nil
    end)
end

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
LTitle.Text = "TAROT UI v46.2 Loading..."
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
    "Loading Blair Ghost Database...",
    "Syncing Independent Drag System...",
    "Optimizing SLS, Writing & EMF Scanner...",
    "Loading Gamepass (Cameras & Sanity)...",
    "Finalizing Tarot UI v46.2..."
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
-- 5. HUNT BANNER (INDEPENDENTLY DRAGGABLE)
-- ==========================================
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame", BG)
Banner.Size = UDim2.new(0, 300, 0, 36)
Banner.Position = UDim2.new(0.5, -150, 0, 8)
Banner.BackgroundColor3 = Color3.fromRGB(28, 18, 38)
Banner.BackgroundTransparency = 0.08
Banner.Active = true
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
makeDraggable(Banner, Banner)

-- ==========================================
-- 6. BUILD MAIN UI (CENTERED ON SCREEN)
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 20
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local TOGGLE_DEFAULT_POS = UDim2.new(0, 18, 0, 96)
local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0, 44, 0, 44)
Toggle.Position = TOGGLE_DEFAULT_POS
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

-- Default Main UI Position: Dead Center of Screen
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
Header.Active = true
Header.ZIndex = 11
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0, 185, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(248, 238, 255)
Title.Text = "≡ TAROT UI v46.2"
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
Sidebar.Active = false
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
Content.Active = false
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

    row.MouseButton1Click:Connect(function()
        state = not state
        render(true)
        if callback then callback(state) end
    end)

    return row, y + 40
end

-- ==========================================
-- 7. POPULATE TABS
-- ==========================================
-- 7.1 HOME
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
execLbl.Text = "Executor: Delta | Mobile | v46.2 | INDEPENDENT DRAG"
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
ResetUIBtn.Text = "Reset All UI Positions (Center / Left)"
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

-- 7.2 MAIN
local MainP = makeScrollPage(520)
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

_, my = makeToggleRow(MainP, "Free Gamepasses (NV, Sanity & Cameras)", my, function(v)
    freePassOn = v
    pcall(function()
        player:SetAttribute("HasCameras", v)
        player:SetAttribute("HasSanityTracker", v)
        player:SetAttribute("NightVision", v)
    end)
    local old = Lighting:FindFirstChild("TarotNV")
    if old then old:Destroy() end
    if v then
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"; cc.Brightness = 0.14
        Lighting.Brightness = 1.3
        Lighting.Ambient = Color3.fromRGB(145, 145, 165)
        Lighting.OutdoorAmbient = Color3.fromRGB(145, 145, 165)
        if not SanityGui then
            SanityGui = Instance.new("ScreenGui", game.CoreGui)
            SanityGui.Name = "TarotSanityPanel"
            SanityGui.ResetOnSpawn = false
            SanityGui.DisplayOrder = 25
            local sf = Instance.new("Frame", SanityGui)
            sf.Name = "Main"
            sf.Size = UDim2.new(0, 190, 0, 145)
            sf.Position = UDim2.new(1, -206, 0.5, -72)
            sf.BackgroundColor3 = Color3.fromRGB(14, 8, 22)
            sf.Active = false
            Instance.new("UICorner", sf).CornerRadius = UDim.new(0, 10)
            local sst = Instance.new("UIStroke", sf)
            sst.Color = Color3.fromRGB(190, 50, 130)
            sst.Thickness = 1.5
            local sh = Instance.new("Frame", sf)
            sh.Size = UDim2.new(1, 0, 0, 24)
            sh.BackgroundColor3 = Color3.fromRGB(24, 12, 38)
            sh.Active = true
            Instance.new("UICorner", sh).CornerRadius = UDim.new(0, 10)
            local shT = Instance.new("TextLabel", sh)
            shT.Size = UDim2.new(1, -26, 1, 0)
            shT.Position = UDim2.new(0, 8, 0, 0)
            shT.BackgroundTransparency = 1
            shT.TextColor3 = Color3.fromRGB(255, 160, 220)
            shT.Text = "≡ Team Sanity & Cameras"
            shT.Font = Enum.Font.GothamBold
            shT.TextSize = 10
            shT.TextXAlignment = Enum.TextXAlignment.Left
            local sClose = Instance.new("TextButton", sh)
            sClose.Size = UDim2.new(0, 20, 0, 20)
            sClose.Position = UDim2.new(1, -22, 0, 2)
            sClose.BackgroundColor3 = Color3.fromRGB(60, 18, 36)
            sClose.Text = "X"
            sClose.TextColor3 = Color3.new(1, 1, 1)
            sClose.Font = Enum.Font.GothamBold
            sClose.TextSize = 10
            sClose.ZIndex = 5
            sClose.Active = true
            Instance.new("UICorner", sClose).CornerRadius = UDim.new(0, 4)
            local sBody = Instance.new("TextLabel", sf)
            sBody.Name = "Body"
            sBody.Size = UDim2.new(1, -12, 1, -30)
            sBody.Position = UDim2.new(0, 6, 0, 26)
            sBody.BackgroundTransparency = 1
            sBody.TextColor3 = Color3.fromRGB(220, 205, 240)
            sBody.Text = "Scanning team sanity..."
            sBody.Font = Enum.Font.Gotham
            sBody.TextSize = 10
            sBody.TextXAlignment = Enum.TextXAlignment.Left
            sBody.TextYAlignment = Enum.TextYAlignment.Top
            makeDraggable(sf, sh)
            sClose.MouseButton1Click:Connect(function() SanityGui:Destroy(); SanityGui = nil end)
        end
    else
        if SanityGui then SanityGui:Destroy(); SanityGui = nil end
    end
end)

_, my = makeToggleRow(MainP, "Infinite Stamina", my, function(v) infiniteStaminaOn = v end)
_, my = makeToggleRow(MainP, "Double Stamina", my, function(v) doubleStaminaOn = v end)
_, my = makeToggleRow(MainP, "Unkillable (Platform)", my, function(v) unkillableOn = v end)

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

-- 7.3 ESP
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
_, ey = makeToggleRow(EspP, "Evidences UI Overlay (Left Side)", ey, function(v)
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

-- 7.4 EVIDENCE TAB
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

-- 7.5 MORE TAB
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
-- 8. TAB SWITCHING & INDEPENDENT MAIN DRAG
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

-- Floating Toggle ("T" button): Independent drag + Tap to toggle
makeDraggableButton(Toggle, function()
    Main.Visible = not Main.Visible
    if Main.Visible then
        Main.Size = UDim2.new(0, 360, 0, 270)
        TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 392, 0, 296)
        }):Play()
    end
end)

local function resetAllPositions()
    Main.Position = MAIN_DEFAULT_POS
    Toggle.Position = TOGGLE_DEFAULT_POS
    Banner.Position = UDim2.new(0.5, -150, 0, 8)
    if EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then f.Position = UDim2.new(0, 14, 0.5, -111) end
    end
    if SanityGui then
        local sf = SanityGui:FindFirstChild("Main")
        if sf then sf.Position = UDim2.new(1, -206, 0.5, -72) end
    end
end

ResetUIBtn.MouseButton1Click:Connect(resetAllPositions)

-- Main UI independently draggable via top Header
makeDraggable(Main, Header)

-- ==========================================
-- 9. MOVABLE EVIDENCE PANEL (STARTS LEFT SIDE)
-- ==========================================
local EV_DEFAULT_POS = UDim2.new(0, 14, 0.5, -111)

function openEvidencePanel()
    if EvGui then EvGui:Destroy() end
    EvGui = Instance.new("ScreenGui", game.CoreGui)
    EvGui.Name = "TarotEvidence"
    EvGui.ResetOnSpawn = false
    EvGui.DisplayOrder = 30

    local f = Instance.new("Frame", EvGui)
    f.Name = "Panel"
    f.Size = UDim2.new(0, 236, 0, 222)
    f.Position = EV_DEFAULT_POS
    f.BackgroundColor3 = Color3.fromRGB(16, 8, 26)
    f.BackgroundTransparency = 0.04
    f.Active = false
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", f)
    st.Color = Color3.fromRGB(195, 50, 135)
    st.Thickness = 1.6

    local dragBar = Instance.new("Frame", f)
    dragBar.Name = "DragBar"
    dragBar.Size = UDim2.new(1, 0, 0, 28)
    dragBar.BackgroundColor3 = Color3.fromRGB(26, 13, 42)
    dragBar.Active = true
    Instance.new("UICorner", dragBar).CornerRadius = UDim.new(0, 12)

    local tt = Instance.new("TextLabel", dragBar)
    tt.Size = UDim2.new(1, -60, 1, 0)
    tt.Position = UDim2.new(0, 10, 0, 0)
    tt.BackgroundTransparency = 1
    tt.TextColor3 = Color3.fromRGB(255, 150, 220)
    tt.Text = "≡ Evidence Panel"
    tt.Font = Enum.Font.GothamBold
    tt.TextSize = 12
    tt.TextXAlignment = Enum.TextXAlignment.Left

    local pReset = Instance.new("TextButton", dragBar)
    pReset.Size = UDim2.new(0, 44, 0, 20)
    pReset.Position = UDim2.new(1, -68, 0, 4)
    pReset.BackgroundColor3 = Color3.fromRGB(45, 22, 75)
    pReset.Text = "RST"
    pReset.TextColor3 = Color3.fromRGB(225, 205, 245)
    pReset.Font = Enum.Font.GothamBold
    pReset.TextSize = 9
    pReset.ZIndex = 5
    pReset.Active = true
    Instance.new("UICorner", pReset).CornerRadius = UDim.new(0, 4)

    local pClose = Instance.new("TextButton", dragBar)
    pClose.Size = UDim2.new(0, 22, 0, 22)
    pClose.Position = UDim2.new(1, -24, 0, 3)
    pClose.BackgroundColor3 = Color3.fromRGB(65, 20, 40)
    pClose.Text = "X"
    pClose.TextColor3 = Color3.new(1, 1, 1)
    pClose.Font = Enum.Font.GothamBold
    pClose.TextSize = 11
    pClose.ZIndex = 5
    pClose.Active = true
    Instance.new("UICorner", pClose).CornerRadius = UDim.new(0, 5)

    for i = 1, 8 do
        local l = Instance.new("TextLabel", f)
        l.Name = "Line" .. i
        l.Size = UDim2.new(1, -14, 0, 21)
        l.Position = UDim2.new(0, 7, 0, 32 + (i - 1) * 23)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(215, 195, 235)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.GothamBold
        l.TextSize = 11
    end

    pReset.MouseButton1Click:Connect(function()
        f.Position = EV_DEFAULT_POS
    end)
    pClose.MouseButton1Click:Connect(function()
        evidenceOn = false
        EvidenceBtn.Text = "Evidence Panel: OFF"
        EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55, 18, 85)
        if EvGui then EvGui:Destroy(); EvGui = nil end
    end)

    makeDraggable(f, dragBar)
end

-- ==========================================
-- 10. ESP HELPERS
-- ==========================================
local function addESP(part, label, kind, fullModel)
    if not part or not part:IsDescendantOf(workspace) then return end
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
    if target and not target:IsDescendantOf(workspace) then
        target = nil
    end
    if target and player.Character and target:IsDescendantOf(player.Character) then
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
-- 11. EVIDENCE, ROOM & AI LOGIC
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

function updateColdestRoom()
    local thermo = nil
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tostring(tool.Name):lower():find("thermo", 1, true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") then
                        local num = tonumber(d.Text:match("[-+]?%d+%.?%d*"))
                        if num then thermo = num break end
                    elseif d:IsA("NumberValue") or d:IsA("StringValue") then
                        local num = tonumber(d.Value) or tonumber(tostring(d.Value):match("[-+]?%d+%.?%d*"))
                        if num then thermo = num break end
                    end
                end
            end
        end
    end
    thermoTemp = thermo

    local bestT, bestPart, bestName = nil, nil, "Coolest Room"
    for _, v in ipairs(workspace:GetDescendants()) do
        local vn = tostring(v.Name):lower()
        local val = nil
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            if vn:find("temp") or vn:find("cold") or vn:find("freez") then val = tonumber(v.Value) end
        elseif v:IsA("StringValue") then
            if vn:find("temp") or vn:find("cold") or vn:find("freez") then val = tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) end
        end
        if not val then
            for k, a in pairs(v:GetAttributes()) do
                local kl = string.lower(tostring(k))
                if (kl:find("temp") or kl:find("cold") or kl:find("freez")) and type(a) == "number" then val = a end
            end
        end
        if val and val < 100 and val >= -30 then
            local par = v:IsA("BasePart") and v or v.Parent
            local full = par and par:GetFullName() or ""
            local low = string.lower(full)
            if not low:find("outside") and not low:find("van") and not low:find("lobby") then
                local p = par and getPart(par)
                if p and (bestT == nil or val < bestT) then
                    bestT, bestPart, bestName = val, p, par.Name
                end
            end
        end
    end

    local myChar = player.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

    if bestT and (thermo == nil or bestT <= thermo) then
        thermoTemp = bestT
    end

    if thermoTemp and thermoTemp <= 0 then
        if not roomLocked or thermoTemp < lockedRoomTemp - 0.3 then
            roomLocked = true
            lockedRoomTemp = thermoTemp
            lockedRoomName = bestName or "Ghost Room (Thermo)"
            lockedRoomPart = bestPart or (myHRP and myHRP.Parent)
        end
    elseif bestPart and bestT then
        lockedRoomName = bestName
        lockedRoomPart = bestPart
        coldestRoomTemp = bestT
    end

    if roomLocked then
        coldestRoomName = lockedRoomName
        coldestRoomTemp = lockedRoomTemp
        return
    end

    if thermoTemp then
        coldestRoomTemp = thermoTemp
        coldestRoomName = bestName ~= "Coolest Room" and bestName or "Thermometer Room"
        lockedRoomPart = bestPart or (myHRP and myHRP.Parent)
    elseif bestPart and bestT then
        coldestRoomTemp = bestT
        coldestRoomName = bestName
        lockedRoomPart = bestPart
    else
        coldestRoomTemp = 10.0
        coldestRoomName = "N/A"
    end
end

local function updateEvidenceAndAI()
    playerSanity = readSanity()
    local confirmed = {}
    local order = {"EMF5","Freezing","Writing","UV","GhostOrbs","SpiritBox","SLS","Water"}
    for _, k in ipairs(order) do
        if evidenceState[k] then
            table.insert(confirmed, k)
        end
    end
    if #confirmed > 3 then
        confirmed = {confirmed[1], confirmed[2], confirmed[3]}
    end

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
        "Confirmed: " .. #confirmed .. "/3"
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

    -- Team Sanity Panel
    if SanityGui then
        local sf = SanityGui:FindFirstChild("Main")
        local body = sf and sf:FindFirstChild("Body")
        if body then
            local txtLines = {}
            for _, pl in ipairs(Players:GetPlayers()) do
                local san = "N/A"
                for _, v in ipairs(pl:GetChildren()) do
                    if (v:IsA("NumberValue") or v:IsA("IntValue")) and string.lower(v.Name):find("sanity",1,true) then
                        san = tostring(math.floor(tonumber(v.Value) or 0))
                    end
                end
                if san == "N/A" then
                    local attr = pl:GetAttribute("Sanity")
                    if attr then san = tostring(math.floor(tonumber(attr) or 0)) end
                end
                table.insert(txtLines, pl.DisplayName .. ": " .. san .. "%")
            end
            table.insert(txtLines, "Cameras: " .. (freePassOn and "UNLOCKED" or "LOCKED"))
            body.Text = table.concat(txtLines, "\n")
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
-- 12. SINGLE-PASS WORLD SCANNER
-- ==========================================
local function isRealWriting(v)
    local nl = string.lower(v.Name)
    if not nl:find("writing", 1, true) then return false end
    for k, a in pairs(v:GetAttributes()) do
        local kl = string.lower(tostring(k))
        if (kl:find("written") or kl:find("ink") or kl:find("scribble") or kl:find("done") or kl:find("active") or kl:find("signed")) and a == true then
            return true
        end
    end
    for _, d in ipairs(v:GetDescendants()) do
        local dn = string.lower(tostring(d.Name))
        if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) or dn:find("signature",1,true) then
            if d:IsA("Decal") or d:IsA("Texture") or d:IsA("TextLabel") or d:IsA("SurfaceGui") or d:IsA("BasePart") then
                return true
            end
        end
        if d:IsA("TextLabel") and #d.Text > 2 and not string.lower(d.Text):find("ghost writing") and not string.lower(d.Text):find("empty") then
            return true
        end
    end
    return false
end

local function scanWorldSinglePass()
    local ghosts, orbs, gens, cursed, slswriting, emfParts = {}, {}, {}, {}, {}, {}
    local seenCursedModels = {}
    local seenWritingModels = {}
    local writingFound, slsFound, uvFound, spiritFound, emfFound, orbFound = false, false, false, false, false, false
    local bestEMF, bestEMFRoom, bestEMFPart = 0, "N/A", nil
    local bestSLSName, bestSLSPart = "N/A", nil
    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position

    for _, v in ipairs(workspace:GetDescendants()) do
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

        if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" or (nl:find("anomaly",1,true) and not nl:find("sound",1,true)) then
            slsFound = true
            local p = getPart(v)
            local target = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
            if p then
                bestSLSPart = target
                if myPos then
                    bestSLSName = string.format("%s (%d studs)", p.Parent and p.Parent.Name or "Room", math.floor((p.Position - myPos).Magnitude))
                else
                    bestSLSName = p.Parent and p.Parent.Name or "Detected"
                end
            else
                bestSLSName = v.Parent and v.Parent.Name or v.Name
            end
            if not seenWritingModels[target] then
                seenWritingModels[target] = true
                table.insert(slswriting, {obj=target, tag="SLS ACTIVE | "..bestSLSName, kind="sls"})
            end
        end

        if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwriting",1,true) then
            local modelKey = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
            if not seenWritingModels[modelKey] then
                seenWritingModels[modelKey] = true
                table.insert(slswriting, {obj=modelKey, tag="Writing Book", kind="writing"})
            end
            if isRealWriting(v) then writingFound = true end
        end

        if not uvFound and (nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true)) then
            uvFound = true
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
            if nl:find("whisper",1,true) or nl:find("spirit",1,true) or nl:find("voice",1,true) or nl:find("response",1,true) then
                local part = v.Parent
                if part and part:IsA("BasePart") and myPos then
                    if (part.Position - myPos).Magnitude < 60 then spiritFound = true end
                else
                    spiritFound = true
                end
            elseif nl:find("flicker",1,true) or nl:find("light",1,true) or nl:find("electronic",1,true) then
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
    if (roomLocked or (thermoTemp and thermoTemp <= 0) or (coldestRoomTemp and coldestRoomTemp <= 0)) then
        autoSet("Freezing", true)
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
-- 13. OPTIMIZED THREADED LOOPS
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
            if unkillableOn then
                if h.MaxHealth < 9999 then h.MaxHealth = 9999 end
                if h.Health < 9000 then h.Health = 9999 end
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

        if huntOn then
            local state = getHuntState()
            local hunting = false
            if state ~= nil then
                hunting = state
            else
                local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
                if myPos then
                    for _, v in ipairs(cachedGhosts) do
                        local p = getPart(v)
                        if p and p.Transparency < 0.9 then
                            local dist = (p.Position - myPos).Magnitude
                            if dist <= 75 then
                                local vel = p.AssemblyLinearVelocity
                                local speed = vel.Magnitude
                                local dir = myPos - p.Position
                                if dir.Magnitude > 0.1 then dir = dir.Unit else dir = Vector3.new(0,0,0) end
                                if speed > 6 and vel:Dot(dir) > 3 then
                                    hunting = true
                                    if speed > 20 then revenantHint = true end
                                    break
                                end
                            end
                        end
                    end
                end
            end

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

        task.wait(0.35)
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _, d in pairs(tracked) do
        pcall(function()
            if d.hl then d.hl:Destroy() end
            if d.bb then d.bb:Destroy() end
        end)
    end
    BG:Destroy()
    if EvGui then EvGui:Destroy() end
    if SanityGui then SanityGui:Destroy() end
    Gui:Destroy()
end)
