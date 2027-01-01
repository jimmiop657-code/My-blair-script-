print("TAROT UI v59.3 (LAG-FREE + FIXED) Loading...")

-- ==========================================
-- 0. CLEANUP + SAFE GLOBALS
-- ==========================================
local function now()
    if tick then local ok,t = pcall(tick) if ok then return t end end
    if os and os.clock then return os.clock() end
    return 0
end
local tWait = (task and task.wait) or wait
local tSpawn = (task and task.spawn) or spawn

local oldDetected = false
for _, n in ipairs({"TarotHubUI","TarotHubLoader","TarotHuntBanner","TarotEvidence","TarotSanityPanel","TarotUnkPanel","TarotDiag"}) do
    local ok, gui = pcall(function() return game.CoreGui:FindFirstChild(n) end)
    if ok and gui then oldDetected = true; pcall(function() gui:Destroy() end) end
end
for _, o in ipairs(workspace:GetChildren()) do
    if o.Name == "TarotInvisibleWall" then pcall(function() o:Destroy() end) end
end
if oldDetected then warn("[TAROT] Old version cleaned. REJOIN if lag persists.") end
print("[TAROT] 0. Cleanup done")

-- ==========================================
-- 1. SERVICES + DATA
-- ==========================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
print("[TAROT] 1. Services loaded")

local GHOST_DATA = {
    ["Banshee"]={"Freezing","SLS","GhostOrbs"},["Demon"]={"Freezing","Writing","SpiritBox"},
    ["Faejkur"]={"Freezing","Writing","EMF5"},["Harrow"]={"Writing","GhostOrbs","SLS"},
    ["Lament"]={"EMF5","GhostOrbs","SpiritBox"},["Mare"]={"Freezing","SpiritBox","SLS"},
    ["Nook"]={"Freezing","GhostOrbs","EMF5"},["Poltergeist"]={"UV","GhostOrbs","SpiritBox"},
    ["Revenant"]={"EMF5","Writing","UV"},["Shade"]={"EMF5","Writing","SLS"},
    ["Spirit"]={"Writing","UV","SpiritBox"},["Strigoi"]={"UV","GhostOrbs","Water"},
    ["Vuult"]={"EMF5","GhostOrbs","SLS"},["Wraith"]={"Freezing","GhostOrbs","SLS"},
    ["Yama"]={"Writing","SpiritBox","SLS"},["Yurei"]={"Freezing","UV","SpiritBox"},
    ["ZoZo"]={"EMF5","UV","SpiritBox"},["Jiangshi"]={"Freezing","UV","SLS"},
    ["Phantom"]={"UV","GhostOrbs","SLS"},["Oni"]={"Writing","UV","SLS"},
    ["Krasue"]={"Freezing","UV","EMF5"},["New Ghost"]={"Writing","UV","Freezing"},
}
local GHOST_TRAITS = {
    ["Banshee"]="Targets one player / sings / freezing",["Demon"]="Aggressive hunts / early hunt",
    ["Faejkur"]="Fast hunt / EMF burst / cold",["Harrow"]="Teleports / SLS shifts / orbs",
    ["Lament"]="Orb heavy / spirit box response",["Mare"]="Turns off lights / darkness / cold",
    ["Nook"]="Corner lurker / cold room / orbs",["Poltergeist"]="Throws multiple objects at once",
    ["Revenant"]="Very fast during hunt, slow otherwise",["Shade"]="Shy / avoids players / calm room",
    ["Spirit"]="Standard / responds to spirit box",["Strigoi"]="Water / UV / aggressive",
    ["Vuult"]="Orb & SLS anomaly / EMF",["Wraith"]="Flies / teleports / no footsteps",
    ["Yama"]="Light flickers / SLS / spirit box",["Yurei"]="High sanity drain / freezing / UV",
    ["ZoZo"]="Spirit box signs / EMF / UV",["Jiangshi"]="Slow stalker / cold room / UV",
    ["Phantom"]="Sanity drain / slow invisibility",["Oni"]="Active / throws props / visible hunts",
    ["Krasue"]="Floating / cold / EMF activity",["New Ghost"]="New Blair entity (Writing / UV / Freezing)",
}
local BLAIR_GHOST_MODELS = {
    "banshee","demon","faejkur","harrow","lament","mare","nook","poltergeist","revenant","shade",
    "spirit","strigoi","vuult","wraith","yama","yurei","zozo","jiangshi","phantom","oni","krasue",
    "harbinger","clown","dreamlurker","martyr","cryptic","smiley","harold","ikiryo","hunchback",
    "gunch","scarecrow","skull trooper","headless","evil santa","krampus","huntress","newghost",
    "new ghost","new_ghost"
}
local CURSED_MAP = {
    booboo="Boo Boo Doll",booboodoll="Boo Boo Doll",booboo_doll="Boo Boo Doll",
    fusebox="Fuse Box",fuse_box="Fuse Box",generator="Generator",breaker="Breaker",
    spiritboard="Spirit Board",spirit_board="Spirit Board",ouijaboard="Spirit Board",ouija="Spirit Board",
    tarotcard="Tarot Card",tarotcards="Tarot Card",tarot_card="Tarot Card",tarotdeck="Tarot Card",
    summoningcircle="Summoning Circle",summoning_circle="Summoning Circle",altar="Summoning Circle",
    musicbox="Music Box",music_box="Music Box"
}
print("[TAROT] 2. Data loaded")

-- ==========================================
-- 2. STATE
-- ==========================================
local evidenceState={EMF5=false,Freezing=false,Writing=false,UV=false,GhostOrbs=false,SpiritBox=false,SLS=false,Water=false,Salt=false}
local manualEv={}
local emfPartName,slsPartName="N/A","N/A"
local playerSanity,simulatedSanity="100%",100
local flickerCount,objectThrowCount,huntCount,emfPeakCount=0,0,0,0
local singingDetected,revenantHint=false,false
local spiritBoxLatched=false
local espOn,ghostOn,roomOn,orbOn,huntOn=false,false,false,false,false
local fullbrightOn,smoothCamOn,genEspOn,slsEspOn,emfEspOn=false,false,false,false,true
local writingEspOn=false
local infiniteStaminaOn,doubleStaminaOn,freePassOn=false,false,false
local evidenceOn=false
local curSpeed=16
local huntStart,huntActive,lastSeenHunt=0,false,0
local coldestRoomName,coldestRoomTemp,thermoTemp="N/A",10,nil
local roomLocked,lockedRoomTemp,lockedRoomName,lockedRoomPart=false,10,"",nil
local lockedRoomPos=nil
local roomTrackedKey=nil
local platformY,triggerDistance,wallSize=10,45,60
local unkillableEnabled,aiAutoTrigger=false,true
local autoLifted,isPlatformLifted=false,false
local savedGroundCFrame,wallPart,wallHighlight,wallBillboard,wallTopY,wallCenterXZ=nil,nil,nil,nil,nil,nil
local camIndex=0
local tracked={}
local EvGui,UnkGui=nil,nil
local cachedGhosts,cachedOrbs,cachedGenerators,cachedCursed,cachedSLS,cachedWritingBooks,cachedEMFParts={},{},{},{},{},{},{}
local lastObjectPositions={}
local needScan = true
local SCAN_INTERVAL = 7  -- seconds (your 5-10s range)

local updateColdestRoom,clearRoomESP,applyCoolestRoomESP,syncESP,openEvidencePanel,clearESPByKind

-- ==========================================
-- 3. CACHE UTILITIES
-- ==========================================
local nameCache = setmetatable({}, {__mode="k"})
local function lname(obj)
    local c = nameCache[obj]
    if not c then
        local ok, n = pcall(function() return obj.Name end)
        c = string.lower(tostring(ok and n or "?"))
        nameCache[obj] = c
    end
    return c
end

local descendantCache = {}
local descendantSet = {}
local function rebuildDescendantCache()
    local ok, list = pcall(function() return workspace:GetDescendants() end)
    if not ok or not list then return end
    descendantCache = list
    descendantSet = {}
    for i=1,#list do descendantSet[list[i]]=true end
end
pcall(rebuildDescendantCache)

pcall(function()
    workspace.DescendantAdded:Connect(function(d)
        if not descendantSet[d] then descendantSet[d]=true; table.insert(descendantCache, d) end
    end)
    workspace.DescendantRemoving:Connect(function(d)
        if descendantSet[d] then descendantSet[d]=nil end
    end)
end)

-- Rebuild every 15s instead of 5s
tSpawn(function()
    while true do
        tWait(15)
        pcall(rebuildDescendantCache)
    end
end)
print("[TAROT] 3. Cache ready")

local function normalizeName(n) return string.lower(tostring(n)):gsub("[_%-%s]","") end

local function isInsideTool(v)
    local p = v
    while p and p ~= workspace do
        if p:IsA("Tool") then return true end
        p = p.Parent
    end
    return false
end

local function isPlayerOrTarot(obj)
    if not obj then return false end
    if player.Character and (obj==player.Character or obj:IsDescendantOf(player.Character)) then return true end
    if obj:IsDescendantOf(game.CoreGui) then return true end
    return false
end

local function getPart(v)
    if not v then return nil end
    if v:IsA("BasePart") then
        if v.Position.Magnitude > 0 then return v end
    elseif v:IsA("Model") then
        local p = v.PrimaryPart or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart",true)
        if p and p.Position.Magnitude > 0 then return p end
    end
    return nil
end

local OUTSIDE_BLACKLIST = {
    "r15","r6","rig","dummy","npc","character","player","van","vehicle","car","truck","bus",
    "tree","pine","bush","grass","leaf","leaves","plant","branch","trunk","fence","gate",
    "porch","yard","garden","snow","snowman","snowball","sky","cloud","sun","moon","star",
    "truss","scaffold","gift","present","christmas","sleigh","reindeer","santa","lobby",
    "outside","exterior","border","boundary","baseplate","terrain","monitor","tarotinvisiblewall"
}

local function hasBlacklistedName(obj, skipSelf)
    local p = skipSelf and obj.Parent or obj
    while p and p ~= workspace do
        local nl = lname(p)
        for i=1,#OUTSIDE_BLACKLIST do
            local bad = OUTSIDE_BLACKLIST[i]
            if nl==bad or nl:find(bad,1,true) then return true end
        end
        p = p.Parent
    end
    return false
end

local roofCache = {}
local function hasRoofAbove(pos)
    local key = math.floor(pos.X/8).."_"..math.floor(pos.Z/8)
    local cached = roofCache[key]
    if cached ~= nil then return cached end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {}
    if player.Character then table.insert(ex, player.Character) end
    if wallPart then table.insert(ex, wallPart) end
    params.FilterDescendantsInstances = ex
    local okR, ray = pcall(function() return workspace:Raycast(pos+Vector3.new(0,3,0), Vector3.new(0,60,0), params) end)
    local result = false
    if okR and ray and ray.Instance then
        local rn = lname(ray.Instance)
        if not (rn:find("truss",1,true) or rn:find("sky",1,true) or rn:find("cloud",1,true) or
                rn:find("tree",1,true) or rn:find("leaf",1,true) or rn:find("branch",1,true) or
                rn:find("fence",1,true) or rn:find("wire",1,true) or rn:find("rope",1,true) or
                rn:find("snow",1,true)) then
            result = true
        end
    end
    roofCache[key] = result
    return result
end

tSpawn(function()
    while true do
        tWait(15)
        roofCache = {}
    end
end)

local function isInsideHouse(obj, part)
    if not obj or not part then return false end
    if isPlayerOrTarot(obj) or isInsideTool(obj) then return false end
    if hasBlacklistedName(obj) then return false end
    local pos = part.Position
    if pos.Y < -10 or pos.Y > 250 then return false end
    local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if myHrp and (pos - myHrp.Position).Magnitude > 350 then return false end
    local p = obj
    local hasHouseAncestor = false
    while p and p ~= workspace do
        local pn = lname(p)
        if pn:find("house",1,true) or pn:find("interior",1,true) or pn:find("building",1,true) or pn:find("room",1,true) then
            hasHouseAncestor = true
            break
        end
        p = p.Parent
    end
    if hasRoofAbove(pos) then return true end
    if hasHouseAncestor and pos.Y > -5 then return true end
    return false
end

-- FIXED: ghost detection - exact name match skips ancestor blacklist
local function isGhostModelStrict(v)
    if not v then return false end
    if isPlayerOrTarot(v) or isInsideTool(v) then return false end
    if not (v:IsA("Model") or v:IsA("BasePart")) then return false end
    local nl = lname(v)
    local norm = normalizeName(v.Name)

    -- EXACT ghost name match - bypass ancestor blacklist (ghosts might be under folders like "NPCs" or "Characters")
    for i=1,#BLAIR_GHOST_MODELS do
        local gn = BLAIR_GHOST_MODELS[i]
        if nl == gn or norm == gn then
            if gn=="spirit" and (nl:find("box",1,true) or nl:find("board",1,true) or nl:find("camera",1,true)) then
                return false
            end
            return v:IsA("Model") or (v:IsA("BasePart") and not (v.Parent and v.Parent:IsA("Model")))
        end
    end

    -- For non-exact matches, apply ancestor blacklist
    if hasBlacklistedName(v) then return false end

    if nl:find("monitor",1,true) or nl:find("snowman",1,true) or nl:find("camera",1,true)
       or nl:find("writing",1,true) or nl:find("book",1,true) or nl:find("door",1,true)
       or nl:find("table",1,true) or nl:find("chair",1,true) or nl:find("prop",1,true)
       or nl:find("item",1,true) or nl:find("boo",1,true) or nl:find("doll",1,true)
       or nl:find("music",1,true) or nl:find("tarot",1,true) or nl:find("board",1,true)
       or nl:find("anomaly",1,true) or nl:find("sls",1,true) or nl:find("orb",1,true)
       or nl:find("salt",1,true) or nl:find("generator",1,true) or nl:find("breaker",1,true)
       or nl:find("fuse",1,true) or nl:find("circle",1,true) or nl:find("altar",1,true)
       or nl:find("hunting",1,true) or nl:find("barrier",1,true) or nl:find("node",1,true)
       or nl:find("mesh",1,true) or nl:find("porcelain",1,true) or nl:find("trigger",1,true)
       or nl:find("sensor",1,true) then
        return false
    end

    if nl=="ghost" or nl=="ghostmodel" or nl=="ghostentity" or nl=="blairghost" then return v:IsA("Model") end
    if nl:find("newghost",1,true) or nl:find("new ghost",1,true) or nl:find("new_ghost",1,true) then return v:IsA("Model") end

    for i=1,#BLAIR_GHOST_MODELS do
        local gn = BLAIR_GHOST_MODELS[i]
        if nl:find(gn,1,true) then
            return v:IsA("Model") or (v:IsA("BasePart") and not (v.Parent and v.Parent:IsA("Model")))
        end
    end

    if v:IsA("Model") then
        local okT, tags = pcall(function() return CollectionService:GetTags(v) end)
        if okT and tags then
            for i=1,#tags do
                local tl = string.lower(tostring(tags[i]))
                if tl:find("ghost",1,true) or tl:find("entity",1,true) then return true end
            end
        end
        local okA, attrs = pcall(function() return v:GetAttributes() end)
        if okA and attrs then
            for k, a in pairs(attrs) do
                local kl = string.lower(tostring(k))
                if kl:find("ghost",1,true) or kl:find("entity",1,true) or kl:find("ghosttype",1,true) then
                    if type(a)=="string" and #a>0 then return true end
                    if a==true then return true end
                end
            end
        end
    end
    return false
