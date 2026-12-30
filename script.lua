print("TAROT UI v42.2 Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- ==========================================
-- 1. DATA & CONFIGURATION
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

-- Toggle states
local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local fullbrightOn, smoothCamOn, genEspOn, emfEspOn, slsEspOn = false, false, false, false, false
local infiniteStaminaOn, doubleStaminaOn, freePassOn, unkillableOn = false, false, false, false
local evidenceOn = false

-- Runtime vars
local tracked = {}
local EvGui = nil
local curSpeed = 16
local coldestRoomName, coldestRoomTemp = "N/A", 10
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 10, nil
local huntStart, huntActive, lastHuntCheck, lastSeenHunt = 0, false, 0, 0
local lastLightFlickerCheck = 0
local lastObjectPositions = {}
local cachedGhosts = {}
local lastGhostCache = 0

-- Cleanup old GUIs
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- ==========================================
-- 2. HELPER & DETECTION FUNCTIONS (DECLARED BEFORE UI)
-- ==========================================
local function blacklisted(n)
    n = tostring(n):lower()
    return n:find("barrier",1,true) or n:find("node",1,true) or n:find("writingbook",1,true)
        or n:find("writing book",1,true) or n:find("mesh",1,true) or n:find("spiritbox",1,true)
        or n:find("spirit box",1,true) or n:find("porcelain",1,true)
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
    if n == "ghost" or n == "ghost_entity" or n == "ghostmodel" or n == "blair_ghost" then
        return true
    end
    return false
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
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,60,60)
            or kind=="room" and Color3.fromRGB(100,230,255)
            or kind=="orb" and Color3.fromRGB(100,255,180)
            or kind=="emf" and Color3.fromRGB(255,220,80)
            or kind=="sls" and Color3.fromRGB(220,130,255)
            or kind=="writing" and Color3.fromRGB(255,190,80)
            or Color3.fromRGB(255,80,140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        tracked[key] = {hl=hl, bb=bb, part=part, label=t, modelName=(fullModel and fullModel.Name) or part.Name, isGhostKind=(kind=="ghost")}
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

local function updateGhostCache()
    local list = {}
    for _,v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) then
            table.insert(list, v)
        end
    end
    cachedGhosts = list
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
    if genEspOn then
        for _,v in ipairs(workspace:GetDescendants()) do
            local nl = tostring(v.Name):lower()
            if nl:find("generator",1,true) or nl:find("breaker",1,true) or nl:find("fusebox",1,true) or nl:find("fuse box",1,true) then
                local p = getPart(v)
                if p then addESP(p, "GENERATOR / BREAKER", "emf", v) end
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

local function scanOrbs()
    if not orbOn then return end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl=="ghostorb" or nl=="ghost orb" or nl=="orb" then
            local p = getPart(v)
            if p then addESP(p, "GHOST ORB", "orb") end
        end
    end
end

local function scanSLSAndWritingESP()
    if not slsEspOn then return end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" then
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
    local bestT, bestP, bestN = nil, nil, ""
    for _,v in ipairs(workspace:GetDescendants()) do
        local vn = tostring(v.Name):lower()
        local val = nil
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            if vn:find("temp") or vn:find("thermo") or vn:find("cold") or vn:find("freez") then
                val = tonumber(v.Value)
            end
        elseif v:IsA("StringValue") then
            if vn:find("temp") or vn:find("thermo") or vn:find("cold") then
                val = tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*"))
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
                if p and (bestT == nil or val < bestT) then
                    bestT, bestP, bestN = val, p, par.Name
                end
            end
        end
    end
    return bestP, bestT, bestN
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
            local vn = tostring(v.Name):lower()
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

-- v40 Fixed Writing Detection
local function hasWritingEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwritingbook",1,true) or nl=="ghostwriting" or nl=="writing" then
            for k, a in pairs(v:GetAttributes()) do
                local kl = tostring(k):lower()
                if (kl:find("written") or kl:find("ink") or kl:find("scribble")) and a == true then return true end
            end
            for _,d in ipairs(v:GetDescendants()) do
                local dn = tostring(d.Name):lower()
                if dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true) or dn:find("writingtext",1,true) then
                    return true
                end
                if d:IsA("Decal") or d:IsA("Texture") then
                    if dn:find("ink",1,true) or dn:find("write",1,true) or dn:find("scribble",1,true) then return true end
                end
            end
        end
    end
    return false
end

