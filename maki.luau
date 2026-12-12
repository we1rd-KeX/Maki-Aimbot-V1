-- Place this LocalScript inside StarterPlayer > StarterPlayerScripts
-- Compiled Maki Aimbot v1: Loading Screen, UI, Aimbot Strength (1-55), SmoothLock + Smooth Adjust (1-100), Team/Enemy Check, Snappy Aim, Match Triggerbot & Enemy-Only ESP

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- Clean up previous instance if re-executed during testing
local existing = playerGui:FindFirstChild("MakiAimbot_v1")
if existing then
	existing:Destroy()
end

-- State
local State = {
	AimbotEnabled = false,
	SmoothLock = true,
	SmoothnessValue = 65, -- 1 to 100
	SnappyAim = true,
	TeamCheck = true,
	EnemyCheck = true,
	TriggerbotEnabled = false,
	AimbotStrength = 38,  -- 1 to 55
	FovScale = 14,        -- 1 to 22
	BoxESP = false,
	SkeletonESP = false,
	ReduceResources = false,
	SelectedColor = Color3.fromRGB(16, 235, 110),
	AutoSkip = (_G.MakiAutoSkip == true),
	IsHoldingLock = false,
	Minimized = false,
	LastTriggerShot = 0,
	LockedModel = nil :: Model?,
}

-- Theme Palette
local Theme = {
	BgDark = Color3.fromRGB(13, 17, 20),
	PanelBg = Color3.fromRGB(20, 26, 30),
	RowBg = Color3.fromRGB(26, 34, 39),
	Emerald = Color3.fromRGB(16, 235, 110),
	EmeraldDim = Color3.fromRGB(14, 130, 68),
	TextMain = Color3.fromRGB(240, 245, 242),
	TextSub = Color3.fromRGB(150, 165, 158),
	ToggleOff = Color3.fromRGB(45, 55, 60),
}

-- 12 ESP Colors
local ColorPalette = {
	Color3.fromRGB(239, 68, 68),   -- Red
	Color3.fromRGB(249, 115, 22),  -- Orange
	Color3.fromRGB(250, 204, 21),  -- Yellow
	Color3.fromRGB(16, 235, 110),  -- Emerald Green
	Color3.fromRGB(6, 182, 212),   -- Cyan
	Color3.fromRGB(59, 130, 246),  -- Blue
	Color3.fromRGB(139, 92, 246),  -- Purple
	Color3.fromRGB(217, 70, 239),  -- Magenta
	Color3.fromRGB(244, 63, 94),   -- Pink
	Color3.fromRGB(255, 255, 255), -- White
	Color3.fromRGB(148, 163, 184), -- Silver
	Color3.fromRGB(132, 204, 22),  -- Lime
}