end

local function matchGhostString(s)
    if not s then return nil end
    local sl = string.lower(tostring(s))
    if sl:find("newghost",1,true) or sl:find("new ghost",1,true) or sl:find("new_ghost",1,true) then return "New Ghost" end
    for i=1,#BLAIR_GHOST_MODELS do
        local gn = BLAIR_GHOST_MODELS[i]
        if gn=="spirit" or gn=="oni" or gn=="mare" or gn=="nook" or gn=="shade" then
            if sl==gn or normalizeName(sl)==gn then
                if gn=="spirit" and (sl:find("box",1,true) or sl:find("board",1,true)) then return nil end
                return gn:sub(1,1):upper()..gn:sub(2)
            end
        else
            if sl==gn or sl:find(gn,1,true) then return gn:sub(1,1):upper()..gn:sub(2) end
        end
    end
    return nil
end

local function getActualGhostName(model)
    if not model then return "Ghost" end
    local raw = tostring(model.Name)
    local nl = lname(model)
    local m = matchGhostString(raw)
    if m and nl~="ghost" and nl~="ghostmodel" then return m end
    if model:IsA("Model") then
        local okA, attrs = pcall(function() return model:GetAttributes() end)
        if okA and attrs then
            for k, a in pairs(attrs) do
                local kl = string.lower(tostring(k))
                if kl:find("ghost",1,true) or kl:find("type",1,true) or kl:find("entity",1,true)
                   or kl:find("identity",1,true) or kl:find("name",1,true) then
                    local mm = matchGhostString(a)
                    if mm then return mm end
                end
            end
        end
        local okT, tags = pcall(function() return CollectionService:GetTags(model) end)
        if okT and tags then
            for i=1,#tags do local mm = matchGhostString(tags[i]) if mm then return mm end end
        end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("StringValue") or d:IsA("ObjectValue") then
            local mm = matchGhostString(d.Value) or matchGhostString(d.Name)
            if mm then return mm end
        elseif d:IsA("TextLabel") or d:IsA("TextButton") then
            if d.Visible then
                local mm = matchGhostString(d.Text) or matchGhostString(d.Name)
                if mm then return mm end
            end
        elseif d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("MeshPart") then
            local mm = matchGhostString(d.Name)
            if mm then return mm end
        end
    end
    if nl=="ghost" or nl=="ghostmodel" or nl=="ghostentity" or nl=="blairghost" then return "Ghost" end
    return raw~="" and raw or "Ghost"
end
print("[TAROT] 4. Helpers ready")