-- v40 Fixed SLS Detection
local function hasSLSEvidence()
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if nl == "anomaly" or nl == "slsanomaly" or nl == "sls" then
            return true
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

-- ==========================================
-- 3. BUILD HYPNOSIS-STYLE TAROT UI
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Floating Toggle Button
local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,46,0,46)
Toggle.Position = UDim2.new(0,16,0,80)
Toggle.BackgroundColor3 = Color3.fromRGB(24,12,38)
Toggle.TextColor3 = Color3.fromRGB(245,90,165)
Toggle.Text = "T"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 22
Toggle.ZIndex = 100
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(1,0)
local TStroke = Instance.new("UIStroke", Toggle)
TStroke.Color = Color3.fromRGB(200,55,140)
TStroke.Thickness = 2

-- Main Window
local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,420,0,410)
Main.Position = UDim2.new(0.5,-210,0.14,0)
Main.BackgroundColor3 = Color3.fromRGB(14,8,22)
Main.BackgroundTransparency = 0.03
Main.Active = true
Main.ZIndex = 10
Instance.new("UICorner", Main).CornerRadius = UDim.new(0,12)
local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(185,50,130)
MainStroke.Thickness = 1.8

-- Top Header
local Header = Instance.new("Frame", Main)
Header.Size = UDim2.new(1,0,0,40)
Header.BackgroundColor3 = Color3.fromRGB(20,10,32)
Header.ZIndex = 11
Instance.new("UICorner", Header).CornerRadius = UDim.new(0,12)

local Title = Instance.new("TextLabel", Header)
Title.Size = UDim2.new(0,200,1,0)
Title.Position = UDim2.new(0,14,0,0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(248,238,255)
Title.Text = "TAROT UI  v42.2"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 12

local SearchBox = Instance.new("TextBox", Header)
SearchBox.Size = UDim2.new(0,130,0,24)
SearchBox.Position = UDim2.new(0,215,0,8)
SearchBox.BackgroundColor3 = Color3.fromRGB(30,16,46)
SearchBox.PlaceholderText = "Search..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(145,125,170)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(235,225,245)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.ZIndex = 12
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0,6)

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0,26,0,26)
MinBtn.Position = UDim2.new(1,-58,0,7)
MinBtn.BackgroundColor3 = Color3.fromRGB(34,18,50)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(225,205,245)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.ZIndex = 12
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0,6)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0,26,0,26)
CloseBtn.Position = UDim2.new(1,-28,0,7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60,18,36)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255,110,140)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 12
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0,6)

local HeaderLine = Instance.new("Frame", Main)
HeaderLine.Size = UDim2.new(1,0,0,1)
HeaderLine.Position = UDim2.new(0,0,0,40)
HeaderLine.BackgroundColor3 = Color3.fromRGB(65,28,88)
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 11

-- Sidebar
local Sidebar = Instance.new("Frame", Main)
Sidebar.Size = UDim2.new(0,54,1,-41)
Sidebar.Position = UDim2.new(0,0,0,41)
Sidebar.BackgroundColor3 = Color3.fromRGB(18,9,28)
Sidebar.ZIndex = 11
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0,10)

local SideLine = Instance.new("Frame", Main)
SideLine.Size = UDim2.new(0,1,1,-41)
SideLine.Position = UDim2.new(0,54,0,41)
SideLine.BackgroundColor3 = Color3.fromRGB(55,25,78)
SideLine.BorderSizePixel = 0
SideLine.ZIndex = 11

-- Content Container
local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1,-64,1,-50)
Content.Position = UDim2.new(0,60,0,48)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.ZIndex = 12

-- Sidebar Buttons
local function makeSideBtn(icon, y)
    local b = Instance.new("TextButton", Sidebar)
    b.Size = UDim2.new(0,38,0,38)
    b.Position = UDim2.new(0,8,0,y)
    b.BackgroundColor3 = Color3.fromRGB(30,15,46)
    b.TextColor3 = Color3.fromRGB(220,190,245)
    b.Text = icon
    b.Font = Enum.Font.GothamBold
    b.TextSize = 18
    b.ZIndex = 12
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)

    local ind = Instance.new("Frame", b)
    ind.Size = UDim2.new(0,3,0,22)
    ind.Position = UDim2.new(0,-5,0,8)
    ind.BackgroundColor3 = Color3.fromRGB(245,70,135)
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.ZIndex = 13
    return b, ind
end

