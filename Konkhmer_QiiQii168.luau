local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")

local localPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = localPlayer:WaitForChild("PlayerGui")

pcall(function()
	local old = playerGui:FindFirstChild("KON_KHMER_Hub")
	if old then old:Destroy() end
end)

-- ================= CONFIG =================
local HUB_NAME = "KON KHMER"
local VERSION_TAG = "v20"
local SCRIPT_AUTHOR = "QIIQII168"
local TELEGRAM_HANDLE = "@qiiqii168"
local TELEGRAM_URL = "https://t.me/qiiqii168"
local SETTINGS_FILE = "QIIQII168_kon_khmer_v20.json"

local BASE_SPEED = 16
local BASE_JUMP_POWER = 50
local BASE_JUMP_HEIGHT = 7.2

local SAFE_KILLER_DIST = 28
local MAX_REVIVE_DIST = 450
local AUTO_REV_DELAY = 1.2

local BASE_NAME_W = 140
local BASE_NAME_H = 16
local BASE_NAME_TEXT = 10
local MIN_NAME_SCALE = 0.70
local MAX_NAME_SCALE = 1.50

local NAME_COLOR_SWATCHES = {
	{ name = "Auto", color = nil, swatch = Color3.fromRGB(145, 165, 225) },
	{ name = "Cyan", color = Color3.fromRGB(115, 225, 255), swatch = Color3.fromRGB(115, 225, 255) },
	{ name = "Lime", color = Color3.fromRGB(110, 245, 165), swatch = Color3.fromRGB(110, 245, 165) },
	{ name = "Gold", color = Color3.fromRGB(255, 215, 95), swatch = Color3.fromRGB(255, 215, 95) },
	{ name = "Pink", color = Color3.fromRGB(255, 145, 205), swatch = Color3.fromRGB(255, 145, 205) },
	{ name = "White", color = Color3.fromRGB(248, 250, 255), swatch = Color3.fromRGB(248, 250, 255) },
	{ name = "Crimson", color = Color3.fromRGB(255, 85, 105), swatch = Color3.fromRGB(255, 85, 105) },
}

local KILLER_COLOR_SWATCHES = {
	{ name = "Crimson", color = Color3.fromRGB(255, 85, 105), swatch = Color3.fromRGB(255, 85, 105) },
	{ name = "Gold", color = Color3.fromRGB(255, 215, 95), swatch = Color3.fromRGB(255, 215, 95) },
	{ name = "Pink", color = Color3.fromRGB(255, 125, 205), swatch = Color3.fromRGB(255, 125, 205) },
	{ name = "Violet", color = Color3.fromRGB(190, 130, 255), swatch = Color3.fromRGB(190, 130, 255) },
	{ name = "Orange", color = Color3.fromRGB(255, 150, 80), swatch = Color3.fromRGB(255, 150, 80) },
	{ name = "Cyan", color = Color3.fromRGB(115, 225, 255), swatch = Color3.fromRGB(115, 225, 255) },
	{ name = "White", color = Color3.fromRGB(248, 250, 255), swatch = Color3.fromRGB(248, 250, 255) },
}

local THEMES = {
	{ name = "Dark Slate", accent = Color3.fromRGB(235, 52, 72), brand = Color3.fromRGB(245, 248, 255) },
	{ name = "Red-Black", accent = Color3.fromRGB(235, 52, 72), brand = Color3.fromRGB(255, 115, 130) },
	{ name = "Blue-Gold", accent = Color3.fromRGB(245, 192, 58), brand = Color3.fromRGB(255, 215, 95) },
	{ name = "RGB Neon", accent = Color3.fromRGB(255, 65, 130), brand = Color3.fromRGB(150, 255, 220) },
}

local SPEED_OPTS = {
	{ label = "1x", mult = 1.0 },
	{ label = "1.5x", mult = 1.5 },
	{ label = "2x", mult = 2.0 },
	{ label = "3x", mult = 3.0 },
}

local JUMP_OPTS = {
	{ label = "1x", mult = 1.0 },
	{ label = "1.5x", mult = 1.5 },
	{ label = "2x", mult = 2.0 },
}

local ALERT_OPTS = {
	{ label = "20m", studs = 20 },
	{ label = "35m", studs = 35 },
	{ label = "60m", studs = 60 },
}

local FILTER_OPTS = { "All", "Killer", "Survivor" }
local KIND_OPTS = { "All", "Event", "Func" }
local SCALE_OPTS = {
	{ label = "85%", scale = 0.85 },
	{ label = "100%", scale = 1.0 },
	{ label = "115%", scale = 1.15 },
}

local ALPHA_OPTS = { 0.25, 0.45, 0.65 }

local state = {
	themeIdx = 1,
	speedIdx = 1,
	jumpIdx = 1,
	alertIdx = 2,
	filterIdx = 1,
	kindIdx = 1,
	scaleIdx = 1,
	alphaIdx = 2,
	nameColorIdx = 1,
	killerColorIdx = 1,
	nameScale = 1.0,
	mirrorGlass = false,
	speedMult = 1.0,
	speedLock = false,
	jumpMult = 1.0,
	jumpLock = false,
	fullbright = false,
	infJump = false,
	antiAfk = false,
	radar = false,
	soundAlert = false,
	alertBanner = true,
	nameEsp = false,
	boxEsp = false,
	exitEsp = false,
	tracer = false,
	freeCam = false,
	highlightKiller = true,
	autoRevive = false,
	autoCopyRemote = false,
	autoSave = true,
	panelOpen = true,
	tab = "Home",
	navSearch = "",
	plrSearch = "",
	remSearch = "",
}

local savedCFrame = nil
local freeCamCF = nil
local pinnedUserId = nil
local spectatePlr = nil
local followPlr = nil
local visuals = {}
local exitVisuals = {}
local playerRows = {}
local remoteRows = {}
local scannedRemotes = {}
local tracerFrames = {}
local radarDots = {}
local lastWorldScan = 0
local lastListRefresh = 0
local lastJumpTime = 0
local lastAlertTime = 0
local lastFollowTime = 0
local lastAutoRevTime = 0
local rescueBusy = false
local notifSeq = 0
local fps = 60
local unloaded = false

local origLight = {
	b = Lighting.Brightness,
	t = Lighting.ClockTime,
	f = Lighting.FogEnd,
	s = Lighting.GlobalShadows,
}

local alertSound = Instance.new("Sound")
alertSound.SoundId = "rbxassetid://9118823101"
alertSound.Volume = 0.65
pcall(function() alertSound.Parent = SoundService end)

local function copyText(txt)
	if type(setclipboard) == "function" then
		pcall(function() setclipboard(tostring(txt)) end)
		return true
	elseif type(toclipboard) == "function" then
		pcall(function() toclipboard(tostring(txt)) end)
		return true
	end
	return false
end

local function saveConfig(force)
	if not state.autoSave and not force then return end
	local encoded = HttpService:JSONEncode(state)
	pcall(function() localPlayer:SetAttribute("KK_V20_CFG", encoded) end)
	if type(writefile) == "function" then
		pcall(function() writefile(SETTINGS_FILE, encoded) end)
	end
end

local function loadConfig()
	local raw = nil
	if type(isfile) == "function" and type(readfile) == "function" then
		pcall(function()
			if isfile(SETTINGS_FILE) then raw = readfile(SETTINGS_FILE) end
		end)
	end
	if type(raw) ~= "string" then
		pcall(function() raw = localPlayer:GetAttribute("KK_V20_CFG") end)
	end
	if type(raw) == "string" then
		local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok and type(dec) == "table" then
			for k, v in pairs(dec) do
				if state[k] ~= nil and type(v) == type(state[k]) then
					state[k] = v
				end
			end
		end
	end
end

pcall(loadConfig)
-- ការពារកុំឱ្យ Auto Revive បើកដោយស្វ័យប្រវត្តិពេល execute ដំបូង (ការពារលោតទៅ Vote Map)
state.autoRevive = false
state.freeCam = false
state.nameScale = math.clamp(tonumber(state.nameScale) or 1.0, MIN_NAME_SCALE, MAX_NAME_SCALE)
state.nameColorIdx = math.clamp(math.floor(tonumber(state.nameColorIdx) or 1), 1, #NAME_COLOR_SWATCHES)
state.killerColorIdx = math.clamp(math.floor(tonumber(state.killerColorIdx) or 1), 1, #KILLER_COLOR_SWATCHES)

-- ================= GUI ROOT =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KON_KHMER_Hub"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local tracerLayer = Instance.new("Frame")
tracerLayer.Size = UDim2.new(1, 0, 1, 0)
tracerLayer.BackgroundTransparency = 1
tracerLayer.ZIndex = 1
tracerLayer.Parent = screenGui

local openBtn = Instance.new("ImageButton")
openBtn.Size = UDim2.new(0, 44, 0, 44)
openBtn.Position = UDim2.new(0.5, -22, 0.03, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
openBtn.Active = true
openBtn.Draggable = true
openBtn.ZIndex = 10
openBtn.Parent = screenGui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Color = Color3.fromRGB(235, 52, 72)
openStroke.Thickness = 2

local openLbl = Instance.new("TextLabel")
openLbl.Size = UDim2.new(1, 0, 1, 0)
openLbl.BackgroundTransparency = 1
openLbl.Text = "KK"
openLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
openLbl.TextSize = 12
openLbl.Font = Enum.Font.GothamBold
openLbl.Parent = openBtn

-- Notification Box (Middle-Right Edge)
local notifLbl = Instance.new("TextLabel")
notifLbl.Size = UDim2.new(0, 176, 0, 24)
notifLbl.Position = UDim2.new(1, -186, 0.5, -12)
notifLbl.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
notifLbl.BackgroundTransparency = 0.12
notifLbl.TextColor3 = Color3.fromRGB(242, 247, 255)
notifLbl.TextSize = 9
notifLbl.Font = Enum.Font.GothamBold
notifLbl.TextTruncate = Enum.TextTruncate.AtEnd
notifLbl.Visible = false
notifLbl.ZIndex = 14
notifLbl.Parent = screenGui
Instance.new("UICorner", notifLbl).CornerRadius = UDim.new(0, 6)
local notifStroke = Instance.new("UIStroke", notifLbl)
notifStroke.Color = Color3.fromRGB(54, 118, 235)
notifStroke.Thickness = 1

local function notify(msg, isEnabledState)
	if unloaded then return end
	notifSeq = notifSeq + 1
	local seq = notifSeq
	notifLbl.Text = " " .. tostring(msg)
	if isEnabledState == true then
		notifStroke.Color = Color3.fromRGB(62, 220, 130)
		notifLbl.TextColor3 = Color3.fromRGB(190, 255, 215)
	elseif isEnabledState == false then
		notifStroke.Color = Color3.fromRGB(235, 72, 92)
		notifLbl.TextColor3 = Color3.fromRGB(255, 195, 202)
	else
		notifStroke.Color = Color3.fromRGB(54, 118, 235)
		notifLbl.TextColor3 = Color3.fromRGB(242, 247, 255)
	end
	notifLbl.Visible = true
	task.delay(2, function()
		if not unloaded and notifSeq == seq then notifLbl.Visible = false end
	end)
end

local function notifyToggle(label, enabled)
	notify(string.format("%s : %s", tostring(label), enabled and "ON" or "OFF"), enabled)
end

local alertLbl = Instance.new("TextLabel")
alertLbl.Size = UDim2.new(0, 210, 0, 20)
alertLbl.Position = UDim2.new(0.5, -105, 0.09, 0)
alertLbl.BackgroundColor3 = Color3.fromRGB(185, 24, 42)
alertLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
alertLbl.TextSize = 9
alertLbl.Font = Enum.Font.GothamBold
alertLbl.Visible = false
alertLbl.ZIndex = 12
alertLbl.Parent = screenGui
Instance.new("UICorner", alertLbl).CornerRadius = UDim.new(0, 6)

local radarFrame = Instance.new("Frame")
radarFrame.Size = UDim2.new(0, 80, 0, 80)
radarFrame.Position = UDim2.new(1, -92, 0.14, 0)
radarFrame.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
radarFrame.BackgroundTransparency = 0.2
radarFrame.Active = true
radarFrame.Draggable = true
radarFrame.Visible = state.radar
radarFrame.ZIndex = 9
radarFrame.Parent = screenGui
Instance.new("UICorner", radarFrame).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", radarFrame).Color = Color3.fromRGB(64, 196, 255)

local radarDotSelf = Instance.new("Frame")
radarDotSelf.Size = UDim2.new(0, 6, 0, 6)
radarDotSelf.Position = UDim2.new(0.5, -3, 0.5, -3)
radarDotSelf.BackgroundColor3 = Color3.fromRGB(255, 255, 110)
radarDotSelf.BorderSizePixel = 0
radarDotSelf.ZIndex = 11
radarDotSelf.Parent = radarFrame
Instance.new("UICorner", radarDotSelf).CornerRadius = UDim.new(1, 0)

-- Main Window (Draggable Mirror Glass + Draggable Sheen)
local mainWin = Instance.new("Frame")
mainWin.Size = UDim2.new(0, 446, 0, 304)
mainWin.Position = UDim2.new(0.03, 0, 0.14, 0)
mainWin.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
mainWin.BackgroundTransparency = 0
mainWin.BorderSizePixel = 0
mainWin.ClipsDescendants = true
mainWin.Active = true
mainWin.Draggable = true
mainWin.Visible = state.panelOpen
mainWin.ZIndex = 4
mainWin.Parent = screenGui
Instance.new("UICorner", mainWin).CornerRadius = UDim.new(0, 12)
local winStroke = Instance.new("UIStroke", mainWin)
winStroke.Color = Color3.fromRGB(34, 38, 50)
winStroke.Thickness = 1.2

local uiScale = Instance.new("UIScale")
uiScale.Scale = (SCALE_OPTS[state.scaleIdx] and SCALE_OPTS[state.scaleIdx].scale) or 0.85
uiScale.Parent = mainWin

-- Mirror Glass Sheen Layer (Draggable Reflection Light)
local mirrorSheen = Instance.new("Frame")
mirrorSheen.Name = "MirrorSheen"
mirrorSheen.Size = UDim2.new(1.5, 0, 1.5, 0)
mirrorSheen.Position = UDim2.new(-0.25, 0, -0.25, 0)
mirrorSheen.BackgroundColor3 = Color3.fromRGB(225, 242, 255)
mirrorSheen.BackgroundTransparency = 0.86
mirrorSheen.BorderSizePixel = 0
mirrorSheen.ZIndex = 9
mirrorSheen.Visible = false
mirrorSheen.Parent = mainWin

local sheenGrad = Instance.new("UIGradient")
sheenGrad.Rotation = 35
sheenGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0.00, 0.96),
	NumberSequenceKeypoint.new(0.32, 0.68),
	NumberSequenceKeypoint.new(0.50, 0.36),
	NumberSequenceKeypoint.new(0.68, 0.68),
	NumberSequenceKeypoint.new(1.00, 0.96),
})
sheenGrad.Parent = mirrorSheen