-- ==========================================
-- 4. LOADER
-- ==========================================
local L = Instance.new("ScreenGui", game.CoreGui)
L.Name = "TarotHubLoader"
L.ResetOnSpawn = false
L.DisplayOrder = 200
local LF = Instance.new("Frame",L)
LF.Size = UDim2.new(0,300,0,92)
LF.Position = UDim2.new(0.5,-150,0.5,-46)
LF.BackgroundColor3 = Color3.fromRGB(14,7,22)
Instance.new("UICorner",LF).CornerRadius = UDim.new(0,14)
local LSt = Instance.new("UIStroke",LF)
LSt.Color = Color3.fromRGB(215,55,145)
LSt.Thickness = 2
local LTitle = Instance.new("TextLabel",LF)
LTitle.Size = UDim2.new(1,0,0,26)
LTitle.Position = UDim2.new(0,0,0,8)
LTitle.BackgroundTransparency = 1
LTitle.TextColor3 = Color3.fromRGB(255,190,235)
LTitle.Text = "TAROT UI v59.3"
LTitle.Font = Enum.Font.GothamBold
LTitle.TextSize = 16
local LSub = Instance.new("TextLabel",LF)
LSub.Size = UDim2.new(1,-20,0,16)
LSub.Position = UDim2.new(0,10,0,33)
LSub.BackgroundTransparency = 1
LSub.TextColor3 = Color3.fromRGB(165,140,195)
LSub.Text = "Loading... 0%"
LSub.Font = Enum.Font.Gotham
LSub.TextSize = 10
local LBg = Instance.new("Frame",LF)
LBg.Size = UDim2.new(0,250,0,10)
LBg.Position = UDim2.new(0.5,-125,0,62)
LBg.BackgroundColor3 = Color3.fromRGB(42,20,64)
Instance.new("UICorner",LBg).CornerRadius = UDim.new(1,0)
local LFill = Instance.new("Frame",LBg)
LFill.Size = UDim2.new(0,0,1,0)
LFill.BackgroundColor3 = Color3.fromRGB(235,60,145)
Instance.new("UICorner",LFill).CornerRadius = UDim.new(1,0)
pcall(function() TweenService:Create(LFill,TweenInfo.new(9.5,Enum.EasingStyle.Linear),{Size=UDim2.new(1,0,1,0)}):Play() end)
tSpawn(function()
    local steps = {"Connecting...","Caching...","Evidence...","Ghosts...","Finalizing..."}
    for i, s in ipairs(steps) do
        LSub.Text = string.format("%s (%d%%)",s,math.floor((i/#steps)*95))
        tWait(1.9)
    end
end)
tSpawn(function() tWait(9.7) LSub.Text = "Ready! 100%" tWait(0.3) pcall(function() L:Destroy() end) end)
print("[TAROT] 5. Loader shown")

-- ==========================================
-- 5. HUNT BANNER
-- ==========================================
local BG = Instance.new("ScreenGui", game.CoreGui)
BG.Name = "TarotHuntBanner"
BG.ResetOnSpawn = false
local Banner = Instance.new("Frame",BG)
Banner.Size = UDim2.new(0,280,0,34)
Banner.Position = UDim2.new(0.5,-140,0,8)
Banner.BackgroundColor3 = Color3.fromRGB(28,18,38)
Banner.BackgroundTransparency = 0.08
Banner.Visible = false
Instance.new("UICorner",Banner).CornerRadius = UDim.new(0,8)
local BStroke = Instance.new("UIStroke",Banner)
BStroke.Color = Color3.fromRGB(220,50,90)
BStroke.Thickness = 2
local BText = Instance.new("TextLabel",Banner)
BText.Size = UDim2.new(1,0,1,0)
BText.BackgroundTransparency = 1
BText.TextColor3 = Color3.fromRGB(230,220,240)
BText.Text = "No Hunt Detected"
BText.Font = Enum.Font.GothamBold
BText.TextSize = 12
local TimerLbl = Instance.new("TextLabel",BG)
TimerLbl.Size = UDim2.new(0,200,0,18)
TimerLbl.Position = UDim2.new(0.5,-100,0,43)
TimerLbl.BackgroundTransparency = 1
TimerLbl.TextColor3 = Color3.fromRGB(255,100,130)
TimerLbl.Font = Enum.Font.GothamBold
TimerLbl.TextSize = 12
TimerLbl.Visible = false
print("[TAROT] 6. Banner created")

-- ==========================================
-- 6. MAIN UI
-- ==========================================
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 20
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Toggle = Instance.new("TextButton",Gui)
Toggle.Size = UDim2.new(0,44,0,44)
Toggle.Position = UDim2.new(0,20,0,80)
Toggle.BackgroundColor3 = Color3.fromRGB(24,12,38)
Toggle.TextColor3 = Color3.fromRGB(245,90,165)
Toggle.Text = "T"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 21
Toggle.Visible = false
Toggle.ZIndex = 100
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)
local TStroke = Instance.new("UIStroke",Toggle)
TStroke.Color = Color3.fromRGB(205,55,140)
TStroke.Thickness = 2

local MAIN_DEFAULT_POS = UDim2.new(0.5,-196,0.5,-148)
local Main = Instance.new("Frame",Gui)
Main.Size = UDim2.new(0,392,0,296)
Main.Position = MAIN_DEFAULT_POS
Main.BackgroundColor3 = Color3.fromRGB(14,8,22)
Main.BackgroundTransparency = 0.02
Main.Active = false
Main.Visible = false
Main.ZIndex = 10
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,12)
local MainStroke = Instance.new("UIStroke",Main)
MainStroke.Color = Color3.fromRGB(190,50,130)
MainStroke.Thickness = 1.8

local Header = Instance.new("Frame",Main)
Header.Size = UDim2.new(1,0,0,38)
Header.BackgroundColor3 = Color3.fromRGB(20,10,32)
Header.ZIndex = 11
Instance.new("UICorner",Header).CornerRadius = UDim.new(0,12)

local Title = Instance.new("TextLabel",Header)
Title.Size = UDim2.new(0,185,1,0)
Title.Position = UDim2.new(0,10,0,0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(248,238,255)
Title.Text = "TAROT UI  v59.3"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 12

local MinBtn = Instance.new("TextButton",Header)
MinBtn.Size = UDim2.new(0,26,0,26)
MinBtn.Position = UDim2.new(1,-58,0,6)
MinBtn.BackgroundColor3 = Color3.fromRGB(34,18,50)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(225,205,245)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.ZIndex = 15
Instance.new("UICorner",MinBtn).CornerRadius = UDim.new(0,6)

local CloseBtn = Instance.new("TextButton",Header)
CloseBtn.Size = UDim2.new(0,26,0,26)
CloseBtn.Position = UDim2.new(1,-28,0,6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60,18,36)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255,110,140)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 15
Instance.new("UICorner",CloseBtn).CornerRadius = UDim.new(0,6)

local HeaderLine = Instance.new("Frame",Main)
HeaderLine.Size = UDim2.new(1,0,0,1)
HeaderLine.Position = UDim2.new(0,0,0,38)
HeaderLine.BackgroundColor3 = Color3.fromRGB(65,28,88)
HeaderLine.BorderSizePixel = 0
HeaderLine.ZIndex = 11

local Sidebar = Instance.new("Frame",Main)
Sidebar.Size = UDim2.new(0,50,1,-39)
Sidebar.Position = UDim2.new(0,0,0,39)
Sidebar.BackgroundColor3 = Color3.fromRGB(18,9,28)
Sidebar.ZIndex = 15
Instance.new("UICorner",Sidebar).CornerRadius = UDim.new(0,10)

local SideLine = Instance.new("Frame",Main)
SideLine.Size = UDim2.new(0,1,1,-39)
SideLine.Position = UDim2.new(0,50,0,39)
SideLine.BackgroundColor3 = Color3.fromRGB(55,25,78)
SideLine.BorderSizePixel = 0
SideLine.ZIndex = 11

local Content = Instance.new("Frame",Main)
Content.Size = UDim2.new(1,-58,1,-46)
Content.Position = UDim2.new(0,55,0,44)
Content.BackgroundTransparency = 1
Content.ClipsDescendants = true
Content.ZIndex = 12

local function makeSideBtn(icon,y)
    local b = Instance.new("TextButton",Sidebar)
    b.Size = UDim2.new(0,36,0,36)
    b.Position = UDim2.new(0,7,0,y)
    b.BackgroundColor3 = Color3.fromRGB(30,15,46)
    b.TextColor3 = Color3.fromRGB(220,190,245)
    b.Text = icon
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.ZIndex = 20
    b.Active = true
    b.AutoButtonColor = false
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    local ind = Instance.new("Frame",b)
    ind.Size = UDim2.new(0,3,0,20)
    ind.Position = UDim2.new(0,-4,0,8)
    ind.BackgroundColor3 = Color3.fromRGB(245,70,135)
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.ZIndex = 21
    return b,ind
end

local HomeTab,HomeInd = makeSideBtn("H",8)
local MainTab,MainInd = makeSideBtn("*",50)
local EspTab,EspInd = makeSideBtn("O",92)
local EvTab,EvInd = makeSideBtn("+",134)
local MoreTab,MoreInd = makeSideBtn("G",176)

local function makeScrollPage(canvasHeight)
    local p = Instance.new("ScrollingFrame",Content)
    p.Size = UDim2.new(1,0,1,0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Color3.fromRGB(190,60,140)
    p.CanvasSize = UDim2.new(0,0,0,canvasHeight or 480)
    p.AutomaticCanvasSize = Enum.AutomaticSize.None
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.ScrollingEnabled = true
    p.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    p.Visible = false
    p.Active = true
    p.ZIndex = 13
    return p
end

local function makeSection(parent,titleText,y)
    local lbl = Instance.new("TextLabel",parent)
    lbl.Size = UDim2.new(1,-10,0,18)
    lbl.Position = UDim2.new(0,5,0,y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(155,125,180)
    lbl.Text = string.upper(titleText)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 14
    return y + 20
end

local function makeToggleRow(parent,text,y,callback,initialState)
    local row = Instance.new("TextButton",parent)
    row.Size = UDim2.new(1,-8,0,34)
    row.Position = UDim2.new(0,4,0,y)
    row.BackgroundColor3 = Color3.fromRGB(22,12,34)
    row.Text = ""
    row.Active = true
    row.AutoButtonColor = false
    row.ZIndex = 14
    Instance.new("UICorner",row).CornerRadius = UDim.new(0,8)
    local stroke = Instance.new("UIStroke",row)
    stroke.Color = Color3.fromRGB(48,26,70)
    stroke.Thickness = 1
    local txt = Instance.new("TextLabel",row)
    txt.Size = UDim2.new(1,-96,1,0)
    txt.Position = UDim2.new(0,10,0,0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(232,220,242)
    txt.Text = text
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 11
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.ZIndex = 15
    local statusLbl = Instance.new("TextLabel",row)
    statusLbl.Size = UDim2.new(0,38,1,0)
    statusLbl.Position = UDim2.new(1,-50,0,0)
    statusLbl.BackgroundTransparency = 1
    statusLbl.TextColor3 = Color3.fromRGB(155,130,180)
    statusLbl.Text = "OFF"
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextSize = 9
    statusLbl.TextXAlignment = Enum.TextXAlignment.Right
    statusLbl.ZIndex = 15
    local sw = Instance.new("Frame",row)
    sw.Size = UDim2.new(0,30,0,15)
    sw.Position = UDim2.new(1,-36,0,9.5)
    sw.BackgroundColor3 = Color3.fromRGB(42,24,62)
    sw.ZIndex = 15
    Instance.new("UICorner",sw).CornerRadius = UDim.new(1,0)
    local dot = Instance.new("Frame",sw)
    dot.Size = UDim2.new(0,11,0,11)
    dot.Position = UDim2.new(0,2,0,2)
    dot.BackgroundColor3 = Color3.fromRGB(140,115,165)
    dot.BorderSizePixel = 0
    dot.ZIndex = 16
    Instance.new("UICorner",dot).CornerRadius = UDim.new(1,0)
    local state = initialState or false
    local function render()
        if state then
            sw.BackgroundColor3 = Color3.fromRGB(195,45,125)
            dot.Position = UDim2.new(1,-13,0,2)
            dot.BackgroundColor3 = Color3.new(1,1,1)
            statusLbl.Text = "ON"
            statusLbl.TextColor3 = Color3.fromRGB(255,95,155)
        else
            sw.BackgroundColor3 = Color3.fromRGB(42,24,62)
            dot.Position = UDim2.new(0,2,0,2)
            dot.BackgroundColor3 = Color3.fromRGB(140,115,165)
            statusLbl.Text = "OFF"
            statusLbl.TextColor3 = Color3.fromRGB(150,125,175)
        end
    end
    render()
    row.MouseButton1Click:Connect(function()
        state = not state
        render()
        if callback then
            local ok, err = pcall(callback, state)
            if not ok then warn("[TAROT] Toggle error:", err) end
        end
    end)
    return row, y + 40
end

-- ==========================================
-- 7. WALL PLATFORM (unchanged - skipped for brevity, keeping full in final)
-- ==========================================
local function destroyWallPlatform()
    if wallBillboard then pcall(function() wallBillboard:Destroy() end); wallBillboard = nil end
    if wallHighlight then pcall(function() wallHighlight:Destroy() end); wallHighlight = nil end
    if wallPart then pcall(function() wallPart:Destroy() end); wallPart = nil end
end

local function updateWallVisuals()
    if not wallPart then return end
    local centerXZ = wallCenterXZ or Vector3.new(0,0,0)
    local thickness = 4
    wallPart.Size = Vector3.new(wallSize,thickness,wallSize)
    wallPart.Position = Vector3.new(centerXZ.X, wallTopY-thickness/2, centerXZ.Z)
    if wallBillboard then
        local lbl = wallBillboard:FindFirstChildWhichIsA("TextLabel")
        if lbl then lbl.Text = string.format("Unkillable Wall | %d studs",wallSize) end
    end
end

local function createWallPlatform(cf)
    destroyWallPlatform()
    wallTopY = cf.Position.Y + platformY
    wallCenterXZ = Vector3.new(cf.Position.X,0,cf.Position.Z)
    local thickness = 4
    local p = Instance.new("Part")
    p.Name = "TarotInvisibleWall"
    p.Size = Vector3.new(wallSize,thickness,wallSize)
    p.Position = Vector3.new(wallCenterXZ.X, wallTopY-thickness/2, wallCenterXZ.Z)
    p.Anchored = true
    p.CanCollide = true
    p.CanTouch = false
    p.Transparency = 1
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = workspace
    wallPart = p
    local hl = Instance.new("Highlight")
    hl.Adornee = p
    hl.FillColor = Color3.fromRGB(0,255,90)
    hl.OutlineColor = Color3.fromRGB(0,255,0)
    hl.FillTransparency = 0.72
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = p
    wallHighlight = hl
    local bb = Instance.new("BillboardGui")
    bb.Adornee = p
    bb.Size = UDim2.new(0,180,0,20)
    bb.StudsOffset = Vector3.new(0,thickness/2+1,0)
    bb.AlwaysOnTop = true
    bb.Parent = p
    local tl = Instance.new("TextLabel",bb)
    tl.Size = UDim2.new(1,0,1,0)
    tl.BackgroundTransparency = 1
    tl.TextColor3 = Color3.fromRGB(80,255,120)
    tl.TextStrokeTransparency = 0.3
    tl.Text = string.format("Unkillable Wall | %d studs",wallSize)
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 11
    wallBillboard = bb
end

local function liftPlatformInstant()
    if not unkillableEnabled then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not h then return end
    if not isPlatformLifted then
        savedGroundCFrame = hrp.CFrame
        isPlatformLifted = true
    end
    createWallPlatform(savedGroundCFrame)
    local targetPos = Vector3.new(savedGroundCFrame.Position.X, wallTopY+3.2, savedGroundCFrame.Position.Z)
    hrp.Anchored = false
    hrp.CFrame = CFrame.new(targetPos, targetPos + savedGroundCFrame.LookVector*5)
    hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
    h.PlatformStand = false
    pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
    h.BreakJointsOnDeath = false
    h.MaxHealth = 1000000000
    h.Health = 1000000000
    h.WalkSpeed = curSpeed
end

local function lowerPlatformInstant()
    destroyWallPlatform()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    isPlatformLifted = false
    autoLifted = false
    wallTopY = nil
    wallCenterXZ = nil
    if hrp then
        hrp.Anchored = false
        if savedGroundCFrame then hrp.CFrame = savedGroundCFrame end
        hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
    end
    if h then
        h.PlatformStand = false
        pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
        h.MaxHealth = 100
        h.Health = 100
    end
    savedGroundCFrame = nil
end

local function lowerPlatformSmooth()
    if not isPlatformLifted then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local h = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then lowerPlatformInstant(); return end
    autoLifted = false
    tSpawn(function()
        local startCF = hrp.CFrame
        local endCF = savedGroundCFrame or (startCF - Vector3.new(0,platformY,0))
        for i = 1, 12 do
            if not hrp or not hrp.Parent or autoLifted or not unkillableEnabled then break end
            hrp.CFrame = startCF:Lerp(endCF, i/12)
            if h then h.Health = h.MaxHealth end
            tWait(0.05)
        end
        if hrp and hrp.Parent and not autoLifted then lowerPlatformInstant() end
    end)
end

local function createUnkPanel()
    if UnkGui then UnkGui:Destroy() end
    UnkGui = Instance.new("ScreenGui", game.CoreGui)
    UnkGui.Name = "TarotUnkPanel"
    UnkGui.ResetOnSpawn = false
    UnkGui.DisplayOrder = 30
    local f = Instance.new("Frame",UnkGui)
    f.Name = "UnkFrame"
    f.Size = UDim2.new(0,224,0,182)
    f.Position = UDim2.new(1,-244,0.32,0)
    f.BackgroundColor3 = Color3.fromRGB(18,9,28)
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner",f).CornerRadius = UDim.new(0,10)
    local st = Instance.new("UIStroke",f)
    st.Color = Color3.fromRGB(190,50,130)
    st.Thickness = 1.5
    local hdr = Instance.new("Frame",f)
    hdr.Size = UDim2.new(1,0,0,24)
    hdr.BackgroundColor3 = Color3.fromRGB(26,13,42)
    Instance.new("UICorner",hdr).CornerRadius = UDim.new(0,10)
    local ht = Instance.new("TextLabel",hdr)
    ht.Size = UDim2.new(1,-28,1,0)
    ht.Position = UDim2.new(0,8,0,0)
    ht.BackgroundTransparency = 1
    ht.Text = "Unkillable Wall Settings"
    ht.TextColor3 = Color3.fromRGB(255,160,225)
    ht.Font = Enum.Font.GothamBold
    ht.TextSize = 11
    ht.TextXAlignment = Enum.TextXAlignment.Left
    local cl = Instance.new("TextButton",hdr)
    cl.Size = UDim2.new(0,20,0,20)
    cl.Position = UDim2.new(1,-22,0,2)
    cl.BackgroundColor3 = Color3.fromRGB(65,20,40)
    cl.Text = "X"
    cl.TextColor3 = Color3.new(1,1,1)
    cl.Font = Enum.Font.GothamBold
    cl.TextSize = 10
    cl.Active = true
    Instance.new("UICorner",cl).CornerRadius = UDim.new(0,4)
    cl.MouseButton1Click:Connect(function()
        if UnkGui then UnkGui.Enabled = false end
    end)

    local aiBtn = Instance.new("TextButton",f)
    aiBtn.Size = UDim2.new(1,-14,0,22)
    aiBtn.Position = UDim2.new(0,7,0,28)
    aiBtn.BackgroundColor3 = aiAutoTrigger and Color3.fromRGB(35,140,100) or Color3.fromRGB(55,22,85)
    aiBtn.TextColor3 = Color3.new(1,1,1)
    aiBtn.Text = "AI Auto Trigger: "..(aiAutoTrigger and "ON" or "OFF")
    aiBtn.Font = Enum.Font.GothamBold
    aiBtn.TextSize = 10
    aiBtn.Active = true
    Instance.new("UICorner",aiBtn).CornerRadius = UDim.new(0,5)

    local yLbl = Instance.new("TextLabel",f)
    yLbl.Size = UDim2.new(1,-12,0,16)
    yLbl.Position = UDim2.new(0,8,0,53)
    yLbl.BackgroundTransparency = 1
    yLbl.TextColor3 = Color3.fromRGB(255,190,235)
    yLbl.Text = "Platform Y Height: "..platformY.." studs"
    yLbl.Font = Enum.Font.GothamBold
    yLbl.TextSize = 10
    yLbl.TextXAlignment = Enum.TextXAlignment.Left

    local ym = Instance.new("TextButton",f)
    ym.Size = UDim2.new(0,66,0,20)
    ym.Position = UDim2.new(0,8,0,71)
    ym.BackgroundColor3 = Color3.fromRGB(55,22,85)
    ym.Text = "-10 Y"
    ym.TextColor3 = Color3.new(1,1,1)
    ym.Font = Enum.Font.GothamBold
    ym.TextSize = 10
    ym.Active = true
    Instance.new("UICorner",ym).CornerRadius = UDim.new(0,5)

    local yp = Instance.new("TextButton",f)
    yp.Size = UDim2.new(0,66,0,20)
    yp.Position = UDim2.new(0,80,0,71)
    yp.BackgroundColor3 = Color3.fromRGB(55,22,85)
    yp.Text = "+10 Y"
    yp.TextColor3 = Color3.new(1,1,1)
    yp.Font = Enum.Font.GothamBold
    yp.TextSize = 10
    yp.Active = true
    Instance.new("UICorner",yp).CornerRadius = UDim.new(0,5)

    local wLbl = Instance.new("TextLabel",f)
    wLbl.Size = UDim2.new(1,-12,0,16)
    wLbl.Position = UDim2.new(0,8,0,95)
    wLbl.BackgroundTransparency = 1
    wLbl.TextColor3 = Color3.fromRGB(160,255,200)
    wLbl.Text = "Invisible Wall Size: "..wallSize.." studs"
    wLbl.Font = Enum.Font.GothamBold
    wLbl.TextSize = 10
    wLbl.TextXAlignment = Enum.TextXAlignment.Left

    local wm = Instance.new("TextButton",f)
    wm.Size = UDim2.new(0,66,0,20)
    wm.Position = UDim2.new(0,8,0,113)
    wm.BackgroundColor3 = Color3.fromRGB(30,90,55)
    wm.Text = "-20 Size"
    wm.TextColor3 = Color3.new(1,1,1)
    wm.Font = Enum.Font.GothamBold
    wm.TextSize = 10
    wm.Active = true
    Instance.new("UICorner",wm).CornerRadius = UDim.new(0,5)

    local wp = Instance.new("TextButton",f)
    wp.Size = UDim2.new(0,66,0,20)
    wp.Position = UDim2.new(0,80,0,113)
    wp.BackgroundColor3 = Color3.fromRGB(30,90,55)
    wp.Text = "+20 Size"
    wp.TextColor3 = Color3.new(1,1,1)
    wp.Font = Enum.Font.GothamBold
    wp.TextSize = 10
    wp.Active = true
    Instance.new("UICorner",wp).CornerRadius = UDim.new(0,5)

    local dLbl = Instance.new("TextLabel",f)
    dLbl.Size = UDim2.new(1,-12,0,16)
    dLbl.Position = UDim2.new(0,8,0,137)
    dLbl.BackgroundTransparency = 1
    dLbl.TextColor3 = Color3.fromRGB(255,190,235)
    dLbl.Text = "Trigger Distance: "..triggerDistance.." studs"
    dLbl.Font = Enum.Font.GothamBold
    dLbl.TextSize = 10
    dLbl.TextXAlignment = Enum.TextXAlignment.Left

    local dm = Instance.new("TextButton",f)
    dm.Size = UDim2.new(0,66,0,20)
    dm.Position = UDim2.new(0,8,0,155)
    dm.BackgroundColor3 = Color3.fromRGB(55,22,85)
    dm.Text = "-5 Dist"
    dm.TextColor3 = Color3.new(1,1,1)
    dm.Font = Enum.Font.GothamBold
    dm.TextSize = 10
    dm.Active = true
    Instance.new("UICorner",dm).CornerRadius = UDim.new(0,5)

    local dp = Instance.new("TextButton",f)
    dp.Size = UDim2.new(0,66,0,20)
    dp.Position = UDim2.new(0,80,0,155)
    dp.BackgroundColor3 = Color3.fromRGB(55,22,85)
    dp.Text = "+5 Dist"
    dp.TextColor3 = Color3.new(1,1,1)
    dp.Font = Enum.Font.GothamBold
    dp.TextSize = 10
    dp.Active = true
    Instance.new("UICorner",dp).CornerRadius = UDim.new(0,5)

    aiBtn.MouseButton1Click:Connect(function()
        aiAutoTrigger = not aiAutoTrigger
        aiBtn.Text = "AI Auto Trigger: "..(aiAutoTrigger and "ON" or "OFF")
        aiBtn.BackgroundColor3 = aiAutoTrigger and Color3.fromRGB(35,140,100) or Color3.fromRGB(55,22,85)
        if not aiAutoTrigger and autoLifted then lowerPlatformSmooth() end
    end)
    ym.MouseButton1Click:Connect(function()
        platformY = math.max(5, platformY-10)
        yLbl.Text = "Platform Y Height: "..platformY.." studs"
        if isPlatformLifted and savedGroundCFrame then
            wallTopY = savedGroundCFrame.Position.Y + platformY
            updateWallVisuals()
            local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(hrp.Position.X, wallTopY+3.2, hrp.Position.Z) end
        end
    end)
    yp.MouseButton1Click:Connect(function()
        platformY = math.min(250, platformY+10)
        yLbl.Text = "Platform Y Height: "..platformY.." studs"
        if isPlatformLifted and savedGroundCFrame then
            wallTopY = savedGroundCFrame.Position.Y + platformY
            updateWallVisuals()
            local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = CFrame.new(hrp.Position.X, wallTopY+3.2, hrp.Position.Z) end
        end
    end)
    wm.MouseButton1Click:Connect(function()
        wallSize = math.max(20, wallSize-20)
        wLbl.Text = "Invisible Wall Size: "..wallSize.." studs"
        if isPlatformLifted then updateWallVisuals() end
    end)
    wp.MouseButton1Click:Connect(function()
        wallSize = math.min(200, wallSize+20)
        wLbl.Text = "Invisible Wall Size: "..wallSize.." studs"
        if isPlatformLifted then updateWallVisuals() end
    end)
    dm.MouseButton1Click:Connect(function()
        triggerDistance = math.max(5, triggerDistance-5)
        dLbl.Text = "Trigger Distance: "..triggerDistance.." studs"
    end)
    dp.MouseButton1Click:Connect(function()
        triggerDistance = math.min(250, triggerDistance+5)
        dLbl.Text = "Trigger Distance: "..triggerDistance.." studs"
    end)
end
print("[TAROT] 7. Wall platform ready")

-- ==========================================
-- 8. SANITY & CAMERA
-- ==========================================
local function readPlayerSanityReal(pl)
    local okA, attrs = pcall(function() return pl:GetAttributes() end)
    if okA and attrs then
        for k, v in pairs(attrs) do
            local kl = string.lower(tostring(k))
            if kl:find("sanity",1,true) and type(v)=="number" then
                if v>1 and v<=100 then return math.floor(v).."%" end
                if v>0 and v<=1 then return math.floor(v*100).."%" end
            end
        end
    end
    local function scanContainer(c)
        if not c then return nil end
        for _, d in ipairs(c:GetChildren()) do
            local dn = lname(d)
            if dn:find("sanity",1,true) then
                if d:IsA("NumberValue") or d:IsA("IntValue") then
                    local val = tonumber(d.Value)
                    if val and val>0 then
                        if val>1 and val<=100 then return math.floor(val).."%" end
                        if val<=1 then return math.floor(val*100).."%" end
                    end
                elseif d:IsA("StringValue") then
                    local num = tonumber(tostring(d.Value):match("[-+]?%d+%.?%d*"))
                    if num and num>0 then return math.floor(num).."%" end
                end
            end
        end
        return nil
    end
    local s1 = scanContainer(pl); if s1 then return s1 end
    if pl.Character then local s2 = scanContainer(pl.Character); if s2 then return s2 end end
    if huntActive then simulatedSanity = math.max(10, simulatedSanity-0.5)
    elseif simulatedSanity<100 then simulatedSanity = math.min(100, simulatedSanity+0.2) end
    return math.floor(simulatedSanity).."%"
end

local function switchCameraToNext()
    local cams = {}
    for i=1,#descendantCache do
        local v = descendantCache[i]
        if v and v.Parent then
            local nl = lname(v)
            if nl:find("videocamera",1,true) or nl:find("video camera",1,true) or nl:find("camera",1,true) then
                if v:IsA("BasePart") and not isPlayerOrTarot(v) and not isInsideTool(v) and v.Name~="TarotInvisibleWall" then
                    table.insert(cams, v)
                elseif v:IsA("Model") then
                    local p = getPart(v)
                    if p and not isPlayerOrTarot(p) then table.insert(cams, p) end
                end
            end
        end
    end
    if #cams>0 then
        camIndex = (camIndex % #cams) + 1
        local target = cams[camIndex]
        local cam = workspace.CurrentCamera
        if cam and target then
            cam.CameraSubject = target
            cam.CameraType = Enum.CameraType.Custom
        end
    end
end

local function applyJournalGamepassUnlock()
    if not freePassOn then return end
    pcall(function()
        for _, attr in ipairs({"HasCameras","OwnsCameras","CamerasUnlocked","CameraAccess","HasSanityTracker","HasSanity","SanityUnlocked","SanityAccess"}) do
            player:SetAttribute(attr, true)
        end
    end)
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextButton") then
            local txt = string.lower(d.Text)
            if txt:find("purchase",1,true) then
                pcall(function()
                    d.Text = "OPEN / UNLOCKED"
                    d.BackgroundColor3 = Color3.fromRGB(35,140,100)
                    d.Active = true
                    if not d:GetAttribute("TarotCamBound") then
                        d:SetAttribute("TarotCamBound", true)
                        d.MouseButton1Click:Connect(function() switchCameraToNext() end)
                    end
                end)
            end
        elseif d:IsA("TextLabel") then
            local t = string.lower(d.Text)
            if t:find("see your whole team's sanity",1,true) then
                local lines = {}
                for _, pl in ipairs(Players:GetPlayers()) do
                    table.insert(lines, pl.DisplayName..": "..readPlayerSanityReal(pl))
                end
                d.Text = "TEAM SANITY (LIVE):\n"..table.concat(lines,"\n")
                d.TextColor3 = Color3.fromRGB(160,255,210)
                d.TextWrapped = true
            elseif t:find("watch every video camera",1,true) then
                d.Text = "CAMERAS ACCESS ENABLED\nTap OPEN / UNLOCKED to view next camera."
                d.TextColor3 = Color3.fromRGB(160,255,210)
                d.TextWrapped = true
            end
        end
    end
end
print("[TAROT] 8. Sanity + camera ready")

-- ==========================================
-- 9. POPULATE TABS (FIXED ESP TOGGLES)
-- ==========================================
local HomeP = makeScrollPage(360)
local hy = makeSection(HomeP,"Session & Client",4)
local execCard = Instance.new("Frame",HomeP)
execCard.Size = UDim2.new(1,-8,0,30)
execCard.Position = UDim2.new(0,4,0,hy)
execCard.BackgroundColor3 = Color3.fromRGB(22,12,34)
execCard.ZIndex = 14
Instance.new("UICorner",execCard).CornerRadius = UDim.new(0,8)
local execLbl = Instance.new("TextLabel",execCard)
execLbl.Size = UDim2.new(1,-14,1,0)
execLbl.Position = UDim2.new(0,8,0,0)
execLbl.BackgroundTransparency = 1
execLbl.TextColor3 = Color3.fromRGB(225,210,245)
execLbl.Text = "Executor: Delta | Mobile | v59.3 | LAG-FREE + FIXED"
execLbl.Font = Enum.Font.GothamBold
execLbl.TextSize = 10
execLbl.TextXAlignment = Enum.TextXAlignment.Left
execLbl.ZIndex = 15
hy = hy + 36

local ResetUIBtn = Instance.new("TextButton",HomeP)
ResetUIBtn.Size = UDim2.new(1,-8,0,30)
ResetUIBtn.Position = UDim2.new(0,4,0,hy)
ResetUIBtn.BackgroundColor3 = Color3.fromRGB(45,22,75)
ResetUIBtn.TextColor3 = Color3.fromRGB(235,210,255)
ResetUIBtn.Text = "Reset Evidence Panel Position"
ResetUIBtn.Font = Enum.Font.GothamBold
ResetUIBtn.TextSize = 11
ResetUIBtn.ZIndex = 15
ResetUIBtn.Active = true
Instance.new("UICorner",ResetUIBtn).CornerRadius = UDim.new(0,8)
hy = hy + 36

hy = makeSection(HomeP,"Live Telemetry",hy)
local topPredLbl = Instance.new("TextLabel",HomeP)
topPredLbl.Size = UDim2.new(1,-8,0,30)
topPredLbl.Position = UDim2.new(0,4,0,hy)
topPredLbl.BackgroundColor3 = Color3.fromRGB(22,12,34)
topPredLbl.TextColor3 = Color3.fromRGB(255,190,230)
topPredLbl.Text = "Top Predicted: Scanning..."
topPredLbl.Font = Enum.Font.GothamBold
topPredLbl.TextSize = 11
topPredLbl.TextXAlignment = Enum.TextXAlignment.Left
topPredLbl.ZIndex = 14
Instance.new("UICorner",topPredLbl).CornerRadius = UDim.new(0,8)
hy = hy + 36

local huntStatLbl = Instance.new("TextLabel",HomeP)
huntStatLbl.Size = UDim2.new(1,-8,0,30)
huntStatLbl.Position = UDim2.new(0,4,0,hy)
huntStatLbl.BackgroundColor3 = Color3.fromRGB(22,12,34)
huntStatLbl.TextColor3 = Color3.fromRGB(190,235,210)
huntStatLbl.Text = "Hunting Status: Calm (Safe)"
huntStatLbl.Font = Enum.Font.GothamBold
huntStatLbl.TextSize = 11
huntStatLbl.TextXAlignment = Enum.TextXAlignment.Left
huntStatLbl.ZIndex = 14
Instance.new("UICorner",huntStatLbl).CornerRadius = UDim.new(0,8)
hy = hy + 40

local RemoveBtn = Instance.new("TextButton",HomeP)
RemoveBtn.Size = UDim2.new(1,-8,0,32)
RemoveBtn.Position = UDim2.new(0,4,0,hy)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140,25,55)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Unload / Remove Tarot UI"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 12
RemoveBtn.ZIndex = 15
RemoveBtn.Active = true
Instance.new("UICorner",RemoveBtn).CornerRadius = UDim.new(0,8)

-- MAIN TAB
local MainP = makeScrollPage(540)
local my = makeSection(MainP,"Movement & Player Modifiers",4)
local SpeedRow = Instance.new("Frame",MainP)
SpeedRow.Size = UDim2.new(1,-8,0,30)
SpeedRow.Position = UDim2.new(0,4,0,my)
SpeedRow.BackgroundColor3 = Color3.fromRGB(22,12,34)
SpeedRow.ZIndex = 14
Instance.new("UICorner",SpeedRow).CornerRadius = UDim.new(0,8)
local speedLbl = Instance.new("TextLabel",SpeedRow)
speedLbl.Size = UDim2.new(1,-14,1,0)
speedLbl.Position = UDim2.new(0,8,0,0)
speedLbl.BackgroundTransparency = 1
speedLbl.TextColor3 = Color3.fromRGB(232,220,242)
speedLbl.Text = "Speed Multiplier: 16"
speedLbl.Font = Enum.Font.GothamBold
speedLbl.TextSize = 11
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.ZIndex = 15
my = my + 36

local function applySpeed()
    speedLbl.Text = "Speed Multiplier: "..curSpeed
    local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = curSpeed end
end

local MinusS = Instance.new("TextButton",MainP)
MinusS.Size = UDim2.new(0,86,0,26)
MinusS.Position = UDim2.new(0,4,0,my)
MinusS.BackgroundColor3 = Color3.fromRGB(62,24,92)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10 Speed"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 11
MinusS.ZIndex = 15
MinusS.Active = true
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)

local PlusS = Instance.new("TextButton",MainP)
PlusS.Size = UDim2.new(0,86,0,26)
PlusS.Position = UDim2.new(0,96,0,my)
PlusS.BackgroundColor3 = Color3.fromRGB(62,24,92)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10 Speed"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 11
PlusS.ZIndex = 15
PlusS.Active = true
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)

MinusS.MouseButton1Click:Connect(function() curSpeed = math.max(10,curSpeed-10) applySpeed() end)
PlusS.MouseButton1Click:Connect(function() curSpeed = math.min(60,curSpeed+10) applySpeed() end)
my = my + 34

_, my = makeToggleRow(MainP,"Free Gamepasses (Journal Cameras & Sanity)",my,function(v)
    freePassOn = v
    if v then applyJournalGamepassUnlock() end
end)
_, my = makeToggleRow(MainP,"Infinite Stamina",my,function(v) infiniteStaminaOn = v end)
_, my = makeToggleRow(MainP,"Double Stamina",my,function(v) doubleStaminaOn = v end)

local UnkRow = Instance.new("Frame",MainP)
UnkRow.Size = UDim2.new(1,-8,0,34)
UnkRow.Position = UDim2.new(0,4,0,my)
UnkRow.BackgroundColor3 = Color3.fromRGB(22,12,34)
UnkRow.ZIndex = 14
Instance.new("UICorner",UnkRow).CornerRadius = UDim.new(0,8)
local UnkStroke = Instance.new("UIStroke",UnkRow)
UnkStroke.Color = Color3.fromRGB(48,26,70)
UnkStroke.Thickness = 1
local UnkTxt = Instance.new("TextLabel",UnkRow)
UnkTxt.Size = UDim2.new(1,-100,1,0)
UnkTxt.Position = UDim2.new(0,10,0,0)
UnkTxt.BackgroundTransparency = 1
UnkTxt.TextColor3 = Color3.fromRGB(232,220,242)
UnkTxt.Text = "Unkillable (Invisible Wall)"
UnkTxt.Font = Enum.Font.GothamBold
UnkTxt.TextSize = 11
UnkTxt.TextXAlignment = Enum.TextXAlignment.Left
UnkTxt.ZIndex = 15
local UnkSwitchLbl = Instance.new("TextLabel",UnkRow)
UnkSwitchLbl.Size = UDim2.new(0,38,1,0)
UnkSwitchLbl.Position = UDim2.new(1,-76,0,0)
UnkSwitchLbl.BackgroundTransparency = 1
UnkSwitchLbl.TextColor3 = Color3.fromRGB(150,125,175)
UnkSwitchLbl.Text = "OFF"
UnkSwitchLbl.Font = Enum.Font.GothamBold
UnkSwitchLbl.TextSize = 9
UnkSwitchLbl.TextXAlignment = Enum.TextXAlignment.Right
UnkSwitchLbl.ZIndex = 15
local UnkSwitchBtn = Instance.new("TextButton",UnkRow)
UnkSwitchBtn.Size = UDim2.new(0,30,0,15)
UnkSwitchBtn.Position = UDim2.new(1,-36,0,9.5)
UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(42,24,62)
UnkSwitchBtn.Text = ""
UnkSwitchBtn.AutoButtonColor = false
UnkSwitchBtn.ZIndex = 16
UnkSwitchBtn.Active = true
Instance.new("UICorner",UnkSwitchBtn).CornerRadius = UDim.new(1,0)
local UnkSwitchDot = Instance.new("Frame",UnkSwitchBtn)
UnkSwitchDot.Size = UDim2.new(0,11,0,11)
UnkSwitchDot.Position = UDim2.new(0,2,0,2)
UnkSwitchDot.BackgroundColor3 = Color3.fromRGB(140,115,165)
UnkSwitchDot.BorderSizePixel = 0
UnkSwitchDot.ZIndex = 17
Instance.new("UICorner",UnkSwitchDot).CornerRadius = UDim.new(1,0)

local UnkArrow = Instance.new("TextButton",UnkRow)
UnkArrow.Size = UDim2.new(0,22,0,22)
UnkArrow.Position = UDim2.new(1,-86,0,6)
UnkArrow.BackgroundColor3 = Color3.fromRGB(45,22,75)
UnkArrow.Text = "^"
UnkArrow.TextColor3 = Color3.fromRGB(240,220,255)
UnkArrow.Font = Enum.Font.GothamBold
UnkArrow.TextSize = 13
UnkArrow.ZIndex = 17
UnkArrow.Active = true
UnkArrow.Visible = false
Instance.new("UICorner",UnkArrow).CornerRadius = UDim.new(0,5)

local function toggleUnkillable(newVal)
    unkillableEnabled = newVal
    if newVal then
        UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(195,45,125)
        UnkSwitchDot.Position = UDim2.new(1,-13,0,2)
        UnkSwitchDot.BackgroundColor3 = Color3.new(1,1,1)
        UnkSwitchLbl.Text = "ON"
        UnkSwitchLbl.TextColor3 = Color3.fromRGB(255,95,155)
    else
        UnkSwitchBtn.BackgroundColor3 = Color3.fromRGB(42,24,62)
        UnkSwitchDot.Position = UDim2.new(0,2,0,2)
        UnkSwitchDot.BackgroundColor3 = Color3.fromRGB(140,115,165)
        UnkSwitchLbl.Text = "OFF"
        UnkSwitchLbl.TextColor3 = Color3.fromRGB(150,125,175)
    end
    UnkArrow.Visible = newVal
    if not newVal then
        UnkArrow.Text = "^"
        if UnkGui then UnkGui.Enabled = false end
        if isPlatformLifted then lowerPlatformInstant() end
    end
end

UnkSwitchBtn.MouseButton1Click:Connect(function() toggleUnkillable(not unkillableEnabled) end)
UnkArrow.MouseButton1Click:Connect(function()
    if not unkillableEnabled then return end
    if not UnkGui then createUnkPanel() end
    UnkGui.Enabled = not UnkGui.Enabled
    UnkArrow.Text = UnkGui.Enabled and "v" or "^"
end)

my = my + 40
my = makeSection(MainP,"Ghost Room Automation",my)
_, my = makeToggleRow(MainP,"Hunting Alert",my,function(v)
    huntOn = v
    Banner.Visible = v
    if not v then huntActive = false; TimerLbl.Visible = false end
end)
_, my = makeToggleRow(MainP,"Freezing / Coolest Room ESP",my,function(v)
    roomOn = v
    if not v then clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    else applyCoolestRoomESP() end
end)

-- ESP TAB (ALL FIXED TOGGLES)
local EspP = makeScrollPage(500)
local ey = makeSection(EspP,"World & Atmosphere",4)
_, ey = makeToggleRow(EspP,"Fullbright",ey,function(v)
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
_, ey = makeToggleRow(EspP,"Smooth Camera",ey,function(v)
    smoothCamOn = v
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = v and 85 or 70 end
end)
_, ey = makeToggleRow(EspP,"Evidences UI Overlay (Compact)",ey,function(v)
    evidenceOn = v
    if v then openEvidencePanel() else if EvGui then EvGui:Destroy() EvGui = nil end end
end)

ey = makeSection(EspP,"Entity & Object ESPs",ey)

-- FIXED: each ESP has its own variable + clearESPByKind on off + needScan on on
_, ey = makeToggleRow(EspP,"ESP Ghost (Real Name + Studs + Speed)",ey,function(v)
    ghostOn = v
    if not v then clearESPByKind("ghost") else needScan = true end
    syncESP()
end)
_, ey = makeToggleRow(EspP,"ESP Coolest Room",ey,function(v)
    roomOn = v
    if not v then clearRoomESP(); roomLocked = false; lockedRoomPart = nil
    else applyCoolestRoomESP() end
end)
_, ey = makeToggleRow(EspP,"ESP Cursed Items",ey,function(v)
    espOn = v
    if not v then clearESPByKind("cursed") else needScan = true end
    syncESP()
end)
_, ey = makeToggleRow(EspP,"ESP Generator / Breaker",ey,function(v)
    genEspOn = v
    if not v then clearESPByKind("gen") else needScan = true end
    syncESP()
end)
_, ey = makeToggleRow(EspP,"ESP Ghost Orbs",ey,function(v)
    orbOn = v
    if not v then clearESPByKind("orb") else needScan = true end
    syncESP()
end)
_, ey = makeToggleRow(EspP,"ESP SLS / Anomaly",ey,function(v)
    slsEspOn = v
    if not v then clearESPByKind("sls") else needScan = true end
    syncESP()
end)
_, ey = makeToggleRow(EspP,"ESP EMF 5 Part",ey,function(v)
    emfEspOn = v
    if not v then clearESPByKind("emf") else needScan = true end
    syncESP()
end)
-- FIXED: writing book now has its OWN variable
_, ey = makeToggleRow(EspP,"ESP Writing Book",ey,function(v)
    writingEspOn = v
    if not v then clearESPByKind("writing") else needScan = true end
    syncESP()
end)

-- EVIDENCE TAB (FIXED - all features work)
local EvP = makeScrollPage(250)
local evTitle = Instance.new("TextLabel",EvP)
evTitle.Size = UDim2.new(1,-8,0,20)
evTitle.Position = UDim2.new(0,4,0,4)
evTitle.BackgroundTransparency = 1
evTitle.TextColor3 = Color3.fromRGB(255,150,220)
evTitle.Text = "EVIDENCE SCANNER"
evTitle.Font = Enum.Font.GothamBold
evTitle.TextSize = 11
evTitle.TextXAlignment = Enum.TextXAlignment.Left
evTitle.ZIndex = 14

local EvidenceBtn = Instance.new("TextButton",EvP)
EvidenceBtn.Size = UDim2.new(1,-8,0,30)
EvidenceBtn.Position = UDim2.new(0,4,0,26)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 11
EvidenceBtn.ZIndex = 15
EvidenceBtn.Active = true
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,8)

local EvReadLbl = Instance.new("TextLabel",EvP)
EvReadLbl.Size = UDim2.new(1,-8,0,160)
EvReadLbl.Position = UDim2.new(0,4,0,60)
EvReadLbl.BackgroundColor3 = Color3.fromRGB(20,11,32)
EvReadLbl.TextColor3 = Color3.fromRGB(225,205,245)
EvReadLbl.Text = "Scanning evidence..."
EvReadLbl.Font = Enum.Font.GothamBold
EvReadLbl.TextSize = 10
EvReadLbl.TextWrapped = true
EvReadLbl.TextXAlignment = Enum.TextXAlignment.Left
EvReadLbl.TextYAlignment = Enum.TextYAlignment.Top
EvReadLbl.ZIndex = 14
Instance.new("UICorner",EvReadLbl).CornerRadius = UDim.new(0,8)

-- MORE TAB (Manual evidence buttons + Ghost guesser)
local MoreP = makeScrollPage(560)
local moreHeader = Instance.new("TextLabel",MoreP)
moreHeader.Size = UDim2.new(1,-8,0,20)
moreHeader.Position = UDim2.new(0,4,0,4)
moreHeader.BackgroundTransparency = 1
moreHeader.TextColor3 = Color3.fromRGB(255,190,235)
moreHeader.Text = "SMART GHOST GUESSER (22 BLAIR GHOSTS)"
moreHeader.Font = Enum.Font.GothamBold
moreHeader.TextSize = 11
moreHeader.TextXAlignment = Enum.TextXAlignment.Left
moreHeader.ZIndex = 14

local evList = {
    {"EMF5","EMF 5"},{"Writing","Ghost Writing"},{"UV","UV"},{"SLS","SLS/Anomaly"},
    {"GhostOrbs","Ghost Orb"},{"SpiritBox","Spirit Box"},{"Freezing","Freezing"},
    {"Salt","Disturbed Salt"},{"Water","Water"}
}
local evButtons = {}
local yPos = 26
for _, item in ipairs(evList) do
    local key, label = item[1], item[2]
    local btn = Instance.new("TextButton",MoreP)
    btn.Size = UDim2.new(1,-8,0,23)
    btn.Position = UDim2.new(0,4,0,yPos)
    btn.BackgroundColor3 = Color3.fromRGB(28,15,44)
    btn.TextColor3 = Color3.fromRGB(225,210,240)
    btn.Text = label..": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.ZIndex = 15
    btn.Active = true
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,6)
    btn.MouseButton1Click:Connect(function()
        local newVal = not (evidenceState[key] or false)
        if newVal then
            local count = 0
            for k,v in pairs(evidenceState) do
                if v and k~="Salt" and k~=key then count = count+1 end
            end
            if count>=3 then return end
        end
        evidenceState[key] = newVal
        manualEv[key] = newVal
        btn.Text = label..": "..(newVal and "YES" or "NO")
        btn.BackgroundColor3 = newVal and Color3.fromRGB(35,140,100) or Color3.fromRGB(28,15,44)
    end)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 27
end

local GuessLbl = Instance.new("TextLabel",MoreP)
GuessLbl.Size = UDim2.new(1,-8,0,195)
GuessLbl.Position = UDim2.new(0,4,0,yPos+6)
GuessLbl.BackgroundColor3 = Color3.fromRGB(20,11,32)
GuessLbl.TextColor3 = Color3.fromRGB(255,190,235)
GuessLbl.Text = "Smart Ghost Guesser: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 10
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left
GuessLbl.TextYAlignment = Enum.TextYAlignment.Top
GuessLbl.ZIndex = 14
Instance.new("UICorner",GuessLbl).CornerRadius = UDim.new(0,8)
print("[TAROT] 9. Tabs populated")

-- ==========================================
-- 10. EVIDENCE PANEL
-- ==========================================
local EV_DEFAULT_POS = UDim2.new(0,10,0.5,-82)
openEvidencePanel = function()
    if EvGui then EvGui:Destroy() end
    EvGui = Instance.new("ScreenGui", game.CoreGui)
    EvGui.Name = "TarotEvidence"
    EvGui.ResetOnSpawn = false
    EvGui.DisplayOrder = 40
    local f = Instance.new("Frame",EvGui)
    f.Name = "Panel"
    f.Size = UDim2.new(0,176,0,168)
    f.Position = EV_DEFAULT_POS
    f.BackgroundColor3 = Color3.fromRGB(18,6,28)
    f.BackgroundTransparency = 0.08
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner",f).CornerRadius = UDim.new(0,10)
    local st = Instance.new("UIStroke",f)
    st.Color = Color3.fromRGB(195,50,135)
    st.Thickness = 1.5
    local tt = Instance.new("TextLabel",f)
    tt.Size = UDim2.new(1,-28,0,22)
    tt.Position = UDim2.new(0,8,0,4)
    tt.BackgroundTransparency = 1
    tt.TextColor3 = Color3.fromRGB(255,150,255)
    tt.Text = "Evidence Panel"
    tt.Font = Enum.Font.GothamBold
    tt.TextSize = 12
    tt.TextXAlignment = Enum.TextXAlignment.Left
    local closeBtn = Instance.new("TextButton",f)
    closeBtn.Size = UDim2.new(0,18,0,18)
    closeBtn.Position = UDim2.new(1,-22,0,4)
    closeBtn.BackgroundColor3 = Color3.fromRGB(60,18,36)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 10
    closeBtn.ZIndex = 5
    closeBtn.Active = true
    Instance.new("UICorner",closeBtn).CornerRadius = UDim.new(0,4)
    closeBtn.MouseButton1Click:Connect(function()
        evidenceOn = false
        EvidenceBtn.Text = "Evidence Panel: OFF"
        EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
        if EvGui then EvGui:Destroy(); EvGui = nil end
    end)
    for i = 1, 7 do
        local l = Instance.new("TextLabel",f)
        l.Name = "Line"..i
        l.Size = UDim2.new(1,-12,0,18)
        l.Position = UDim2.new(0,6,0,26+(i-1)*19)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.fromRGB(215,195,235)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Font = Enum.Font.Gotham
        l.TextSize = 10
    end
end

-- ==========================================
-- 11. TAB SWITCHING
-- ==========================================
local pages = {H=HomeP, M=MainP, E=EspP, V=EvP, More=MoreP}
local function show(p)
    for k, page in pairs(pages) do
        page.Visible = (k==p)
        if k==p then page.CanvasPosition = Vector2.new(0,0) end
    end
    local tabs = {
        H={HomeTab,HomeInd}, M={MainTab,MainInd}, E={EspTab,EspInd},
        V={EvTab,EvInd}, More={MoreTab,MoreInd}
    }
    for k, pair in pairs(tabs) do
        local active = (k==p)
        pair[2].Visible = active
        pair[1].BackgroundColor3 = active and Color3.fromRGB(60,24,86) or Color3.fromRGB(30,15,46)
    end
end

HomeTab.MouseButton1Click:Connect(function() show("H") end)
MainTab.MouseButton1Click:Connect(function() show("M") end)
EspTab.MouseButton1Click:Connect(function() show("E") end)
EvTab.MouseButton1Click:Connect(function() show("V") end)
MoreTab.MouseButton1Click:Connect(function() show("More") end)
pcall(function() show("H") end)

tSpawn(function()
    tWait(10.0)
    Main.Visible = true
    Toggle.Visible = true
    Main.Position = MAIN_DEFAULT_POS
    Main.Size = UDim2.new(0,0,0,0)
    pcall(function()
        TweenService:Create(Main, TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out), {
            Size = UDim2.new(0,392,0,296)
        }):Play()
    end)
end)