local HomeTab, HomeInd = makeSideBtn("⌂", 10)
local MainTab, MainInd = makeSideBtn("★", 54)
local EspTab,  EspInd  = makeSideBtn("◉", 98)
local EvTab,   EvInd   = makeSideBtn("✦", 142)
local MoreTab, MoreInd = makeSideBtn("◎", 186)

local function makeScrollPage()
    local p = Instance.new("ScrollingFrame", Content)
    p.Size = UDim2.new(1,0,1,0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(190,60,140)
    p.CanvasSize = UDim2.new(0,0,0,0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.Visible = false
    p.Active = true
    p.ZIndex = 12
    return p
end

local function makeSection(parent, titleText, y)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1,-12,0,20)
    lbl.Position = UDim2.new(0,6,0,y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(155,125,180)
    lbl.Text = string.upper(titleText)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 13
    return y + 22
end

-- Reliable mobile row (Row itself is TextButton so touch always works once)
local function makeToggleRow(parent, text, y, callback, initialState)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1,-10,0,36)
    row.Position = UDim2.new(0,4,0,y)
    row.BackgroundColor3 = Color3.fromRGB(22,12,34)
    row.Text = ""
    row.AutoButtonColor = false
    row.ZIndex = 13
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,8)
    local stroke = Instance.new("UIStroke", row)
    stroke.Color = Color3.fromRGB(48,26,70)
    stroke.Thickness = 1

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1,-90,1,0)
    txt.Position = UDim2.new(0,12,0,0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(232,220,242)
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 12
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 14

    local statusLbl = Instance.new("TextLabel", row)
    statusLbl.Size = UDim2.new(0,44,1,0)
    statusLbl.Position = UDim2.new(1,-56,0,0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(155,130,180)
    statusLbl.Text = "NONE"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 14

    local sw = Instance.new("Frame", row)
    sw.Size = UDim2.new(0,32,0,16)
    sw.Position = UDim2.new(1,-38,0,10)
    sw.BackgroundColor3 = Color3.fromRGB(42,24,62)
    sw.ZIndex = 14
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1,0)
    local dot = Instance.new("Frame", sw)
    dot.Size = UDim2.new(0,12,0,12)
    dot.Position = UDim2.new(0,2,0,2)
    dot.BackgroundColor3 = Color3.fromRGB(140,115,165)
    dot.BorderSizePixel = 0
    dot.ZIndex = 15
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1,0)

    local state = initialState or false
    local function render()
        statusLbl.Text = state and "ACTIVE" or "NONE"
        statusLbl.TextColor3 = state and Color3.fromRGB(255,95,155) or Color3.fromRGB(150,125,175)
        sw.BackgroundColor3 = state and Color3.fromRGB(195,45,125) or Color3.fromRGB(42,24,62)
        dot.Position = state and UDim2.new(1,-14,0,2) or UDim2.new(0,2,0,2)
        dot.BackgroundColor3 = state and Color3.new(1,1,1) or Color3.fromRGB(140,115,165)
    end
    render()

    row.MouseButton1Click:Connect(function()
        state = not state
        render()
        if callback then callback(state) end
    end)

    return row, y + 42
end

-- ==========================================
-- 4. POPULATE TABS
-- ==========================================

-- 4.1 HOME TAB
local HomeP = makeScrollPage()
local hy = makeSection(HomeP, "Session & Client", 6)

local execCard = Instance.new("Frame", HomeP)
execCard.Size = UDim2.new(1,-10,0,34)
execCard.Position = UDim2.new(0,4,0,hy)
execCard.BackgroundColor3 = Color3.fromRGB(22,12,34)
execCard.ZIndex = 13
Instance.new("UICorner", execCard).CornerRadius = UDim.new(0,8)
local execLbl = Instance.new("TextLabel", execCard)
execLbl.Size = UDim2.new(1,-16,1,0)
execLbl.Position = UDim2.new(0,10,0,0)
execLbl.BackgroundTransparency = 1
execLbl.TextColor3 = Color3.fromRGB(225,210,245)
execLbl.Text = "Executor: Delta | Platform: Mobile | v42.2"
execLbl.Font = Enum.Font.GothamBold
execLbl.TextSize = 11
execLbl.TextXAlignment = Enum.TextXAlignment.Left
execLbl.ZIndex = 14
hy = hy + 42

hy = makeSection(HomeP, "Live Telemetry", hy)

