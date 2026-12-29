-- Tarot Hub v34 - Anti Self-Detection, Strict Evidence, Freezing Fix, Ghost ESP Distance
print("Tarot Hub Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- ==================== GHOST EVIDENCE DATABASE ====================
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

local GHOST_TRAITS = {
    Demon = { huntSanity = 90, aggressive = true, crossWeak = true },
    Poltergeist = { throwObjects = true, highInteraction = true },
    Banshee = { targetOnly = true },
    Wraith = { saltImmune = true, teleports = true },
    Shade = { huntSanity = 35, shy = true },
    Revenant = { chaseSpeed = "high", idleSpeed = "low" },
    Mare = { darknessBoost = true, lightWeak = true },
    Oni = { saltWeaken = true, crossWeaken = true, clumsy = true },
    Phantom = { photoWeak = true, stealthy = true },
    Jiangshi = { repeatInteractions = true, jumps = true },
    Nook = { itemSteal = true, roamItems = true },
    Vuult = { chargeBased = true },
    Harrow = { roomBound = true, roomAggro = true },
    Krasue = { fireWeak = true, anywhereHunt = true },
    Lament = { noChaseSpeed = true },
    Yama = { roamHeavy = true, incenseStun = true },
    Spirit = { baseline = true },
    ZoZo = { huntSanity = 80 },
    Yurei = { noChaseSpeed = true },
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

-- ==================== ANTI SELF-DETECTION ====================
local function isTarotOwned(v)
    local n = v.Name
    if n:find("TarotESP_",1,true) or n:find("TarotLabel_",1,true)
       or n:find("TarotRoom_",1,true) or n == "TarotNV" then
        return true
    end
    if v:IsA("BillboardGui") or v:IsA("Highlight") then return true end
    return false
end

local function blacklisted(n)
    n = n:lower()
    return n:find("barrier",1,true) or n:find("node",1,true)
        or n:find("mesh",1,true) or n:find("porcelain",1,true)
        or n:find("tarotesp",1,true) or n:find("tarotlabel",1,true)
end

local function isGhost(n)
    n = n:lower()
    for _, k in ipairs(GHOSTS) do
        if n:find(k,1,true) then return true end
    end
    return false
end

local function getPart(v)
    if v:IsA("BasePart") and v.Position.Magnitude > 0 then return v end
    if v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart",true)
        if p and p.Position.Magnitude > 0 then return p end
    end
    return nil
end

-- ==================== SANITY ====================
local function getPlayerSanity()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("NumberValue") or v:IsA("IntValue") then
            local nl = v.Name:lower()
            if nl:find("sanity") and v.Value >= 0 and v.Value <= 100 then
                return tonumber(v.Value)
            end
        end
    end
    for _, gui in ipairs(game.CoreGui:GetDescendants()) do
        if gui:IsA("TextLabel") then
            local txt = gui.Text
            local num = tonumber(txt:match("(%d+)%%"))
            if num and txt:lower():find("sanity") then return num end
        end
    end
    return nil
end

local function getAverageSanity()
    return getPlayerSanity() or 100
end

-- ==================== STRICT EVIDENCE ====================
local function hasWritingEvidence()
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        local nl = v.Name:lower()
        if nl == "ghostwriting" or nl == "ghost writing" or nl == "writingbook"
           or nl == "ghostwritingbook" or nl == "ghost writing book" then
            local inChar = false
            local char = player.Character
            if char then
                for _, tool in ipairs(char:GetChildren()) do
                    if tool:IsA("Tool") and (tool:IsAncestorOf(v) or tool == v) then
                        inChar = true
                        break
                    end
                end
            end
            if inChar then continue end

            for _, d in ipairs(v:GetDescendants()) do
                if isTarotOwned(d) then continue end
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local t = d.Text
                    if #t > 2 and t:match("%a") and t:lower() ~= "book"
                       and not t:lower():find("writing") then
                        return true
                    end
                elseif d:IsA("StringValue") then
                    local t = d.Value
                    if #t > 2 and t:match("%a") then return true end
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    if d.Transparency < 0.95 and d.Name:lower():find("ink",1,true) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local function detectSpiritBox()
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        local nl = v.Name:lower()
        if nl == "spiritresponse" or nl == "spiritboxresponse"
           or nl == "spiritboxanswer" then
            return true
        end
        if v:IsA("Sound") and v.IsPlaying then
            local sn = v.Name:lower()
            if sn == "spiritresponse" or sn == "spiritboxresponse"
               or sn == "spiritbox" or sn:find("spiritbox",1,true) then
                return true
            end
        end
    end
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("spiritbox",1,true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") and #d.Text > 0 then
                        local t = d.Text:lower()
                        if t == "here" or t == "get out" or t == "worship" then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function detectUV()
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        local nl = v.Name
        if nl == "UVPrint" or nl == "Fingerprint" or nl == "Handprint"
           or nl == "Footprint" or nl == "Ultraviolet" or nl == "UVFingerprint" then
            return true
        end
    end
    return false
end

local function detectSLS()
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        local nl = v.Name
        if nl == "Anomaly" or nl == "SLSAnomaly" or nl == "SLSAnomalyObject" then
            return true
        end
    end
    return false
end

local function detectOrbs()
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        local nl = v.Name:lower()
        if nl == "ghostorb" or nl == "ghost orb" or nl == "ghostorbparticle" then
            return true
        end
    end
    return false
end

local function detectSalt()
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        if v.Name:lower() == "salt" and v:IsA("BasePart") then
            if v.Transparency > 0.2 then return true end
        end
    end
    return false
end

local function scanEMF()
    local bestVal, bestRoom = 0, "N/A"
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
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

-- ==================== THERMOMETER / FREEZING ====================
local function readThermometer()
    local temp = nil
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("thermo",1,true) then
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
    return temp
end

local function findHouseColdest()
    local bestT, bestN = nil, ""
    for _, v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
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

    if thermo then
        if thermo <= 0.5 then
            if not roomLocked or thermo < lockedRoomTemp - 0.2 then
                roomLocked = true
                lockedRoomTemp = thermo
                lockedRoomName = (houseN ~= "" and houseN) or "Ghost Room"
            end
        end
    end

    if houseT and houseT <= 0.5 then
        if not roomLocked or houseT < lockedRoomTemp - 0.2 then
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

-- ==================== JOURNAL READING ====================
local function readJournalEvidence()
    local detected = {}
    for _, gui in ipairs(game.CoreGui:GetDescendants()) do
        if isTarotOwned(gui) then continue end
        if gui:IsA("TextLabel") or gui:IsA("TextButton") then
            local txt = gui.Text:lower()
            if txt:find("emf") or txt:find("freezing") or txt:find("writing")
               or txt:find("uv") or txt:find("orb") or txt:find("spirit")
               or txt:find("sls") then
                if gui.BackgroundColor3.R > 0.5 and gui.BackgroundColor3.G > 0.5 then
                    if txt:find("emf") then detected.EMF5 = true end
                    if txt:find("writing") then detected.Writing = true end
                    if txt:find("uv") then detected.UV = true end
                    if txt:find("sls") then detected.SLS = true end
                    if txt:find("orb") then detected.GhostOrbs = true end
                    if txt:find("spirit") then detected.SpiritBox = true end
                    if txt:find("freezing") then detected.Freezing = true end
                end
            end
        end
    end
    return detected
end

-- ==================== CLEAN OLD UI ====================
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence"}) do
    local o = game.CoreGui:FindFirstChild(n)
    if o then o:Destroy() end
end

-- ==================== LOADING ====================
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
print("Tarot Hub v34 Loaded")

-- ==================== HUNT BANNER ====================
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

-- ==================== MAIN UI ====================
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
Main.Size = UDim2.new(0,360,0,470)
Main.Position = UDim2.new(0.5,-180,0.08,0)
Main.BackgroundColor3 = Color3.fromRGB(16,6,26)
Main.BackgroundTransparency = 0.15
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Main.ClipsDescendants = false
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,16)

local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(200,50,150)
St.Thickness = 2.5
St.Transparency = 0.1
St.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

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
SpeedLabel.Size = UDim2.new(1,0,0,22)
SpeedLabel.Position = UDim2.new(0,0,0,2)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = Color3.fromRGB(230,200,255)
SpeedLabel.Text = "Speed: 16"
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextSize = 14
SpeedLabel.ZIndex = 4

local curSpeed = 16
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
    b.BackgroundTransparency = 0.1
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
    b.BackgroundTransparency = 0.1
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
EvidenceBtn.BackgroundTransparency = 0.1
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
    {"EMF5","EMF 5"},
    {"Writing","Ghost Writing"},
    {"UV","UV"},
    {"SLS","SLS/Anomaly"},
    {"GhostOrbs","Ghost Orb"},
    {"SpiritBox","Spirit Box"},
    {"Freezing","Freezing"},
    {"Salt","Disturbed Salt"},
    {"Water","Water"},
}

local evButtons = {}
local yPos = 4
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton", moreScroll)
    btn.Size = UDim2.new(1,-8,0,28)
    btn.Position = UDim2.new(0,4,0,yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50,20,80)
    btn.BackgroundTransparency = 0.1
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.ZIndex = 4
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,6)

    btn.MouseButton1Click:Connect(function()
        local cur = evidenceState[key] or false
        evidenceState[key] = not cur
        btn.Text = label .. ": " .. (evidenceState[key] and "YES" or "NO")
        btn.BackgroundColor3 = evidenceState[key] and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    end)

    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 32