MinBtn.MouseButton1Click:Connect(function() Main.Visible = false; Toggle.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false; Toggle.Visible = true end)
Toggle.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
    if Main.Visible then
        Main.Size = UDim2.new(0,360,0,270)
        pcall(function()
            TweenService:Create(Main, TweenInfo.new(0.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out), {
                Size = UDim2.new(0,392,0,296)
            }):Play()
        end)
    end
end)

ResetUIBtn.MouseButton1Click:Connect(function()
    Main.Position = MAIN_DEFAULT_POS
    Main.Visible = true
    if EvGui then
        local f = EvGui:FindFirstChild("Panel")
        if f then f.Position = EV_DEFAULT_POS end
    end
end)
print("[TAROT] 10. Tab switching ready")

-- ==========================================
-- 12. ESP HELPERS (FIXED: clearESPByKind added)
-- ==========================================
local function addESP(part, label, kind, fullModel)
    if not part or not part:IsDescendantOf(workspace) then return end
    if isPlayerOrTarot(part) or part.Name=="TarotInvisibleWall" then return end
    local target = fullModel or part
    local key = tostring(target)
    if tracked[key] then
        if tracked[key].label and tracked[key].label.Text~=label then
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
        elseif kind=="emf" or kind=="gen" then hl.FillColor=Color3.fromRGB(255,200,0) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="sls" then hl.FillColor=Color3.fromRGB(180,0,255) hl.OutlineColor=Color3.fromRGB(230,150,255)
        elseif kind=="writing" then hl.FillColor=Color3.fromRGB(255,160,0) hl.OutlineColor=Color3.new(1,1,1)
        elseif kind=="uv" then hl.FillColor=Color3.fromRGB(0,180,255) hl.OutlineColor=Color3.fromRGB(180,240,255)
        else hl.FillColor=Color3.fromRGB(255,30,80) hl.OutlineColor=Color3.fromRGB(200,60,255) end
        hl.FillTransparency = 0.55
        hl.Parent = part
        local bb = Instance.new("BillboardGui")
        bb.Adornee = part
        bb.Size = UDim2.new(0,170,0,22)
        bb.StudsOffset = Vector3.new(0,2.5,0)
        bb.AlwaysOnTop = true
        bb.Parent = part
        local t = Instance.new("TextLabel",bb)
        t.Size = UDim2.new(1,0,1,0)
        t.BackgroundTransparency = 1
        t.TextColor3 = kind=="ghost" and Color3.fromRGB(255,70,70)
            or kind=="room" and Color3.fromRGB(100,230,255)
            or kind=="orb" and Color3.fromRGB(100,255,180)
            or (kind=="emf" or kind=="gen") and Color3.fromRGB(255,220,80)
            or kind=="sls" and Color3.fromRGB(220,130,255)
            or kind=="writing" and Color3.fromRGB(255,190,80)
            or kind=="uv" and Color3.fromRGB(120,220,255)
            or Color3.fromRGB(255,80,140)
        t.TextStrokeTransparency = 0
        t.Text = label
        t.Font = Enum.Font.GothamBold
        t.TextSize = 10
        local mName = (fullModel and fullModel.Name) or part.Name
        if kind == "ghost" then mName = getActualGhostName(fullModel or part) end
        tracked[key] = {hl=hl, bb=bb, part=part, label=t, modelName=mName, isGhostKind=(kind=="ghost"), kind=kind}
    end)