local topPredLbl = Instance.new("TextLabel", HomeP)
topPredLbl.Size = UDim2.new(1,-10,0,32)
topPredLbl.Position = UDim2.new(0,4,0,hy)
topPredLbl.BackgroundColor3 = Color3.fromRGB(22,12,34)
topPredLbl.TextColor3 = Color3.fromRGB(255,190,230)
topPredLbl.Text = "Top Predicted: Scanning..."
topPredLbl.Font = Enum.Font.GothamBold
topPredLbl.TextSize = 12
topPredLbl.TextXAlignment = Enum.TextXAlignment.Left
topPredLbl.ZIndex = 13
Instance.new("UICorner", topPredLbl).CornerRadius = UDim.new(0,8)
hy = hy + 38

local huntStatLbl = Instance.new("TextLabel", HomeP)
huntStatLbl.Size = UDim2.new(1,-10,0,32)
huntStatLbl.Position = UDim2.new(0,4,0,hy)
huntStatLbl.BackgroundColor3 = Color3.fromRGB(22,12,34)
huntStatLbl.TextColor3 = Color3.fromRGB(190,235,210)
huntStatLbl.Text = "Hunting Status: Calm (Safe)"
huntStatLbl.Font = Enum.Font.GothamBold
huntStatLbl.TextSize = 12
huntStatLbl.TextXAlignment = Enum.TextXAlignment.Left
huntStatLbl.ZIndex = 13
Instance.new("UICorner", huntStatLbl).CornerRadius = UDim.new(0,8)
hy = hy + 42

local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1,-10,0,36)
RemoveBtn.Position = UDim2.new(0,4,0,hy)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140,25,55)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Unload / Remove Tarot UI"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 13
RemoveBtn.ZIndex = 13
Instance.new("UICorner", RemoveBtn).CornerRadius = UDim.new(0,8)

-- 4.2 MAIN TAB
local MainP = makeScrollPage()
local my = makeSection(MainP, "Movement & Player Modifiers", 6)

local SpeedRow = Instance.new("Frame", MainP)
SpeedRow.Size = UDim2.new(1,-10,0,34)
SpeedRow.Position = UDim2.new(0,4,0,my)
SpeedRow.BackgroundColor3 = Color3.fromRGB(22,12,34)
SpeedRow.ZIndex = 13
Instance.new("UICorner", SpeedRow).CornerRadius = UDim.new(0,8)
local speedLbl = Instance.new("TextLabel", SpeedRow)
speedLbl.Size = UDim2.new(1,-16,1,0)
speedLbl.Position = UDim2.new(0,10,0,0)
speedLbl.BackgroundTransparency = 1
speedLbl.TextColor3 = Color3.fromRGB(232,220,242)
speedLbl.Text = "Speed Multiplier: 16"
speedLbl.Font = Enum.Font.GothamBold
speedLbl.TextSize = 12
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.ZIndex = 14
my = my + 40

local function applySpeed()
    speedLbl.Text = "Speed Multiplier: " .. curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end

local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0,90,0,28)
MinusS.Position = UDim2.new(0,4,0,my)
MinusS.BackgroundColor3 = Color3.fromRGB(62,24,92)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10 Speed"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 12
MinusS.ZIndex = 13
Instance.new("UICorner", MinusS).CornerRadius = UDim.new(0,6)

local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,90,0,28)
PlusS.Position = UDim2.new(0,100,0,my)
PlusS.BackgroundColor3 = Color3.fromRGB(62,24,92)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10 Speed"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 12
PlusS.ZIndex = 13
Instance.new("UICorner", PlusS).CornerRadius = UDim.new(0,6)

MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10, curSpeed - 10) applySpeed() end)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(60, curSpeed + 10) applySpeed() end)
my = my + 36

_, my = makeToggleRow(MainP, "Infinite Stamina", my, function(v)
    infiniteStaminaOn = v
end)

_, my = makeToggleRow(MainP, "Double Stamina", my, function(v)
    doubleStaminaOn = v
end)

_, my = makeToggleRow(MainP, "Free Gamepasses (Night Vision & Sanity)", my, function(v)
    freePassOn = v
    if v then
        nvOn = true
        local old = Lighting:FindFirstChild("TarotNV")
        if old then old:Destroy() end
        local cc = Instance.new("ColorCorrectionEffect", Lighting)
        cc.Name = "TarotNV"; cc.Brightness = 0.14
        Lighting.Brightness = 1.3
        Lighting.Ambient = Color3.fromRGB(145,145,165)
        Lighting.OutdoorAmbient = Color3.fromRGB(145,145,165)
    end
end)