-- Sidebar
local sideBar = Instance.new("Frame")
sideBar.Size = UDim2.new(0, 116, 1, 0)
sideBar.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
sideBar.BorderSizePixel = 0
sideBar.ZIndex = 5
sideBar.Parent = mainWin

local brandLbl = Instance.new("TextLabel")
brandLbl.Size = UDim2.new(1, -14, 0, 14)
brandLbl.Position = UDim2.new(0, 8, 0, 7)
brandLbl.BackgroundTransparency = 1
brandLbl.Text = HUB_NAME
brandLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
brandLbl.TextSize = 11
brandLbl.Font = Enum.Font.GothamBold
brandLbl.TextXAlignment = Enum.TextXAlignment.Left
brandLbl.ZIndex = 6
brandLbl.Parent = sideBar

local subLbl = Instance.new("TextLabel")
subLbl.Size = UDim2.new(1, -14, 0, 11)
subLbl.Position = UDim2.new(0, 8, 0, 21)
subLbl.BackgroundTransparency = 1
subLbl.Text = VERSION_TAG .. " • " .. SCRIPT_AUTHOR
subLbl.TextColor3 = Color3.fromRGB(125, 135, 156)
subLbl.TextSize = 8
subLbl.Font = Enum.Font.Gotham
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.ZIndex = 6
subLbl.Parent = sideBar

local navSearchBox = Instance.new("TextBox")
navSearchBox.Size = UDim2.new(1, -14, 0, 18)
navSearchBox.Position = UDim2.new(0, 7, 0, 36)
navSearchBox.BackgroundColor3 = Color3.fromRGB(21, 24, 32)
navSearchBox.TextColor3 = Color3.fromRGB(238, 242, 252)
navSearchBox.PlaceholderText = "Search..."
navSearchBox.PlaceholderColor3 = Color3.fromRGB(120, 130, 152)
navSearchBox.Text = ""
navSearchBox.ClearTextOnFocus = false
navSearchBox.TextSize = 9
navSearchBox.Font = Enum.Font.Gotham
navSearchBox.ZIndex = 6
navSearchBox.Parent = sideBar
Instance.new("UICorner", navSearchBox).CornerRadius = UDim.new(0, 5)

local navNames = { "Home", "General", "Items", "Remotes", "Settings" }
local navButtons = {}
for i, name in ipairs(navNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -14, 0, 20)
	b.Position = UDim2.new(0, 7, 0, 58 + (i - 1) * 23)
	b.BackgroundColor3 = Color3.fromRGB(15, 17, 23)
	b.TextColor3 = Color3.fromRGB(170, 178, 198)
	b.Text = "  " .. name
	b.TextSize = 9
	b.Font = Enum.Font.GothamBold
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.BorderSizePixel = 0
	b.ZIndex = 6
	b.Parent = sideBar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	navButtons[name] = b
end

local tgBtn = Instance.new("TextButton")
tgBtn.Size = UDim2.new(1, -14, 0, 18)
tgBtn.Position = UDim2.new(0, 7, 1, -60)
tgBtn.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
tgBtn.TextColor3 = Color3.fromRGB(190, 205, 232)
tgBtn.Text = "Copy " .. TELEGRAM_HANDLE
tgBtn.TextSize = 8
tgBtn.Font = Enum.Font.GothamBold
tgBtn.ZIndex = 6
tgBtn.Parent = sideBar
Instance.new("UICorner", tgBtn).CornerRadius = UDim.new(0, 5)

local footerCard = Instance.new("Frame")
footerCard.Size = UDim2.new(1, -14, 0, 34)
footerCard.Position = UDim2.new(0, 7, 1, -38)
footerCard.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
footerCard.BorderSizePixel = 0
footerCard.ZIndex = 6
footerCard.Parent = sideBar
Instance.new("UICorner", footerCard).CornerRadius = UDim.new(0, 6)

local footerTxt = Instance.new("TextLabel")
footerTxt.Size = UDim2.new(1, -10, 1, 0)
footerTxt.Position = UDim2.new(0, 6, 0, 0)
footerTxt.BackgroundTransparency = 1
footerTxt.Text = SCRIPT_AUTHOR .. "\n" .. TELEGRAM_HANDLE
footerTxt.TextColor3 = Color3.fromRGB(225, 232, 248)
footerTxt.TextSize = 8
footerTxt.Font = Enum.Font.GothamBold
footerTxt.TextXAlignment = Enum.TextXAlignment.Left
footerTxt.ZIndex = 7
footerTxt.Parent = footerCard

-- Right Area
local rightArea = Instance.new("Frame")
rightArea.Size = UDim2.new(1, -116, 1, 0)
rightArea.Position = UDim2.new(0, 116, 0, 0)
rightArea.BackgroundColor3 = Color3.fromRGB(14, 16, 21)
rightArea.BorderSizePixel = 0
rightArea.ZIndex = 5
rightArea.Parent = mainWin

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 26)
topBar.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
topBar.BorderSizePixel = 0
topBar.ZIndex = 6
topBar.Parent = rightArea

local tabCycleBtn = Instance.new("TextButton")
tabCycleBtn.Size = UDim2.new(0, 102, 0, 18)
tabCycleBtn.Position = UDim2.new(0, 8, 0.5, -9)
tabCycleBtn.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
tabCycleBtn.TextColor3 = Color3.fromRGB(238, 242, 252)
tabCycleBtn.Text = "  Home       v"
tabCycleBtn.TextSize = 9
tabCycleBtn.Font = Enum.Font.GothamBold
tabCycleBtn.TextXAlignment = Enum.TextXAlignment.Left
tabCycleBtn.ZIndex = 7
tabCycleBtn.Parent = topBar
Instance.new("UICorner", tabCycleBtn).CornerRadius = UDim.new(0, 5)

local mirrorTopBtn = Instance.new("TextButton")
mirrorTopBtn.Size = UDim2.new(0, 46, 0, 18)
mirrorTopBtn.Position = UDim2.new(1, -114, 0.5, -9)
mirrorTopBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
mirrorTopBtn.TextColor3 = Color3.fromRGB(185, 225, 255)
mirrorTopBtn.Text = "Mirror"
mirrorTopBtn.TextSize = 8
mirrorTopBtn.Font = Enum.Font.GothamBold
mirrorTopBtn.ZIndex = 7
mirrorTopBtn.Parent = topBar
Instance.new("UICorner", mirrorTopBtn).CornerRadius = UDim.new(0, 5)

local scaleTopBtn = Instance.new("TextButton")
scaleTopBtn.Size = UDim2.new(0, 34, 0, 18)
scaleTopBtn.Position = UDim2.new(1, -64, 0.5, -9)
scaleTopBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
scaleTopBtn.TextColor3 = Color3.fromRGB(220, 226, 242)
scaleTopBtn.Text = "85%"
scaleTopBtn.TextSize = 9
scaleTopBtn.Font = Enum.Font.GothamBold
scaleTopBtn.ZIndex = 7
scaleTopBtn.Parent = topBar
Instance.new("UICorner", scaleTopBtn).CornerRadius = UDim.new(0, 5)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 18)
closeBtn.Position = UDim2.new(1, -26, 0.5, -9)
closeBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
closeBtn.TextColor3 = Color3.fromRGB(220, 226, 242)
closeBtn.Text = "×"
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.ZIndex = 7
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local pageTitleLbl = Instance.new("TextLabel")
pageTitleLbl.Size = UDim2.new(1, -16, 0, 15)
pageTitleLbl.Position = UDim2.new(0, 8, 0, 28)
pageTitleLbl.BackgroundTransparency = 1
pageTitleLbl.Text = "Home"
pageTitleLbl.TextColor3 = Color3.fromRGB(242, 245, 255)
pageTitleLbl.TextSize = 11
pageTitleLbl.Font = Enum.Font.GothamBold
pageTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
pageTitleLbl.ZIndex = 6
pageTitleLbl.Parent = rightArea

local contentHost = Instance.new("Frame")
contentHost.Size = UDim2.new(1, 0, 1, -60)
contentHost.Position = UDim2.new(0, 0, 0, 44)
contentHost.BackgroundTransparency = 1
contentHost.ZIndex = 6
contentHost.Parent = rightArea

local bottomBar = Instance.new("Frame")
bottomBar.Size = UDim2.new(1, 0, 0, 16)
bottomBar.Position = UDim2.new(0, 0, 1, -16)
bottomBar.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
bottomBar.BorderSizePixel = 0
bottomBar.ZIndex = 7
bottomBar.Parent = rightArea

