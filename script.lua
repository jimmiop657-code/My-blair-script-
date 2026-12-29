print("Tarot Hub Loading...")

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- Rayfield UI Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Tarot Hub",
    LoadingTitle = "Tarot Hub Loading...",
    LoadingSubtitle = "Blair Helper",
    ConfigurationSaving = {
        Enabled = false,
    },
    KeySystem = false
})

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
local playerSanity = "N/A"
local flickerCount, objectThrowCount, huntCount = 0, 0, 0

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

-- EVIDENCE PANEL
local EvGui, EvPanel = nil, nil
local function createEvidencePanel()
    if EvGui then EvGui:Destroy() end
    EvGui = Instance.new("ScreenGui", game.CoreGui)
    EvGui.Name = "TarotEvidence"
    EvGui.ResetOnSpawn = false
    EvPanel = Instance.new("Frame", EvGui)
    EvPanel.Name = "Panel"
    EvPanel.Size = UDim2.new(0,240,0,250)
    EvPanel.Position = UDim2.new(0.5,-120,0.5,-125)
    EvPanel.BackgroundColor3 = Color3.fromRGB(18,6,28)
    EvPanel.BackgroundTransparency = 0.08
    EvPanel.Active = true
    EvPanel.Draggable = true
    Instance.new("UICorner",EvPanel).CornerRadius = UDim.new(0,10)
    local tt = Instance.new("TextLabel", EvPanel)
    tt.Size = UDim2.new(1,0,0,24)
    tt.Position = UDim2.new(0,0,0,6)
    tt.BackgroundTransparency = 1
    tt.TextColor3 = Color3.fromRGB(255,150,255)
    tt.Text = "Evidence Panel"
    tt.Font = Enum.Font.GothamBold
    tt.TextSize = 15
    for i=1,7 do
        local l = Instance.new("TextLabel", EvPanel)
        l.Name = "Line"..i
        l.Size = UDim2.new(1,-16,0,20)
        l.Position = UDim2.new(0,8,0,34+(i-1)*26)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(215,195,235)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 13
    end
end

local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local evidenceOn = false
local tracked = {}
local coldestRoomName, coldestRoomTemp = "", 10
local thermoTemp = nil
local roomTrackedKey = nil
local roomLocked = false
local lockedRoomName, lockedRoomTemp, lockedRoomPart = "", 10, nil
local curSpeed = 16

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
    local bestT,bestP,bestN = nil,nil,""
    for _,v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local vn = v.Name:lower()
            if vn:find("temp") or vn:find("thermo") then
                local val = tonumber(v.Value)
                if val and val < 100 and val >= -10 then
                    local par = v.Parent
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

local function scanJournalFor(keyword)
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return false end
    for _,v in ipairs(pg:GetDescendants()) do
        if v:IsA("TextLabel") or v:IsA("TextButton") then
            if v.Text and v.Text:lower():find(keyword,1,true) then return true end
        elseif v:IsA("StringValue") or v:IsA("NumberValue") or v:IsA("IntValue") then
            if tostring(v.Value):lower():find(keyword,1,true) then return true end
        end
    end
    return false
end

local function holdingTool(keyword)
    local char = player.Character
    if not char then return false end
    for _,t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.Name:lower():find(keyword,1,true) then return true end
    end
    return false
end

local function hasUVEvidence()
    if scanJournalFor("uv") or scanJournalFor("fingerprint") or scanJournalFor("handprint") then return true end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("uvprint",1,true) or nl:find("fingerprint",1,true) or nl:find("handprint",1,true) or nl:find("footprint",1,true) then return true end
    end
    if holdingTool("uv") then return true end
    return false
end