_, my = makeToggleRow(MainP, "Unkillable (Platform)", my, function(v)
    unkillableOn = v
end)

my = makeSection(MainP, "Ghost Room Automation", my)

_, my = makeToggleRow(MainP, "Hunting Alert", my, function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)

_, my = makeToggleRow(MainP, "Freezing / Coolest Room ESP", my, function(v)
    roomOn = v
    clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    if v then
        local p, t, n = updateColdestRoom()
        if p then addESP(p, string.format("%s | %.1f C", n, t), "room"); roomTrackedKey = p end
    end
end)

-- 4.3 ESP TAB
local EspP = makeScrollPage()
local ey = makeSection(EspP, "World & Atmosphere", 6)

_, ey = makeToggleRow(EspP, "Fullbright", ey, function(v)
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

_, ey = makeToggleRow(EspP, "Evidences UI Overlay", ey, function(v)
    evidenceOn = v
    if v then
        if EvGui then EvGui:Destroy() end
        EvGui = Instance.new("ScreenGui", game.CoreGui)
        EvGui.Name = "TarotEvidence"
        EvGui.ResetOnSpawn = false
        local f = Instance.new("Frame", EvGui)
        f.Name = "Panel"
        f.Size = UDim2.new(0,250,0,240)
        f.Position = UDim2.new(0.5,-125,0.5,-120)
        f.BackgroundColor3 = Color3.fromRGB(18,9,28)
        f.Active = true
        Instance.new("UICorner", f).CornerRadius = UDim.new(0,12)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,26)
        tt.Position = UDim2.new(0,0,0,6)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255,145,215)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 15
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-16,0,22)
            l.Position = UDim2.new(0,8,0,34+(i-1)*26)
            l.BackgroundTransparency = 1
            l.TextColor3 = Color3.fromRGB(215,195,235)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Font = Enum.Font.Gotham
            l.TextSize = 13
        end
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

ey = makeSection(EspP, "Entity & Object ESPs", ey)

_, ey = makeToggleRow(EspP, "ESP Ghost", ey, function(v) ghostOn = v; scanESP() end)
_, ey = makeToggleRow(EspP, "ESP Coolest Room", ey, function(v)
    roomOn = v
    clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    if v then
        local p, t, n = updateColdestRoom()
        if p then addESP(p, string.format("%s | %.1f C", n, t), "room"); roomTrackedKey = p end
    end
end)
_, ey = makeToggleRow(EspP, "ESP Cursed Items", ey, function(v) espOn = v; scanESP() end)
_, ey = makeToggleRow(EspP, "ESP Generator / Breaker", ey, function(v) genEspOn = v; scanESP() end)
_, ey = makeToggleRow(EspP, "ESP Ghost Orbs", ey, function(v) orbOn = v; if v then scanOrbs() end end)
_, ey = makeToggleRow(EspP, "ESP SLS / Writing Book", ey, function(v) slsEspOn = v; if v then scanSLSAndWritingESP() end end)

-- 4.4 EVIDENCE TAB
local EvP = makeScrollPage()
local evTitle = Instance.new("TextLabel", EvP)
evTitle.Size = UDim2.new(1,-10,0,24)
evTitle.Position = UDim2.new(0,4,0,4)
evTitle.BackgroundTransparency = 1
evTitle.TextColor3 = Color3.fromRGB(255,150,220)
evTitle.Text = "EVIDENCE SCANNER"
evTitle.Font = Enum.Font.GothamBold
evTitle.TextSize = 13
evTitle.TextXAlignment = Enum.TextXAlignment.Left
evTitle.ZIndex = 13

local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1,-10,0,36)
EvidenceBtn.Position = UDim2.new(0,4,0,32)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 13
EvidenceBtn.ZIndex = 13
Instance.new("UICorner", EvidenceBtn).CornerRadius = UDim.new(0,8)