local bottomL = Instance.new("TextLabel")
bottomL.Size = UDim2.new(0.6, -8, 1, 0)
bottomL.Position = UDim2.new(0, 8, 0, 0)
bottomL.BackgroundTransparency = 1
bottomL.Text = HUB_NAME .. " " .. VERSION_TAG .. " • " .. SCRIPT_AUTHOR
bottomL.TextColor3 = Color3.fromRGB(130, 138, 158)
bottomL.TextSize = 8
bottomL.Font = Enum.Font.Gotham
bottomL.TextXAlignment = Enum.TextXAlignment.Left
bottomL.ZIndex = 8
bottomL.Parent = bottomBar

local bottomR = Instance.new("TextLabel")
bottomR.Size = UDim2.new(0.4, -8, 1, 0)
bottomR.Position = UDim2.new(0.6, 0, 0, 0)
bottomR.BackgroundTransparency = 1
bottomR.Text = TELEGRAM_HANDLE
bottomR.TextColor3 = Color3.fromRGB(130, 138, 158)
bottomR.TextSize = 8
bottomR.Font = Enum.Font.Gotham
bottomR.TextXAlignment = Enum.TextXAlignment.Right
bottomR.ZIndex = 8
bottomR.Parent = bottomBar

-- ================= CARD & WIDGET HELPERS =================
local cardRegistry = {}

local function makeCard(parent, title, col, yPos, bodyH)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(0.5, -10, 0, 20 + bodyH)
	card.Position = (col == 1) and UDim2.new(0, 7, 0, yPos) or UDim2.new(0.5, 3, 0, yPos)
	card.BackgroundColor3 = Color3.fromRGB(18, 20, 27)
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 7
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", card)
	st.Color = Color3.fromRGB(32, 36, 48)

	local hdr = Instance.new("TextButton")
	hdr.Size = UDim2.new(1, 0, 0, 20)
	hdr.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	hdr.Text = ""
	hdr.BorderSizePixel = 0
	hdr.ZIndex = 8
	hdr.Parent = card

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -22, 1, 0)
	tLbl.Position = UDim2.new(0, 7, 0, 0)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = Color3.fromRGB(238, 242, 252)
	tLbl.TextSize = 9
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.ZIndex = 9
	tLbl.Parent = hdr

	local arr = Instance.new("TextLabel")
	arr.Size = UDim2.new(0, 14, 1, 0)
	arr.Position = UDim2.new(1, -16, 0, 0)
	arr.BackgroundTransparency = 1
	arr.Text = "^"
	arr.TextColor3 = Color3.fromRGB(155, 165, 188)
	arr.TextSize = 9
	arr.Font = Enum.Font.GothamBold
	arr.ZIndex = 9
	arr.Parent = hdr

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, 0, 0, bodyH)
	body.Position = UDim2.new(0, 0, 0, 20)
	body.BackgroundTransparency = 1
	body.ZIndex = 8
	body.Parent = card

	table.insert(cardRegistry, { card = card, hdr = hdr, st = st })

	local open = true
	hdr.MouseButton1Click:Connect(function()
		open = not open
		body.Visible = open
		arr.Text = open and "^" or "v"
		card.Size = UDim2.new(0.5, -10, 0, open and (20 + bodyH) or 20)
	end)

	return card, body
end

local function makeCheckbox(parent, text, yPos, initVal, onClick)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 17)
	btn.Position = UDim2.new(0, 6, 0, yPos)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.ZIndex = 9
	btn.Parent = parent

	local box = Instance.new("Frame")
	box.Size = UDim2.new(0, 11, 0, 11)
	box.Position = UDim2.new(0, 0, 0.5, -5.5)
	box.BackgroundColor3 = initVal and Color3.fromRGB(54, 118, 235) or Color3.fromRGB(27, 30, 40)
	box.BorderSizePixel = 0
	box.ZIndex = 10
	box.Parent = btn
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)

	local mark = Instance.new("TextLabel")
	mark.Size = UDim2.new(1, 0, 1, 0)
	mark.BackgroundTransparency = 1
	mark.Text = "✓"
	mark.TextColor3 = Color3.fromRGB(255, 255, 255)
	mark.TextSize = 8
	mark.Font = Enum.Font.GothamBold
	mark.Visible = initVal
	mark.ZIndex = 11
	mark.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0)
	lbl.Position = UDim2.new(0, 16, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = initVal and Color3.fromRGB(242, 246, 255) or Color3.fromRGB(175, 184, 204)
	lbl.TextSize = 9
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.ZIndex = 10
	lbl.Parent = btn

	local function setVisual(v)
		box.BackgroundColor3 = v and Color3.fromRGB(54, 118, 235) or Color3.fromRGB(27, 30, 40)
		mark.Visible = v
		lbl.TextColor3 = v and Color3.fromRGB(242, 246, 255) or Color3.fromRGB(175, 184, 204)
	end

	btn.MouseButton1Click:Connect(function()
		if onClick then onClick(setVisual) end
	end)

	return setVisual
end

local function makeDropdown(parent, leftLbl, yPos, initVal, onClick)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 17)
	btn.Position = UDim2.new(0, 6, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	btn.Text = ""
	btn.BorderSizePixel = 0
	btn.ZIndex = 9
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
	Instance.new("UIStroke", btn).Color = Color3.fromRGB(38, 43, 58)

	local lTxt = Instance.new("TextLabel")
	lTxt.Size = UDim2.new(0.45, -4, 1, 0)
	lTxt.Position = UDim2.new(0, 6, 0, 0)
	lTxt.BackgroundTransparency = 1
	lTxt.Text = leftLbl
	lTxt.TextColor3 = Color3.fromRGB(145, 155, 178)
	lTxt.TextSize = 8
	lTxt.Font = Enum.Font.Gotham
	lTxt.TextXAlignment = Enum.TextXAlignment.Left
	lTxt.ZIndex = 10
	lTxt.Parent = btn

	local rTxt = Instance.new("TextLabel")
	rTxt.Size = UDim2.new(0.55, -14, 1, 0)
	rTxt.Position = UDim2.new(0.45, 0, 0, 0)
	rTxt.BackgroundTransparency = 1
	rTxt.Text = tostring(initVal)
	rTxt.TextColor3 = Color3.fromRGB(238, 242, 252)
	rTxt.TextSize = 8
	rTxt.Font = Enum.Font.GothamBold
	rTxt.TextXAlignment = Enum.TextXAlignment.Right
	rTxt.TextTruncate = Enum.TextTruncate.AtEnd
	rTxt.ZIndex = 10
	rTxt.Parent = btn

	local chev = Instance.new("TextLabel")
	chev.Size = UDim2.new(0, 10, 1, 0)
	chev.Position = UDim2.new(1, -11, 0, 0)
	chev.BackgroundTransparency = 1
	chev.Text = "v"
	chev.TextColor3 = Color3.fromRGB(150, 160, 182)
	chev.TextSize = 8
	chev.Font = Enum.Font.GothamBold
	chev.ZIndex = 10
	chev.Parent = btn

	local function setText(v)
		rTxt.Text = tostring(v)
	end

	btn.MouseButton1Click:Connect(function()
		if onClick then onClick(setText) end
	end)

	return setText
end

local function makeSlider(parent, label, yPos, initRatio, onRatioChange)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -12, 0, 20)
	holder.Position = UDim2.new(0, 6, 0, yPos)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 9
	holder.Parent = parent

	local topLbl = Instance.new("TextLabel")
	topLbl.Size = UDim2.new(0.55, 0, 0, 10)
	topLbl.Position = UDim2.new(0, 0, 0, 0)
	topLbl.BackgroundTransparency = 1
	topLbl.Text = label
	topLbl.TextColor3 = Color3.fromRGB(165, 175, 198)
	topLbl.TextSize = 8
	topLbl.Font = Enum.Font.GothamBold
	topLbl.TextXAlignment = Enum.TextXAlignment.Left
	topLbl.ZIndex = 10
	topLbl.Parent = holder

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0.45, 0, 0, 10)
	valLbl.Position = UDim2.new(0.55, 0, 0, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.Text = string.format("%.2fx", state.nameScale)
	valLbl.TextColor3 = Color3.fromRGB(235, 242, 255)
	valLbl.TextSize = 8
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.ZIndex = 10
	valLbl.Parent = holder

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, 0, 0, 7)
	track.Position = UDim2.new(0, 0, 0, 11)
	track.BackgroundColor3 = Color3.fromRGB(26, 30, 42)
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.ZIndex = 10
	track.Parent = holder
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local clampedRatio = math.clamp(initRatio or 0.375, 0, 1)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(clampedRatio, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(54, 118, 235)
	fill.BorderSizePixel = 0
	fill.ZIndex = 11
	fill.Parent = track
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 9, 0, 9)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(clampedRatio, 0, 0.5, 0)
	knob.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
	knob.BorderSizePixel = 0
	knob.ZIndex = 12
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local dragging = false

	local function applyRatio(r, persist)
		local cr = math.clamp(r, 0, 1)
		fill.Size = UDim2.new(cr, 0, 1, 0)
		knob.Position = UDim2.new(cr, 0, 0.5, 0)
		if onRatioChange then onRatioChange(cr, valLbl, persist) end
	end

	local function updateFromInput(input)
		local absPos = track.AbsolutePosition.X
		local absW = math.max(1, track.AbsoluteSize.X)
		applyRatio((input.Position.X - absPos) / absW, false)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput(input)
		end
	end)

	track.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			applyRatio((input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), true)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			saveConfig(false)
		end
	end)

	return function(newScale)
		local s = math.clamp(tonumber(newScale) or 1.0, MIN_NAME_SCALE, MAX_NAME_SCALE)
		local r = (s - MIN_NAME_SCALE) / (MAX_NAME_SCALE - MIN_NAME_SCALE)
		fill.Size = UDim2.new(r, 0, 1, 0)
		knob.Position = UDim2.new(r, 0, 0.5, 0)
		valLbl.Text = string.format("%.2fx", s)
	end
end

local function makeColorSwatches(parent, label, yPos, palette, initIdx, onSelect)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -12, 0, 20)
	holder.Position = UDim2.new(0, 6, 0, yPos)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 9
	holder.Parent = parent

	local lLbl = Instance.new("TextLabel")
	lLbl.Size = UDim2.new(0.45, 0, 0, 9)
	lLbl.Position = UDim2.new(0, 0, 0, 0)
	lLbl.BackgroundTransparency = 1
	lLbl.Text = label
	lLbl.TextColor3 = Color3.fromRGB(165, 175, 198)
	lLbl.TextSize = 8
	lLbl.Font = Enum.Font.GothamBold
	lLbl.TextXAlignment = Enum.TextXAlignment.Left
	lLbl.ZIndex = 10
	lLbl.Parent = holder

	local activeLbl = Instance.new("TextLabel")
	activeLbl.Size = UDim2.new(0.55, 0, 0, 9)
	activeLbl.Position = UDim2.new(0.45, 0, 0, 0)
	activeLbl.BackgroundTransparency = 1
	local curOpt = palette[initIdx] or palette[1]
	activeLbl.Text = curOpt.name
	activeLbl.TextColor3 = curOpt.swatch
	activeLbl.TextSize = 8
	activeLbl.Font = Enum.Font.GothamBold
	activeLbl.TextXAlignment = Enum.TextXAlignment.Right
	activeLbl.ZIndex = 10
	activeLbl.Parent = holder

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 11)
	row.Position = UDim2.new(0, 0, 0, 9)
	row.BackgroundTransparency = 1
	row.ZIndex = 10
	row.Parent = holder

	local layout = Instance.new("UIListLayout", row)
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	local dotBtns = {}
	local function highlightIdx(idx)
		for i, item in ipairs(dotBtns) do
			local isSel = (i == idx)
			item.stroke.Color = isSel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(30, 34, 46)
			item.stroke.Thickness = isSel and 1.5 or 0.8
			item.btn.Size = isSel and UDim2.new(0, 11, 0, 11) or UDim2.new(0, 9, 0, 9)
		end
		local chosen = palette[idx] or palette[1]
		activeLbl.Text = chosen.name
		activeLbl.TextColor3 = chosen.swatch
	end

	for i, opt in ipairs(palette) do
		local dot = Instance.new("TextButton")
		dot.Size = UDim2.new(0, 9, 0, 9)
		dot.BackgroundColor3 = opt.swatch
		dot.Text = ""
		dot.AutoButtonColor = false
		dot.BorderSizePixel = 0
		dot.LayoutOrder = i
		dot.ZIndex = 11
		dot.Parent = row
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
		local st = Instance.new("UIStroke", dot)
		st.Color = Color3.fromRGB(30, 34, 46)
		st.Thickness = 0.8
		table.insert(dotBtns, { btn = dot, stroke = st })

		dot.MouseButton1Click:Connect(function()
			highlightIdx(i)
			if onSelect then onSelect(i) end
		end)
	end

	highlightIdx(initIdx)
	return highlightIdx