local function hasWritingEvidence()
    if scanJournalFor("writing") then return true end
    for _,v in ipairs(workspace:GetDescendants()) do
        local nl = v.Name:lower()
        if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwritingbook",1,true) or nl=="ghostwriting" or nl=="writing" then
            for _,d in ipairs(v:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    if #d.Text > 0 and d.Text:match("%a") then return true end
                elseif d:IsA("StringValue") then
                    if #d.Value > 0 and d.Value:match("%a") then return true end
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    return true
                end
            end
        end
    end
    return false
end

local function hasSpiritBoxEvidence()
    if scanJournalFor("spirit box") or scanJournalFor("spiritbox") then return true end
    local char = player.Character
    local myPos = char and char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position
    for _,s in ipairs(game:GetDescendants()) do
        if s:IsA("Sound") and s.IsPlaying then
            local sn = s.Name:lower()
            if sn:find("spirit",1,true) or sn:find("whisper",1,true) or sn:find("voice",1,true) or sn:find("response",1,true) then
                local part = s.Parent
                if part and part:IsA("BasePart") and myPos then
                    if (part.Position - myPos).Magnitude < 60 then return true end
                else
                    return true
                end
            end
        end
    end
    if holdingTool("spirit") then
        for _,v in ipairs(workspace:GetDescendants()) do
            local nl = v.Name:lower()
            if nl:find("spiritresponse",1,true) or nl:find("spiritboxresponse",1,true) then return true end
        end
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

-- RAYFIELD TABS
local MainTab = Window:CreateTab("Main", 4483362458)
local EspTab = Window:CreateTab("ESP", 4483362458)
local EvTab = Window:CreateTab("Evidence", 4483362458)
local MoreTab = Window:CreateTab("More", 4483362458)

-- MAIN CONTROLS
MainTab:CreateSlider({
    Name = "Walk Speed",
    Range = {10, 50},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "SpeedSlider",
    Callback = function(Value)
        curSpeed = Value
        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = curSpeed end
    end
})

MainTab:CreateToggle({
    Name = "Night Vision",
    CurrentValue = false,
    Flag = "NightVisionToggle",
    Callback = function(Value)
        nvOn = Value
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
    end
})

MainTab:CreateToggle({
    Name = "Hunt Detect",
    CurrentValue = false,
    Flag = "HuntToggle",
    Callback = function(Value)
        huntOn = Value
        if not huntOn then
            Banner.Visible = false; TimerLbl.Visible = false; huntActive = false
        else
            Banner.Visible = true; TimerLbl.Visible = false
            Banner.BackgroundColor3 = Color3.fromRGB(240,240,240)
            BText.Text = "No Hunt Detected"; BText.TextColor3 = Color3.fromRGB(80,80,80)
        end
    end
})

MainTab:CreateToggle({
    Name = "Freezing Room ESP",
    CurrentValue = false,
    Flag = "FreezingToggle",
    Callback = function(Value)
        roomOn = Value
        clearRoomESP(); roomLocked = false; lockedRoomPart = nil
        if roomOn then
            local p,t,n = updateColdestRoom()
            if p then addESP(p, string.format("%s | %.1f C", n, t), "room"); roomTrackedKey = p end
        end
    end
})

-- ESP CONTROLS
EspTab:CreateToggle({
    Name = "Cursed Items ESP",
    CurrentValue = false,
    Flag = "CursedToggle",
    Callback = function(Value)
        espOn = Value
        scanESP()
    end
})

EspTab:CreateToggle({
    Name = "Ghost ESP",
    CurrentValue = false,
    Flag = "GhostToggle",
    Callback = function(Value)
        ghostOn = Value
        scanESP()
    end
})

EspTab:CreateToggle({
    Name = "Ghost Orb ESP",
    CurrentValue = false,
    Flag = "OrbToggle",
    Callback = function(Value)
        orbOn = Value
        if orbOn then scanOrbs() end
    end
})

-- EVIDENCE PANEL TOGGLE
EvTab:CreateToggle({
    Name = "Evidence Panel",
    CurrentValue = false,
    Flag = "EvidenceToggle",
    Callback = function(Value)
        evidenceOn = Value
        if evidenceOn then
            createEvidencePanel()
        else
            if EvGui then EvGui:Destroy() EvGui = nil EvPanel = nil end
        end
    end
})

-- MORE TAB: manual evidences + smart helper
local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},
    {"SLS","SLS/Anomaly"},{"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},{"Salt","Disturbed Salt"},{"Water","Water"},
}
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    MoreTab:CreateToggle({
        Name = label,
        CurrentValue = false,
        Flag = "Ev_"..key,
        Callback = function(Value)
            evidenceState[key] = Value
        end
    })
end

local HelperParagraph = MoreTab:CreateParagraph({
    Title = "Smart Helper",
    Content = "Scanning..."
})

local function updateEvidence()
    local det = detectEvidenceStrict()
    if det.EMF5 then evidenceState.EMF5 = true end
    if det.Writing then evidenceState.Writing = true end
    if det.UV then evidenceState.UV = true end
    if det.SLS then evidenceState.SLS = true end
    if det.GhostOrbs then evidenceState.GhostOrbs = true end
    if det.SpiritBox then evidenceState.SpiritBox = true end
    if det.Freezing then evidenceState.Freezing = true end
    playerSanity = readSanity()

    if evidenceOn and EvPanel then
        local f = EvPanel
        local safeTemp = (coldestRoomTemp and coldestRoomTemp < 100) and coldestRoomTemp or 0
        local texts = {
            "Freezing: "..(evidenceState.Freezing and "YES" or "NO")..string.format(" (%.1f C)", safeTemp),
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
    if scanJournalFor("sls") or scanJournalFor("anomaly") then result.SLS = true end
    if scanJournalFor("orb") then result.GhostOrbs = true end
    local emfVal = scanEMF(); if emfVal >= 5 then result.EMF5 = true end
    if roomLocked or (thermoTemp and thermoTemp <= 0) or coldestRoomTemp <= 0 then result.Freezing = true end
    return result
end

local function updateSmartHelper()
    local confirmed = {}
    for k, v in pairs(evidenceState) do if v then table.insert(confirmed, k) end end
    if #confirmed > 3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end
    local special = ""
    if flickerCount >= 3 then special = "Possible Yama (light flickers)\n" end
    if objectThrowCount >= 2 then special = special .. "Possible Poltergeist (objects moved)\n" end
    if huntCount >= 3 and tostring(playerSanity) ~= "N/A" and tonumber(playerSanity) and tonumber(playerSanity) >= 80 then
        special = special .. "Possible Demon (aggressive hunts + high sanity)\n"
    end
    if #confirmed == 0 then
        HelperParagraph:Set("Sanity: "..playerSanity.."\nNo evidences confirmed yet.\n"..special)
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
    HelperParagraph:Set(text)
end

local huntStart,huntActive,lastHuntCheck,lastSeenHunt = 0,false,0,0
local lastLightFlickerCheck, lastObjectMoveCheck = 0, 0
local lastObjectPositions = {}

RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end

    if tick() - lastLightFlickerCheck > 1.0 then
        lastLightFlickerCheck = tick()
        for _,s in ipairs(game:GetDescendants()) do
            if s:IsA("Sound") and s.IsPlaying then
                local sn = s.Name:lower()
                if sn:find("flicker",1,true) or sn:find("light",1,true) or sn:find("electronic",1,true) then
                    flickerCount = flickerCount + 1
                    break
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
                    huntActive = true; huntStart = tick(); huntCount = huntCount + 1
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