end

-- NEW: clear ESP by kind (fixes toggle-off leaving highlights)
clearESPByKind = function(kind)
    local toRemove = {}
    for key, d in pairs(tracked) do
        if d.kind == kind then table.insert(toRemove, key) end
    end
    for i=1,#toRemove do
        local key = toRemove[i]
        local d = tracked[key]
        pcall(function()
            if d.hl then d.hl:Destroy() end
            if d.bb then d.bb:Destroy() end
        end)
        tracked[key] = nil
    end
end

clearRoomESP = function()
    if roomTrackedKey and tracked[roomTrackedKey] then
        pcall(function()
            if tracked[roomTrackedKey].hl then tracked[roomTrackedKey].hl:Destroy() end
            if tracked[roomTrackedKey].bb then tracked[roomTrackedKey].bb:Destroy() end
        end)
        tracked[roomTrackedKey] = nil
        roomTrackedKey = nil
    end
end

local function getRoomAtPosition(pos)
    if not pos then return nil, "Ghost Room" end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {}
    if player.Character then table.insert(ex, player.Character) end
    if wallPart then table.insert(ex, wallPart) end
    params.FilterDescendantsInstances = ex
    local okR, ray = pcall(function() return workspace:Raycast(pos+Vector3.new(0,5,0), Vector3.new(0,-35,0), params) end)
    if okR and ray and ray.Instance then
        local inst = ray.Instance
        if inst.Name ~= "TarotInvisibleWall" then
            local model = inst:FindFirstAncestorOfClass("Model")
            if model and not isPlayerOrTarot(model) and not isGhostModelStrict(model) and not hasBlacklistedName(model) and isInsideHouse(model, inst) then
                if #model.Name>0 then return model, model.Name end
            end
            if isInsideHouse(inst, inst) then return inst, inst.Name end
        end
    end
    return nil, "Ghost Room"
