print("Tarot Hub UI Test Loading...")

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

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
TweenService:Create(LFill, TweenInfo.new(3.2), {Size = UDim2.new(1,0,1,0)}):Play()
task.wait(3.5)
L:Destroy()

-- UI
local Gui = Instance.new("ScreenGui", game.CoreGui)
Gui.Name = "TarotHubUI"
Gui.ResetOnSpawn = false
Gui.DisplayOrder = 10

local Toggle = Instance.new("TextButton", Gui)
Toggle.Size = UDim2.new(0,44,0,44)
Toggle.Position = UDim2.new(0,20,0,80)
Toggle.BackgroundColor3 = Color3.fromRGB(30,10,45)
Toggle.BackgroundTransparency = 0.05
Toggle.TextColor3 = Color3.fromRGB(230,100,255)
Toggle.Text = "-"
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 26
Toggle.ZIndex = 5
Instance.new("UICorner",Toggle).CornerRadius = UDim.new(1,0)

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0,360,0,470)
Main.Position = UDim2.new(0.5,-180,0.08,0)
Main.BackgroundColor3 = Color3.fromRGB(16,6,26)
Main.BackgroundTransparency = 0.12
Main.Active = true
Main.Draggable = true
Main.ZIndex = 2
Instance.new("UICorner",Main).CornerRadius = UDim.new(0,16)
local St = Instance.new("UIStroke", Main)
St.Color = Color3.fromRGB(200,50,150)
St.Thickness = 2.5

Main.Size = UDim2.new(0,0,0,0)
local openInfo = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
TweenService:Create(Main, openInfo, {Size = UDim2.new(0,360,0,470)}):Play()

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
    b.BackgroundTransparency = 0.1
    b.TextColor3 = Color3.fromRGB(235,215,255)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.ZIndex = 4
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,6)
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

local HomeP = Instance.new("Frame", Content)
HomeP.Size = UDim2.new(1,0,1,0)
HomeP.BackgroundTransparency = 1
local HT = Instance.new("TextLabel", HomeP)
HT.Size = UDim2.new(1,0,0,45)
HT.Position = UDim2.new(0,0,0,20)
HT.BackgroundTransparency = 1
HT.TextColor3 = Color3.fromRGB(255,80,140)
HT.Text = "Welcome to Tarot Hub"
HT.Font = Enum.Font.GothamBold
HT.TextSize = 19
local RemoveBtn = Instance.new("TextButton", HomeP)
RemoveBtn.Size = UDim2.new(1,0,0,36)
RemoveBtn.Position = UDim2.new(0,0,0,120)
RemoveBtn.BackgroundColor3 = Color3.fromRGB(140,30,50)
RemoveBtn.TextColor3 = Color3.new(1,1,1)
RemoveBtn.Text = "Remove / Unload Tarot Hub"
RemoveBtn.Font = Enum.Font.GothamBold
RemoveBtn.TextSize = 14
Instance.new("UICorner",RemoveBtn).CornerRadius = UDim.new(0,8)

local MainP = Instance.new("Frame", Content)
MainP.Size = UDim2.new(1,0,1,0)
MainP.BackgroundTransparency = 1
MainP.Visible = false
local SpeedLabel = Instance.new("TextLabel", MainP)
SpeedLabel.Size = UDim2.new(1,0,0,22)
SpeedLabel.Position = UDim2.new(0,0,0,2)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextColor3 = Color3.fromRGB(230,200,255)
SpeedLabel.Text = "Speed: 16"
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.TextSize = 14
local MinusS = Instance.new("TextButton", MainP)
MinusS.Size = UDim2.new(0,90,0,32)
MinusS.Position = UDim2.new(0,0,0,28)
MinusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
MinusS.TextColor3 = Color3.new(1,1,1)
MinusS.Text = "-10"
MinusS.Font = Enum.Font.GothamBold
MinusS.TextSize = 14
Instance.new("UICorner",MinusS).CornerRadius = UDim.new(0,6)
local PlusS = Instance.new("TextButton", MainP)
PlusS.Size = UDim2.new(0,90,0,32)
PlusS.Position = UDim2.new(0,100,0,28)
PlusS.BackgroundColor3 = Color3.fromRGB(80,25,110)
PlusS.TextColor3 = Color3.new(1,1,1)
PlusS.Text = "+10"
PlusS.Font = Enum.Font.GothamBold
PlusS.TextSize = 14
Instance.new("UICorner",PlusS).CornerRadius = UDim.new(0,6)
local NVBtn = Instance.new("TextButton", MainP)
NVBtn.Size = UDim2.new(1,0,0,34)
NVBtn.Position = UDim2.new(0,0,0,68)
NVBtn.BackgroundColor3 = Color3.fromRGB(45,20,75)
NVBtn.TextColor3 = Color3.new(1,1,1)
NVBtn.Text = "Night Vision: OFF"
NVBtn.Font = Enum.Font.GothamBold
NVBtn.TextSize = 13
Instance.new("UICorner",NVBtn).CornerRadius = UDim.new(0,8)
local HuntBtn = Instance.new("TextButton", MainP)
HuntBtn.Size = UDim2.new(1,0,0,34)
HuntBtn.Position = UDim2.new(0,0,0,106)
HuntBtn.BackgroundColor3 = Color3.fromRGB(50,20,80)
HuntBtn.TextColor3 = Color3.new(1,1,1)
HuntBtn.Text = "Hunt Detect: OFF"
HuntBtn.Font = Enum.Font.GothamBold
HuntBtn.TextSize = 13
Instance.new("UICorner",HuntBtn).CornerRadius = UDim.new(0,8)
local RoomBtn = Instance.new("TextButton", MainP)
RoomBtn.Size = UDim2.new(1,0,0,34)
RoomBtn.Position = UDim2.new(0,0,0,144)
RoomBtn.BackgroundColor3 = Color3.fromRGB(45,20,75)
RoomBtn.TextColor3 = Color3.new(1,1,1)
RoomBtn.Text = "Freezing Room ESP: OFF"
RoomBtn.Font = Enum.Font.GothamBold
RoomBtn.TextSize = 13
Instance.new("UICorner",RoomBtn).CornerRadius = UDim.new(0,8)
local ResLbl = Instance.new("TextLabel", MainP)
ResLbl.Size = UDim2.new(1,0,0,20)
ResLbl.Position = UDim2.new(0,0,0,185)
ResLbl.BackgroundTransparency = 1
ResLbl.TextColor3 = Color3.fromRGB(255,100,160)
ResLbl.Text = "Made by jimmiop - All Rights Reserved"
ResLbl.Font = Enum.Font.GothamBold
ResLbl.TextSize = 11