local EvReadLbl = Instance.new("TextLabel", EvP)
EvReadLbl.Size = UDim2.new(1,-10,0,220)
EvReadLbl.Position = UDim2.new(0,4,0,74)
EvReadLbl.BackgroundColor3 = Color3.fromRGB(20,11,32)
EvReadLbl.TextColor3 = Color3.fromRGB(225,205,245)
EvReadLbl.Text = "Scanning evidence..."
EvReadLbl.Font = Enum.Font.GothamBold
EvReadLbl.TextSize = 12
EvReadLbl.TextWrapped = true
EvReadLbl.TextXAlignment = Enum.TextXAlignment.Left
EvReadLbl.TextYAlignment = Enum.TextYAlignment.Top
EvReadLbl.ZIndex = 13
Instance.new("UICorner", EvReadLbl).CornerRadius = UDim.new(0,8)

-- 4.5 MORE TAB (Manual Evidence + Smart Ghost Guesser)
local MoreP = makeScrollPage()
local moreHeader = Instance.new("TextLabel", MoreP)
moreHeader.Size = UDim2.new(1,-10,0,24)
moreHeader.Position = UDim2.new(0,4,0,4)
moreHeader.BackgroundTransparency = 1
moreHeader.TextColor3 = Color3.fromRGB(255,190,235)
moreHeader.Text = "SMART GHOST GUESSER"
moreHeader.Font = Enum.Font.GothamBold
moreHeader.TextSize = 13
moreHeader.TextXAlignment = Enum.TextXAlignment.Left
moreHeader.ZIndex = 13

local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
local evButtons = {}
local yPos = 30
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", MoreP)
    btn.Size = UDim2.new(1,-10,0,26)
    btn.Position = UDim2.new(0,4,0,yPos)
    btn.BackgroundColor3 = Color3.fromRGB(28,15,44)
    btn.TextColor3 = Color3.fromRGB(225,210,240)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.ZIndex = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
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
GuessLbl.Size = UDim2.new(1,-10,0,220)
GuessLbl.Position = UDim2.new(0,4,0,yPos+8)
GuessLbl.BackgroundColor3 = Color3.fromRGB(20,11,32)
GuessLbl.TextColor3 = Color3.fromRGB(255,190,235)
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 13
Instance.new("UICorner", GuessLbl).CornerRadius = UDim.new(0,8)

-- ==========================================
-- 5. TAB SWITCHING & HEADER CONTROLS
-- ==========================================
local pages = { H=HomeP, M=MainP, E=EspP, V=EvP, More=MoreP }

local function show(p)
    for k, page in pairs(pages) do
        page.Visible = (k == p)
    end
    HomeTab.BackgroundColor3 = p=="H" and Color3.fromRGB(60,24,86) or Color3.fromRGB(30,15,46)
    MainTab.BackgroundColor3 = p=="M" and Color3.fromRGB(60,24,86) or Color3.fromRGB(30,15,46)
    EspTab.BackgroundColor3  = p=="E" and Color3.fromRGB(60,24,86) or Color3.fromRGB(30,15,46)
    EvTab.BackgroundColor3   = p=="V" and Color3.fromRGB(60,24,86) or Color3.fromRGB(30,15,46)
    MoreTab.BackgroundColor3 = p=="More" and Color3.fromRGB(60,24,86) or Color3.fromRGB(30,15,46)
    HomeInd.Visible = (p=="H")
    MainInd.Visible = (p=="M")
    EspInd.Visible  = (p=="E")
    EvInd.Visible   = (p=="V")
    MoreInd.Visible = (p=="More")
end