end

applyCoolestRoomESP = function()
    if not roomOn then return end
    local target = lockedRoomPart
    if target and (not target:IsDescendantOf(workspace) or isPlayerOrTarot(target) or hasBlacklistedName(target)) then
        target = nil
    end
    if not target and lockedRoomPos then
        local rp = getRoomAtPosition(lockedRoomPos)
        target = rp
        lockedRoomPart = rp
    end
    if target then
        local p = getPart(target) or target
        local key = tostring(target)
        local label = string.format("Coolest: %s (%.1f C)", coldestRoomName, coldestRoomTemp)
        if roomTrackedKey~=key then
            clearRoomESP()
            addESP(p, label, "room", target)
            roomTrackedKey = key
        elseif tracked[key] and tracked[key].label then
            tracked[key].label.Text = label
        end
    else
        clearRoomESP()
    end
end

-- FIXED: generators use "gen", writing uses its own flag
syncESP = function()
    if espOn then
        for i=1,#cachedCursed do
            local v = cachedCursed[i]
            local p = getPart(v)
            if p and isInsideHouse(v,p) then
                local norm = normalizeName(v.Name)
                local nl = lname(v)
                local cleanName = CURSED_MAP[norm] or CURSED_MAP[nl] or v.Name
                addESP(p, cleanName, "cursed", v)
            end
        end
    end
    if genEspOn then
        for i=1,#cachedGenerators do
            local v = cachedGenerators[i]
            local p = getPart(v)
            if p and isInsideHouse(v,p) then addESP(p, "GENERATOR", "gen", v) end
        end
    end
    if ghostOn then
        for i=1,#cachedGhosts do
            local v = cachedGhosts[i]
            local p = getPart(v)
            if p and isInsideHouse(v,p) then addESP(p, getActualGhostName(v), "ghost", v) end
        end
    end
    if orbOn then
        for i=1,#cachedOrbs do
            local v = cachedOrbs[i]
            local p = getPart(v)
            if p and isInsideHouse(v,p) then addESP(p, "GHOST ORB", "orb", v) end
        end
    end
    if slsEspOn then
        for i=1,#cachedSLS do
            local v = cachedSLS[i]
            local p = getPart(v)
            if p and isInsideHouse(v,p) then addESP(p, "SLS / Anomaly", "sls", v) end
        end
    end
    if writingEspOn then
        for i=1,#cachedWritingBooks do
            local v = cachedWritingBooks[i]
            local p = getPart(v)
            if p and isInsideHouse(v,p) then addESP(p, "Writing Book", "writing", v) end
        end
    end
    if emfEspOn then
        for i=1,#cachedEMFParts do
            local item = cachedEMFParts[i]
            local p = getPart(item.obj)
            if p and isInsideHouse(item.obj,p) then addESP(p, item.tag, "emf", item.obj) end
        end
    end
end
print("[TAROT] 11. ESP helpers ready")