-- Root ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MakiAimbot_v1"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Helper: UI Corner & Stroke
local function addCorner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function addStroke(parent: Instance, color: Color3, thickness: number, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- ============================================================================
-- FOV CIRCLE HUD
-- ============================================================================
local fovFrame = Instance.new("Frame")
fovFrame.Name = "FOVCircle"
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.fromScale(0.5, 0.5)
fovFrame.Size = UDim2.fromOffset(State.FovScale * 18, State.FovScale * 18)
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.Parent = screenGui
addCorner(fovFrame, 999)
local fovStroke = addStroke(fovFrame, State.SelectedColor, 1.8, 0.15)

-- ============================================================================
-- ESP OVERLAY CONTAINER
-- ============================================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "ESPOverlay"
espFolder.Parent = screenGui

-- ============================================================================
-- 1. LOADING SCREEN
-- ============================================================================
local loaderFrame = Instance.new("Frame")
loaderFrame.Name = "LoaderWindow"
loaderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
loaderFrame.Position = UDim2.fromScale(0.5, 0.5)
loaderFrame.Size = UDim2.fromOffset(420, 260)
loaderFrame.BackgroundColor3 = Theme.BgDark
loaderFrame.Parent = screenGui
addCorner(loaderFrame, 12)
addStroke(loaderFrame, Theme.Emerald, 1.5, 0.25)

local loaderTitle = Instance.new("TextLabel")
loaderTitle.Position = UDim2.fromOffset(20, 14)
loaderTitle.Size = UDim2.fromOffset(220, 28)
loaderTitle.BackgroundTransparency = 1
loaderTitle.Font = Enum.Font.GothamBold
loaderTitle.Text = "Maki Aimbot"
loaderTitle.TextColor3 = Theme.TextMain
loaderTitle.TextSize = 20
loaderTitle.TextXAlignment = Enum.TextXAlignment.Left
loaderTitle.Parent = loaderFrame

local loaderVer = Instance.new("TextLabel")
loaderVer.Position = UDim2.new(1, -60, 0, 14)
loaderVer.Size = UDim2.fromOffset(40, 28)
loaderVer.BackgroundTransparency = 1
loaderVer.Font = Enum.Font.GothamBold
loaderVer.Text = "v1"
loaderVer.TextColor3 = Theme.Emerald
loaderVer.TextSize = 18
loaderVer.TextXAlignment = Enum.TextXAlignment.Right
loaderVer.Parent = loaderFrame

-- Spinning Cyber Ring
local ringOuter = Instance.new("Frame")
ringOuter.AnchorPoint = Vector2.new(0.5, 0.5)
ringOuter.Position = UDim2.new(0.5, 0, 0, 96)
ringOuter.Size = UDim2.fromOffset(66, 66)
ringOuter.BackgroundTransparency = 1
ringOuter.Parent = loaderFrame
addCorner(ringOuter, 999)
addStroke(ringOuter, Theme.Emerald, 4, 0.1)

local ringInner = Instance.new("Frame")
ringInner.AnchorPoint = Vector2.new(0.5, 0.5)
ringInner.Position = UDim2.fromScale(0.5, 0.5)
ringInner.Size = UDim2.fromOffset(44, 44)
ringInner.BackgroundTransparency = 1
ringInner.Parent = ringOuter
addCorner(ringInner, 999)
addStroke(ringInner, Theme.EmeraldDim, 3, 0.2)

-- Progress Bar Track
local barBg = Instance.new("Frame")
barBg.AnchorPoint = Vector2.new(0.5, 0)
barBg.Position = UDim2.new(0.5, 0, 0, 146)
barBg.Size = UDim2.fromOffset(360, 10)
barBg.BackgroundColor3 = Theme.RowBg
barBg.Parent = loaderFrame
addCorner(barBg, 999)
addStroke(barBg, Theme.EmeraldDim, 1, 0.5)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.fromScale(0, 1)
barFill.BackgroundColor3 = Theme.Emerald
barFill.Parent = barBg
addCorner(barFill, 999)

local statusText = Instance.new("TextLabel")
statusText.AnchorPoint = Vector2.new(0.5, 0)
statusText.Position = UDim2.new(0.5, 0, 0, 162)
statusText.Size = UDim2.fromOffset(360, 20)
statusText.BackgroundTransparency = 1
statusText.Font = Enum.Font.Gotham
statusText.Text = "0% - Initializing Testing Modules..."
statusText.TextColor3 = Theme.TextSub
statusText.TextSize = 12
statusText.Parent = loaderFrame

-- Skip Button + Auto Skip Checkbox
local controlsHolder = Instance.new("Frame")
controlsHolder.AnchorPoint = Vector2.new(0.5, 0)
controlsHolder.Position = UDim2.new(0.5, 0, 0, 192)
controlsHolder.Size = UDim2.fromOffset(230, 30)
controlsHolder.BackgroundTransparency = 1
controlsHolder.Parent = loaderFrame

local skipBtn = Instance.new("TextButton")
skipBtn.Position = UDim2.fromOffset(0, 0)
skipBtn.Size = UDim2.fromOffset(96, 28)
skipBtn.BackgroundColor3 = Theme.PanelBg
skipBtn.Font = Enum.Font.GothamSemibold
skipBtn.Text = "✓  Skip"
skipBtn.TextColor3 = Theme.TextMain
skipBtn.TextSize = 13
skipBtn.Parent = controlsHolder
addCorner(skipBtn, 6)
addStroke(skipBtn, Theme.Emerald, 1.2, 0.2)

local autoSkipBtn = Instance.new("TextButton")
autoSkipBtn.Position = UDim2.fromOffset(112, 0)
autoSkipBtn.Size = UDim2.fromOffset(118, 28)
autoSkipBtn.BackgroundTransparency = 1
autoSkipBtn.Font = Enum.Font.Gotham
autoSkipBtn.Text = ""
autoSkipBtn.Parent = controlsHolder

local checkBox = Instance.new("Frame")
checkBox.Position = UDim2.fromOffset(0, 5)
checkBox.Size = UDim2.fromOffset(18, 18)
checkBox.BackgroundColor3 = State.AutoSkip and Theme.Emerald or Theme.RowBg
checkBox.Parent = autoSkipBtn
addCorner(checkBox, 4)
addStroke(checkBox, Theme.EmeraldDim, 1, 0.3)

local checkMark = Instance.new("TextLabel")
checkMark.Size = UDim2.fromScale(1, 1)
checkMark.BackgroundTransparency = 1
checkMark.Font = Enum.Font.GothamBold
checkMark.Text = State.AutoSkip and "✓" or ""
checkMark.TextColor3 = Theme.BgDark
checkMark.TextSize = 13
checkMark.Parent = checkBox

local autoSkipLabel = Instance.new("TextLabel")
autoSkipLabel.Position = UDim2.fromOffset(25, 0)
autoSkipLabel.Size = UDim2.fromOffset(90, 28)
autoSkipLabel.BackgroundTransparency = 1
autoSkipLabel.Font = Enum.Font.Gotham
autoSkipLabel.Text = "Auto Skip"
autoSkipLabel.TextColor3 = Theme.TextMain
autoSkipLabel.TextSize = 13
autoSkipLabel.TextXAlignment = Enum.TextXAlignment.Left
autoSkipLabel.Parent = autoSkipBtn

local loaderCredit = Instance.new("TextLabel")
loaderCredit.Position = UDim2.fromOffset(20, 232)
loaderCredit.Size = UDim2.fromOffset(200, 18)
loaderCredit.BackgroundTransparency = 1
loaderCredit.Font = Enum.Font.Gotham
loaderCredit.Text = "@tczexploits | YT"
loaderCredit.TextColor3 = Theme.EmeraldDim
loaderCredit.TextSize = 11
loaderCredit.TextXAlignment = Enum.TextXAlignment.Left
loaderCredit.Parent = loaderFrame

-- ============================================================================
-- 2. MAIN MENU WINDOW
-- ============================================================================
local MAIN_W = 464
local MAIN_H = 656

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.Size = UDim2.fromOffset(MAIN_W, MAIN_H)
mainFrame.BackgroundColor3 = Theme.BgDark
mainFrame.Visible = false
mainFrame.Parent = screenGui
addCorner(mainFrame, 12)
addStroke(mainFrame, Theme.Emerald, 1.8, 0.1)

-- Draggable Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = Theme.PanelBg
header.Parent = mainFrame
addCorner(header, 12)

local headerDivider = Instance.new("Frame")
headerDivider.Position = UDim2.new(0, 14, 1, -1)
headerDivider.Size = UDim2.new(1, -28, 0, 1)
headerDivider.BackgroundColor3 = Theme.EmeraldDim
headerDivider.BackgroundTransparency = 0.4
headerDivider.BorderSizePixel = 0
headerDivider.Parent = header

local mainTitle = Instance.new("TextLabel")
mainTitle.Position = UDim2.fromOffset(18, 9)
mainTitle.Size = UDim2.fromOffset(220, 28)
mainTitle.BackgroundTransparency = 1
mainTitle.Font = Enum.Font.GothamBold
mainTitle.Text = "Maki Aimbot"
mainTitle.TextColor3 = Theme.TextMain
mainTitle.TextSize = 20
mainTitle.TextXAlignment = Enum.TextXAlignment.Left
mainTitle.Parent = header

local mainVer = Instance.new("TextLabel")
mainVer.Position = UDim2.new(1, -60, 0, 16)
mainVer.Size = UDim2.fromOffset(42, 24)
mainVer.BackgroundTransparency = 1
mainVer.Font = Enum.Font.GothamBold
mainVer.Text = "v1"
mainVer.TextColor3 = Theme.Emerald
mainVer.TextSize = 18
mainVer.TextXAlignment = Enum.TextXAlignment.Right
mainVer.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Position = UDim2.new(1, -54, 0, 4)
minBtn.Size = UDim2.fromOffset(20, 16)
minBtn.BackgroundTransparency = 1
minBtn.Font = Enum.Font.GothamBold
minBtn.Text = "—"
minBtn.TextColor3 = Theme.TextSub
minBtn.TextSize = 11
minBtn.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Position = UDim2.new(1, -30, 0, 4)
closeBtn.Size = UDim2.fromOffset(20, 16)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "✕"
closeBtn.TextColor3 = Theme.TextSub
closeBtn.TextSize = 12
closeBtn.Parent = header

-- Dragging Logic
do
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Content Body
local content = Instance.new("Frame")
content.Name = "Content"
content.Position = UDim2.fromOffset(14, 54)
content.Size = UDim2.new(1, -28, 1, -86)
content.BackgroundTransparency = 1
content.Parent = mainFrame

-- Section Builder
local function createSection(name: string, yPos: number, height: number)
	local sec = Instance.new("Frame")
	sec.Position = UDim2.fromOffset(0, yPos)
	sec.Size = UDim2.new(1, 0, 0, height)
	sec.BackgroundColor3 = Theme.PanelBg
	sec.Parent = content
	addCorner(sec, 8)
	addStroke(sec, Theme.EmeraldDim, 1, 0.55)

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(12, 6)
	lbl.Size = UDim2.new(1, -24, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.Text = name
	lbl.TextColor3 = Theme.Emerald
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = sec

	return sec
end

-- Pill Toggle Builder
local function createToggle(parent: Instance, pos: UDim2, initial: boolean, callback: (boolean) -> ())
	local pill = Instance.new("TextButton")
	pill.Position = pos
	pill.Size = UDim2.fromOffset(44, 22)
	pill.BackgroundColor3 = initial and Theme.EmeraldDim or Theme.ToggleOff
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.Parent = parent
	addCorner(pill, 999)
	addStroke(pill, initial and Theme.Emerald or Theme.TextSub, 1, 0.4)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = initial and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
	knob.Size = UDim2.fromOffset(16, 16)
	knob.BackgroundColor3 = initial and Theme.Emerald or Theme.TextMain
	knob.Parent = pill
	addCorner(knob, 999)

	local value = initial
	pill.MouseButton1Click:Connect(function()
		value = not value
		TweenService:Create(pill, TweenInfo.new(0.15), {
			BackgroundColor3 = value and Theme.EmeraldDim or Theme.ToggleOff,
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = value and Theme.Emerald or Theme.TextMain,
		}):Play()
		callback(value)
	end)

	return pill
end

-- Slider Builder
local function createSlider(parent: Instance, yPos: number, labelText: string, minVal: number, maxVal: number, defaultVal: number, callback: (number) -> ())
	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(12, yPos)
	lbl.Size = UDim2.fromOffset(136, 24)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.Text = labelText
	lbl.TextColor3 = Theme.TextMain
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = parent

	local minLbl = Instance.new("TextLabel")
	minLbl.Position = UDim2.fromOffset(152, yPos)
	minLbl.Size = UDim2.fromOffset(26, 24)
	minLbl.BackgroundTransparency = 1
	minLbl.Font = Enum.Font.Gotham
	minLbl.Text = tostring(minVal)
	minLbl.TextColor3 = Theme.TextSub
	minLbl.TextSize = 12
	minLbl.Parent = parent

	local track = Instance.new("TextButton")
	track.Position = UDim2.fromOffset(184, yPos + 9)
	track.Size = UDim2.fromOffset(186, 6)
	track.BackgroundColor3 = Theme.RowBg
	track.Text = ""
	track.AutoButtonColor = false
	track.Parent = parent
	addCorner(track, 999)

	local initAlpha = (defaultVal - minVal) / (maxVal - minVal)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(initAlpha, 1)
	fill.BackgroundColor3 = Theme.Emerald
	fill.Parent = track
	addCorner(fill, 999)

	local badge = Instance.new("TextLabel")
	badge.AnchorPoint = Vector2.new(0.5, 0.5)
	badge.Position = UDim2.new(initAlpha, 0, 0.5, 0)
	badge.Size = UDim2.fromOffset(30, 18)
	badge.BackgroundColor3 = Theme.BgDark
	badge.Font = Enum.Font.GothamBold
	badge.Text = tostring(defaultVal)
	badge.TextColor3 = Theme.TextMain
	badge.TextSize = 11
	badge.Parent = track
	addCorner(badge, 4)
	addStroke(badge, Theme.EmeraldDim, 1, 0.3)

	local maxLbl = Instance.new("TextLabel")
	maxLbl.Position = UDim2.fromOffset(376, yPos)
	maxLbl.Size = UDim2.fromOffset(32, 24)
	maxLbl.BackgroundTransparency = 1
	maxLbl.Font = Enum.Font.Gotham
	maxLbl.Text = tostring(maxVal)
	maxLbl.TextColor3 = Theme.TextSub
	maxLbl.TextSize = 12
	maxLbl.Parent = parent

	local sliding = false
	local function updateFromInput(inputPos: Vector3)
		local relX = math.clamp((inputPos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local val = math.floor(minVal + relX * (maxVal - minVal) + 0.5)
		local snappedAlpha = (val - minVal) / (maxVal - minVal)
		fill.Size = UDim2.fromScale(snappedAlpha, 1)
		badge.Position = UDim2.new(snappedAlpha, 0, 0.5, 0)
		badge.Text = tostring(val)
		callback(val)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromInput(input.Position)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)
end

-- ----------------------------------------------------------------------------
-- SECTION 1: AIMBOT, FILTERS & TRIGGERBOT SETTINGS
-- ----------------------------------------------------------------------------
local aimSec = createSection("AIMBOT, FILTERS & TRIGGERBOT", 0, 326)

local aimLbl = Instance.new("TextLabel")
aimLbl.Position = UDim2.fromOffset(12, 26)
aimLbl.Size = UDim2.fromOffset(180, 18)
aimLbl.BackgroundTransparency = 1
aimLbl.Font = Enum.Font.GothamSemibold
aimLbl.Text = "Aimbot Toggle"
aimLbl.TextColor3 = Theme.TextMain
aimLbl.TextSize = 14
aimLbl.TextXAlignment = Enum.TextXAlignment.Left
aimLbl.Parent = aimSec

local aimSub = Instance.new("TextLabel")
aimSub.Position = UDim2.fromOffset(12, 44)
aimSub.Size = UDim2.fromOffset(280, 14)
aimSub.BackgroundTransparency = 1
aimSub.Font = Enum.Font.Gotham
aimSub.Text = "Status: OFF / Standby (Hold RMB or Q)"
aimSub.TextColor3 = Theme.TextSub
aimSub.TextSize = 11
aimSub.TextXAlignment = Enum.TextXAlignment.Left
aimSub.Parent = aimSec

createToggle(aimSec, UDim2.new(1, -58, 0, 30), State.AimbotEnabled, function(on)
	State.AimbotEnabled = on
	fovFrame.Visible = on
	if not on then
		State.LockedModel = nil
	end
	aimSub.Text = on and "Status: ON / Active (Hold RMB or Q)" or "Status: OFF / Standby (Hold RMB or Q)"
	aimSub.TextColor3 = on and Theme.Emerald or Theme.TextSub
end)

-- Aimbot Strength (1-55) Slider clearly visible right below Aimbot Toggle
createSlider(aimSec, 66, "Aimbot Strength", 1, 55, State.AimbotStrength, function(v)
	State.AimbotStrength = v
end)

-- SmoothLock & Snappy Aim toggles
local smoothLbl = Instance.new("TextLabel")
smoothLbl.Position = UDim2.fromOffset(12, 102)
smoothLbl.Size = UDim2.fromOffset(115, 22)
smoothLbl.BackgroundTransparency = 1
smoothLbl.Font = Enum.Font.GothamSemibold
smoothLbl.Text = "SmoothLock"
smoothLbl.TextColor3 = Theme.TextMain
smoothLbl.TextSize = 13
smoothLbl.TextXAlignment = Enum.TextXAlignment.Left
smoothLbl.Parent = aimSec

createToggle(aimSec, UDim2.fromOffset(128, 102), State.SmoothLock, function(on)
	State.SmoothLock = on
end)

local snappyLbl = Instance.new("TextLabel")
snappyLbl.Position = UDim2.fromOffset(220, 102)
snappyLbl.Size = UDim2.fromOffset(105, 22)
snappyLbl.BackgroundTransparency = 1
snappyLbl.Font = Enum.Font.GothamSemibold
snappyLbl.Text = "Snappy Aim"
snappyLbl.TextColor3 = Theme.TextMain
snappyLbl.TextSize = 13
snappyLbl.TextXAlignment = Enum.TextXAlignment.Left
snappyLbl.Parent = aimSec

createToggle(aimSec, UDim2.new(1, -58, 0, 102), State.SnappyAim, function(on)
	State.SnappyAim = on
end)

-- Smooth Adjust (1-100) directly under SmoothLock
createSlider(aimSec, 134, "Smooth Adjust", 1, 100, State.SmoothnessValue, function(v)
	State.SmoothnessValue = v
end)

-- Team Check & Enemy Check toggles
local teamLbl = Instance.new("TextLabel")
teamLbl.Position = UDim2.fromOffset(12, 170)
teamLbl.Size = UDim2.fromOffset(115, 22)
teamLbl.BackgroundTransparency = 1
teamLbl.Font = Enum.Font.GothamSemibold
teamLbl.Text = "Team Check"
teamLbl.TextColor3 = Theme.TextMain
teamLbl.TextSize = 13
teamLbl.TextXAlignment = Enum.TextXAlignment.Left
teamLbl.Parent = aimSec

createToggle(aimSec, UDim2.fromOffset(128, 170), State.TeamCheck, function(on)
	State.TeamCheck = on
end)

local enemyLbl = Instance.new("TextLabel")
enemyLbl.Position = UDim2.fromOffset(220, 170)
enemyLbl.Size = UDim2.fromOffset(105, 22)
enemyLbl.BackgroundTransparency = 1
enemyLbl.Font = Enum.Font.GothamSemibold
enemyLbl.Text = "Enemy Check"
enemyLbl.TextColor3 = Theme.TextMain
enemyLbl.TextSize = 13
enemyLbl.TextXAlignment = Enum.TextXAlignment.Left
enemyLbl.Parent = aimSec

createToggle(aimSec, UDim2.new(1, -58, 0, 170), State.EnemyCheck, function(on)
	State.EnemyCheck = on
end)

-- Triggerbot toggle (Match-only)
local trigLbl = Instance.new("TextLabel")
trigLbl.Position = UDim2.fromOffset(12, 204)
trigLbl.Size = UDim2.fromOffset(260, 22)
trigLbl.BackgroundTransparency = 1
trigLbl.Font = Enum.Font.GothamSemibold
trigLbl.Text = "Triggerbot (Match Only)"
trigLbl.TextColor3 = Theme.TextMain
trigLbl.TextSize = 13
trigLbl.TextXAlignment = Enum.TextXAlignment.Left
trigLbl.Parent = aimSec

createToggle(aimSec, UDim2.new(1, -58, 0, 204), State.TriggerbotEnabled, function(on)
	State.TriggerbotEnabled = on
end)

-- FOV Circle (1-22)
createSlider(aimSec, 240, "FOV Circle", 1, 22, State.FovScale, function(v)
	State.FovScale = v
	local diameter = v * 18
	fovFrame.Size = UDim2.fromOffset(diameter, diameter)
end)

-- ----------------------------------------------------------------------------
-- SECTION 2: ESP / VISUALS (ENEMY ONLY)
-- ----------------------------------------------------------------------------
local espSec = createSection("ESP / VISUALS (ENEMIES ONLY)", 336, 142)

local boxLbl = Instance.new("TextLabel")
boxLbl.Position = UDim2.fromOffset(12, 32)
boxLbl.Size = UDim2.fromOffset(140, 22)
boxLbl.BackgroundTransparency = 1
boxLbl.Font = Enum.Font.GothamSemibold
boxLbl.Text = "Box ESP"
boxLbl.TextColor3 = Theme.TextMain
boxLbl.TextSize = 13
boxLbl.TextXAlignment = Enum.TextXAlignment.Left
boxLbl.Parent = espSec

createToggle(espSec, UDim2.fromOffset(195, 32), State.BoxESP, function(on)
	State.BoxESP = on
end)

local skelLbl = Instance.new("TextLabel")
skelLbl.Position = UDim2.fromOffset(12, 68)
skelLbl.Size = UDim2.fromOffset(140, 22)
skelLbl.BackgroundTransparency = 1
skelLbl.Font = Enum.Font.GothamSemibold
skelLbl.Text = "Skeleton ESP"
skelLbl.TextColor3 = Theme.TextMain
skelLbl.TextSize = 13
skelLbl.TextXAlignment = Enum.TextXAlignment.Left
skelLbl.Parent = espSec

createToggle(espSec, UDim2.fromOffset(195, 68), State.SkeletonESP, function(on)
	State.SkeletonESP = on
end)

local colorLbl = Instance.new("TextLabel")
colorLbl.Position = UDim2.fromOffset(12, 106)
colorLbl.Size = UDim2.fromOffset(180, 22)
colorLbl.BackgroundTransparency = 1
colorLbl.Font = Enum.Font.GothamSemibold
colorLbl.Text = "ESP Color Selection"
colorLbl.TextColor3 = Theme.TextMain
colorLbl.TextSize = 13
colorLbl.TextXAlignment = Enum.TextXAlignment.Left
colorLbl.Parent = espSec

-- 12-Color Swatch Grid (4 columns x 3 rows)
local gridHolder = Instance.new("Frame")
gridHolder.Position = UDim2.new(1, -148, 0, 28)
gridHolder.Size = UDim2.fromOffset(136, 102)
gridHolder.BackgroundColor3 = Theme.RowBg
gridHolder.Parent = espSec
addCorner(gridHolder, 8)
addStroke(gridHolder, Theme.EmeraldDim, 1, 0.5)

local swatchButtons = {}
for idx, col in ipairs(ColorPalette) do
	local row = math.floor((idx - 1) / 4)
	local cIdx = (idx - 1) % 4

	local sw = Instance.new("TextButton")
	sw.Position = UDim2.fromOffset(8 + cIdx * 31, 8 + row * 30)
	sw.Size = UDim2.fromOffset(24, 24)
	sw.BackgroundColor3 = col
	sw.Text = ""
	sw.Parent = gridHolder
	addCorner(sw, 5)
	local stroke = addStroke(sw, Color3.new(1, 1, 1), 2, col == State.SelectedColor and 0 or 1)
	swatchButtons[idx] = stroke

	sw.MouseButton1Click:Connect(function()
		State.SelectedColor = col
		fovStroke.Color = col
		for _, st in ipairs(swatchButtons) do
			st.Transparency = 1
		end
		stroke.Transparency = 0
	end)
end

-- ----------------------------------------------------------------------------
-- SECTION 3: PERFORMANCE
-- ----------------------------------------------------------------------------
local perfSec = createSection("PERFORMANCE", 488, 72)

local perfLbl = Instance.new("TextLabel")
perfLbl.Position = UDim2.fromOffset(12, 26)
perfLbl.Size = UDim2.fromOffset(240, 18)
perfLbl.BackgroundTransparency = 1
perfLbl.Font = Enum.Font.GothamSemibold
perfLbl.Text = "Reduce Resources Taking"
perfLbl.TextColor3 = Theme.TextMain
perfLbl.TextSize = 13
perfLbl.TextXAlignment = Enum.TextXAlignment.Left
perfLbl.Parent = perfSec

local perfSub = Instance.new("TextLabel")
perfSub.Position = UDim2.fromOffset(12, 44)
perfSub.Size = UDim2.fromOffset(260, 14)
perfSub.BackgroundTransparency = 1
perfSub.Font = Enum.Font.Gotham
perfSub.Text = "Optimizes memory & render cycles"
perfSub.TextColor3 = Theme.TextSub
perfSub.TextSize = 11
perfSub.TextXAlignment = Enum.TextXAlignment.Left
perfSub.Parent = perfSec

createToggle(perfSec, UDim2.new(1, -58, 0, 32), State.ReduceResources, function(on)
	State.ReduceResources = on
end)

-- Footer
local footerCredit = Instance.new("TextLabel")
footerCredit.Position = UDim2.new(0, 16, 1, -24)
footerCredit.Size = UDim2.fromOffset(160, 16)
footerCredit.BackgroundTransparency = 1
footerCredit.Font = Enum.Font.Gotham
footerCredit.Text = "@tczexploits | YT"
footerCredit.TextColor3 = Theme.EmeraldDim
footerCredit.TextSize = 11
footerCredit.TextXAlignment = Enum.TextXAlignment.Left
footerCredit.Parent = mainFrame

local footerStatus = Instance.new("TextLabel")
footerStatus.Position = UDim2.new(1, -240, 1, -24)
footerStatus.Size = UDim2.fromOffset(224, 16)
footerStatus.BackgroundTransparency = 1
footerStatus.Font = Enum.Font.GothamSemibold
footerStatus.Text = "STATUS: RUNNING // DEV TEST MODE"
footerStatus.TextColor3 = Theme.Emerald
footerStatus.TextSize = 10
footerStatus.TextXAlignment = Enum.TextXAlignment.Right
footerStatus.Parent = mainFrame

-- Minimize & Close Controls
minBtn.MouseButton1Click:Connect(function()
	State.Minimized = not State.Minimized
	content.Visible = not State.Minimized
	footerCredit.Visible = not State.Minimized
	footerStatus.Visible = not State.Minimized
	mainFrame.Size = State.Minimized and UDim2.fromOffset(MAIN_W, 46) or UDim2.fromOffset(MAIN_W, MAIN_H)
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
end)

-- ============================================================================
-- LOADING SEQUENCE & SKIP LOGIC
-- ============================================================================
local skipped = false
local function finishLoading()
	if skipped then
		return
	end
	skipped = true
	loaderFrame.Visible = false
	mainFrame.Visible = true
end

skipBtn.MouseButton1Click:Connect(finishLoading)

autoSkipBtn.MouseButton1Click:Connect(function()
	State.AutoSkip = not State.AutoSkip
	_G.MakiAutoSkip = State.AutoSkip
	checkBox.BackgroundColor3 = State.AutoSkip and Theme.Emerald or Theme.RowBg
	checkMark.Text = State.AutoSkip and "✓" or ""
	if State.AutoSkip then
		finishLoading()
	end
end)

task.spawn(function()
	if State.AutoSkip then
		finishLoading()
		return
	end

	local steps = {
		{ pct = 24, msg = "Loading Aimbot Core..." },
		{ pct = 52, msg = "Building Visual ESP Buffers..." },
		{ pct = 68, msg = "Initializing Testing Modules..." },
		{ pct = 91, msg = "Applying Resource Optimizer..." },
		{ pct = 100, msg = "Ready!" },
	}

	local rot = 0
	local spinConn = RunService.RenderStepped:Connect(function(dt)
		rot = (rot + dt * 240) % 360
		ringOuter.Rotation = rot
	end)

	for _, step in ipairs(steps) do
		if skipped then
			break
		end
		TweenService:Create(barFill, TweenInfo.new(0.32), {
			Size = UDim2.fromScale(step.pct / 100, 1),
		}):Play()
		statusText.Text = string.format("%d%% - %s", step.pct, step.msg)
		task.wait(0.38)
	end

	spinConn:Disconnect()
	task.wait(0.15)
	finishLoading()
end)

-- ============================================================================
-- MATCH DETECTION, TEAM/ENEMY VALIDATION & TARGET COLLECTION
-- ============================================================================
local function isCurrentlyInMatch(): boolean
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart) :: BasePart?
	if not (char and hum and hum.Health > 0 and root) then
		return false
	end

	-- Respect explicit match attributes only when explicitly set to false
	if workspace:GetAttribute("InMatch") == false or workspace:GetAttribute("MatchActive") == false then
		return false
	end
	if localPlayer:GetAttribute("InMatch") == false then
		return false
	end

	-- Block if clearly on a Lobby / Menu / Intermission team
	if localPlayer.Team then
		local tName = string.lower(localPlayer.Team.Name)
		if string.find(tName, "lobby") or string.find(tName, "menu") or string.find(tName, "intermission") then
			return false
		end
	end

	return true
end

local function isSameTeam(plr: Player): boolean
	if not State.TeamCheck then
		return false
	end

	if localPlayer.Team ~= nil and plr.Team ~= nil then
		return localPlayer.Team == plr.Team
	end

	if localPlayer.TeamColor and plr.TeamColor and localPlayer.TeamColor ~= BrickColor.White() then
		return localPlayer.TeamColor == plr.TeamColor
	end

	return false
end

local function getValidEnemyModel(candidate: Instance?): Model?
	local current = candidate
	while current and current ~= workspace do
		if current:IsA("Model") and current ~= localPlayer.Character then
			local hum = current:FindFirstChildOfClass("Humanoid")
			local root = (current:FindFirstChild("HumanoidRootPart") or current:FindFirstChild("Head") or current.PrimaryPart) :: BasePart?
			if hum and hum.Health > 0 and root then
				local plr = Players:GetPlayerFromCharacter(current)
				local hasEnemyTag = CollectionService:HasTag(current, "Enemy")
				local hasAllyTag = CollectionService:HasTag(current, "Ally") or CollectionService:HasTag(current, "Teammate")

				if hasAllyTag then
					return nil
				end

				if plr then
					if isSameTeam(plr) then
						return nil
					end
					if State.EnemyCheck then
						return current
					end
				elseif hasEnemyTag then
					return current
				end
			end
		end
		current = current.Parent
	end
	return nil
end

local function getEnemyCharacters(): { Model }
	local list = {}
	local seen = {}

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and plr.Character then
			local enemyModel = getValidEnemyModel(plr.Character)
			if enemyModel and not seen[enemyModel] then
				seen[enemyModel] = true
				table.insert(list, enemyModel)
			end
		end
	end

	for _, npc in ipairs(CollectionService:GetTagged("Enemy")) do
		local enemyModel = getValidEnemyModel(npc)
		if enemyModel and not seen[enemyModel] then
			seen[enemyModel] = true
			table.insert(list, enemyModel)
		end
	end

	return list
end

local function hasLineOfSight(char: Model, targetPart: BasePart): boolean
	if State.ReduceResources then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { localPlayer.Character }

	local origin = camera.CFrame.Position
	local result = workspace:Raycast(origin, targetPart.Position - origin, params)
	return result ~= nil and result.Instance:IsDescendantOf(char)
end

local function isModelStillValid(model: Model?): (boolean, BasePart?)
	if not model or not model.Parent then
		return false, nil
	end
	local validEnemy = getValidEnemyModel(model)
	if not validEnemy then
		return false, nil
	end
	local hum = validEnemy:FindFirstChildOfClass("Humanoid")
	local aimPart = (validEnemy:FindFirstChild("Head") or validEnemy:FindFirstChild("HumanoidRootPart")) :: BasePart?
	if not (hum and hum.Health > 0 and aimPart) then
		return false, nil
	end
	if not hasLineOfSight(validEnemy, aimPart) then
		return false, nil
	end
	return true, aimPart
end

local function getBestEnemyTarget(): (Model?, BasePart?, number)
	local center = camera.ViewportSize / 2
	local radius = (State.FovScale * 18) / 2

	if State.LockedModel then
		local ok, lockedPart = isModelStillValid(State.LockedModel)
		if ok and lockedPart then
			local lPos, lOnScreen = camera:WorldToViewportPoint(lockedPart.Position)
			if lOnScreen then
				local lDist = (Vector2.new(lPos.X, lPos.Y) - center).Magnitude
				if lDist <= radius * 1.15 then
					return State.LockedModel, lockedPart, lDist
				end
			end
		end
		State.LockedModel = nil
	end

	local bestModel: Model? = nil
	local bestPart: BasePart? = nil
	local shortest = radius

	for _, char in ipairs(getEnemyCharacters()) do
		local hum = char:FindFirstChildOfClass("Humanoid")
		local aimPart = (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")) :: BasePart?
		if hum and hum.Health > 0 and aimPart then
			local pos, onScreen = camera:WorldToViewportPoint(aimPart.Position)
			if onScreen then
				local screenPt = Vector2.new(pos.X, pos.Y)
				local dist = (screenPt - center).Magnitude
				if dist < shortest and hasLineOfSight(char, aimPart) then
					shortest = dist
					bestModel = char
					bestPart = aimPart
				end
			end
		end
	end

	State.LockedModel = bestModel
	return bestModel, bestPart, shortest
end

local function triggerFireAction()
	local now = os.clock()
	if (now - State.LastTriggerShot) < 0.09 then
		return
	end
	State.LastTriggerShot = now

	local char = localPlayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end

	local center = camera.ViewportSize / 2
	if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
		pcall(function()
			mouse1press()
			task.delay(0.025, function()
				pcall(mouse1release)
			end)
		end)
		return
	end

	if typeof(mouse1click) == "function" then
		pcall(mouse1click)
		return
	end

	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 1)
			task.delay(0.025, function()
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 1)
				end)
			end)
		end)
	end