end

local function makeBtn(parent, txt, yPos, bg, fg)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -12, 0, 17)
	b.Position = UDim2.new(0, 6, 0, yPos)
	b.BackgroundColor3 = bg or Color3.fromRGB(26, 30, 40)
	b.TextColor3 = fg or Color3.fromRGB(235, 240, 252)
	b.Text = txt
	b.TextSize = 9
	b.Font = Enum.Font.GothamBold
	b.TextTruncate = Enum.TextTruncate.AtEnd
	b.ZIndex = 9
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	return b
end

local function makeInput(parent, ph, yPos)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -12, 0, 16)
	box.Position = UDim2.new(0, 6, 0, yPos)
	box.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
	box.TextColor3 = Color3.fromRGB(240, 246, 255)
	box.PlaceholderText = ph
	box.PlaceholderColor3 = Color3.fromRGB(110, 120, 142)
	box.Text = ""
	box.ClearTextOnFocus = false
	box.TextSize = 8
	box.Font = Enum.Font.Gotham
	box.ZIndex = 9
	box.Parent = parent
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
	return box
end

local function makeInfo(parent, txt, yPos)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -12, 0, 12)
	l.Position = UDim2.new(0, 6, 0, yPos)
	l.BackgroundTransparency = 1
	l.Text = txt
	l.TextColor3 = Color3.fromRGB(135, 145, 168)
	l.TextSize = 8
	l.Font = Enum.Font.Gotham
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.ZIndex = 9
	l.Parent = parent
	return l
end

-- ================= PAGES =================
local pages = {}
for _, name in ipairs(navNames) do
	local p = Instance.new("ScrollingFrame")
	p.Size = UDim2.new(1, 0, 1, 0)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 2
	p.CanvasSize = UDim2.new(0, 0, 0, 380)
	p.Visible = (name == state.tab)
	p.ZIndex = 6
	p.Parent = contentHost
	pages[name] = p
end

-- HOME
local _, hL = makeCard(pages.Home, "Hub Overview", 1, 2, 140)
makeInfo(hL, HUB_NAME .. " " .. VERSION_TAG .. " by " .. SCRIPT_AUTHOR, 3)
local hStats = makeInfo(hL, "FPS: 60 | Alive: 0 | Exits: 0", 17)
local hCopyTg = makeBtn(hL, "Copy Telegram", 33, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))
local hHideOpen = makeBtn(hL, "Hide KK Icon : OFF", 53)
local hGoSet = makeBtn(hL, "Go To Settings", 73)

local _, hR = makeCard(pages.Home, "Server Actions", 2, 2, 140)
local hRejoin = makeBtn(hR, "Rejoin Server", 3, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))
local hHop = makeBtn(hR, "Server Hop", 23)
makeInfo(hR, "PlaceId: " .. tostring(game.PlaceId), 45)

-- GENERAL
local _, gL = makeCard(pages.General, "Movement", 1, 2, 212)
local moveInfo = makeInfo(gL, "SPD: 1x (16) | JMP: 1x", 2)
local setSpdLockVis, setSpdDropTxt, setJmpLockVis, setJmpDropTxt

setSpdLockVis = makeCheckbox(gL, "Lock Speed", 16, state.speedLock, function(sv)
	state.speedLock = not state.speedLock
	if state.speedLock and state.speedMult <= 1 then state.speedMult = 1.5
	elseif not state.speedLock then state.speedMult = 1.0 end
	sv(state.speedLock)
	moveInfo.Text = string.format("SPD: %.2gx (%g) | JMP: %.2gx", state.speedMult, BASE_SPEED * state.speedMult, state.jumpMult)
	notifyToggle("Lock Speed", state.speedLock)
	saveConfig(false)
end)

setSpdDropTxt = makeDropdown(gL, "Speed", 35, SPEED_OPTS[state.speedIdx].label, function(st)
	state.speedIdx = (state.speedIdx % #SPEED_OPTS) + 1
	local opt = SPEED_OPTS[state.speedIdx]
	state.speedMult = opt.mult
	state.speedLock = opt.mult > 1
	setSpdLockVis(state.speedLock)
	st(opt.label)
	moveInfo.Text = string.format("SPD: %.2gx (%g) | JMP: %.2gx", state.speedMult, BASE_SPEED * state.speedMult, state.jumpMult)
	notify("Speed : " .. opt.label, opt.mult > 1)
	saveConfig(false)
end)

local spdBox = makeInput(gL, "Custom speed (e.g. 24)", 55)
local spdApply = makeBtn(gL, "Apply Speed", 73, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))

setJmpLockVis = makeCheckbox(gL, "Lock Jump", 93, state.jumpLock, function(sv)
	state.jumpLock = not state.jumpLock
	if state.jumpLock and state.jumpMult <= 1 then state.jumpMult = 1.5
	elseif not state.jumpLock then state.jumpMult = 1.0 end
	sv(state.jumpLock)
	moveInfo.Text = string.format("SPD: %.2gx (%g) | JMP: %.2gx", state.speedMult, BASE_SPEED * state.speedMult, state.jumpMult)
	notifyToggle("Lock Jump", state.jumpLock)
	saveConfig(false)
end)

setJmpDropTxt = makeDropdown(gL, "Jump", 112, JUMP_OPTS[state.jumpIdx].label, function(st)
	state.jumpIdx = (state.jumpIdx % #JUMP_OPTS) + 1
	local opt = JUMP_OPTS[state.jumpIdx]
	state.jumpMult = opt.mult
	state.jumpLock = opt.mult > 1
	setJmpLockVis(state.jumpLock)
	st(opt.label)
	moveInfo.Text = string.format("SPD: %.2gx (%g) | JMP: %.2gx", state.speedMult, BASE_SPEED * state.speedMult, state.jumpMult)
	notify("Jump : " .. opt.label, opt.mult > 1)
	saveConfig(false)
end)

local jmpBox = makeInput(gL, "Custom jump (e.g. 75)", 132)
local jmpApply = makeBtn(gL, "Apply Jump", 150, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))

local savePosB = makeBtn(gL, "Save Pos", 171)
savePosB.Size = UDim2.new(0.5, -8, 0, 17)
local tpPosB = makeBtn(gL, "TP Saved", 171)
tpPosB.Size = UDim2.new(0.5, -8, 0, 17)
tpPosB.Position = UDim2.new(0.5, 2, 0, 171)
local respawnB = makeBtn(gL, "Quick Respawn", 191, Color3.fromRGB(115, 34, 44), Color3.fromRGB(255, 225, 228))

local _, gR1 = makeCard(pages.General, "World & Presets", 2, 2, 130)
local setFbVis = makeCheckbox(gR1, "Fullbright", 3, state.fullbright, function(sv)
	state.fullbright = not state.fullbright
	sv(state.fullbright)
	pcall(function()
		if state.fullbright then
			Lighting.Brightness = 2.5; Lighting.ClockTime = 14; Lighting.FogEnd = 100000; Lighting.GlobalShadows = false
		else
			Lighting.Brightness = origLight.b; Lighting.ClockTime = origLight.t; Lighting.FogEnd = origLight.f; Lighting.GlobalShadows = origLight.s
		end
	end)
	notifyToggle("Fullbright", state.fullbright)
	saveConfig(false)
end)
local setInfVis = makeCheckbox(gR1, "Infinite Jump", 22, state.infJump, function(sv)
	state.infJump = not state.infJump; sv(state.infJump); notifyToggle("Infinite Jump", state.infJump); saveConfig(false)
end)
local setAfkVis = makeCheckbox(gR1, "Anti-AFK", 41, state.antiAfk, function(sv)
	state.antiAfk = not state.antiAfk; sv(state.antiAfk); notifyToggle("Anti-AFK", state.antiAfk); saveConfig(false)
end)
local pStealth = makeBtn(gR1, "Preset : Stealth", 62)
local pExplore = makeBtn(gR1, "Preset : Explorer", 82)
local pAfk = makeBtn(gR1, "Preset : AFK", 102)

local _, gR2 = makeCard(pages.General, "Alert & Radar", 2, 156, 80)
local setRadarVis = makeCheckbox(gR2, "Mini-Radar", 3, state.radar, function(sv)
	state.radar = not state.radar; radarFrame.Visible = state.radar; sv(state.radar); notifyToggle("Mini-Radar", state.radar); saveConfig(false)
end)
local setSoundVis = makeCheckbox(gR2, "Alert Sound", 22, state.soundAlert, function(sv)
	state.soundAlert = not state.soundAlert; sv(state.soundAlert); notifyToggle("Alert Sound", state.soundAlert); saveConfig(false)
end)
local setBannerVis = makeCheckbox(gR2, "Alert Banner", 41, state.alertBanner, function(sv)
	state.alertBanner = not state.alertBanner
	if not state.alertBanner then alertLbl.Visible = false end
	sv(state.alertBanner); notifyToggle("Alert Banner", state.alertBanner); saveConfig(false)
end)
makeDropdown(gR2, "Range", 59, ALERT_OPTS[state.alertIdx].label, function(st)
	state.alertIdx = (state.alertIdx % #ALERT_OPTS) + 1
	local rLbl = ALERT_OPTS[state.alertIdx].label
	st(rLbl); notify("Range : " .. rLbl); saveConfig(false)
end)

-- ITEMS
local _, iL = makeCard(pages.Items, "ESP & Camera", 1, 2, 260)
local setNameVis = makeCheckbox(iL, "Name ESP", 2, state.nameEsp, function(sv)
	state.nameEsp = not state.nameEsp; sv(state.nameEsp); notifyToggle("Name ESP", state.nameEsp); saveConfig(false)
end)

local applyNameTagSize
local initNameRatio = (state.nameScale - MIN_NAME_SCALE) / (MAX_NAME_SCALE - MIN_NAME_SCALE)
local setNameSliderVal = makeSlider(iL, "Name Size", 19, initNameRatio, function(ratio, valLbl, persist)
	local newScale = MIN_NAME_SCALE + ratio * (MAX_NAME_SCALE - MIN_NAME_SCALE)
	state.nameScale = math.floor(newScale * 100 + 0.5) / 100
	valLbl.Text = string.format("%.2fx", state.nameScale)
	if applyNameTagSize then applyNameTagSize() end
	if persist then saveConfig(false) end
end)

local setNameSwatchIdx = makeColorSwatches(iL, "Name Color", 41, NAME_COLOR_SWATCHES, state.nameColorIdx, function(chosenIdx)
	state.nameColorIdx = chosenIdx
	local cName = NAME_COLOR_SWATCHES[chosenIdx] and NAME_COLOR_SWATCHES[chosenIdx].name or "Auto"
	notify("Name Color : " .. cName)
	saveConfig(false)
end)

local setKillerSwatchIdx = makeColorSwatches(iL, "Killer Color", 63, KILLER_COLOR_SWATCHES, state.killerColorIdx, function(chosenIdx)
	state.killerColorIdx = chosenIdx
	local cName = KILLER_COLOR_SWATCHES[chosenIdx] and KILLER_COLOR_SWATCHES[chosenIdx].name or "Crimson"
	notify("Killer Color : " .. cName)
	saveConfig(false)
end)

local setBoxVis = makeCheckbox(iL, "Box ESP", 86, state.boxEsp, function(sv)
	state.boxEsp = not state.boxEsp; sv(state.boxEsp); notifyToggle("Box ESP", state.boxEsp); saveConfig(false)
end)
local setExitVis = makeCheckbox(iL, "Exit ESP", 105, state.exitEsp, function(sv)
	state.exitEsp = not state.exitEsp; sv(state.exitEsp); notifyToggle("Exit ESP", state.exitEsp); saveConfig(false)
end)
local setTraceVis = makeCheckbox(iL, "Tracer Lines", 124, state.tracer, function(sv)
	state.tracer = not state.tracer; sv(state.tracer); notifyToggle("Tracer Lines", state.tracer); saveConfig(false)
end)
local setCamVis = makeCheckbox(iL, "Free Camera", 143, state.freeCam, function(sv)
	state.freeCam = not state.freeCam; sv(state.freeCam)
	pcall(function()
		local cam = workspace.CurrentCamera
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if state.freeCam and cam then
			localPlayer.CameraMaxZoomDistance = 1200
			freeCamCF = cam.CFrame * CFrame.new(0, 16, 12)
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = freeCamCF
		else
			localPlayer.CameraMaxZoomDistance = 128
			freeCamCF = nil
			if cam then
				cam.CameraType = Enum.CameraType.Custom
				if hum then cam.CameraSubject = hum end
			end
		end
	end)
	notifyToggle("Free Camera", state.freeCam)
end)
local scanMapB = makeBtn(iL, "Scan Map Exits", 164, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))
local specB = makeBtn(iL, "Spec : OFF", 184)
specB.Size = UDim2.new(0.74, -8, 0, 17)
local specNextB = makeBtn(iL, ">", 184)
specNextB.Size = UDim2.new(0.26, -4, 0, 17)
specNextB.Position = UDim2.new(0.74, 0, 0, 184)
local followB = makeBtn(iL, "Follow : OFF", 204)
followB.Size = UDim2.new(0.66, -8, 0, 17)
local resetMarkB = makeBtn(iL, "Reset", 204)
resetMarkB.Size = UDim2.new(0.34, -4, 0, 17)
resetMarkB.Position = UDim2.new(0.66, 0, 0, 204)