-- ==========================================
-- 13. THERMOMETER + SPIRIT BOX
-- ==========================================
local function readThermometerQuick()
    local char = player.Character
    if not char then return nil end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and lname(tool):find("thermo",1,true) then
            for _, d in ipairs(tool:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local num = tonumber(d.Text:match("[-+]?%d+%.?%d*"))
                    if num then return num end
                elseif d:IsA("StringValue") or d:IsA("NumberValue") then
                    local num = tonumber(d.Value) or tonumber(tostring(d.Value):match("[-+]?%d+%.?%d*"))
                    if num then return num end
                end
            end
        end
    end
    return nil
end

local SPIRIT_KEYWORDS = {"right here","here","yes","no","far","behind","left","right","outside","hunt","goodbye","how old","how many","are you","hello","respond"}
local function isSpiritResponseText(txt)
    local t = string.lower(tostring(txt))
    if #t<1 then return false end
    if t:find("spirit box") or t:find("ask") or t=="off" or t:find("scan") or t:find("channel") or t:find("frequency") or t=="0" or t:find("static") or t:find("ready") then
        return false
    end
    for i=1,#SPIRIT_KEYWORDS do
        local kw = SPIRIT_KEYWORDS[i]
        if t==kw or t:find(kw,1,true) then return true end
    end
    return false
end

local spiritBoxCache = {time=0, result=false}
local function checkSpiritBoxResponse()
    local tm = now()
    if tm - spiritBoxCache.time < 1 then return spiritBoxCache.result end
    spiritBoxCache.time = tm
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                local tn = lname(tool)
                if tn:find("spirit",1,true) or tn:find("radio",1,true) or tn:find("box",1,true) then
                    for _, d in ipairs(tool:GetDescendants()) do
                        if d:IsA("TextLabel") or d:IsA("TextButton") then
                            if d.Visible and isSpiritResponseText(d.Text) then spiritBoxCache.result=true; return true end
                        elseif d:IsA("StringValue") or d:IsA("ObjectValue") then
                            if isSpiritResponseText(d.Value) then spiritBoxCache.result=true; return true end
                        elseif d:IsA("BoolValue") then
                            local dn = lname(d)
                            if (dn:find("response",1,true) or dn:find("active",1,true) or dn:find("talk",1,true) or dn:find("speak",1,true)) and d.Value==true then
                                spiritBoxCache.result=true; return true
                            end
                        end
                    end
                end
            end
        end
    end
    local pg = player:FindFirstChild("PlayerGui")
    if pg then
        for _, v in ipairs(pg:GetDescendants()) do
            if v:IsA("TextLabel") and v.Visible and isSpiritResponseText(v.Text) then
                local c = v.TextColor3
                if (c.R>0.6 and c.G<0.6) or lname(v):find("here",1,true) then
                    spiritBoxCache.result=true; return true
                end
            elseif v:IsA("StringValue") and isSpiritResponseText(v.Value) then
                spiritBoxCache.result=true; return true
            end
        end
    end
    spiritBoxCache.result = false
    return false
end
print("[TAROT] 12. Thermometer + spirit box ready")

-- ==========================================
-- 14. SCANNER (FIXED SLS + IMPROVED DETECTION)
-- ==========================================
local function scanEverything()
    local ghosts, orbs, gens, cursed, slsList, writingBooks, emfParts = {},{},{},{},{},{},{}
    local seenCursed, seenWriting, seenSLS = {},{},{}
    local writingFound = false
    local spiritFound = checkSpiritBoxResponse()
    if spiritFound then spiritBoxLatched = true end
    local slsFound, uvFound, emfFound, orbFound = false,false,false,false
    local bestEMF, bestEMFRoom, bestEMFPart = 0, "N/A", nil
    local bestSLSPart, bestSLSName = nil, "N/A"
    local bestT, bestRoomPart, bestRoomName = nil, nil, ""
    local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local myPos = myHrp and myHrp.Position

    local descendants = descendantCache
    local count = #descendants

    for i = 1, count do
        local v = descendants[i]
        if v and v.Parent then
            local classN = v.ClassName
            if classN == "Model" or classN == "BasePart" or classN == "MeshPart" or classN == "Part" then
                if not isPlayerOrTarot(v) and v.Name ~= "TarotInvisibleWall" and not isInsideTool(v) then
                    local nl = lname(v)

                    -- GHOST
                    if (v:IsA("Model") or v:IsA("BasePart")) and isGhostModelStrict(v) then
                        local p = getPart(v)
                        if p then
                            -- Ghost exact match bypasses house check if ancestor is blacklisted
                            local bypass = false
                            for j=1,#BLAIR_GHOST_MODELS do
                                if nl == BLAIR_GHOST_MODELS[j] then bypass = true; break end
                            end
                            if bypass or isInsideHouse(v,p) then
                                table.insert(ghosts, v)
                            end
                        end
                    end

                    local norm = normalizeName(v.Name)

                    -- CURSED
                    local isCursedCand = CURSED_MAP[norm] or CURSED_MAP[nl]
                        or nl:find("booboo",1,true) or nl:find("boo boo",1,true) or nl:find("tarot",1,true)
                        or nl:find("spiritboard",1,true) or nl:find("ouija",1,true)
                        or nl:find("summoningcircle",1,true) or nl:find("musicbox",1,true)
                        or nl:find("fusebox",1,true) or nl:find("fuse box",1,true)
                    if isCursedCand then
                        local p = getPart(v)
                        if p and isInsideHouse(v,p) then
                            local mk = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                            if not seenCursed[mk] and not hasBlacklistedName(mk) then
                                seenCursed[mk] = true
                                table.insert(cursed, mk)
                            end
                        end
                    end

                    -- GENERATOR
                    if nl:find("generator",1,true) or nl:find("breaker",1,true) or nl:find("fusebox",1,true) or nl:find("fuse box",1,true) then
                        local p = getPart(v)
                        if p and isInsideHouse(v,p) then table.insert(gens, v) end
                    end

                    -- ORB
                    if (nl=="ghostorb" or nl=="ghost orb" or nl=="ghost_orb" or nl=="orb" or nl=="ghostorbmodel")
                       and not nl:find("pool",1,true) and not nl:find("billiard",1,true) then
                        local p = getPart(v)
                        if p and isInsideHouse(v,p) then
                            table.insert(orbs, v)
                            orbFound = true
                        end
                    end

                    -- SLS / ANOMALY (FIXED: more patterns + attribute check)
                    if not nl:find("camera",1,true) and not nl:find("tool",1,true) then
                        local isSLS = false
                        -- Name-based
                        if nl=="anomaly" or nl=="slsanomaly" or nl=="sls_anomaly" or nl=="ghostanomaly"
                           or nl:find("anomaly",1,true) or nl=="sls" or nl=="stickfigure" or nl=="slsfigure"
                           or nl=="stick_figure" or nl=="slsrig" or nl=="skeleton" or nl=="sls_rig" then
                            isSLS = true
                        end
                        -- Attribute-based
                        if not isSLS then
                            local okA, attrs = pcall(function() return v:GetAttributes() end)
                            if okA and attrs then
                                for k, a in pairs(attrs) do
                                    local kl = string.lower(tostring(k))
                                    if (kl:find("anomaly",1,true) or kl:find("sls",1,true) or kl:find("isstickfigure",1,true)) and (a==true or (type(a)=="string" and #a>0)) then
                                        isSLS = true; break
                                    end
                                end
                            end
                        end
                        -- Tag-based
                        if not isSLS and v:IsA("Model") then
                            local okT, tags = pcall(function() return CollectionService:GetTags(v) end)
                            if okT and tags then
                                for j=1,#tags do
                                    local tl = string.lower(tostring(tags[j]))
                                    if tl:find("anomaly",1,true) or tl:find("sls",1,true) then
                                        isSLS = true; break
                                    end
                                end
                            end
                        end

                        if isSLS then
                            local p = getPart(v)
                            if p and isInsideHouse(v,p) then
                                slsFound = true
                                local target = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                                bestSLSPart = target
                                bestSLSName = string.format("%s (%d studs)",
                                    (p.Parent and p.Parent.Name) or "Anomaly",
                                    myPos and math.floor((p.Position-myPos).Magnitude) or 0)
                                if not seenSLS[target] then seenSLS[target]=true; table.insert(slsList, target) end
                            end
                        end
                    end

                    -- WRITING
                    if nl:find("writingbook",1,true) or nl:find("writing book",1,true) or nl:find("ghostwriting",1,true)
                       or nl:find("writing_book",1,true) or norm=="writingbook" then
                        local p = getPart(v)
                        if p and isInsideHouse(v,p) then
                            local mk = (v:IsA("Model") and v) or (v.Parent and v.Parent:IsA("Model") and v.Parent) or v
                            if not seenWriting[mk] and not hasBlacklistedName(mk) then
                                seenWriting[mk] = true
                                table.insert(writingBooks, mk)
                            end
                            local okA, attrs = pcall(function() return v:GetAttributes() end)
                            if okA and attrs then
                                for k,a in pairs(attrs) do
                                    local kl = string.lower(tostring(k))
                                    if kl:find("written",1,true) or kl:find("ink",1,true) or kl:find("scribble",1,true)
                                       or kl:find("signed",1,true) or kl:find("haswriting",1,true) or kl:find("completed",1,true) then
                                        if a==true or (type(a)=="number" and a>0) or (type(a)=="string" and #a>0 and a~="false") then
                                            writingFound = true
                                        end
                                    end
                                end
                            end
                            for _, d in ipairs(v:GetDescendants()) do
                                if d~=v and not d:IsA("Highlight") and not d:IsA("BillboardGui") then
                                    local dn = lname(d)
                                    if d:IsA("BoolValue") then
                                        if (dn:find("written",1,true) or dn:find("ink",1,true) or dn:find("completed",1,true)
                                           or dn:find("haswriting",1,true) or dn:find("done",1,true)) and d.Value==true then
                                            writingFound = true
                                        end
                                    elseif dn:find("ink",1,true) or dn:find("scribble",1,true) or dn:find("written",1,true)
                                       or dn:find("writingtext",1,true) or dn:find("signature",1,true) or dn:find("symbol",1,true)
                                       or dn:find("drawing",1,true) or dn:find("handwriting",1,true) then
                                        if d:IsA("Decal") or d:IsA("Texture") then
                                            if d.Transparency<0.95 then writingFound = true end
                                        elseif d:IsA("BasePart") then
                                            if d.Transparency<0.95 then writingFound = true end
                                        elseif d:IsA("TextLabel") then
                                            if d.Visible and #d.Text>1 then writingFound = true end
                                        elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
                                            if d.Enabled then writingFound = true end
                                        else
                                            writingFound = true
                                        end
                                    end
                                end
                            end
                        end
                    end

                    -- UV prints
                    if nl:find("uvprint",1,true) or nl:find("uv_print",1,true) or nl:find("handprint",1,true)
                       or nl:find("footprint",1,true) or nl:find("fingerprint",1,true) or nl:find("hand_print",1,true)
                       or nl:find("foot_print",1,true) or nl:find("finger_print",1,true) or nl:find("palmprint",1,true)
                       or nl:find("uvmark",1,true) or nl=="uv" then
                        local p = getPart(v)
                        if p and isInsideHouse(v,p) then
                            uvFound = true
                            addESP(p, "UV Print", "uv", v)
                        end
                    end

                    -- UV attribute on walls
                    if nl:find("wall",1,true) or nl:find("floor",1,true) or nl:find("room",1,true)
                       or nl:find("house",1,true) or nl:find("decal",1,true) then
                        local okA, attrs = pcall(function() return v:GetAttributes() end)
                        if okA and attrs then
                            for k,a in pairs(attrs) do
                                local kl = string.lower(tostring(k))
                                if (kl:find("uv",1,true) or kl:find("handprint",1,true) or kl:find("footprint",1,true) or kl:find("fingerprint",1,true)) and a==true then
                                    local p = getPart(v)
                                    if p and isInsideHouse(v,p) then uvFound=true; addESP(p, "UV Print", "uv", v) end
                                end
                            end
                        end
                    end

                    -- Temp from attributes
                    if nl:find("temp",1,true) or nl:find("cold",1,true) or nl:find("freez",1,true) or nl:find("thermo",1,true) then
                        local valT = nil
                        local okA, attrs = pcall(function() return v:GetAttributes() end)
                        if okA and attrs then
                            for k,a in pairs(attrs) do
                                local kl = string.lower(tostring(k))
                                if (kl:find("temp",1,true) or kl:find("cold",1,true) or kl:find("freez",1,true)) and type(a)=="number" then
                                    valT = a
                                end
                            end
                        end
                        if valT and valT<100 and valT>=-30 then
                            local p = getPart(v)
                            if p and isInsideHouse(v,p) then
                                if bestT==nil or valT<bestT then bestT, bestRoomPart, bestRoomName = valT, p, v.Name end
                            end
                        end
                    end

                    -- Moving props
                    if nl:find("prop",1,true) or nl:find("object",1,true) or nl:find("item",1,true) then
                        local p = getPart(v)
                        if p and isInsideHouse(v,p) then
                            local old = lastObjectPositions[v]
                            if old and (v.Position-old).Magnitude>8 then objectThrowCount = objectThrowCount+1 end
                            lastObjectPositions[v] = v.Position
                        end
                    end
                end
            elseif classN == "NumberValue" or classN == "IntValue" or classN == "StringValue" then
                local nl = lname(v)
                if nl:find("emf",1,true) then
                    local val = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*")) or 0
                    if val>=5 and val<=5.5 then
                        local par = v.Parent
                        local p = par and getPart(par)
                        if p and isInsideHouse(par,p) then
                            bestEMF = val; bestEMFRoom = par.Name or "EMF Source"; bestEMFPart = par
                        end
                    end
                end
                if nl:find("temp",1,true) or nl:find("cold",1,true) or nl:find("freez",1,true) then
                    local valT = tonumber(v.Value) or tonumber(tostring(v.Value):match("[-+]?%d+%.?%d*"))
                    if valT and valT<100 and valT>=-30 then
                        local par = v.Parent
                        local p = par and getPart(par)
                        if p and isInsideHouse(par,p) then
                            if bestT==nil or valT<bestT then bestT, bestRoomPart, bestRoomName = valT, p, par.Name end
                        end
                    end
                end
            elseif classN == "Sound" then
                if v.IsPlaying then
                    local nl = lname(v)
                    if nl:find("flicker",1,true) or nl:find("electronic",1,true) then flickerCount = flickerCount + 1
                    elseif nl:find("sing",1,true) or nl:find("lullaby",1,true) or nl:find("hymn",1,true) then singingDetected = true end
                end
            end
        end
    end

    -- Held EMF check
    local char = player.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and lname(tool):find("emf",1,true) then
                for _, d in ipairs(tool:GetDescendants()) do
                    if d:IsA("TextLabel") then
                        local val = tonumber(d.Text:match("%d+%.?%d*"))
                        if val and val>=5 and val<=5.5 then bestEMF = val; bestEMFRoom = "Held EMF"; bestEMFPart = tool end
                    elseif d:IsA("NumberValue") or d:IsA("IntValue") then
                        local val = tonumber(d.Value)
                        if val and val>=5 and val<=5.5 then bestEMF = val; bestEMFRoom = "Held EMF"; bestEMFPart = tool end
                    end
                end
            end
        end
    end

    if bestEMF>=5 then
        emfFound = true; emfPartName = bestEMFRoom; emfPeakCount = emfPeakCount+1
        if bestEMFPart then
            local p = getPart(bestEMFPart)
            local distStr = (myPos and p) and string.format("(%d studs)", math.floor((p.Position-myPos).Magnitude)) or ""
            table.insert(emfParts, {obj=bestEMFPart, tag="EMF 5 | "..emfPartName.." "..distStr})
        end
    end

    local thermo = readThermometerQuick()
    thermoTemp = thermo
    if thermo and thermo<=0 then
        if not roomLocked or thermo<lockedRoomTemp-0.3 then
            roomLocked = true
            lockedRoomTemp = thermo
            lockedRoomPos = myPos and (myPos+Vector3.new(0,2,0)) or nil
            local rp, rn = getRoomAtPosition(myPos)
            lockedRoomPart = bestRoomPart or rp
            lockedRoomName = (bestRoomName~="" and bestRoomName) or rn or "Ghost Room"
        end
    elseif bestT and bestT<=0 then
        if not roomLocked or bestT<lockedRoomTemp-0.3 then
            roomLocked = true; lockedRoomTemp = bestT
            lockedRoomPart = bestRoomPart
            lockedRoomName = bestRoomName~="" and bestRoomName or "Ghost Room"
            local p = bestRoomPart and getPart(bestRoomPart)
            lockedRoomPos = p and p.Position or myPos
        end
    end
    if roomLocked then
        coldestRoomName = lockedRoomName
        coldestRoomTemp = lockedRoomTemp
    elseif bestRoomPart and bestT then
        coldestRoomTemp = bestT; coldestRoomName = bestRoomName; lockedRoomPart = bestRoomPart
        local p = getPart(bestRoomPart)
        lockedRoomPos = p and p.Position or myPos
    elseif thermo then
        coldestRoomTemp = thermo; coldestRoomName = "Thermometer"
    else
        coldestRoomTemp = 10.0; coldestRoomName = "N/A"
    end

    cachedGhosts = ghosts; cachedOrbs = orbs; cachedGenerators = gens; cachedCursed = cursed
    cachedSLS = slsList; cachedWritingBooks = writingBooks; cachedEMFParts = emfParts
    slsPartName = bestSLSName

    local function autoSet(key, detected)
        if detected and manualEv[key]~=false then
            local c = 0
            for k,v in pairs(evidenceState) do
                if v and k~="Salt" and k~=key then c = c+1 end
            end
            if c<3 then evidenceState[key] = true end
        end
    end
    autoSet("EMF5", emfFound)
    autoSet("Writing", writingFound)
    autoSet("SLS", slsFound)
    autoSet("UV", uvFound)
    autoSet("SpiritBox", spiritFound or spiritBoxLatched)
    autoSet("GhostOrbs", orbFound)

    local realFreezing = false
    if roomLocked and lockedRoomTemp<=0 then realFreezing = true
    elseif thermoTemp~=nil and thermoTemp<=0 then realFreezing = true
    elseif not roomLocked and coldestRoomTemp and coldestRoomTemp<=0 then realFreezing = true end
    if manualEv.Freezing~=false then evidenceState.Freezing = realFreezing end
end

updateColdestRoom = function() end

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
print("[TAROT] 13. Scanner ready")

-- ==========================================
-- 15. UI UPDATE
-- ==========================================
local function updateUI()
    playerSanity = readPlayerSanityReal(player)
    local confirmed = {}
    local order = {"EMF5","Freezing","Writing","UV","GhostOrbs","SpiritBox","SLS","Water"}
    for i=1,#order do
        if evidenceState[order[i]] then table.insert(confirmed, order[i]) end
    end
    if #confirmed>3 then confirmed = {confirmed[1], confirmed[2], confirmed[3]} end

    local scores = {}
    for ghostName, ghostEvidences in pairs(GHOST_DATA) do
        local matchCount, mismatchCount = 0, 0
        for i=1,#ghostEvidences do
            local ev = ghostEvidences[i]
            if evidenceState[ev] then matchCount = matchCount+1 else mismatchCount = mismatchCount+1 end
        end
        for ev, isOn in pairs(evidenceState) do
            if isOn and ev~="Salt" then
                local found = false
                for i=1,#ghostEvidences do if ghostEvidences[i]==ev then found=true break end end
                if not found then mismatchCount = mismatchCount+1 end
            end
        end
        table.insert(scores, {name=ghostName, match=matchCount, mismatch=mismatchCount, total=#ghostEvidences})
    end
    table.sort(scores, function(a,b)
        if a.match~=b.match then return a.match>b.match end
        return a.mismatch<b.mismatch
    end)

    local topName, topConf, topTrait = "Scanning...", 0, ""
    if #confirmed>0 and scores[1] then
        topName = scores[1].name.." ("..scores[1].match.."/"..scores[1].total..")"
        topConf = math.floor((scores[1].match/math.max(1,scores[1].total))*100)
        topTrait = GHOST_TRAITS[scores[1].name] or ""
    end

    topPredLbl.Text = "Top Predicted: "..topName
    huntStatLbl.Text = huntActive and "Hunting Status: HUNTING!" or "Hunting Status: Calm (Safe)"
    huntStatLbl.TextColor3 = huntActive and Color3.fromRGB(255,90,110) or Color3.fromRGB(190,235,210)

    for key, data in pairs(evButtons) do
        local on = evidenceState[key] or false
        data.btn.Text = data.label..": "..(on and "YES" or "NO")
        data.btn.BackgroundColor3 = on and Color3.fromRGB(35,140,100) or Color3.fromRGB(28,15,44)
    end

    local displayTemp = (roomLocked and lockedRoomTemp) or thermoTemp or coldestRoomTemp or 0
    local lines = {
        "Freezing: "..(evidenceState.Freezing and "YES" or "NO")..string.format(" (%.1f C)",displayTemp),
        "EMF 5: "..(evidenceState.EMF5 and "YES" or "NO").." | "..emfPartName,
        "Writing: "..(evidenceState.Writing and "YES" or "NO"),
        "SLS: "..(evidenceState.SLS and "YES" or "NO").." | "..slsPartName,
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

    local special = ""
    if singingDetected then special = special.."Trait: Singing (Banshee)\n" end
    if flickerCount>=3 then special = special.."Trait: Light Flickers (Yama)\n" end
    if objectThrowCount>=2 then special = special.."Trait: Throws Objects (Poltergeist)\n" end
    if huntCount>=3 then special = special.."Trait: Aggressive Hunts (Demon)\n" end
    if revenantHint then special = special.."Trait: Fast Chase (Revenant)\n" end

    local top = {}
    for i = 1, math.min(5,#scores) do
        if #confirmed==0 or scores[i].match>=1 then
            local tr = GHOST_TRAITS[scores[i].name] or ""
            if #tr>24 then tr = tr:sub(1,24).."..." end
            table.insert(top, string.format("%d. %s (%d/%d) - %s", i, scores[i].name, scores[i].match, scores[i].total, tr))
        end
    end

    GuessLbl.Text =
        "Top: "..topName.." | Conf: "..topConf.."%\n"..
        "Trait: "..topTrait.."\n"..
        "Evidence: "..#confirmed.."/3 confirmed\n"..
        "Sanity: "..playerSanity.." | Hunts: "..huntCount.."\n"..
        "Top 5 Guesses:\n"..(#top>0 and table.concat(top,"\n") or "Waiting...").."\n"..
        special
end

EvidenceBtn.MouseButton1Click:Connect(function()
    evidenceOn = not evidenceOn
    EvidenceBtn.Text = evidenceOn and "Evidence Panel: ON" or "Evidence Panel: OFF"
    EvidenceBtn.BackgroundColor3 = evidenceOn and Color3.fromRGB(35,140,100) or Color3.fromRGB(55,18,85)
    if evidenceOn then openEvidencePanel()
    else if EvGui then EvGui:Destroy() EvGui = nil end end
end)
print("[TAROT] 14. UI update ready")

-- ==========================================
-- 16. MAIN LOOP (SCAN EVERY 7s + smart ESP trigger)
-- ==========================================
local lastScan, lastUI, lastHunt, lastESP, lastTracked, lastUnlock, lastRoomESP = 0,0,0,0,0,0,0
local firstIter = true

tSpawn(function()
    while true do
        local ok, err = pcall(function()
            if firstIter then
                firstIter = false
                print("[TAROT] 15. Main loop started (SCAN_INTERVAL="..SCAN_INTERVAL.."s)")
            end

            local currentTime = now()
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local h = char and char:FindFirstChildOfClass("Humanoid")

            -- Movement / Platform / Stamina
            if h then
                if isPlatformLifted and wallPart and wallTopY and wallCenterXZ and hrp then
                    if hrp.Anchored then hrp.Anchored = false end
                    local pos = hrp.Position
                    local half = (wallSize/2) - 3
                    local clampedX = math.clamp(pos.X, wallCenterXZ.X - half, wallCenterXZ.X + half)
                    local clampedZ = math.clamp(pos.Z, wallCenterXZ.Z - half, wallCenterXZ.Z + half)
                    if pos.Y < wallTopY + 2.6 then
                        hrp.CFrame = CFrame.new(clampedX, wallTopY+3.2, clampedZ) * hrp.CFrame.Rotation
                        hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
                    elseif clampedX~=pos.X or clampedZ~=pos.Z then
                        hrp.CFrame = CFrame.new(clampedX, pos.Y, clampedZ) * hrp.CFrame.Rotation
                    end
                    if h.PlatformStand then h.PlatformStand = false end
                    if h.MaxHealth<1000000000 then h.MaxHealth = 1000000000 end
                    if h.Health<999000000 then h.Health = 1000000000 end
                    if h.WalkSpeed~=curSpeed then h.WalkSpeed = curSpeed end
                    if not wallPart.Parent then pcall(function() wallPart.Parent = workspace end) end
                    if wallHighlight and not wallHighlight.Parent then wallHighlight.Parent = wallPart end
                    for i=1,#cachedGhosts do
                        local gp = getPart(cachedGhosts[i])
                        if gp then
                            local gpos = gp.Position
                            if math.abs(gpos.X-wallCenterXZ.X)<wallSize/2+5 and math.abs(gpos.Z-wallCenterXZ.Z)<wallSize/2+5 and gpos.Y>wallTopY-6 then
                                pcall(function()
                                    gp.CFrame = CFrame.new(gpos.X, (savedGroundCFrame and savedGroundCFrame.Position.Y-5) or (wallTopY-20), gpos.Z)
                                end)
                            end
                        end
                    end
                else
                    if curSpeed and h.WalkSpeed~=curSpeed then h.WalkSpeed = curSpeed end
                    if infiniteStaminaOn then
                        local stam = char:FindFirstChild("Stamina", true)
                        if stam and stam:IsA("NumberValue") then stam.Value = 100 end
                    end
                    if doubleStaminaOn then
                        local stam = char:FindFirstChild("Stamina", true)
                        if stam and stam:IsA("NumberValue") then stam.Value = math.max(stam.Value, 200) end
                    end
                end
            end

            -- SCAN every 7s OR when needScan is true
            if needScan or (currentTime - lastScan >= SCAN_INTERVAL) then
                needScan = false
                lastScan = currentTime
                pcall(scanEverything)
                -- Immediately sync ESP after scan if any ESP is on
                if espOn or ghostOn or genEspOn or orbOn or slsEspOn or emfEspOn or writingEspOn then
                    lastESP = currentTime
                    pcall(syncESP)
                end
            end

            -- Room ESP every 3s
            if currentTime - lastRoomESP >= 3 and roomOn then
                lastRoomESP = currentTime
                pcall(applyCoolestRoomESP)
            end

            -- ESP sync every 2s
            if currentTime - lastESP >= 2 and (espOn or ghostOn or genEspOn or orbOn or slsEspOn or emfEspOn or writingEspOn) then
                lastESP = currentTime
                pcall(syncESP)
            end

            -- Tracked label updates every 2s
            if currentTime - lastTracked >= 2 and next(tracked) then
                lastTracked = currentTime
                local myPos = hrp and hrp.Position
                if myPos then
                    for key, d in pairs(tracked) do
                        if not d.part or not d.part.Parent then
                            pcall(function()
                                if d.hl then d.hl:Destroy() end
                                if d.bb then d.bb:Destroy() end
                            end)
                            tracked[key] = nil
                        else
                            local p = getPart(d.part)
                            if p then
                                local dist = math.floor((p.Position-myPos).Magnitude)
                                if d.isGhostKind then
                                    local vel = math.floor(p.AssemblyLinearVelocity.Magnitude)
                                    d.label.Text = string.format("%s | %d studs | Spd:%d", d.modelName, dist, vel)
                                elseif d.kind=="sls" or d.kind=="emf" or d.kind=="gen" then
                                    d.label.Text = d.label.Text:gsub("%d+ studs", dist.." studs")
                                end
                            end
                        end
                    end
                end
            end

            -- UI update every 2s
            if currentTime - lastUI >= 2 then
                lastUI = currentTime
                pcall(updateUI)
            end

            -- Hunt detection every 1s
            if currentTime - lastHunt >= 1 and (huntOn or (unkillableEnabled and aiAutoTrigger)) then
                lastHunt = currentTime
                local state = getHuntState()
                local hunting = false
                local ghostNearTrigger = false
                local myPos = hrp and hrp.Position

                if state~=nil then
                    hunting = state
                elseif myPos then
                    for i=1,#cachedGhosts do
                        local p = getPart(cachedGhosts[i])
                        if p and p.Transparency<0.9 then
                            local dist = (p.Position-myPos).Magnitude
                            local vel = p.AssemblyLinearVelocity
                            local speed = vel.Magnitude
                            local dir = myPos - p.Position
                            if dir.Magnitude>0.1 then dir = dir.Unit else dir = Vector3.new(0,0,0) end
                            if dist<=75 and speed>6 and vel:Dot(dir)>3 then
                                hunting = true
                                if speed>20 then revenantHint = true end
                            end
                            if dist<=triggerDistance and (speed>4 or state==true) then
                                ghostNearTrigger = true
                            end
                        end
                    end
                end

                if huntOn then
                    if hunting then
                        lastSeenHunt = currentTime
                        if not huntActive then
                            huntActive = true; huntStart = currentTime; huntCount = huntCount+1
                            Banner.BackgroundColor3 = Color3.fromRGB(155,15,35)
                            BText.Text = "GHOST IS HUNTING"
                            BText.TextColor3 = Color3.new(1,1,1)
                            TimerLbl.Visible = true
                        end
                    elseif huntActive and currentTime-lastSeenHunt>3 then
                        huntActive = false
                        Banner.BackgroundColor3 = Color3.fromRGB(28,18,38)
                        BText.Text = "No Hunt Detected"
                        BText.TextColor3 = Color3.fromRGB(210,200,225)
                        TimerLbl.Visible = false
                        TimerLbl.Text = ""
                    end
                    if huntActive then TimerLbl.Text = string.format("Hunting: %.0fs", currentTime-huntStart) end
                end

                if unkillableEnabled and aiAutoTrigger then
                    if hunting or ghostNearTrigger then
                        lastSeenHunt = currentTime
                        if not autoLifted and not isPlatformLifted then
                            autoLifted = true
                            liftPlatformInstant()
                        end
                    elseif autoLifted and not hunting and not ghostNearTrigger and currentTime-lastSeenHunt>2.5 then
                        lowerPlatformSmooth()
                    end
                end
            end

            -- Gamepass unlock every 4s
            if currentTime - lastUnlock >= 4 and freePassOn then
                lastUnlock = currentTime
                pcall(applyJournalGamepassUnlock)
            end
        end)
        if not ok then
            warn("[TAROT UI] Main loop error:", err)
        end
        tWait(0.12)
    end
end)

RemoveBtn.MouseButton1Click:Connect(function()
    if isPlatformLifted then lowerPlatformInstant() end
    for _, d in pairs(tracked) do
        pcall(function()
            if d.hl then d.hl:Destroy() end
            if d.bb then d.bb:Destroy() end
        end)
    end
    pcall(function() BG:Destroy() end)
    if EvGui then pcall(function() EvGui:Destroy() end) end
    if UnkGui then pcall(function() UnkGui:Destroy() end) end
    pcall(function() Gui:Destroy() end)
    print("[TAROT UI] Unloaded.")
end)

print("[TAROT] 16. ALL DONE — v59.3 running")
print("[TAROT] Scan interval: "..SCAN_INTERVAL.."s | Ghost/SLS/Evidence FIXED")