HomeTab.MouseButton1Click:Connect(function() show("H") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
EvTab.MouseButton1Click:Connect(function() show("V") end)
MoreTab.MouseButton1Click:Connect(function() show("More") end)
show("H")

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)
CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- Mobile + PC Drag on Header
local dragging, dragInput, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local target = input.Target
        if target and (target:IsA("TextButton") or target:IsA("TextBox")) then return end
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Search filter
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = SearchBox.Text:lower()
    for _, p in pairs(pages) do
        if p.Visible then
            for _, obj in ipairs(p:GetChildren()) do
                if obj:IsA("TextButton") or obj:IsA("Frame") then
                    local lbl = obj:FindFirstChildWhichIsA("TextLabel")
                    if lbl then
                        obj.Visible = (q == "" or lbl.Text:lower():find(q, 1, true) ~= nil)
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- 6. HUNT BANNER
-- ==========================================
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame", BG)
Banner.Size = UDim2.new(0,320,0,40)
Banner.Position = UDim2.new(0.5,-160,0,10)
Banner.BackgroundColor3 = Color3.fromRGB(28,18,38)
Banner.BackgroundTransparency = 0.08
Banner.Visible = false
Instance.new("UICorner", Banner).CornerRadius = UDim.new(0,8)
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
-- 7. EVIDENCE & AI UPDATER
-- ==========================================
local function updateEvidence()
    local emfVal = scanEMF()
    if emfVal >= 5 and manualEv.EMF5 ~= false then evidenceState.EMF5 = true end
    if hasWritingEvidence() and manualEv.Writing ~= false then evidenceState.Writing = true end
    if hasSLSEvidence() and manualEv.SLS ~= false then evidenceState.SLS = true end
    if hasUVEvidence() and manualEv.UV ~= false then evidenceState.UV = true end
    if hasSpiritBoxEvidence() and manualEv.SpiritBox ~= false then evidenceState.SpiritBox = true end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = tostring(v.Name):lower()
        if (nl == "ghostorb" or nl == "orb") and manualEv.GhostOrbs ~= false then
            evidenceState.GhostOrbs = true
        end
    end
    if (roomLocked or (thermoTemp and thermoTemp <= 0) or (coldestRoomTemp and coldestRoomTemp <= 0)) and manualEv.Freezing ~= false then
        evidenceState.Freezing = true
    end

    playerSanity = readSanity()
    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label .. ": " .. (on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35,140,100) or Color3.fromRGB(28,15,44)
    end

    local safeTemp = (coldestRoomTemp and coldestRoomTemp < 100) and coldestRoomTemp or 0
    local lines = {
        "Freezing: "..(evidenceState.Freezing and "YES" or "NO")..string.format(" (%.1f C)", safeTemp),
        "EMF 5: "..(evidenceState.EMF5 and "YES" or "NO").." | "..emfPartName,
        "Writing: "..(evidenceState.Writing and "YES" or "NO"),
        "SLS: "..(evidenceState.SLS and "YES" or "NO"),
        "UV: "..(evidenceState.UV and "YES" or "NO"),
        "Orbs: "..(evidenceState.GhostOrbs and "YES" or "NO"),
        "Spirit Box: "..(evidenceState.SpiritBox and "YES" or "NO"),
    }
    EvReadLbl.Text = table.concat(lines, "\n")

    if evidenceOn and EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then
            for i, txt in ipairs(lines) do
                local l = f:FindFirstChild("Line"..i)
                if l then l.Text = txt end
            end
        end
    end
end

