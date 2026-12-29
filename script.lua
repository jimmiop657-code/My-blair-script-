print("Tarot Hub Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- ============ GHOST DATA ============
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

-- ============ GHOST TRAITS ============
local GHOST_TRAITS = {
    Demon = { huntSanity = 90, aggressive = true, crossWeak = true },
    Poltergeist = { interactionRate = "high", throwObjects = true },
    Banshee = { targetOnly = true },
    Wraith = { saltImmune = true, teleports = true },
    Shade = { huntSanity = 35, shy = true },
    Revenant = { chaseSpeed = "high" },
    Mare = { darknessBoost = true, lightWeak = true },
    Oni = { saltWeaken = true, crossWeaken = true },
    Phantom = { photoWeak = true, stealthy = true },
    Jiangshi = { repeatInteractions = true },
    Nook = { itemSteal = true, roamItems = true },
    Vuult = { chargeBased = true },
    Harrow = { roomBound = true },
    Krasue = { fireWeak = true, anywhereHunt = true },
    Lament = { noChaseSpeed = true },
    Yama = { roamHeavy = true },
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

-- ============ HELPER FUNCTIONS ============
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

local function getPart(v)
    if v:IsA("BasePart") and v.Position.Magnitude>0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart",true)
        if p and p.Position.Magnitude>0 then return p end
    end
    return nil
end

-- ============ SANITY FUNCTIONS ============
local function getPlayerSanity()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local nl = v.Name:lower()
            if nl:find("sanity") and v.Value <= 100 and v.Value >= 0 then
                return v.Value
            end
        end
    end
    for _, gui in ipairs(game.CoreGui:GetDescendants()) do
        if gui:IsA("TextLabel") then
            local txt = gui.Text
            local num = tonumber(txt:match("(%d+)%%"))
            if num and txt:lower():find("sanity") then
                return num
            end
        end
    end
    return nil
end

local function getAverageSanity()
    local s = getPlayerSanity()
    return s or 100
end

-- ============ EVIDENCE DETECTION ============
local function hasWritingEvidence()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("writingbook", 1, true) or nl:find("writing book", 1, true) 
           or nl:find("ghostwritingbook", 1, true) or nl == "ghostwriting" or nl == "writing" then
            for _, d in ipairs(v:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    if #d.Text > 0 and d.Text:match("%a") and d.Text:lower() ~= "book" then 
                        return true 
                    end
                elseif d:IsA("StringValue") then
                    if #d.Value > 0 and d.Value:match("%a") then return true end
                end
            end
        end
    end
    return false
end

local function detectSpiritBox()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl == "spiritresponse" or nl == "spiritboxresponse" then return true end
        if v:IsA("Sound") and v.IsPlaying then
            local sn = v.Name:lower()
            if sn:find("spirit", 1, true) or sn:find("response", 1, true) then
                return true
            end
        end
    end
    for _, gui in ipairs(game.CoreGui:GetDescendants()) do
        if gui:IsA("TextLabel") then
            local txt = gui.Text:lower()
            if txt:find("spirit") and (txt:find("yes") or txt:find("no") or txt:find("response")) then
                return true
            end
        end
    end
    return false
end

local function detectUV()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name
        if nl == "UVPrint" or nl == "Fingerprint" or nl == "Handprint" 
           or nl == "Footprint" or nl == "UV" or nl == "Ultraviolet" then
            return true
        end
    end
    return false
end

local function detectSLS()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name
        if nl == "Anomaly" or nl == "SLSAnomaly" or nl == "SLS" then
            return true
        end
    end
    return false
end

local function detectOrbs()
    for _, v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl == "ghostorb" or nl == "ghost orb" or nl == "orb" then
            return true
        end
    end
    return false
end

local function detectSalt()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name:lower():find("salt") and v:IsA("BasePart") then
            if v.Transparency > 0.1 then return true end
        end
    end
    return false
end

local function scanEMF()
    local bestVal, bestRoom = 0, "N/A"
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local vn = v.Name:lower()
            if vn:find("emf") then
                local val = tonumber(v.Value) or 0
                if val > bestVal then
                    bestVal = val
                    bestRoom = v.Parent and v.Parent.Name or "N/A"
                end
            end
        end
    end
    if bestVal >= 5 then
        evidenceState.EMF5 = true
        emfPartName = bestRoom
    end
    return bestVal
end

-- ============ THERMOMETER / FREEZING ============
local function readThermometer()
    local temp = nil
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                local tn = tool.Name:lower()
                if tn:find("thermo", 1, true) then
                    for _, d in ipairs(tool:GetDescendants()) do
                        if d:IsA("TextLabel") then
                            local txt = d.Text
                            local num = tonumber(txt:match("[-+]?%d+%.?%d*"))
                            if num and num >= -50 and num <= 100 then 
                                temp = num 
                                break 
                            end
                        end
                    end
                end
            end
        end
    end
    return temp
end

local function findHouseColdest()
    local bestT, bestN = nil, ""
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local vn = v.Name:lower()
            if vn:find("temp") or vn:find("thermo") then
                local val = tonumber(v.Value)
                if val and val < 100 and val >= -50 then
                    local par = v.Parent
                    local full = par and par:GetFullName() or ""
                    local low = full:lower()
                    if not low:find("outside") and not low:find("van") and not low:find("lobby") then
                        if not bestT or val < bestT then
                            bestT, bestN = val, par and par.Name or ""
                        end
                    end
                end
            end
        end
    end
    return bestT, bestN
end

local coldestRoomName, coldestRoomTemp = "", 100
local roomLocked = false
local lockedRoomName, lockedRoomTemp = "", 100
local thermoTemp = nil

local function updateColdestRoom()
    local thermo = readThermometer()
    thermoTemp = thermo
    local houseT, houseN = findHouseColdest()

    -- Priority: thermometer reading (actual tool)
    if thermo then
        if thermo <= 0.10 then
            if not roomLocked or thermo < lockedRoomTemp - 0.3 then
                roomLocked = true
                lockedRoomTemp = thermo
                lockedRoomName = (houseN ~= "" and houseN) or "Ghost Room"
            end
        end
    end

    -- Fallback: house scan
    if houseT and houseT <= 0.10 then
        if not roomLocked or houseT < lockedRoomTemp - 0.3 then
            roomLocked = true
            lockedRoomTemp = houseT
            lockedRoomName = houseN
        end
    end

    if roomLocked then
        coldestRoomName = lockedRoomName
        coldestRoomTemp = lockedRoomTemp
        return coldestRoomTemp, coldestRoomName
    end

    if thermo and houseT then
        if thermo < houseT then
            coldestRoomTemp = thermo
            coldestRoomName = (houseN ~= "" and houseN) or "Thermometer"
        else
            coldestRoomTemp = houseT
            coldestRoomName = houseN
        end
    elseif thermo then
        coldestRoomTemp = thermo
        coldestRoomName = "Thermometer"
    elseif houseT then
        coldestRoomTemp = houseT
        coldestRoomName = houseN
    else
        coldestRoomTemp = 10.0
        coldestRoomName = "N/A"
    end

    return coldestRoomTemp, coldestRoomName
end

-- ============ HUNT TRACKING ============
local huntActive, huntStart = false, 0
local lastHuntSanity = 100
local huntCount = 0
local huntTimes = {}

-- ============ UI SETUP (same as before) ============
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- (UI creation code stays the same...)
-- ... [UI code from original script] ...

-- ============ MAIN LOOP ============
RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end

    -- Hunt Detection
    if huntOn then
        if tick()-lastHuntCheck > 0.5 then
            lastHuntCheck = tick()
            local soundHunt = false
            for _, v in ipairs(game:GetDescendants()) do
                if v:IsA("Sound") and v.IsPlaying then
                    local nl = v.Name:lower()
                    if nl:find("dub",1,true) or nl:find("heart",1,true) or nl:find("hunt",1,true) then 
                        soundHunt = true break 
                    end
                end
            end
            local activeGhost = false
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
            for _, v in ipairs(workspace:GetDescendants()) do
                if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
                    local p = getPart(v)
                    if p and myPos then
                        local isVisible = true
                        if v:IsA("Model") then
                            for _, d in ipairs(v:GetDescendants()) do 
                                if d:IsA("BasePart") and d.Transparency >= 0.9 then isVisible = false end 
                            end
                        elseif v:IsA("BasePart") and v.Transparency >= 0.9 then 
                            isVisible = false 
                        end
                        if isVisible then
                            local dist = (p.Position - myPos).Magnitude
                            local vel = p.AssemblyLinearVelocity.Magnitude
                            if dist < 45 or (dist < 70 and vel > 6) then 
                                activeGhost = true break 
                            end
                        end
                    end
                end
            end
            if soundHunt or activeGhost then
                lastSeenHunt = tick()
                if not huntActive then
                    huntActive = true
                    huntStart = tick()
                    lastHuntSanity = getAverageSanity()
                    huntCount = huntCount + 1
                    table.insert(huntTimes, tick())
                    while #huntTimes > 0 and tick() - huntTimes[1] > 300 do
                        table.remove(huntTimes, 1)
                    end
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
            TimerLbl.Text = string.format("Hunting: %.0fs", tick()-huntStart) 
        end
    end

    -- Evidence Updates
    if tick()%0.5 < 0.05 then
        local det = {
            EMF5 = scanEMF() >= 5,
            Writing = hasWritingEvidence(),
            UV = detectUV(),
            SLS = detectSLS(),
            GhostOrbs = detectOrbs(),
            SpiritBox = detectSpiritBox(),
            Salt = detectSalt(),
        }
        if det.EMF5 then evidenceState.EMF5 = true end
        if det.Writing then evidenceState.Writing = true end
        if det.UV then evidenceState.UV = true end
        if det.SLS then evidenceState.SLS = true end
        if det.GhostOrbs then evidenceState.GhostOrbs = true end
        if det.SpiritBox then evidenceState.SpiritBox = true end
        if det.Salt then evidenceState.Salt = true end

        local temp, room = updateColdestRoom()
        if temp and temp <= 0.10 then evidenceState.Freezing = true end

        syncMoreButtons()
        updateEvidencePanel()
        updateSmartHelper()
    end

    -- ESP Updates
    if (espOn or ghostOn) and tick()%1 < 0.05 then
        scanESP()
    end
    if orbOn and tick()%2 < 0.05 then scanOrbs() end
    if roomOn and tick()%1 < 0.05 then
        local t, n = updateColdestRoom()
        if t and n then
            -- Update room ESP
        end
    end
end)
