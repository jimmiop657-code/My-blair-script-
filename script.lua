print("Tarot Hub Script Loaded!")
-- ============================================
-- Manual Teleport Script
-- Adjustable Y (10-100), Tween or Instant
-- No ghost detection, no key
-- ============================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

-- ====== CONFIG ======
local MIN_Y = 10
local MAX_Y = 100
local DEFAULT_Y = 15
local USE_TWEEN = true      -- true = smooth, false = instant
local TWEEN_TIME = 0.4      -- seconds (only if USE_TWEEN = true)
-- ====================

local currentY = DEFAULT_Y

-- UI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "TarotHubUI"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 280, 0, 200)
MainFrame.Position = UDim2.new(0.5, -140, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, -20, 0, 30)
Title.Position = UDim2.new(0, 10, 0, 5)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Text = "Tarot Hub"
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true

-- Y value display + buttons
local YLabel = Instance.new("TextLabel", MainFrame)
YLabel.Size = UDim2.new(1, -20, 0, 25)
YLabel.Position = UDim2.new(0, 10, 0, 40)
YLabel.BackgroundTransparency = 1
YLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
YLabel.Text = "Y = " .. currentY
YLabel.Font = Enum.Font.Gotham
YLabel.TextScaled = true

local MinusBtn = Instance.new("TextButton", MainFrame)
MinusBtn.Size = UDim2.new(0, 60, 0, 30)
MinusBtn.Position = UDim2.new(0, 10, 0, 70)
MinusBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
MinusBtn.TextColor3 = Color3.new(1, 1, 1)
MinusBtn.Text = "-5"
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextScaled = true

local PlusBtn = Instance.new("TextButton", MainFrame)
PlusBtn.Size = UDim2.new(0, 60, 0, 30)
PlusBtn.Position = UDim2.new(0, 80, 0, 70)
PlusBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
PlusBtn.TextColor3 = Color3.new(1, 1, 1)
PlusBtn.Text = "+5"
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextScaled = true

local ModeBtn = Instance.new("TextButton", MainFrame)
ModeBtn.Size = UDim2.new(0, 120, 0, 30)
ModeBtn.Position = UDim2.new(0, 150, 0, 70)
ModeBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
ModeBtn.TextColor3 = Color3.new(1, 1, 1)
ModeBtn.Text = USE_TWEEN and "Mode: Tween" or "Mode: Instant"
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextScaled = true

local TPButton = Instance.new("TextButton", MainFrame)
TPButton.Size = UDim2.new(1, -20, 0, 45)
TPButton.Position = UDim2.new(0, 10, 0, 110)
TPButton.BackgroundColor3 = Color3.fromRGB(60, 130, 80)
TPButton.TextColor3 = Color3.new(1, 1, 1)
TPButton.Text = "Teleport Up"
TPButton.Font = Enum.Font.GothamBold
TPButton.TextScaled = true

local ResetBtn = Instance.new("TextButton", MainFrame)
ResetBtn.Size = UDim2.new(1, -20, 0, 30)
ResetBtn.Position = UDim2.new(0, 10, 0, 160)
ResetBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 60)
ResetBtn.TextColor3 = Color3.new(1, 1, 1)
ResetBtn.Text = "Reset Y to Default"
ResetBtn.Font = Enum.Font.Gotham
ResetBtn.TextScaled = true

-- Logic
local function updateYLabel()
    YLabel.Text = "Y = " .. currentY
end

MinusBtn.MouseButton1Click:Connect(function()
    currentY = math.max(MIN_Y, currentY - 5)
    updateYLabel()
end)

PlusBtn.MouseButton1Click:Connect(function()
    currentY = math.min(MAX_Y, currentY + 5)
    updateYLabel()
end)

ModeBtn.MouseButton1Click:Connect(function()
    USE_TWEEN = not USE_TWEEN
    ModeBtn.Text = USE_TWEEN and "Mode: Tween" or "Mode: Instant"
end)

ResetBtn.MouseButton1Click:Connect(function()
    currentY = DEFAULT_Y
    updateYLabel()
end)

local function teleportUp()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local target = CFrame.new(hrp.Position.X, currentY, hrp.Position.Z)

    if USE_TWEEN then
        local tween = TweenService:Create(hrp, TweenInfo.new(TWEEN_TIME, Enum.EasingStyle.Linear), {CFrame = target})
        tween:Play()
    else
        hrp.CFrame = target
    end
end

TPButton.MouseButton1Click:Connect(teleportUp)