local _, iR1 = makeCard(pages.Items, "Players", 2, 2, 134)
local plrSearch = makeInput(iR1, "Search player...", 3)
local plrCountLbl = makeInfo(iR1, "PLAYERS (0/0)", 21)
local plrScroll = Instance.new("ScrollingFrame")
plrScroll.Size = UDim2.new(1, -12, 1, -37)
plrScroll.Position = UDim2.new(0, 6, 0, 34)
plrScroll.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
plrScroll.BorderSizePixel = 0
plrScroll.ScrollBarThickness = 2
plrScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
plrScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
plrScroll.ZIndex = 9
plrScroll.Parent = iR1
Instance.new("UICorner", plrScroll).CornerRadius = UDim.new(0, 5)
local plrLayout = Instance.new("UIListLayout", plrScroll)
plrLayout.Padding = UDim.new(0, 2)
plrLayout.SortOrder = Enum.SortOrder.LayoutOrder

local _, iR2 = makeCard(pages.Items, "Target Filter", 2, 160, 62)
makeDropdown(iR2, "Show", 3, FILTER_OPTS[state.filterIdx], function(st)
	state.filterIdx = (state.filterIdx % #FILTER_OPTS) + 1
	local fName = FILTER_OPTS[state.filterIdx]
	st(fName); lastListRefresh = 0; notify("Filter : " .. fName); saveConfig(false)
end)
local setHiKillerVis = makeCheckbox(iR2, "Highlight Killer", 22, state.highlightKiller, function(sv)
	state.highlightKiller = not state.highlightKiller; sv(state.highlightKiller); notifyToggle("Highlight Killer", state.highlightKiller); saveConfig(false)
end)
local setAutoRevVis = makeCheckbox(iR2, "Auto Revive", 41, state.autoRevive, function(sv)
	state.autoRevive = not state.autoRevive; sv(state.autoRevive); notifyToggle("Auto Revive", state.autoRevive)
end)

-- REMOTES
local _, rL = makeCard(pages.Remotes, "Remote Scanner", 1, 2, 196)
local scanRemB = makeBtn(rL, "Scan Remotes", 3, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))
scanRemB.Size = UDim2.new(0.56, -8, 0, 17)
local remCountLbl = makeInfo(rL, "Found: 0", 5)
remCountLbl.Size = UDim2.new(0.44, -6, 0, 13)
remCountLbl.Position = UDim2.new(0.56, 2, 0, 5)
local remSearch = makeInput(rL, "Filter remote...", 23)
local remScroll = Instance.new("ScrollingFrame")
remScroll.Size = UDim2.new(1, -12, 1, -45)
remScroll.Position = UDim2.new(0, 6, 0, 42)
remScroll.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
remScroll.BorderSizePixel = 0
remScroll.ScrollBarThickness = 2
remScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
remScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
remScroll.ZIndex = 9
remScroll.Parent = rL
Instance.new("UICorner", remScroll).CornerRadius = UDim.new(0, 5)
local remLayout = Instance.new("UIListLayout", remScroll)
remLayout.Padding = UDim.new(0, 2)
remLayout.SortOrder = Enum.SortOrder.LayoutOrder