local EspP = Instance.new("Frame", Content)
EspP.Size = UDim2.new(1,0,1,0)
EspP.BackgroundTransparency = 1
EspP.Visible = false
local CursedBtn = Instance.new("TextButton", EspP)
CursedBtn.Size = UDim2.new(1,0,0,36)
CursedBtn.Position = UDim2.new(0,0,0,6)
CursedBtn.BackgroundColor3 = Color3.fromRGB(50,20,80)
CursedBtn.TextColor3 = Color3.new(1,1,1)
CursedBtn.Text = "Cursed Items ESP: OFF"
CursedBtn.Font = Enum.Font.GothamBold
CursedBtn.TextSize = 14
Instance.new("UICorner",CursedBtn).CornerRadius = UDim.new(0,8)
local GhostBtn = Instance.new("TextButton", EspP)
GhostBtn.Size = UDim2.new(1,0,0,36)
GhostBtn.Position = UDim2.new(0,0,0,46)
GhostBtn.BackgroundColor3 = Color3.fromRGB(100,20,30)
GhostBtn.TextColor3 = Color3.new(1,1,1)
GhostBtn.Text = "Ghost ESP: OFF"
GhostBtn.Font = Enum.Font.GothamBold
GhostBtn.TextSize = 14
Instance.new("UICorner",GhostBtn).CornerRadius = UDim.new(0,8)
local OrbBtn = Instance.new("TextButton", EspP)
OrbBtn.Size = UDim2.new(1,0,0,36)
OrbBtn.Position = UDim2.new(0,0,0,86)
OrbBtn.BackgroundColor3 = Color3.fromRGB(45,20,75)
OrbBtn.TextColor3 = Color3.new(1,1,1)
OrbBtn.Text = "Ghost Orb ESP: OFF"
OrbBtn.Font = Enum.Font.GothamBold
OrbBtn.TextSize = 14
Instance.new("UICorner",OrbBtn).CornerRadius = UDim.new(0,8)

local EvP = Instance.new("Frame", Content)
EvP.Size = UDim2.new(1,0,1,0)
EvP.BackgroundTransparency = 1
EvP.Visible = false
local EvidenceBtn = Instance.new("TextButton", EvP)
EvidenceBtn.Size = UDim2.new(1,0,0,40)
EvidenceBtn.Position = UDim2.new(0,0,0,10)
EvidenceBtn.BackgroundColor3 = Color3.fromRGB(55,18,85)
EvidenceBtn.TextColor3 = Color3.new(1,1,1)
EvidenceBtn.Text = "Evidence Panel: OFF"
EvidenceBtn.Font = Enum.Font.GothamBold
EvidenceBtn.TextSize = 14
Instance.new("UICorner",EvidenceBtn).CornerRadius = UDim.new(0,8)

local MoreP = Instance.new("Frame", Content)
MoreP.Size = UDim2.new(1,0,1,0)
MoreP.BackgroundTransparency = 1
MoreP.Visible = false
local moreScroll = Instance.new("ScrollingFrame", MoreP)
moreScroll.Size = UDim2.new(1,0,1,0)
moreScroll.BackgroundTransparency = 1
moreScroll.ScrollBarThickness = 4
moreScroll.CanvasSize = UDim2.new(0,0,0,640)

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
    btn.Size = UDim2.new(1,-8,0,28)
    btn.Position = UDim2.new(0,4,0,yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50,20,80)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Text = label .. ": NO"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    Instance.new("UICorner",btn).CornerRadius = UDim.new(0,6)
    evButtons[key] = {btn=btn, label=label}
    yPos = yPos + 32
end

local GuessLbl = Instance.new("TextLabel", moreScroll)
GuessLbl.Size = UDim2.new(1,-8,0,200)
GuessLbl.Position = UDim2.new(0,4,0,yPos)
GuessLbl.BackgroundTransparency = 1
GuessLbl.TextColor3 = Color3.fromRGB(255,190,235)
GuessLbl.Text = "Smart Helper: Scanning..."
GuessLbl.Font = Enum.Font.GothamBold
GuessLbl.TextSize = 11
GuessLbl.TextWrapped = true
GuessLbl.TextXAlignment = Enum.TextXAlignment.Left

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
RemoveBtn.MouseButton1Click:Connect(function()
    if game.CoreGui:FindFirstChild("TarotHubUI") then game.CoreGui.TarotHubUI:Destroy() end
end)
print("Tarot Hub UI Test Loaded")