end

local function isEnemyUnderCrosshair(): boolean
	if not isCurrentlyInMatch() then
		return false
	end

	local char = localPlayer.Character
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, fovFrame, espFolder }

	local center = camera.ViewportSize / 2
	local rayFromScreen = camera:ViewportPointToRay(center.X, center.Y)

	-- Check center ray first, then slight fallback along look vector
	local result = workspace:Raycast(rayFromScreen.Origin, rayFromScreen.Direction * 800, params)
	if result and getValidEnemyModel(result.Instance) then
		return true
	end

	local lookResult = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * 800, params)
	if lookResult and getValidEnemyModel(lookResult.Instance) then
		return true
	end

	-- Also check if an enemy's screen bounding box / head sits directly under the center crosshair
	for _, enemyChar in ipairs(getEnemyCharacters()) do
		for _, partName in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart" }) do
			local part = enemyChar:FindFirstChild(partName) :: BasePart?
			if part then
				local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local delta = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
					local dist3D = (part.Position - camera.CFrame.Position).Magnitude
					local hitRadius = math.clamp(2200 / math.max(dist3D, 8), 10, 42)
					if delta <= hitRadius and hasLineOfSight(enemyChar, part) then
						return true
					end
				end
			end
		end
	end

	return false
end

local function runTriggerbot()
	if not State.TriggerbotEnabled then
		return
	end

	-- Avoid firing while hovering over our own menu
	local mousePos = UserInputService:GetMouseLocation()
	for _, g in ipairs(playerGui:GetGuiObjectsAtPosition(mousePos.X, mousePos.Y)) do
		if g:IsDescendantOf(mainFrame) and mainFrame.Visible then
			return
		end
		if g:IsDescendantOf(loaderFrame) and loaderFrame.Visible then
			return
		end
	end

	if isEnemyUnderCrosshair() then
		triggerFireAction()
	end