local _, rR = makeCard(pages.Remotes, "Remote Filter", 2, 2, 92)
local rebuildRemotes
makeDropdown(rR, "Kind", 4, KIND_OPTS[state.kindIdx], function(st)
	state.kindIdx = (state.kindIdx % #KIND_OPTS) + 1
	local kName = KIND_OPTS[state.kindIdx]
	st(kName)
	if rebuildRemotes then rebuildRemotes() end
	notify("Kind : " .. kName)
	saveConfig(false)
end)
makeCheckbox(rR, "Auto Copy First", 25, state.autoCopyRemote, function(sv)
	state.autoCopyRemote = not state.autoCopyRemote; sv(state.autoCopyRemote); notifyToggle("Auto Copy First", state.autoCopyRemote); saveConfig(false)
end)
makeInfo(rR, "Tap Copy on any remote", 48)

-- SETTINGS
local _, sL = makeCard(pages.Settings, "Appearance", 1, 2, 134)
local applyTheme, applyMirrorGlass
local setThemeTxt = makeDropdown(sL, "Theme", 4, THEMES[state.themeIdx].name, function(st)
	state.themeIdx = (state.themeIdx % #THEMES) + 1
	local tName = THEMES[state.themeIdx].name
	st(tName)
	if applyTheme then applyTheme() end
	notify("Theme : " .. tName)
	saveConfig(false)
end)
local setMirrorVis = makeCheckbox(sL, "Mirror Glass UI", 23, state.mirrorGlass, function(sv)
	state.mirrorGlass = not state.mirrorGlass
	sv(state.mirrorGlass)
	if applyMirrorGlass then applyMirrorGlass() end
	notifyToggle("Mirror Glass UI", state.mirrorGlass)
	saveConfig(false)
end)
makeDropdown(sL, "BG Alpha", 42, tostring(ALPHA_OPTS[state.alphaIdx]), function(st)
	state.alphaIdx = (state.alphaIdx % #ALPHA_OPTS) + 1
	local aVal = tostring(ALPHA_OPTS[state.alphaIdx])
	st(aVal); notify("BG Alpha : " .. aVal)
	saveConfig(false)
end)
local setScaleTxt = makeDropdown(sL, "UI Scale", 62, SCALE_OPTS[state.scaleIdx].label, function(st)
	state.scaleIdx = (state.scaleIdx % #SCALE_OPTS) + 1
	local sc = SCALE_OPTS[state.scaleIdx]
	uiScale.Scale = sc.scale
	scaleTopBtn.Text = sc.label
	st(sc.label); notify("UI Scale : " .. sc.label)
	saveConfig(false)
end)
makeCheckbox(sL, "Auto Save", 83, state.autoSave, function(sv)
	state.autoSave = not state.autoSave; sv(state.autoSave); notifyToggle("Auto Save", state.autoSave)
	if state.autoSave then saveConfig(true) end
end)

local _, sR = makeCard(pages.Settings, "Config & Hub", 2, 2, 115)
local saveB = makeBtn(sR, "Save Settings", 4, Color3.fromRGB(54, 118, 235), Color3.fromRGB(255, 255, 255))
local resetB = makeBtn(sR, "Reset All", 25)
local unloadB = makeBtn(sR, "Unload Hub", 46, Color3.fromRGB(115, 34, 44), Color3.fromRGB(255, 225, 228))

-- ================= MIRROR SHEEN DRAG =================
local sheenOffset = Vector2.new(0, 0)
local sheenDragging = false
local sheenLastPos = Vector2.zero

mainWin.InputBegan:Connect(function(input)
	if not state.mirrorGlass or not mirrorSheen.Visible then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sheenDragging = true
		sheenLastPos = Vector2.new(input.Position.X, input.Position.Y)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not sheenDragging or not state.mirrorGlass then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local cur = Vector2.new(input.Position.X, input.Position.Y)
		local delta = cur - sheenLastPos
		sheenLastPos = cur
		sheenOffset = Vector2.new(
			math.clamp(sheenOffset.X + delta.X * 0.0024, -0.35, 0.35),
			math.clamp(sheenOffset.Y + delta.Y * 0.0024, -0.35, 0.35)
		)
		sheenGrad.Offset = sheenOffset
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sheenDragging = false
	end
end)

-- ================= HELPERS & LOGIC =================
applyMirrorGlass = function()
	local g = state.mirrorGlass
	mirrorSheen.Visible = g
	mainWin.BackgroundColor3 = g and Color3.fromRGB(24, 29, 42) or Color3.fromRGB(13, 15, 20)
	mainWin.BackgroundTransparency = g and 0.42 or 0
	sideBar.BackgroundColor3 = g and Color3.fromRGB(20, 24, 36) or Color3.fromRGB(15, 17, 23)
	sideBar.BackgroundTransparency = g and 0.36 or 0
	rightArea.BackgroundColor3 = g and Color3.fromRGB(22, 26, 38) or Color3.fromRGB(14, 16, 21)
	rightArea.BackgroundTransparency = g and 0.48 or 0
	topBar.BackgroundColor3 = g and Color3.fromRGB(28, 34, 48) or Color3.fromRGB(16, 18, 24)
	topBar.BackgroundTransparency = g and 0.32 or 0
	bottomBar.BackgroundColor3 = g and Color3.fromRGB(28, 34, 48) or Color3.fromRGB(16, 18, 24)
	bottomBar.BackgroundTransparency = g and 0.32 or 0
	footerCard.BackgroundColor3 = g and Color3.fromRGB(32, 38, 54) or Color3.fromRGB(20, 23, 31)
	footerCard.BackgroundTransparency = g and 0.35 or 0

	winStroke.Color = g and Color3.fromRGB(210, 230, 255) or Color3.fromRGB(34, 38, 50)
	winStroke.Transparency = g and 0.25 or 0
	winStroke.Thickness = g and 1.5 or 1.2

	mirrorTopBtn.BackgroundColor3 = g and Color3.fromRGB(62, 128, 245) or Color3.fromRGB(24, 28, 38)
	mirrorTopBtn.TextColor3 = g and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 225, 255)

	for _, entry in ipairs(cardRegistry) do
		entry.card.BackgroundColor3 = g and Color3.fromRGB(26, 31, 45) or Color3.fromRGB(18, 20, 27)
		entry.card.BackgroundTransparency = g and 0.45 or 0
		entry.hdr.BackgroundColor3 = g and Color3.fromRGB(34, 40, 58) or Color3.fromRGB(22, 25, 34)
		entry.hdr.BackgroundTransparency = g and 0.35 or 0
		entry.st.Color = g and Color3.fromRGB(190, 218, 255) or Color3.fromRGB(32, 36, 48)
		entry.st.Transparency = g and 0.45 or 0
	end
end

applyNameTagSize = function()
	local sc = math.clamp(tonumber(state.nameScale) or 1.0, MIN_NAME_SCALE, MAX_NAME_SCALE)
	local w = math.floor(BASE_NAME_W * sc + 0.5)
	local h = math.floor(BASE_NAME_H * sc + 0.5)
	local tSize = math.clamp(math.floor(BASE_NAME_TEXT * sc + 0.5), 7, 16)
	for _, v in pairs(visuals) do
		if v and v.tag and v.txt then
			pcall(function()
				v.tag.Size = UDim2.new(0, w, 0, h)
				v.txt.TextSize = tSize
			end)
		end
	end
end

local function isKiller(plr)
	if pinnedUserId ~= nil then return plr.UserId == pinnedUserId end
	local found = false
	pcall(function()
		if plr.Team and string.find(string.lower(plr.Team.Name), "killer", 1, true) then
			found = true; return
		end
		local char = plr.Character
		if char then
			for _, it in ipairs(char:GetChildren()) do
				if it:IsA("Tool") and string.find(string.lower(it.Name), "killer", 1, true) then
					found = true; return
				end
			end
		end
	end)
	return found
end

-- ពិនិត្យថា player នៅ Lobby ឬកន្លែង Vote Map ឬអត់ (ការពារកុំឱ្យ TP ទៅ Lobby / Vote Map)
local function isPlayerInLobby(plr)
	if not plr then return true end
	local inLobby = false
	pcall(function()
		if plr.Team then
			local tn = string.lower(plr.Team.Name)
			if string.find(tn, "lobby", 1, true) or string.find(tn, "neutral", 1, true) or string.find(tn, "spectat", 1, true) or string.find(tn, "wait", 1, true) then
				inLobby = true
				return
			end
		end
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then
			inLobby = true
			return
		end
		if char:GetAttribute("InLobby") == true or plr:GetAttribute("InLobby") == true or char:GetAttribute("Lobby") == true then
			inLobby = true
			return
		end
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("SpawnLocation") and (obj.Position - root.Position).Magnitude <= 55 then
				inLobby = true
				return
			end
		end
	end)
	return inLobby
end

local function isPlayerDowned(plr)
	if not plr or isKiller(plr) or isPlayerInLobby(plr) then return false end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	if char:GetAttribute("Downed") == true or char:GetAttribute("IsDown") == true or plr:GetAttribute("Downed") == true then
		return true
	end
	if hum.PlatformStand then return true end
	local okSt, st = pcall(function() return hum:GetState() end)
	if okSt and (st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown) then
		return true
	end
	return false
end

local function isLocalPlayerDowned()
	return isPlayerDowned(localPlayer)
end

local function getNearestKillerDistFrom(pos)
	local best = math.huge
	if not pos then return best end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer and isKiller(plr) then
			local ch = plr.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root and root.Parent then
				local d = (root.Position - pos).Magnitude
				if d < best then best = d end
			end
		end
	end
	return best
end

local function triggerRescuePrompts(targetChar, targetRoot)
	pcall(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ProximityPrompt") and obj.Enabled then
				local pParent = obj.Parent
				local pos = nil
				if pParent and pParent:IsA("BasePart") then
					pos = pParent.Position
				elseif pParent and pParent:IsA("Attachment") and pParent.Parent and pParent.Parent:IsA("BasePart") then
					pos = pParent.Parent.Position
				end
				if pos and (pos - targetRoot.Position).Magnitude <= (obj.MaxActivationDistance + 12) then
					local actLow = string.lower(tostring(obj.ActionText) .. " " .. tostring(obj.ObjectText) .. " " .. tostring(obj.Name))
					-- មិនចុច prompt vote ឬ map ដាច់ខាត
					if string.find(actLow, "vote", 1, true) or string.find(actLow, "map", 1, true) or string.find(actLow, "shop", 1, true) then
						continue
					end
					if string.find(actLow, "rescue", 1, true)
						or string.find(actLow, "revive", 1, true)
						or string.find(actLow, "lift", 1, true)
						or string.find(actLow, "carry", 1, true)
						or string.find(actLow, "save", 1, true)
						or string.find(actLow, "help", 1, true)
						or obj:IsDescendantOf(targetChar)
					then
						fireproximityprompt(obj)
					end
				end
			end
		end
	end)
end

local function rescuePlayerAndReturn(targetPlr, isAuto)
	if rescueBusy or unloaded then return end
	if isAuto and (isLocalPlayerDowned() or isPlayerInLobby(localPlayer)) then return end
	if isAuto and isPlayerInLobby(targetPlr) then return end

	local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local tRoot = targetPlr and targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot or not tRoot or not tRoot.Parent then
		if not isAuto then notify("Target not ready") end
		return
	end

	-- បើ target នៅឆ្ងាយពេក (ឧទាហរណ៍នៅ Lobby ផ្សេងពី Map) ហាម teleport
	if isAuto and (myRoot.Position - tRoot.Position).Magnitude > MAX_REVIVE_DIST then
		return
	end

	rescueBusy = true

	task.spawn(function()
		if isAuto and AUTO_REV_DELAY > 0 then
			local waited = 0
			while waited < AUTO_REV_DELAY and not unloaded do
				if isLocalPlayerDowned() or isPlayerInLobby(localPlayer) or isPlayerInLobby(targetPlr) then
					rescueBusy = false
					return
				end
				local curTRoot = targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
				local curMyRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if not targetPlr.Parent or not curTRoot or not curMyRoot or not isPlayerDowned(targetPlr) then
					rescueBusy = false
					return
				end
				if (curMyRoot.Position - curTRoot.Position).Magnitude > MAX_REVIVE_DIST then
					rescueBusy = false
					return
				end
				if getNearestKillerDistFrom(curTRoot.Position) < SAFE_KILLER_DIST then
					notify("Killer near target, waiting...")
				end
				task.wait(0.25)
				waited = waited + 0.25
			end
		end

		local maxSteps = isAuto and 2 or 3
		for step = 1, maxSteps do
			if unloaded or not targetPlr.Parent or not targetPlr.Character then break end
			if isAuto and (isLocalPlayerDowned() or isPlayerInLobby(localPlayer) or isPlayerInLobby(targetPlr)) then
				break
			end
			local curTRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
			local curMyRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not curTRoot or not curTRoot.Parent or not curMyRoot then break end

			if isAuto and (curMyRoot.Position - curTRoot.Position).Magnitude > MAX_REVIVE_DIST then
				break
			end

			if isAuto and getNearestKillerDistFrom(curTRoot.Position) < SAFE_KILLER_DIST then
				notify("Abort: Killer too close!")
				break
			end

			pcall(function()
				if step == 1 then
					notify("Rev TP -> " .. targetPlr.DisplayName, true)
				end
				curMyRoot.CFrame = curTRoot.CFrame * CFrame.new(0, 1.8, 3.8)
				triggerRescuePrompts(targetPlr.Character, curTRoot)
			end)

			task.wait(0.5)
			if isAuto and (not isPlayerDowned(targetPlr) or isPlayerInLobby(targetPlr)) then break end
		end

		rescueBusy = false
	end)
end

applyTheme = function()
	local th = THEMES[state.themeIdx] or THEMES[1]
	openStroke.Color = th.accent
	brandLbl.TextColor3 = th.brand
	setThemeTxt(th.name)
	for name, b in pairs(navButtons) do
		local active = (name == state.tab)
		b.BackgroundColor3 = active and Color3.fromRGB(24, 28, 38) or Color3.fromRGB(15, 17, 23)
		b.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(170, 178, 198)
	end
end

local function switchTab(name)
	if not pages[name] then return end
	state.tab = name
	pageTitleLbl.Text = name
	tabCycleBtn.Text = "  " .. name .. "       v"
	for n, p in pairs(pages) do p.Visible = (n == name) end
	applyTheme()
end

tabCycleBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, n in ipairs(navNames) do if n == state.tab then idx = i break end end
	switchTab(navNames[(idx % #navNames) + 1])
end)

for name, b in pairs(navButtons) do
	b.MouseButton1Click:Connect(function() switchTab(name) end)
end

navSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(navSearchBox.Text or "")
	local y = 58
	for _, name in ipairs(navNames) do
		local b = navButtons[name]
		local ok = (q == "") or string.find(string.lower(name), q, 1, true) ~= nil
		b.Visible = ok
		if ok then b.Position = UDim2.new(0, 7, 0, y); y = y + 23 end
	end
end)

rebuildRemotes = function()
	for _, r in ipairs(remoteRows) do if r.Parent then r:Destroy() end end
	remoteRows = {}
	local kindF = KIND_OPTS[state.kindIdx] or "All"
	local q = string.lower(remSearch.Text or "")
	local shown = 0
	local copiedFirst = false
	for i, item in ipairs(scannedRemotes) do
		local okKind = (kindF == "All") or (item.kind == kindF)
		local okTxt = (q == "") or string.find(string.lower(item.name), q, 1, true) ~= nil
		if okKind and okTxt then
			shown = shown + 1
			if state.autoCopyRemote and not copiedFirst then
				copiedFirst = true
				copyText(item.path)
			end
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 18)
			row.BackgroundColor3 = Color3.fromRGB(21, 24, 32)
			row.BorderSizePixel = 0
			row.LayoutOrder = i
			row.ZIndex = 10
			row.Parent = remScroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(1, -40, 1, 0)
			l.Position = UDim2.new(0, 5, 0, 0)
			l.BackgroundTransparency = 1
			l.Text = "[" .. item.kind .. "] " .. item.name
			l.TextColor3 = Color3.fromRGB(160, 215, 255)
			l.TextSize = 8
			l.Font = Enum.Font.GothamBold
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.TextTruncate = Enum.TextTruncate.AtEnd
			l.ZIndex = 11
			l.Parent = row

			local cp = Instance.new("TextButton")
			cp.Size = UDim2.new(0, 34, 0, 13)
			cp.Position = UDim2.new(1, -37, 0.5, -6.5)
			cp.BackgroundColor3 = Color3.fromRGB(34, 98, 72)
			cp.TextColor3 = Color3.fromRGB(215, 255, 230)
			cp.Text = "Copy"
			cp.TextSize = 8
			cp.Font = Enum.Font.GothamBold
			cp.ZIndex = 11
			cp.Parent = row
			Instance.new("UICorner", cp).CornerRadius = UDim.new(0, 4)
			cp.MouseButton1Click:Connect(function()
				copyText(item.path)
				notify("Copied: " .. item.name)
			end)
			table.insert(remoteRows, row)
		end
	end
	remCountLbl.Text = string.format("Show: %d/%d", shown, #scannedRemotes)
end

scanRemB.MouseButton1Click:Connect(function()
	scannedRemotes = {}
	for _, root in ipairs({ game:GetService("ReplicatedStorage"), workspace }) do
		pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent") then
					table.insert(scannedRemotes, { name = d.Name, kind = "Event", path = d:GetFullName() })
				elseif d:IsA("RemoteFunction") then
					table.insert(scannedRemotes, { name = d.Name, kind = "Func", path = d:GetFullName() })
				end
			end
		end)
	end
	rebuildRemotes()
	notify("Scanned " .. tostring(#scannedRemotes) .. " remotes")
end)

remSearch:GetPropertyChangedSignal("Text"):Connect(rebuildRemotes)

local function rebuildPlayers()
	for uid, row in pairs(playerRows) do
		local p = Players:GetPlayerByUserId(uid)
		if not p or p == localPlayer then
			if row.Parent then row:Destroy() end
			playerRows[uid] = nil
		end
	end
	local mode = FILTER_OPTS[state.filterIdx] or "All"
	local q = string.lower(plrSearch.Text or "")
	local visCount, totCount, ord = 0, 0, 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			totCount = totCount + 1; ord = ord + 1
			local k = isKiller(p)
			local okMode = (mode == "All") or (mode == "Killer" and k) or (mode == "Survivor" and not k)
			local okTxt = (q == "") or string.find(string.lower(p.DisplayName), q, 1, true) ~= nil
			local ok = okMode and okTxt
			if ok then visCount = visCount + 1 end
			local row = playerRows[p.UserId]
			if not row then
				row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 18)
				row.BackgroundColor3 = Color3.fromRGB(21, 24, 32)
				row.BorderSizePixel = 0
				row.LayoutOrder = ord
				row.Visible = ok
				row.ZIndex = 10
				row.Parent = plrScroll
				Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

				local nl = Instance.new("TextLabel")
				nl.Size = UDim2.new(1, -80, 1, 0)
				nl.Position = UDim2.new(0, 4, 0, 0)
				nl.BackgroundTransparency = 1
				nl.Text = p.DisplayName
				nl.TextColor3 = Color3.fromRGB(225, 232, 248)
				nl.TextSize = 8
				nl.Font = Enum.Font.GothamBold
				nl.TextXAlignment = Enum.TextXAlignment.Left
				nl.TextTruncate = Enum.TextTruncate.AtEnd
				nl.ZIndex = 11
				nl.Parent = row

				local go = Instance.new("TextButton")
				go.Size = UDim2.new(0, 22, 0, 13)
				go.Position = UDim2.new(1, -25, 0.5, -6.5)
				go.BackgroundColor3 = Color3.fromRGB(34, 98, 72)
				go.TextColor3 = Color3.fromRGB(190, 255, 220)
				go.Text = "Go"
				go.TextSize = 8
				go.Font = Enum.Font.GothamBold
				go.ZIndex = 11
				go.Parent = row
				Instance.new("UICorner", go).CornerRadius = UDim.new(0, 3)
				go.MouseButton1Click:Connect(function()
					local r1 = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
					local r2 = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if r1 and r2 then pcall(function() r1.CFrame = r2.CFrame * CFrame.new(0, 2, 3) end); notify("TP -> " .. p.DisplayName) end
				end)

				local rev = Instance.new("TextButton")
				rev.Size = UDim2.new(0, 24, 0, 13)
				rev.Position = UDim2.new(1, -51, 0.5, -6.5)
				rev.BackgroundColor3 = Color3.fromRGB(54, 118, 235)
				rev.TextColor3 = Color3.fromRGB(255, 255, 255)
				rev.Text = "Rev"
				rev.TextSize = 8
				rev.Font = Enum.Font.GothamBold
				rev.ZIndex = 11
				rev.Parent = row
				Instance.new("UICorner", rev).CornerRadius = UDim.new(0, 3)
				rev.MouseButton1Click:Connect(function()
					rescuePlayerAndReturn(p, false)
				end)

				local pin = Instance.new("TextButton")
				pin.Size = UDim2.new(0, 22, 0, 13)
				pin.Position = UDim2.new(1, -75, 0.5, -6.5)
				pin.BackgroundColor3 = Color3.fromRGB(58, 28, 36)
				pin.TextColor3 = Color3.fromRGB(255, 165, 175)
				pin.Text = "Pin"
				pin.TextSize = 8
				pin.Font = Enum.Font.GothamBold
				pin.ZIndex = 11
				pin.Parent = row
				Instance.new("UICorner", pin).CornerRadius = UDim.new(0, 3)
				pin.MouseButton1Click:Connect(function()
					pinnedUserId = (pinnedUserId == p.UserId) and nil or p.UserId
					notify(pinnedUserId and ("Pinned: " .. p.DisplayName) or "Unpinned", pinnedUserId ~= nil)
				end)

				playerRows[p.UserId] = row
			else
				row.LayoutOrder = ord
				row.Visible = ok
			end
		end
	end
	plrCountLbl.Text = string.format("PLAYERS (%d/%d)", visCount, totCount)
end

local function attachPlr(plr)
	if plr == localPlayer then return end
	local function onChar(char)
		if visuals[plr] then
			pcall(function()
				if visuals[plr].box then visuals[plr].box:Destroy() end
				if visuals[plr].tag then visuals[plr].tag:Destroy() end
			end)
			visuals[plr] = nil
		end
		task.spawn(function()
			local hum = char:WaitForChild("Humanoid", 6)
			local head = char:WaitForChild("Head", 6)
			if not hum or not head or unloaded then return end
			local box = Instance.new("Highlight")
			box.Adornee = char
			box.FillTransparency = 0.75
			box.OutlineTransparency = 0.05
			box.Enabled = state.boxEsp
			box.Parent = char

			local sc = math.clamp(tonumber(state.nameScale) or 1.0, MIN_NAME_SCALE, MAX_NAME_SCALE)
			local tag = Instance.new("BillboardGui")
			tag.Adornee = head
			tag.Size = UDim2.new(0, math.floor(BASE_NAME_W * sc + 0.5), 0, math.floor(BASE_NAME_H * sc + 0.5))
			tag.StudsOffset = Vector3.new(0, 2.1, 0)
			tag.MaxDistance = 350
			tag.AlwaysOnTop = true
			tag.Enabled = state.nameEsp
			tag.Parent = head

			local txt = Instance.new("TextLabel")
			txt.Size = UDim2.new(1, 0, 1, 0)
			txt.BackgroundTransparency = 1
			txt.TextSize = math.clamp(math.floor(BASE_NAME_TEXT * sc + 0.5), 7, 16)
			txt.TextStrokeTransparency = 0.25
			txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			txt.Font = Enum.Font.GothamBold
			txt.Text = "[S] " .. plr.DisplayName
			txt.TextColor3 = Color3.fromRGB(248, 250, 255)
			txt.Parent = tag

			visuals[plr] = { char = char, hum = hum, box = box, tag = tag, txt = txt }
		end)
	end
	if plr.Character then onChar(plr.Character) end
	plr.CharacterAdded:Connect(onChar)
end

for _, p in ipairs(Players:GetPlayers()) do attachPlr(p) end
Players.PlayerAdded:Connect(function(p) attachPlr(p); rebuildPlayers() end)
Players.PlayerRemoving:Connect(function(p)
	if visuals[p] then
		pcall(function()
			if visuals[p].box then visuals[p].box:Destroy() end
			if visuals[p].tag then visuals[p].tag:Destroy() end
		end)
		visuals[p] = nil
	end
	rebuildPlayers()
end)

-- BUTTON CONNECTIONS
mirrorTopBtn.MouseButton1Click:Connect(function()
	state.mirrorGlass = not state.mirrorGlass
	setMirrorVis(state.mirrorGlass)
	applyMirrorGlass()
	saveConfig(false)
	notifyToggle("Mirror Glass UI", state.mirrorGlass)
end)

tgBtn.MouseButton1Click:Connect(function() copyText(TELEGRAM_URL); notify("Copied Telegram") end)
hCopyTg.MouseButton1Click:Connect(function() copyText(TELEGRAM_URL); notify("Copied Telegram") end)
hHideOpen.MouseButton1Click:Connect(function()
	openBtn.Visible = not openBtn.Visible
	hHideOpen.Text = openBtn.Visible and "Hide KK Icon : OFF" or "Hide KK Icon : ON"
	notifyToggle("Hide KK Icon", not openBtn.Visible)
end)
hGoSet.MouseButton1Click:Connect(function() switchTab("Settings") end)
hRejoin.MouseButton1Click:Connect(function() notify("Rejoining..."); pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer) end) end)
hHop.MouseButton1Click:Connect(function() notify("Server Hopping..."); pcall(function() TeleportService:Teleport(game.PlaceId, localPlayer) end) end)

spdApply.MouseButton1Click:Connect(function()
	local n = tonumber(spdBox.Text)
	if not n or n <= 0 then notify("Invalid speed", false); return end
	state.speedMult = math.clamp((n > 8) and (n / BASE_SPEED) or n, 0.25, 10)
	state.speedLock = true
	setSpdLockVis(true)
	moveInfo.Text = string.format("SPD: %.2gx (%g) | JMP: %.2gx", state.speedMult, BASE_SPEED * state.speedMult, state.jumpMult)
	notify(string.format("Speed : %.2gx", state.speedMult), true)
	saveConfig(false)
end)

jmpApply.MouseButton1Click:Connect(function()
	local n = tonumber(jmpBox.Text)
	if not n or n <= 0 then notify("Invalid jump", false); return end
	state.jumpMult = math.clamp((n > 8) and (n / BASE_JUMP_POWER) or n, 0.25, 10)
	state.jumpLock = true
	setJmpLockVis(true)
	moveInfo.Text = string.format("SPD: %.2gx (%g) | JMP: %.2gx", state.speedMult, BASE_SPEED * state.speedMult, state.jumpMult)
	notify(string.format("Jump : %.2gx", state.jumpMult), true)
	saveConfig(false)
end)

savePosB.MouseButton1Click:Connect(function()
	local r = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if r then savedCFrame = r.CFrame; notify("Saved pos ✓", true) end
end)
tpPosB.MouseButton1Click:Connect(function()
	local r = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if r and savedCFrame then pcall(function() r.CFrame = savedCFrame end); notify("TP Saved ✓", true) end
end)
respawnB.MouseButton1Click:Connect(function()
	local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if h then pcall(function() h.Health = 0 end); notify("Respawned") end
end)

pStealth.MouseButton1Click:Connect(function()
	state.radar = true; state.soundAlert = true; state.nameEsp = true
	radarFrame.Visible = true; setRadarVis(true); setSoundVis(true); setNameVis(true)
	saveConfig(false); notify("Stealth : ON", true)
end)
pExplore.MouseButton1Click:Connect(function()
	state.fullbright = true; state.infJump = true; state.exitEsp = true
	setFbVis(true); setInfVis(true); setExitVis(true)
	pcall(function() Lighting.Brightness = 2.5; Lighting.ClockTime = 14; Lighting.FogEnd = 100000; Lighting.GlobalShadows = false end)
	saveConfig(false); notify("Explorer : ON", true)
end)
pAfk.MouseButton1Click:Connect(function()
	state.antiAfk = true; setAfkVis(true); saveConfig(false); notify("AFK : ON", true)
end)

specNextB.MouseButton1Click:Connect(function()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p ~= spectatePlr and p.Character then
			local h = p.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then
				spectatePlr = p
				specB.Text = "Spec: " .. p.DisplayName
				pcall(function() workspace.CurrentCamera.CameraSubject = h end)
				notify("Spec : " .. p.DisplayName, true)
				return
			end
		end
	end
end)
specB.MouseButton1Click:Connect(function()
	spectatePlr = nil
	specB.Text = "Spec : OFF"
	pcall(function()
		local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if h then workspace.CurrentCamera.CameraSubject = h end
	end)
	notifyToggle("Spec", false)
end)
followB.MouseButton1Click:Connect(function()
	if followPlr then followPlr = nil; followB.Text = "Follow : OFF"; notifyToggle("Follow", false); return end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			followPlr = p; followB.Text = "Follow: " .. p.DisplayName; notify("Follow : " .. p.DisplayName, true); return
		end
	end
end)
resetMarkB.MouseButton1Click:Connect(function()
	pinnedUserId = nil; spectatePlr = nil; followPlr = nil; state.freeCam = false
	specB.Text = "Spec : OFF"; followB.Text = "Follow : OFF"; setCamVis(false)
	notify("Marks Reset", false)
end)
scanMapB.MouseButton1Click:Connect(function()
	state.exitEsp = true; setExitVis(true); notifyToggle("Exit ESP", true)
end)

plrSearch:GetPropertyChangedSignal("Text"):Connect(function() lastListRefresh = 0 end)
scaleTopBtn.MouseButton1Click:Connect(function()
	state.scaleIdx = (state.scaleIdx % #SCALE_OPTS) + 1
	local sc = SCALE_OPTS[state.scaleIdx]
	uiScale.Scale = sc.scale; scaleTopBtn.Text = sc.label; setScaleTxt(sc.label); notify("UI Scale : " .. sc.label); saveConfig(false)
end)
closeBtn.MouseButton1Click:Connect(function() state.panelOpen = false; mainWin.Visible = false; saveConfig(false) end)
openBtn.MouseButton1Click:Connect(function() state.panelOpen = not state.panelOpen; mainWin.Visible = state.panelOpen; saveConfig(false) end)

saveB.MouseButton1Click:Connect(function() saveConfig(true); notify("Saved ✓", true) end)
resetB.MouseButton1Click:Connect(function()
	state.speedMult = 1.0; state.speedLock = false; state.jumpMult = 1.0; state.jumpLock = false
	state.fullbright = false; state.infJump = false; state.antiAfk = false; state.radar = false
	state.nameEsp = false; state.boxEsp = false; state.exitEsp = false; state.tracer = false; state.freeCam = false
	state.nameScale = 1.0; state.nameColorIdx = 1; state.killerColorIdx = 1; state.mirrorGlass = false
	state.autoRevive = false
	sheenOffset = Vector2.new(0, 0)
	sheenGrad.Offset = sheenOffset
	pinnedUserId = nil; spectatePlr = nil; followPlr = nil; radarFrame.Visible = false
	setSpdLockVis(false); setJmpLockVis(false); setFbVis(false); setInfVis(false); setAfkVis(false)
	setRadarVis(false); setNameVis(false); setBoxVis(false); setExitVis(false); setTraceVis(false); setCamVis(false)
	setMirrorVis(false); setAutoRevVis(false)
	setNameSliderVal(1.0)
	setNameSwatchIdx(1)
	setKillerSwatchIdx(1)
	applyNameTagSize()
	applyMirrorGlass()
	pcall(function() Lighting.Brightness = origLight.b; Lighting.ClockTime = origLight.t; Lighting.FogEnd = origLight.f; Lighting.GlobalShadows = origLight.s end)
	saveConfig(true); notify("Reset ✓", false)
end)
unloadB.MouseButton1Click:Connect(function()
	unloaded = true
	pcall(function() Lighting.Brightness = origLight.b; Lighting.ClockTime = origLight.t; Lighting.FogEnd = origLight.f; Lighting.GlobalShadows = origLight.s end)
	pcall(function() if screenGui then screenGui:Destroy() end end)
end)

UserInputService.JumpRequest:Connect(function()
	if not state.infJump or unloaded then return end
	local now = os.clock()
	if now - lastJumpTime < 0.18 then return end
	lastJumpTime = now
	local h = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if h and h.Health > 0 then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
end)

localPlayer.Idled:Connect(function()
	if not state.antiAfk or unloaded then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(0, 0), workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new())
	end)
end)

applyTheme()
applyMirrorGlass()
applyNameTagSize()
rebuildPlayers()

RunService.RenderStepped:Connect(function(dt)
	if unloaded then return end
	pcall(function()
		if dt and dt > 0 then fps = math.floor(1 / dt) end
		local now = os.clock()

		if state.mirrorGlass and not sheenDragging then
			local wave = math.sin(now * 0.9) * 0.18
			sheenGrad.Offset = Vector2.new(sheenOffset.X + wave, sheenOffset.Y + (wave * 0.4))
		end

		local myChar = localPlayer.Character
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if myHum then
			if state.speedLock then myHum.WalkSpeed = BASE_SPEED * state.speedMult end
			if state.jumpLock then
				if myHum.UseJumpPower then myHum.JumpPower = BASE_JUMP_POWER * state.jumpMult
				else myHum.JumpHeight = BASE_JUMP_HEIGHT * state.jumpMult end
			end
		end

		if state.autoRevive and not rescueBusy and not isLocalPlayerDowned() and not isPlayerInLobby(localPlayer) and myRoot and (now - lastAutoRevTime >= 3.0) then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= localPlayer and isPlayerDowned(p) and not isPlayerInLobby(p) then
					local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if tr and (myRoot.Position - tr.Position).Magnitude <= MAX_REVIVE_DIST and getNearestKillerDistFrom(tr.Position) >= SAFE_KILLER_DIST then
						lastAutoRevTime = now
						rescuePlayerAndReturn(p, true)
						break
					end
				end
			end
		end

		local cam = workspace.CurrentCamera
		if state.freeCam and cam and freeCamCF then
			local mv = myHum and myHum.MoveDirection or Vector3.zero
			freeCamCF = freeCamCF + (cam.CFrame.RightVector * mv.X - cam.CFrame.LookVector * mv.Z) * (40 * (dt or 0.016))
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.lookAt(freeCamCF.Position, freeCamCF.Position + cam.CFrame.LookVector)
		end

		if followPlr and now - lastFollowTime >= 0.35 then
			lastFollowTime = now
			local tr = followPlr.Character and followPlr.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and tr then myRoot.CFrame = tr.CFrame * CFrame.new(0, 2, 3) end
		end

		if now - lastWorldScan >= 1.5 then
			lastWorldScan = now
			if not state.exitEsp then
				for obj, v in pairs(exitVisuals) do
					pcall(function() if v.box then v.box:Destroy() end; if v.tag then v.tag:Destroy() end end)
					exitVisuals[obj] = nil
				end
			else
				for _, d in ipairs(workspace:GetDescendants()) do
					if not exitVisuals[d] and (d:IsA("BasePart") or d:IsA("Model")) then
						local low = string.lower(d.Name)
						if string.find(low, "exit", 1, true) or string.find(low, "escape", 1, true) then
							local part = d:IsA("BasePart") and d or d:FindFirstChildWhichIsA("BasePart")
							if part then
								local box = Instance.new("Highlight")
								box.Adornee = d; box.FillColor = Color3.fromRGB(62, 235, 130); box.FillTransparency = 0.65; box.Parent = d
								local tag = Instance.new("BillboardGui")
								tag.Adornee = part; tag.Size = UDim2.new(0, 86, 0, 16); tag.AlwaysOnTop = true; tag.Parent = part
								local tl = Instance.new("TextLabel")
								tl.Size = UDim2.new(1, 0, 1, 0); tl.BackgroundTransparency = 1
								tl.TextColor3 = Color3.fromRGB(62, 235, 130); tl.TextStrokeTransparency = 0.25; tl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
								tl.TextSize = 9; tl.Font = Enum.Font.GothamBold; tl.Text = "[EXIT]"; tl.Parent = tag
								exitVisuals[d] = { part = part, box = box, tag = tag, tl = tl }
							end
						end
					end
				end
			end
		end

		for _, line in ipairs(tracerFrames) do line.Visible = false end
		for _, dot in ipairs(radarDots) do dot.Visible = false end
		local tIdx, rIdx = 0, 0
		local origin = cam and Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.92) or Vector2.new(0, 0)

		local exitCount = 0
		for obj, v in pairs(exitVisuals) do
			if not obj.Parent or not state.exitEsp then
				pcall(function() if v.box then v.box:Destroy() end; if v.tag then v.tag:Destroy() end end)
				exitVisuals[obj] = nil
			else
				exitCount = exitCount + 1
				local dStr = myRoot and string.format(" %dm", math.floor((myRoot.Position - v.part.Position).Magnitude)) or ""
				v.tl.Text = "[EXIT]" .. dStr
				if state.tracer and cam then
					local sp, onScr = cam:WorldToViewportPoint(v.part.Position)
					if onScr and sp.Z > 0 then
						tIdx = tIdx + 1
						local line = tracerFrames[tIdx]
						if not line then
							line = Instance.new("Frame"); line.AnchorPoint = Vector2.new(0.5, 0.5); line.BorderSizePixel = 0; line.ZIndex = 1; line.Parent = tracerLayer
							tracerFrames[tIdx] = line
						end
						local delta = Vector2.new(sp.X, sp.Y) - origin
						local mid = (origin + Vector2.new(sp.X, sp.Y)) * 0.5
						line.Size = UDim2.new(0, delta.Magnitude, 0, 1.5); line.Position = UDim2.new(0, mid.X, 0, mid.Y)
						line.Rotation = math.deg(math.atan2(delta.Y, delta.X)); line.BackgroundColor3 = Color3.fromRGB(62, 235, 130); line.Visible = true
					end
				end
			end
		end

		local nearDist, nearName, aliveCount = math.huge, "", 0
		local alertRange = (ALERT_OPTS[state.alertIdx] and ALERT_OPTS[state.alertIdx].studs) or 35
		local chosenNameSwatch = NAME_COLOR_SWATCHES[state.nameColorIdx] or NAME_COLOR_SWATCHES[1]
		local chosenKillerSwatch = KILLER_COLOR_SWATCHES[state.killerColorIdx] or KILLER_COLOR_SWATCHES[1]
		local killerCustomCol = chosenKillerSwatch.color or Color3.fromRGB(255, 85, 105)

		for plr, v in pairs(visuals) do
			local alive = plr.Parent ~= nil and v.char.Parent ~= nil and v.hum.Health > 0
			if alive then aliveCount = aliveCount + 1 end
			local rawKiller = isKiller(plr)
			local k = rawKiller and state.highlightKiller
			local roleTag = rawKiller and "[K] " or "[S] "
			local survCol = chosenNameSwatch.color or Color3.fromRGB(248, 250, 255)
			local nameCol = k and killerCustomCol or survCol
			v.box.FillColor = k and killerCustomCol or Color3.fromRGB(115, 225, 255)
			v.box.Enabled = alive and state.boxEsp
			v.tag.Enabled = alive and state.nameEsp
			local root = v.char:FindFirstChild("HumanoidRootPart")
			local dist = (myRoot and root) and (myRoot.Position - root.Position).Magnitude or nil
			if alive and k and dist and dist < nearDist then nearDist = dist; nearName = plr.DisplayName end
			if alive and state.nameEsp then
				local dStr = dist and string.format(" %dm", math.floor(dist)) or ""
				v.txt.Text = roleTag .. plr.DisplayName .. dStr
				v.txt.TextColor3 = nameCol
			end
			if state.radar and alive and myRoot and root then
				rIdx = rIdx + 1
				local dot = radarDots[rIdx]
				if not dot then
					dot = Instance.new("Frame"); dot.Size = UDim2.new(0, 6, 0, 6); dot.BorderSizePixel = 0; dot.ZIndex = 10; dot.Parent = radarFrame
					Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
					radarDots[rIdx] = dot
				end
				local off = root.Position - myRoot.Position
				local nx = math.clamp(off.X / 140, -1, 1)
				local nz = math.clamp(off.Z / 140, -1, 1)
				local mag = math.min(1, math.sqrt(nx * nx + nz * nz))
				local ang = math.atan2(nz, nx)
				dot.Position = UDim2.new(0, 40 + math.cos(ang) * (mag * 33) - 3, 0, 40 + math.sin(ang) * (mag * 33) - 3)
				dot.BackgroundColor3 = k and killerCustomCol or Color3.fromRGB(115, 225, 255)
				dot.Visible = true
			end
		end

		if now - lastListRefresh >= 0.4 then
			lastListRefresh = now
			hStats.Text = string.format("FPS: %d | Alive: %d | Exits: %d", fps, aliveCount, exitCount)
			if pages.Items.Visible then rebuildPlayers() end
		end

		if nearDist <= alertRange then
			if state.alertBanner then
				alertLbl.Visible = true
				alertLbl.Text = string.format("⚠ KILLER NEAR: %s (%dm)", nearName, math.floor(nearDist))
			else
				alertLbl.Visible = false
			end
			if state.soundAlert and now - lastAlertTime >= 2.2 then
				lastAlertTime = now
				pcall(function() alertSound:Play() end)
			end
		else
			alertLbl.Visible = false
		end
	end)
end)

notify("KON KHMER v20 Anti-Lobby TP Ready ✓", true)