local function updateSmartHelper()
    local confirmed = {}
    for k, v in pairs(evidenceState) do
        if v and (k == "EMF5" or k == "Freezing" or k == "Writing" or k == "UV" or k == "GhostOrbs" or k == "SpiritBox" or k == "SLS" or k == "Water") then
            table.insert(confirmed, k)
        end
    end
    if #confirmed > 3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end

    local special = ""
    if singingDetected then special = special .. "Possible Banshee (Singing)\n" end
    if flickerCount >= 3 then special = special .. "Possible Yama (light flickers)\n" end
    if objectThrowCount >= 2 then special = special .. "Possible Poltergeist (objects moved)\n" end
    if huntCount >= 3 then special = special .. "Possible Demon (aggressive hunts)\n" end
    if revenantHint then special = special .. "Possible Revenant (fast chase)\n" end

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
    table.sort(scores, function(a, b)
        if a.match ~= b.match then return a.match > b.match end
        return a.mismatch < b.mismatch
    end)

    local topName, topConf = "Scanning...", 0
    if #confirmed > 0 and scores[1] then
        topName = scores[1].name .. " (" .. scores[1].match .. "/" .. scores[1].total .. ")"
        topConf = math.floor((scores[1].match / math.max(1, scores[1].total)) * 100)
    end

    topPredLbl.Text = "Top Predicted: " .. topName
    huntStatLbl.Text = huntActive and "Hunting Status: HUNTING!" or "Hunting Status: Calm (Safe)"
    huntStatLbl.TextColor3 = huntActive and Color3.fromRGB(255,90,110) or Color3.fromRGB(190,235,210)

    local top = {}
    for i=1,math.min(4,#scores) do
        if scores[i].match >= 2 then
            table.insert(top, scores[i].name.." ("..scores[i].match.."/"..scores[i].total..")")
        end
    end

    GuessLbl.Text =
        "Top: " .. topName .. "\n" ..
        "Confidence: " .. topConf .. "%\n" ..
        "Evidence: " .. #confirmed .. "/3 confirmed\n" ..
        "Activity: " .. (flickerCount + objectThrowCount) .. " | EMF/min: " .. emfPeakCount .. "\n" ..
        "Sanity: " .. playerSanity .. "\n" ..
        "Hunts: " .. huntCount .. "\n" ..
        "Possible: " .. (#top > 0 and table.concat(top, ", ") or "None yet") .. "\n" ..
        special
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
        f.Size = UDim2.new(0,250,0,240)
        f.Position = UDim2.new(0.5,-125,0.5,-120)
        f.BackgroundColor3 = Color3.fromRGB(18,9,28)
        f.Active = true
        Instance.new("UICorner", f).CornerRadius = UDim.new(0,12)
        local tt = Instance.new("TextLabel", f)
        tt.Size = UDim2.new(1,0,0,26)
        tt.Position = UDim2.new(0,0,0,6)
        tt.BackgroundTransparency = 1
        tt.TextColor3 = Color3.fromRGB(255,145,215)
        tt.Text = "Evidence Panel"
        tt.Font = Enum.Font.GothamBold
        tt.TextSize = 15
        for i=1,7 do
            local l = Instance.new("TextLabel", f)
            l.Name = "Line"..i
            l.Size = UDim2.new(1,-16,0,22)
            l.Position = UDim2.new(0,8,0,34+(i-1)*26)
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
-- 8. HUNT DETECTION (v41 SYNCED)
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
                    local dir = myPos - p.Position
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
-- 9. MAIN HEARTBEAT LOOP
-- ==========================================
RunService.Heartbeat:Connect(function()
    local char = player.Character
    local h = char and char:FindFirstChildOfClass("Humanoid")

    -- Speed & Player Modifiers
    if h then
        if h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end
        if unkillableOn then
            if h.MaxHealth < 9999 then h.MaxHealth = 9999 end
            if h.Health < 9000 then h.Health = 9999 end
        end
    end

    -- Ghost cache every 1.2s
    if tick() - lastGhostCache > 1.2 then
        lastGhostCache = tick()
        updateGhostCache()
    end

    -- Ambient / Light / Object detection every 1.2s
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

    -- Hunt detection every 0.6s
    if huntOn and tick() - lastHuntCheck > 0.6 then
        lastHuntCheck = tick()
        local state = getHuntState()
        local hunting = false
        if state ~= nil then
            hunting = state
        else
            local chase, speed = isVisibleGhostChasing(75)
            if chase then
                hunting = true
                if speed > 20 then revenantHint = true end
            end
            if not hunting and huntSoundPlaying() then
                local chase2 = isVisibleGhostChasing(95)
                if chase2 then hunting = true end
            end
        end
        if hunting then
            lastSeenHunt = tick()
            if not huntActive then
                huntActive = true; huntStart = tick(); huntCount = huntCount + 1
                Banner.BackgroundColor3 = Color3.fromRGB(155,15,35)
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

    -- ESP updates every 1.5s
    if (espOn or ghostOn or genEspOn) and tick() % 1.5 < 0.05 then
        for key, d in pairs(tracked) do
            if not d.part or not d.part.Parent then
                pcall(function()
                    if d.hl then d.hl:Destroy() end
                    if d.bb then d.bb:Destroy() end
                end)
                tracked[key] = nil
            else
                if d.isGhostKind then
                    local myPos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
                    local dist = myPos and (d.part.Position - myPos).Magnitude or 0
                    local vel = d.part.AssemblyLinearVelocity.Magnitude
                    d.label.Text = string.format("%s | %d studs | Spd:%d", d.modelName, dist, vel)
                end
            end
        end
        scanESP()
    end

    if orbOn and tick() % 1.5 < 0.05 then scanOrbs() end
    if slsEspOn and tick() % 1.5 < 0.05 then scanSLSAndWritingESP() end

    -- Coldest room update every 1.2s
    if tick() % 1.2 < 0.05 then
        local p, t, n = updateColdestRoom()
        if roomOn and p then
            if roomTrackedKey ~= p then
                clearRoomESP()
                addESP(p, string.format("%s | %.1f C", n, t), "room")
                roomTrackedKey = p
            else
                if tracked[p] and tracked[p].label then
                    tracked[p].label.Text = string.format("%s | %.1f C", n, t)
                end
            end
        end
    end

    -- Evidence & AI scan every 0.5s
    if tick() % 0.5 < 0.05 then
        updateEvidence()
        updateSmartHelper()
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
    Gui:Destroy()
end)