end

-- Input Handling:
-- * E or RightShift toggles the UI window (ignored while typing in a TextBox)
-- * Right Mouse Button (even when ADS sets gameProcessed = true) or Q holds Aim Lock
UserInputService.InputBegan:Connect(function(input, gp)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		State.IsHoldingLock = true
		return
	end

	if gp then
		return
	end

	if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.RightShift then
		mainFrame.Visible = not mainFrame.Visible
	elseif input.KeyCode == Enum.KeyCode.Q then
		State.IsHoldingLock = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 or input.KeyCode == Enum.KeyCode.Q then
		State.IsHoldingLock = false
		State.LockedModel = nil
	end
end)

-- ============================================================================
-- BOX & SKELETON ESP RENDERER (ENEMIES ONLY)
-- ============================================================================
local R15_BONES = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

local R6_BONES = {
	{ "Head", "Torso" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

local espPool = {}

local function getOrCreateESP(char: Model)
	if espPool[char] then
		return espPool[char]
	end

	local container = Instance.new("Folder")
	container.Parent = espFolder

	local box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.Visible = false
	box.Parent = container
	local stroke = addStroke(box, State.SelectedColor, 1.5, 0)

	local lines = {}
	for i = 1, 14 do
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.BackgroundColor3 = State.SelectedColor
		line.Visible = false
		line.Parent = container
		lines[i] = line
	end

	local entry = { Container = container, Box = box, Stroke = stroke, Lines = lines }
	espPool[char] = entry
	return entry
end

local function drawLine(line: Frame, p1: Vector2, p2: Vector2, color: Color3)
	local diff = p2 - p1
	local mid = (p1 + p2) / 2
	line.Position = UDim2.fromOffset(mid.X, mid.Y)
	line.Size = UDim2.fromOffset(diff.Magnitude, 1.5)
	line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
	line.BackgroundColor3 = color
	line.Visible = true
end

-- Run aimbot AFTER Camera update priority so custom FPS cameras don't overwrite it
RunService:UnbindFromRenderStep("MakiAimbotCamera")
RunService:BindToRenderStep("MakiAimbotCamera", Enum.RenderPriority.Last.Value, function(dt: number)
	if State.AimbotEnabled and State.IsHoldingLock then
		local _, target, screenDist = getBestEnemyTarget()
		if target then
			local strengthFactor = State.AimbotStrength / 55
			local speed = 6 + strengthFactor * 36
			if State.SnappyAim then
				speed *= 1.35
			end

			if State.SmoothLock then
				local smoothAlpha = State.SmoothnessValue / 100
				speed *= (0.25 + smoothAlpha * 1.15)
				if screenDist < 10 then
					speed *= (0.45 + smoothAlpha * 0.55)
				end
			end

			local alpha = 1 - math.exp(-speed * math.clamp(dt, 0.001, 0.05))
			local camPos = camera.CFrame.Position
			local goal = CFrame.lookAt(camPos, target.Position)
			camera.CFrame = camera.CFrame:Lerp(goal, alpha)

			if typeof(mousemoverel) == "function" then
				local screenPos, onScreen = camera:WorldToViewportPoint(target.Position)
				if onScreen then
					local center = camera.ViewportSize / 2
					local dx = (screenPos.X - center.X) * alpha
					local dy = (screenPos.Y - center.Y) * alpha
					mousemoverel(dx, dy)
				end
			end
		end
	else
		State.LockedModel = nil
	end

	runTriggerbot()
end)

local lastEspTick = 0
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	if State.ReduceResources and (now - lastEspTick) < (1 / 30) then
		return
	end
	lastEspTick = now

	local activeEnemies = {}
	if State.BoxESP or State.SkeletonESP then
		for _, char in ipairs(getEnemyCharacters()) do
			local hum = char:FindFirstChildOfClass("Humanoid")
			local root = (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart) :: BasePart?
			if hum and hum.Health > 0 and root then
				activeEnemies[char] = true
				local esp = getOrCreateESP(char)
				local rootPos, onScreen = camera:WorldToViewportPoint(root.Position)

				if onScreen then
					if State.BoxESP then
						local topPos = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
						local botPos = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
						local h = math.abs(botPos.Y - topPos.Y)
						local w = h * 0.62
						esp.Box.Position = UDim2.fromOffset(rootPos.X - w / 2, topPos.Y)
						esp.Box.Size = UDim2.fromOffset(w, h)
						esp.Stroke.Color = State.SelectedColor
						esp.Box.Visible = true
					else
						esp.Box.Visible = false
					end

					if State.SkeletonESP then
						local bones = char:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
						for i = 1, 14 do
							local pair = bones[i]
							local line = esp.Lines[i]
							if pair then
								local pA = char:FindFirstChild(pair[1]) :: BasePart?
								local pB = char:FindFirstChild(pair[2]) :: BasePart?
								if pA and pB then
									local sA, visA = camera:WorldToViewportPoint(pA.Position)
									local sB, visB = camera:WorldToViewportPoint(pB.Position)
									if visA and visB then
										drawLine(line, Vector2.new(sA.X, sA.Y), Vector2.new(sB.X, sB.Y), State.SelectedColor)
									else
										line.Visible = false
									end
								else
									line.Visible = false
								end
							else
								line.Visible = false
							end
						end
					else
						for _, line in ipairs(esp.Lines) do
							line.Visible = false
						end
					end
				else
					esp.Box.Visible = false
					for _, line in ipairs(esp.Lines) do
						line.Visible = false
					end
				end
			end
		end
	end

	for char, esp in pairs(espPool) do
		if not activeEnemies[char] then
			esp.Container:Destroy()
			espPool[char] = nil
		end
	end
end)