end

local GuessLbl = Instance.new("TextLabel", moreScroll)
GuessLbl.Size = UDim2.new(1,-8,0,200)
GuessLbl.Position = UDim2.new(0,4,0,yPos)
GuessLbl.BackgroundTransparency = 1
GuessLbl.TextColor3 = Color3.fromRGB(255,180,230)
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

-- ==================== STATE ====================
local espOn, ghostOn, nvOn, roomOn, orbOn, huntOn = false, false, false, false, false, false
local evidenceOn = false
local tracked, EvGui = {}, nil
local roomTrackedKey = nil
local huntActive, huntStart, lastHuntCheck, lastSeenHunt = false, 0, 0, 0
local lastHuntSanity = 100
local huntTimes = {}
local objectThrowCount = 0
local lastObjectCheck = 0

-- ==================== ESP ====================
local function addESP(part,label,kind,fullModel)
    local key = fullModel or part
    if tracked[key] or not part:IsDescendantOf(workspace) then return end
    pcall(function()
        local hl = Instance.new("Highlight")
        hl.Name = "TarotESP_HL"
        hl.Adornee = fullModel or part
        if kind=="ghost" then hl.FillColor=Color3.fromRGB(255,0,0) hl.OutlineColor=Color3.fromRGB(255,60,60)
        elseif kind=="room" then hl.FillColor=Color3.fromRGB(0,200,255) hl.OutlineColor=Color3.fromRGB(150,240,255)
        elseif kind=="orb" then hl.FillColor=Color3.fromRGB(0,255,150) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="emf" then hl.FillColor=Color3.fromRGB(255,200,0) hl.OutlineColor=Color3.new(1,1,1)
        else hl.FillColor=Color3.fromRGB(255,30,80) hl.OutlineColor=Color3.fromRGB(200,60,255) end
        hl.FillTransparency = 0.55
        hl.Parent = part
        local bb = Instance.new("BillboardGui")
        bb.Name = "TarotESP_BB"
        bb.Adornee = part
        bb.Size = UDim2.new(0,200,0,32)
        bb.StudsOffset = Vector3.new(0,2.5,0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local t = Instance.new("TextLabel", bb)
        t.Name = "TarotLabel"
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
            if isTarotOwned(v) then continue end
            if CURSED[v.Name] and not blacklisted(v.Name) then
                local p = getPart(v)
                if p then addESP(p, v.Name, "cursed", v) end
            end
        end
    end
    if ghostOn then
        for _,v in ipairs(workspace:GetDescendants()) do
            if isTarotOwned(v) then continue end
            if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
                local p = getPart(v)
                if p then addESP(p, v.Name, "ghost", v) end
            end
        end
    end
end

local function scanOrbs()
    if not orbOn then return end
    for _,v in ipairs(workspace:GetDescendants()) do
        if isTarotOwned(v) then continue end
        local nl = v.Name:lower()
        if nl == "ghostorb" or nl == "ghost orb" then
            local p = getPart(v)
            if p then addESP(p,"ORB DETECTED","orb") end
        end
    end
end

-- ==================== EVIDENCE UI ====================
local function syncMoreButtons()
    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label .. ": " .. (on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35,140,100) or Color3.fromRGB(50,20,80)
    end
end

local function updateEvidencePanel()
    if not evidenceOn or not EvGui then return end
    local f = EvGui:FindFirstChild("Panel")
    if not f then return end
    local safeTemp = (coldestRoomTemp and coldestRoomTemp < 100) and coldestRoomTemp or 0
    local texts = {
        "Freezing: " .. (evidenceState.Freezing and "YES" or "NO") .. string.format(" (%.1f C)", safeTemp),
        "EMF 5: " .. (evidenceState.EMF5 and "YES" or "NO") .. " | " .. emfPartName,
        "Writing: " .. (evidenceState.Writing and "YES" or "NO"),
        "SLS: " .. (evidenceState.SLS and "YES" or "NO"),
        "UV: " .. (evidenceState.UV and "YES" or "NO"),
        "Orbs: " .. (evidenceState.GhostOrbs and "YES" or "NO"),
        "Spirit: " .. (evidenceState.SpiritBox and "YES" or "NO"),
    }
    for i, txt in ipairs(texts) do
        local l = f:FindFirstChild("Line"..i)
        if l then l.Text = txt end
    end
end

-- ==================== AI GUESSER ====================
local function updateSmartHelper()
    local confirmed = {}
    for k, v in pairs(evidenceState) do
        if v then table.insert(confirmed, k) end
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
            if isOn then
                local found = false
                for _, gev in ipairs(ghostEvidences) do
                    if gev == ev then found = true break end
                end
                if not found then mismatchCount = mismatchCount + 1 end
            end
        end
        local behaviorBonus = 0
        if ghostName == "Demon" and lastHuntSanity >= 85 then behaviorBonus = behaviorBonus + 30 end
        if ghostName == "Demon" and #huntTimes >= 3 then behaviorBonus = behaviorBonus + 25 end
        if ghostName == "Poltergeist" and objectThrowCount >= 2 then behaviorBonus = behaviorBonus + 20 end
        if ghostName == "Wraith" and evidenceState.Salt then behaviorBonus = behaviorBonus - 15 end
        if ghostName == "Shade" and #huntTimes == 0 and lastHuntSanity < 50 then behaviorBonus = behaviorBonus + 10 end

        table.insert(scores, {
            name=ghostName, match=matchCount, mismatch=mismatchCount,
            total=#ghostEvidences, bonus=behaviorBonus
        })
    end

    table.sort(scores, function(a,b)
        local sa = a.match * 10 + a.bonus - a.mismatch * 8
        local sb = b.match * 10 + b.bonus - b.mismatch * 8
        return sa > sb
    end)

    local topMatches = {}
    for i=1,math.min(5,#scores) do
        if scores[i].match >= 1 or scores[i].bonus > 0 then
            table.insert(topMatches, scores[i].name .. " (" .. scores[i].match .. "/" .. scores[i].total .. ")")
        end
    end

    local text = "Confirmed: " .. (#confirmed > 0 and table.concat(confirmed, ", ") or "None") .. "\n"
    text = text .. "EMF Part: " .. emfPartName .. "\n"
    text = text .. "Last Hunt Sanity: " .. string.format("%.0f%%", lastHuntSanity) .. "\n"
    text = text .. "Possible: " .. (#topMatches > 0 and table.concat(topMatches, ", ") or "None yet") .. "\n"
    text = text .. "Hunts (5min): " .. #huntTimes .. " | Throws: " .. objectThrowCount .. "\n"
    text = text .. "You decide the final ghost."
    GuessLbl.Text = text
end

-- ==================== BUTTONS ====================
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
        huntActive = false
    else
        Banner.Visible = true
        TimerLbl.Visible = false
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
    roomLocked = false
    lockedRoomTemp = 100
    if roomOn then
        local t,n = updateColdestRoom()
        if n ~= "N/A" then
            local p = getPart(workspace:FindFirstChild(n, true))
            if p then
                addESP(p, string.format("%s | %.1f C", n, t), "room")
                roomTrackedKey = p
            end
        end
    end
end)
OrbBtn.MouseButton1Click:Connect(function()
    orbOn = not orbOn
    OrbBtn.Text = orbOn and "Ghost Orb ESP: ON" or "Ghost Orb ESP: OFF"
    OrbBtn.BackgroundColor3 = orbOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(45,20,75)
    if orbOn then scanOrbs() end
end)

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
        updateEvidencePanel()
    else
        if EvGui then EvGui:Destroy() EvGui = nil end
    end
end)

-- ==================== MAIN LOOP ====================
RunService.Heartbeat:Connect(function()
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h and h.WalkSpeed ~= curSpeed then h.WalkSpeed = curSpeed end

    if huntOn then
        if tick()-lastHuntCheck > 0.5 then
            lastHuntCheck = tick()
            local soundHunt = false
            for _,v in ipairs(game:GetDescendants()) do
                if isTarotOwned(v) then continue end
                if v:IsA("Sound") and v.IsPlaying then
                    local nl = v.Name:lower()
                    if nl:find("dub",1,true) or nl:find("heart",1,true) or nl:find("hunt",1,true) then
                        soundHunt = true break
                    end
                end
            end
            local activeGhost = false
            local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
            for _,v in ipairs(workspace:GetDescendants()) do
                if isTarotOwned(v) then continue end
                if (v:IsA("Model") or v:IsA("BasePart")) and isGhost(v.Name) and not blacklisted(v.Name) then
                    local p = getPart(v)
                    if p and myPos then
                        local dist = (p.Position - myPos).Magnitude
                        local vel = p.AssemblyLinearVelocity.Magnitude
                        if dist < 45 or (dist < 70 and vel > 6) then activeGhost = true break end
                    end
                end
            end
            if soundHunt or activeGhost then
                lastSeenHunt = tick()
                if not huntActive then
                    huntActive = true
                    huntStart = tick()
                    lastHuntSanity = getAverageSanity()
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

    if tick()-lastObjectCheck > 1 then
        lastObjectCheck = tick()
        local thrownCount = 0
        for _,v in ipairs(workspace:GetDescendants()) do
            if isTarotOwned(v) then continue end
            if v:IsA("BasePart") and v.AssemblyLinearVelocity.Magnitude > 15 then
                local nl = v.Name:lower()
                if not nl:find("ghost") and not nl:find("player") then
                    thrownCount = thrownCount + 1
                end
            end
        end
        if thrownCount >= 3 then
            objectThrowCount = objectThrowCount + 1
        end
    end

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
        local journal = readJournalEvidence()
        for k,v in pairs(journal) do
            if v then det[k] = true end
        end

        if det.EMF5 then evidenceState.EMF5 = true end
        if det.Writing then evidenceState.Writing = true end
        if det.UV then evidenceState.UV = true end
        if det.SLS then evidenceState.SLS = true end
        if det.GhostOrbs then evidenceState.GhostOrbs = true end
        if det.SpiritBox then evidenceState.SpiritBox = true end
        if det.Salt then evidenceState.Salt = true end

        local temp, room = updateColdestRoom()
        if temp and temp <= 0.5 then evidenceState.Freezing = true end

        syncMoreButtons()
        updateEvidencePanel()
        updateSmartHelper()
    end

    if (espOn or ghostOn) and tick()%0.5 < 0.05 then
        scanESP()
        for key, d in pairs(tracked) do
            if d.part and d.part.Parent then
                if d.label and isGhost(d.part.Name) then
                    local myPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position
                    if myPos then
                        local dist = (d.part.Position - myPos).Magnitude
                        local vel = d.part.AssemblyLinearVelocity.Magnitude
                        d.label.Text = string.format("%s | %d studs | Spd:%d", d.part.Name, dist, vel)
                    end
                end
            end
        end
    end

    if orbOn and tick()%2 < 0.05 then scanOrbs() end
    if roomOn and tick()%1 < 0.05 then
        local t,n = updateColdestRoom()
        if n ~= "N/A" and roomTrackedKey then
            if tracked[roomTrackedKey] and tracked[roomTrackedKey].label then
                tracked[roomTrackedKey].label.Text = string.format("%s | %.1f C", n, t)
            end
        end
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    for _,d in pairs(tracked) do
        pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end)
    end
    BG:Destroy()
    if EvGui then EvGui:Destroy() end
    Gui:Destroy()
end)
