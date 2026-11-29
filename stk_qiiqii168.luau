local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local existingGui = playerGui:FindFirstChild("KON_KHMER_Hub")
if existingGui then
	existingGui:Destroy()
end

-- ================= CONFIG & BRANDING =================
local HUB_NAME = "KON KHMER"
local SCRIPT_AUTHOR = "by QIIQII168"
local TELEGRAM_HANDLE = "@qiiqii168"
local TELEGRAM_URL = "https://t.me/qiiqii168"

-- រូបលើប៊ូតុងមូល QII (ឧទាហរណ៍: "rbxassetid://1236280328")
local OPEN_BUTTON_IMAGE_ID = ""

-- រូប Logo Anime ក្នុងផ្ទាំងមេ (ឧទាហរណ៍: "rbxassetid://1236280328")
local LOGO_IMAGE_ID = ""

-- រូបផ្ទៃខាងក្រោយ Anime ក្នុងផ្ទាំងមេ MainWindow (ឧទាហរណ៍: "rbxassetid://9760440177")
local PANEL_BG_IMAGE_ID = ""
local PANEL_BG_TRANSPARENCY = 0.45

local SETTINGS_FILE = "QIIQII168_kon_khmer_settings.json"
local ALERT_DISTANCE_STUDS = 35

local THEMES = {
	{
		name = "Red-Black",
		accent = Color3.fromRGB(235, 52, 72),
		tabActive = Color3.fromRGB(178, 34, 52),
		brandText = Color3.fromRGB(255, 110, 126),
		btnPrimary = Color3.fromRGB(178, 34, 52),
	},
	{
		name = "Blue-Gold",
		accent = Color3.fromRGB(245, 192, 58),
		tabActive = Color3.fromRGB(36, 98, 210),
		brandText = Color3.fromRGB(255, 215, 95),
		btnPrimary = Color3.fromRGB(196, 142, 24),
	},
	{
		name = "Cyber Blue",
		accent = Color3.fromRGB(80, 165, 255),
		tabActive = Color3.fromRGB(48, 95, 215),
		brandText = Color3.fromRGB(130, 210, 255),
		btnPrimary = Color3.fromRGB(36, 98, 210),
	},
}

local currentThemeIndex = 1
local compactScale = true

local BASE_SPEED = 16
local BASE_JUMP_POWER = 50
local BASE_JUMP_HEIGHT = 7.2

local speedMultiplier = 1.0
local speedLockEnabled = false

local jumpMultiplier = 1.0
local jumpLockEnabled = false

local boxNameMoveEnabled = false
local exitEspEnabled = false
local spectateEnabled = false
local spectateIndex = 0
local panelOpen = true
local currentTabName = "Home"

local pinnedKillerUserId = nil
local visuals = {}
local exitVisuals = {}
local lastWorldScan = 0
local notifToken = 0

-- ================= SETTING SAVE / LOAD =================
local function applySettingsTable(data)
	if type(data) ~= "table" then return end

	if type(data.openButtonImageId) == "string" and data.openButtonImageId ~= "" then
		OPEN_BUTTON_IMAGE_ID = data.openButtonImageId
	end
	if type(data.logoImageId) == "string" and data.logoImageId ~= "" then
		LOGO_IMAGE_ID = data.logoImageId
	end
	if type(data.panelBgImageId) == "string" and data.panelBgImageId ~= "" then
		PANEL_BG_IMAGE_ID = data.panelBgImageId
	end
	if type(data.themeIndex) == "number" and data.themeIndex >= 1 and data.themeIndex <= #THEMES then
		currentThemeIndex = math.floor(data.themeIndex)
	end
	if type(data.compactScale) == "boolean" then
		compactScale = data.compactScale
	end
	if type(data.speedMultiplier) == "number" then
		speedMultiplier = data.speedMultiplier
		speedLockEnabled = (speedMultiplier > 1.0)
	end
	if type(data.jumpMultiplier) == "number" then
		jumpMultiplier = data.jumpMultiplier
		jumpLockEnabled = (jumpMultiplier > 1.0)
	end
	if type(data.boxNameMoveEnabled) == "boolean" then
		boxNameMoveEnabled = data.boxNameMoveEnabled
	end
	if type(data.exitEspEnabled) == "boolean" then
		exitEspEnabled = data.exitEspEnabled
	end
	if type(data.panelOpen) == "boolean" then
		panelOpen = data.panelOpen
	end
end

local function saveSettings()
	local payload = {
		speedMultiplier = speedMultiplier,
		jumpMultiplier = jumpMultiplier,
		boxNameMoveEnabled = boxNameMoveEnabled,
		exitEspEnabled = exitEspEnabled,
		panelOpen = panelOpen,
		themeIndex = currentThemeIndex,
		compactScale = compactScale,
		openButtonImageId = OPEN_BUTTON_IMAGE_ID,
		logoImageId = LOGO_IMAGE_ID,
		panelBgImageId = PANEL_BG_IMAGE_ID,
	}

	pcall(function()
		localPlayer:SetAttribute("KON_KHMER_SavedSettings", HttpService:JSONEncode(payload))
	end)

	if type(writefile) == "function" then
		pcall(function()
			writefile(SETTINGS_FILE, HttpService:JSONEncode(payload))
		end)
	end
end

local function loadSettings()
	if type(isfile) == "function" and type(readfile) == "function" then
		local ok, content = pcall(function()
			if isfile(SETTINGS_FILE) then
				return readfile(SETTINGS_FILE)
			end
			return nil
		end)
		if ok and type(content) == "string" then
			local decOk, decoded = pcall(function()
				return HttpService:JSONDecode(content)
			end)
			if decOk and type(decoded) == "table" then
				applySettingsTable(decoded)
				return
			end
		end
	end

	local attrOk, attrJson = pcall(function()
		return localPlayer:GetAttribute("KON_KHMER_SavedSettings")
	end)
	if attrOk and type(attrJson) == "string" then
		local decOk, decoded = pcall(function()
			return HttpService:JSONDecode(attrJson)
		end)
		if decOk and type(decoded) == "table" then
			applySettingsTable(decoded)
		end
	end
end

loadSettings()

-- ================= COLORS (KILLER VS SURVIVOR + EXIT) =================
local KILLER_COLOR = Color3.fromRGB(255, 68, 82)
local KILLER_OUTLINE = Color3.fromRGB(255, 175, 182)
local SURVIVOR_COLOR = Color3.fromRGB(64, 196, 255)
local SURVIVOR_OUTLINE = Color3.fromRGB(185, 236, 255)

local EXIT_COLOR = Color3.fromRGB(62, 235, 130)
local EXIT_OUTLINE = Color3.fromRGB(185, 255, 210)

local STRICT_KILLER_WORDS = {
	"killer", "murder", "hunter", "machete", "cleaver", "chainsaw"
}

local function matchesStrictKiller(str)
	if type(str) ~= "string" then return false end
	local lower = string.lower(str)
	if string.find(lower, "surviv", 1, true) then
		return false
	end
	for _, word in ipairs(STRICT_KILLER_WORDS) do
		if string.find(lower, word, 1, true) then
			return true
		end
	end
	return false
end

local function autoDetectKiller(plr)
	if plr.Team and matchesStrictKiller(plr.Team.Name) then
		return true
	end

	for attrName, attrVal in pairs(plr:GetAttributes()) do
		local nLower = string.lower(tostring(attrName))
		if nLower == "role" or nLower == "team" or nLower == "iskiller" then
			if type(attrVal) == "string" and matchesStrictKiller(attrVal) then
				return true
			elseif type(attrVal) == "boolean" and attrVal then
				return true
			end
		end
	end

	for _, obj in ipairs(plr:GetChildren()) do
		if obj:IsA("ValueBase") then
			local nLower = string.lower(obj.Name)
			if nLower == "role" or nLower == "team" or nLower == "iskiller" then
				local val = obj.Value
				if type(val) == "string" and matchesStrictKiller(val) then
					return true
				elseif type(val) == "boolean" and val then
					return true
				end
			end
		end
	end

	local char = plr.Character
	if char then
		for attrName, attrVal in pairs(char:GetAttributes()) do
			local nLower = string.lower(tostring(attrName))
			if nLower == "role" or nLower == "team" or nLower == "iskiller" then
				if type(attrVal) == "string" and matchesStrictKiller(attrVal) then
					return true
				elseif type(attrVal) == "boolean" and attrVal then
					return true
				end
			end
		end

		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Tool") and matchesStrictKiller(item.Name) then
				return true
			end
		end
	end

	return false
end

local function isPlayerKiller(plr)
	if pinnedKillerUserId ~= nil then
		return plr.UserId == pinnedKillerUserId
	end
	return autoDetectKiller(plr)
end

-- ================= SCREEN GUI & PHOTO FLOATING BUTTON =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KON_KHMER_Hub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local photoOpenBtn = Instance.new("ImageButton")
photoOpenBtn.Name = "PhotoToggleButton"
photoOpenBtn.Size = UDim2.new(0, 52, 0, 52)
photoOpenBtn.Position = UDim2.new(0.5, -26, 0.02, 0)
photoOpenBtn.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
photoOpenBtn.BorderSizePixel = 0
photoOpenBtn.Image = OPEN_BUTTON_IMAGE_ID
photoOpenBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
photoOpenBtn.ScaleType = Enum.ScaleType.Crop
photoOpenBtn.Active = true
photoOpenBtn.Draggable = true
photoOpenBtn.ZIndex = 10
photoOpenBtn.Parent = screenGui
Instance.new("UICorner", photoOpenBtn).CornerRadius = UDim.new(1, 0)

local photoStroke = Instance.new("UIStroke")
photoStroke.Color = Color3.fromRGB(235, 52, 72)
photoStroke.Thickness = 2
photoStroke.Parent = photoOpenBtn

local fallbackText = Instance.new("TextLabel")
fallbackText.Size = UDim2.new(1, 0, 1, 0)
fallbackText.BackgroundTransparency = 1
fallbackText.Text = "QII"
fallbackText.TextColor3 = Color3.fromRGB(255, 110, 126)
fallbackText.TextSize = 12
fallbackText.Font = Enum.Font.GothamBold
fallbackText.Visible = (OPEN_BUTTON_IMAGE_ID == "")
fallbackText.Parent = photoOpenBtn

-- ================= NOTIFICATION TOAST =================
local notifBanner = Instance.new("TextLabel")
notifBanner.Name = "KonKhmerNotification"
notifBanner.Size = UDim2.new(0, 240, 0, 26)
notifBanner.Position = UDim2.new(0.5, -120, 0.13, 0)
notifBanner.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
notifBanner.BackgroundTransparency = 0.08
notifBanner.TextColor3 = Color3.fromRGB(240, 246, 255)
notifBanner.Text = ""
notifBanner.TextSize = 10
notifBanner.Font = Enum.Font.GothamBold
notifBanner.Visible = false
notifBanner.ZIndex = 13
notifBanner.Parent = screenGui
Instance.new("UICorner", notifBanner).CornerRadius = UDim.new(0, 7)

local notifStroke = Instance.new("UIStroke")
notifStroke.Color = Color3.fromRGB(62, 235, 130)
notifStroke.Thickness = 1.2
notifStroke.Parent = notifBanner

local function notify(msg, accentCol)
	notifToken = notifToken + 1
	local currentToken = notifToken
	notifBanner.Text = "• " .. tostring(msg)
	notifStroke.Color = accentCol or Color3.fromRGB(62, 235, 130)
	notifBanner.Visible = true
	task.delay(2.4, function()
		if notifToken == currentToken then
			notifBanner.Visible = false
		end
	end)
end

-- ================= KILLER PROXIMITY ALERT BADGE =================
local alertBanner = Instance.new("TextLabel")
alertBanner.Name = "KillerAlertBanner"
alertBanner.Size = UDim2.new(0, 220, 0, 24)
alertBanner.Position = UDim2.new(0.5, -110, 0.09, 0)
alertBanner.BackgroundColor3 = Color3.fromRGB(185, 24, 42)
alertBanner.BackgroundTransparency = 0.12
alertBanner.TextColor3 = Color3.fromRGB(255, 255, 255)
alertBanner.Text = ""
alertBanner.TextSize = 11
alertBanner.Font = Enum.Font.GothamBold
alertBanner.Visible = false
alertBanner.ZIndex = 12
alertBanner.Parent = screenGui
Instance.new("UICorner", alertBanner).CornerRadius = UDim.new(0, 8)

-- ================= MAIN WINDOW + BACKGROUND PHOTO =================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 354, 0, 268)
mainFrame.Position = UDim2.new(0.04, 0, 0.18, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 22)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = panelOpen
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local uiScale = Instance.new("UIScale")
uiScale.Scale = compactScale and 0.85 or 1.0
uiScale.Parent = mainFrame

local panelBgImage = Instance.new("ImageLabel")
panelBgImage.Name = "PanelBackgroundPhoto"
panelBgImage.Size = UDim2.new(1, 0, 1, 0)
panelBgImage.Position = UDim2.new(0, 0, 0, 0)
panelBgImage.BackgroundTransparency = 1
panelBgImage.Image = PANEL_BG_IMAGE_ID
panelBgImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
panelBgImage.ImageTransparency = PANEL_BG_TRANSPARENCY
panelBgImage.ScaleType = Enum.ScaleType.Crop
panelBgImage.Visible = (PANEL_BG_IMAGE_ID ~= "")
panelBgImage.ZIndex = 0
panelBgImage.Parent = mainFrame
Instance.new("UICorner", panelBgImage).CornerRadius = UDim.new(0, 10)

local winStroke = Instance.new("UIStroke")
winStroke.Color = Color3.fromRGB(235, 52, 72)
winStroke.Thickness = 1.4
winStroke.Parent = mainFrame

local hasBgPhoto = (PANEL_BG_IMAGE_ID ~= "")
local headerBgAlpha = hasBgPhoto and 0.45 or 0
local sidebarBgAlpha = hasBgPhoto and 0.50 or 0
local cardBgAlpha = hasBgPhoto and 0.55 or 0

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundColor3 = Color3.fromRGB(17, 21, 31)
header.BackgroundTransparency = headerBgAlpha
header.BorderSizePixel = 0
header.ZIndex = 2
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.new(0, 7, 0, 7)
accentDot.Position = UDim2.new(0, 10, 0.5, -3.5)
accentDot.BackgroundColor3 = Color3.fromRGB(235, 52, 72)
accentDot.BorderSizePixel = 0
accentDot.ZIndex = 3
accentDot.Parent = header
Instance.new("UICorner", accentDot).CornerRadius = UDim.new(1, 0)

local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(1, -110, 1, 0)
headerTitle.Position = UDim2.new(0, 22, 0, 0)
headerTitle.BackgroundTransparency = 1
headerTitle.Text = HUB_NAME .. "  " .. SCRIPT_AUTHOR
headerTitle.TextColor3 = Color3.fromRGB(238, 243, 255)
headerTitle.TextSize = 11
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.ZIndex = 3
headerTitle.Parent = header

local sizeBtn = Instance.new("TextButton")
sizeBtn.Size = UDim2.new(0, 34, 0, 20)
sizeBtn.Position = UDim2.new(1, -66, 0.5, -10)
sizeBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
sizeBtn.TextColor3 = Color3.fromRGB(220, 226, 242)
sizeBtn.Text = compactScale and "85%" or "100%"
sizeBtn.TextSize = 10
sizeBtn.Font = Enum.Font.GothamBold
sizeBtn.ZIndex = 3
sizeBtn.Parent = header
Instance.new("UICorner", sizeBtn).CornerRadius = UDim.new(0, 5)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 20)
closeBtn.Position = UDim2.new(1, -28, 0.5, -10)
closeBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
closeBtn.TextColor3 = Color3.fromRGB(220, 226, 242)
closeBtn.Text = "×"
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.ZIndex = 3
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local topLine = Instance.new("Frame")
topLine.Size = UDim2.new(1, 0, 0, 1)
topLine.Position = UDim2.new(0, 0, 0, 32)
topLine.BackgroundColor3 = Color3.fromRGB(42, 53, 76)
topLine.BorderSizePixel = 0
topLine.ZIndex = 2
topLine.Parent = mainFrame

-- Body
local bodyFrame = Instance.new("Frame")
bodyFrame.Size = UDim2.new(1, 0, 1, -33)
bodyFrame.Position = UDim2.new(0, 0, 0, 33)
bodyFrame.BackgroundTransparency = 1
bodyFrame.ZIndex = 2
bodyFrame.Parent = mainFrame

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 92, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(15, 19, 28)
sidebar.BackgroundTransparency = sidebarBgAlpha
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 2
sidebar.Parent = bodyFrame

local sideLine = Instance.new("Frame")
sideLine.Size = UDim2.new(0, 1, 1, 0)
sideLine.Position = UDim2.new(0, 92, 0, 0)
sideLine.BackgroundColor3 = Color3.fromRGB(42, 53, 76)
sideLine.BorderSizePixel = 0
sideLine.ZIndex = 2
sideLine.Parent = bodyFrame

local rightArea = Instance.new("Frame")
rightArea.Size = UDim2.new(1, -93, 1, 0)
rightArea.Position = UDim2.new(0, 93, 0, 0)
rightArea.BackgroundTransparency = 1
rightArea.ZIndex = 2
rightArea.Parent = bodyFrame

-- ================= TAB 1: HOME =================
local homeCard = Instance.new("Frame")
homeCard.Size = UDim2.new(1, -14, 1, -14)
homeCard.Position = UDim2.new(0, 7, 0, 7)
homeCard.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
homeCard.BackgroundTransparency = cardBgAlpha
homeCard.BorderSizePixel = 0
homeCard.Visible = true
homeCard.Parent = rightArea
Instance.new("UICorner", homeCard).CornerRadius = UDim.new(0, 8)
local hStroke = Instance.new("UIStroke", homeCard)
hStroke.Color = Color3.fromRGB(46, 58, 84)
hStroke.Thickness = 1

local logoBanner = Instance.new("Frame")
logoBanner.Size = UDim2.new(1, -16, 0, 44)
logoBanner.Position = UDim2.new(0, 8, 0, 8)
logoBanner.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
logoBanner.BackgroundTransparency = hasBgPhoto and 0.35 or 0
logoBanner.BorderSizePixel = 0
logoBanner.Parent = homeCard
Instance.new("UICorner", logoBanner).CornerRadius = UDim.new(0, 6)

local logoImg = Instance.new("ImageLabel")
logoImg.Size = UDim2.new(0, 34, 0, 34)
logoImg.Position = UDim2.new(0, 6, 0.5, -17)
logoImg.BackgroundTransparency = 1
logoImg.Image = LOGO_IMAGE_ID
logoImg.ScaleType = Enum.ScaleType.Crop
logoImg.Visible = (LOGO_IMAGE_ID ~= "")
logoImg.Parent = logoBanner
Instance.new("UICorner", logoImg).CornerRadius = UDim.new(1, 0)

local logoBrandLabel = Instance.new("TextLabel")
logoBrandLabel.Size = UDim2.new(1, -50, 0, 20)
logoBrandLabel.Position = UDim2.new(0, (LOGO_IMAGE_ID ~= "" and 46 or 10), 0, 4)
logoBrandLabel.BackgroundTransparency = 1
logoBrandLabel.Text = HUB_NAME
logoBrandLabel.TextColor3 = Color3.fromRGB(255, 110, 126)
logoBrandLabel.TextSize = 13
logoBrandLabel.Font = Enum.Font.GothamBold
logoBrandLabel.TextXAlignment = Enum.TextXAlignment.Left
logoBrandLabel.Parent = logoBanner

local authorSubLabel = Instance.new("TextLabel")
authorSubLabel.Size = UDim2.new(1, -50, 0, 16)
authorSubLabel.Position = UDim2.new(0, (LOGO_IMAGE_ID ~= "" and 46 or 10), 0, 23)
authorSubLabel.BackgroundTransparency = 1
authorSubLabel.Text = SCRIPT_AUTHOR .. " • " .. TELEGRAM_HANDLE
authorSubLabel.TextColor3 = Color3.fromRGB(185, 200, 225)
authorSubLabel.TextSize = 10
authorSubLabel.Font = Enum.Font.Gotham
authorSubLabel.TextXAlignment = Enum.TextXAlignment.Left
authorSubLabel.Parent = logoBanner

local copyTgBtn = Instance.new("TextButton")
copyTgBtn.Size = UDim2.new(1, -16, 0, 32)
copyTgBtn.Position = UDim2.new(0, 8, 0, 60)
copyTgBtn.BackgroundColor3 = Color3.fromRGB(178, 34, 52)
copyTgBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
copyTgBtn.Text = "Copy Link: " .. TELEGRAM_HANDLE
copyTgBtn.TextSize = 11
copyTgBtn.Font = Enum.Font.GothamBold
copyTgBtn.Parent = homeCard
Instance.new("UICorner", copyTgBtn).CornerRadius = UDim.new(0, 6)

copyTgBtn.MouseButton1Click:Connect(function()
	if type(setclipboard) == "function" then
		pcall(function() setclipboard(TELEGRAM_URL) end)
		copyTgBtn.Text = "Copied: " .. TELEGRAM_URL
	else
		copyTgBtn.Text = TELEGRAM_HANDLE .. " (" .. TELEGRAM_URL .. ")"
	end
	notify("Copied Telegram link", Color3.fromRGB(80, 165, 255))
end)

local hubStatusNote = Instance.new("TextLabel")
hubStatusNote.Size = UDim2.new(1, -16, 0, 64)
hubStatusNote.Position = UDim2.new(0, 8, 0, 100)
hubStatusNote.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
hubStatusNote.BackgroundTransparency = hasBgPhoto and 0.35 or 0
hubStatusNote.TextColor3 = Color3.fromRGB(185, 202, 228)
hubStatusNote.Text = HUB_NAME .. " v4 Ready\nExit ESP Only • Notifications • Auto Save"
hubStatusNote.TextSize = 10
hubStatusNote.Font = Enum.Font.GothamBold
hubStatusNote.Parent = homeCard
Instance.new("UICorner", hubStatusNote).CornerRadius = UDim.new(0, 6)

-- ================= TAB 2: GENERAL =================
local generalCard = Instance.new("Frame")
generalCard.Size = UDim2.new(1, -14, 1, -14)
generalCard.Position = UDim2.new(0, 7, 0, 7)
generalCard.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
generalCard.BackgroundTransparency = cardBgAlpha
generalCard.BorderSizePixel = 0
generalCard.Visible = false
generalCard.Parent = rightArea
Instance.new("UICorner", generalCard).CornerRadius = UDim.new(0, 8)
local gStroke = Instance.new("UIStroke", generalCard)
gStroke.Color = Color3.fromRGB(46, 58, 84)
gStroke.Thickness = 1

local gTitle = Instance.new("TextLabel")
gTitle.Size = UDim2.new(1, -14, 0, 20)
gTitle.Position = UDim2.new(0, 8, 0, 3)
gTitle.BackgroundTransparency = 1
gTitle.Text = HUB_NAME .. " • SPEED / JUMP / THEME"
gTitle.TextColor3 = Color3.fromRGB(150, 170, 210)
gTitle.TextSize = 10
gTitle.Font = Enum.Font.GothamBold
gTitle.TextXAlignment = Enum.TextXAlignment.Left
gTitle.Parent = generalCard

local gDiv = Instance.new("Frame")
gDiv.Size = UDim2.new(1, 0, 0, 1)
gDiv.Position = UDim2.new(0, 0, 0, 24)
gDiv.BackgroundColor3 = Color3.fromRGB(42, 53, 76)
gDiv.BorderSizePixel = 0
gDiv.Parent = generalCard

local popStatus = Instance.new("TextLabel")
popStatus.Size = UDim2.new(1, -16, 0, 22)
popStatus.Position = UDim2.new(0, 8, 0, 29)
popStatus.BackgroundColor3 = Color3.fromRGB(25, 31, 45)
popStatus.TextColor3 = Color3.fromRGB(175, 190, 220)
popStatus.Text = "SPD: 1x (16)  |  JMP: 1x"
popStatus.TextSize = 10
popStatus.Font = Enum.Font.GothamBold
popStatus.Parent = generalCard
Instance.new("UICorner", popStatus).CornerRadius = UDim.new(0, 6)

local function bumpBadge(activeAny)
	popStatus.Text = string.format(
		"SPD: %s (%g)  |  JMP: %s",
		speedMultiplier == 1.0 and "1x" or (speedMultiplier == 1.5 and "x1.5" or "x2"),
		BASE_SPEED * speedMultiplier,
		jumpMultiplier == 1.0 and "1x" or (jumpMultiplier == 1.5 and "x1.5" or "x2")
	)
	popStatus.BackgroundColor3 = activeAny and Color3.fromRGB(26, 98, 56) or Color3.fromRGB(25, 31, 45)
	popStatus.TextColor3 = activeAny and Color3.fromRGB(220, 255, 232) or Color3.fromRGB(175, 190, 220)
	popStatus.Size = UDim2.new(1, -24, 0, 18)
	TweenService:Create(popStatus, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, -16, 0, 22)
	}):Play()
end

local spdLbl = Instance.new("TextLabel")
spdLbl.Size = UDim2.new(0, 44, 0, 24)
spdLbl.Position = UDim2.new(0, 8, 0, 55)
spdLbl.BackgroundTransparency = 1
spdLbl.Text = "Speed"
spdLbl.TextColor3 = Color3.fromRGB(205, 215, 235)
spdLbl.TextSize = 11
spdLbl.Font = Enum.Font.GothamBold
spdLbl.TextXAlignment = Enum.TextXAlignment.Left
spdLbl.Parent = generalCard

local s1Btn = Instance.new("TextButton")
s1Btn.Size = UDim2.new(0, 46, 0, 24)
s1Btn.Position = UDim2.new(0, 54, 0, 55)
s1Btn.BackgroundColor3 = Color3.fromRGB(135, 42, 50)
s1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
s1Btn.Text = "1x"
s1Btn.TextSize = 11
s1Btn.Font = Enum.Font.GothamBold
s1Btn.Parent = generalCard
Instance.new("UICorner", s1Btn).CornerRadius = UDim.new(0, 6)

local s15Btn = Instance.new("TextButton")
s15Btn.Size = UDim2.new(0, 52, 0, 24)
s15Btn.Position = UDim2.new(0, 106, 0, 55)
s15Btn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
s15Btn.TextColor3 = Color3.fromRGB(235, 240, 252)
s15Btn.Text = "x1.5"
s15Btn.TextSize = 11
s15Btn.Font = Enum.Font.GothamBold
s15Btn.Parent = generalCard
Instance.new("UICorner", s15Btn).CornerRadius = UDim.new(0, 6)

local s2Btn = Instance.new("TextButton")
s2Btn.Size = UDim2.new(0, 48, 0, 24)
s2Btn.Position = UDim2.new(0, 164, 0, 55)
s2Btn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
s2Btn.TextColor3 = Color3.fromRGB(235, 240, 252)
s2Btn.Text = "x2"
s2Btn.TextSize = 11
s2Btn.Font = Enum.Font.GothamBold
s2Btn.Parent = generalCard
Instance.new("UICorner", s2Btn).CornerRadius = UDim.new(0, 6)

local jmpLbl = Instance.new("TextLabel")
jmpLbl.Size = UDim2.new(0, 44, 0, 24)
jmpLbl.Position = UDim2.new(0, 8, 0, 84)
jmpLbl.BackgroundTransparency = 1
jmpLbl.Text = "Jump"
jmpLbl.TextColor3 = Color3.fromRGB(205, 215, 235)
jmpLbl.TextSize = 11
jmpLbl.Font = Enum.Font.GothamBold
jmpLbl.TextXAlignment = Enum.TextXAlignment.Left
jmpLbl.Parent = generalCard

local j1Btn = Instance.new("TextButton")
j1Btn.Size = UDim2.new(0, 46, 0, 24)
j1Btn.Position = UDim2.new(0, 54, 0, 84)
j1Btn.BackgroundColor3 = Color3.fromRGB(135, 42, 50)
j1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
j1Btn.Text = "1x"
j1Btn.TextSize = 11
j1Btn.Font = Enum.Font.GothamBold
j1Btn.Parent = generalCard
Instance.new("UICorner", j1Btn).CornerRadius = UDim.new(0, 6)

local j15Btn = Instance.new("TextButton")
j15Btn.Size = UDim2.new(0, 52, 0, 24)
j15Btn.Position = UDim2.new(0, 106, 0, 84)
j15Btn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
j15Btn.TextColor3 = Color3.fromRGB(235, 240, 252)
j15Btn.Text = "x1.5"
j15Btn.TextSize = 11
j15Btn.Font = Enum.Font.GothamBold
j15Btn.Parent = generalCard
Instance.new("UICorner", j15Btn).CornerRadius = UDim.new(0, 6)

local j2Btn = Instance.new("TextButton")
j2Btn.Size = UDim2.new(0, 48, 0, 24)
j2Btn.Position = UDim2.new(0, 164, 0, 84)
j2Btn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
j2Btn.TextColor3 = Color3.fromRGB(235, 240, 252)
j2Btn.Text = "x2"
j2Btn.TextSize = 11
j2Btn.Font = Enum.Font.GothamBold
j2Btn.Parent = generalCard
Instance.new("UICorner", j2Btn).CornerRadius = UDim.new(0, 6)

local themeBtn = Instance.new("TextButton")
themeBtn.Size = UDim2.new(1, -16, 0, 24)
themeBtn.Position = UDim2.new(0, 8, 0, 113)
themeBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
themeBtn.TextColor3 = Color3.fromRGB(255, 225, 130)
themeBtn.Text = "Theme: Red-Black"
themeBtn.TextSize = 10
themeBtn.Font = Enum.Font.GothamBold
themeBtn.Parent = generalCard
Instance.new("UICorner", themeBtn).CornerRadius = UDim.new(0, 6)

local saveSettingBtn = Instance.new("TextButton")
saveSettingBtn.Size = UDim2.new(0, 132, 0, 24)
saveSettingBtn.Position = UDim2.new(0, 8, 0, 142)
saveSettingBtn.BackgroundColor3 = Color3.fromRGB(178, 34, 52)
saveSettingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveSettingBtn.Text = "Save Settings"
saveSettingBtn.TextSize = 10
saveSettingBtn.Font = Enum.Font.GothamBold
saveSettingBtn.Parent = generalCard
Instance.new("UICorner", saveSettingBtn).CornerRadius = UDim.new(0, 6)

local resetSettingBtn = Instance.new("TextButton")
resetSettingBtn.Size = UDim2.new(0, 68, 0, 24)
resetSettingBtn.Position = UDim2.new(1, -76, 0, 142)
resetSettingBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
resetSettingBtn.TextColor3 = Color3.fromRGB(220, 226, 242)
resetSettingBtn.Text = "Reset"
resetSettingBtn.TextSize = 10
resetSettingBtn.Font = Enum.Font.GothamBold
resetSettingBtn.Parent = generalCard
Instance.new("UICorner", resetSettingBtn).CornerRadius = UDim.new(0, 6)

local function applyJumpToHumanoid(hum)
	local desiredPower = BASE_JUMP_POWER * jumpMultiplier
	local desiredHeight = BASE_JUMP_HEIGHT * jumpMultiplier
	pcall(function()
		if hum.UseJumpPower then
			if hum.JumpPower ~= desiredPower then
				hum.JumpPower = desiredPower
			end
		else
			if hum.JumpHeight ~= desiredHeight then
				hum.JumpHeight = desiredHeight
			end
		end
	end)
end

local function refreshSpeedButtons()
	local idleBg = Color3.fromRGB(27, 33, 47)
	local activeBg = Color3.fromRGB(34, 130, 68)
	local offBg = Color3.fromRGB(135, 42, 50)
	s1Btn.BackgroundColor3 = (speedMultiplier == 1.0) and offBg or idleBg
	s15Btn.BackgroundColor3 = (speedMultiplier == 1.5) and activeBg or idleBg
	s2Btn.BackgroundColor3 = (speedMultiplier == 2.0) and activeBg or idleBg
end

local function refreshJumpButtons()
	local idleBg = Color3.fromRGB(27, 33, 47)
	local activeBg = Color3.fromRGB(34, 130, 68)
	local offBg = Color3.fromRGB(135, 42, 50)
	j1Btn.BackgroundColor3 = (jumpMultiplier == 1.0) and offBg or idleBg
	j15Btn.BackgroundColor3 = (jumpMultiplier == 1.5) and activeBg or idleBg
	j2Btn.BackgroundColor3 = (jumpMultiplier == 2.0) and activeBg or idleBg
end

local function setSpeed(mult)
	speedMultiplier = mult
	speedLockEnabled = (mult > 1.0)
	refreshSpeedButtons()
	bumpBadge(speedLockEnabled or jumpLockEnabled)
	saveSettings()
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function() hum.WalkSpeed = BASE_SPEED * speedMultiplier end)
	end
	notify("Speed set to " .. tostring(mult) .. "x", Color3.fromRGB(64, 196, 255))
end

local function setJump(mult)
	jumpMultiplier = mult
	jumpLockEnabled = (mult > 1.0)
	refreshJumpButtons()
	bumpBadge(speedLockEnabled or jumpLockEnabled)
	saveSettings()
	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		applyJumpToHumanoid(hum)
	end
	notify("Jump set to " .. tostring(mult) .. "x", Color3.fromRGB(64, 196, 255))
end

s1Btn.MouseButton1Click:Connect(function() setSpeed(1.0) end)
s15Btn.MouseButton1Click:Connect(function() setSpeed(1.5) end)
s2Btn.MouseButton1Click:Connect(function() setSpeed(2.0) end)

j1Btn.MouseButton1Click:Connect(function() setJump(1.0) end)
j15Btn.MouseButton1Click:Connect(function() setJump(1.5) end)
j2Btn.MouseButton1Click:Connect(function() setJump(2.0) end)

saveSettingBtn.MouseButton1Click:Connect(function()
	saveSettings()
	saveSettingBtn.Text = "Saved ✓"
	saveSettingBtn.BackgroundColor3 = Color3.fromRGB(34, 130, 68)
	notify("Settings saved", Color3.fromRGB(62, 235, 130))
	task.delay(1.2, function()
		if saveSettingBtn then
			local th = THEMES[currentThemeIndex] or THEMES[1]
			saveSettingBtn.Text = "Save Settings"
			saveSettingBtn.BackgroundColor3 = th.btnPrimary
		end
	end)
end)

-- ================= TAB 3: ITEMS (PLAYER ESP + EXIT ESP ONLY + SPECTATE + PIN) =================
local itemsCard = Instance.new("Frame")
itemsCard.Size = UDim2.new(1, -14, 1, -14)
itemsCard.Position = UDim2.new(0, 7, 0, 7)
itemsCard.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
itemsCard.BackgroundTransparency = cardBgAlpha
itemsCard.BorderSizePixel = 0
itemsCard.Visible = false
itemsCard.Parent = rightArea
Instance.new("UICorner", itemsCard).CornerRadius = UDim.new(0, 8)
local iStroke = Instance.new("UIStroke", itemsCard)
iStroke.Color = Color3.fromRGB(46, 58, 84)
iStroke.Thickness = 1

local iTitle = Instance.new("TextLabel")
iTitle.Size = UDim2.new(1, -14, 0, 20)
iTitle.Position = UDim2.new(0, 8, 0, 3)
iTitle.BackgroundTransparency = 1
iTitle.Text = HUB_NAME .. " • ESP / EXIT ONLY"
iTitle.TextColor3 = Color3.fromRGB(150, 170, 210)
iTitle.TextSize = 10
iTitle.Font = Enum.Font.GothamBold
iTitle.TextXAlignment = Enum.TextXAlignment.Left
iTitle.Parent = itemsCard

local iDiv = Instance.new("Frame")
iDiv.Size = UDim2.new(1, 0, 0, 1)
iDiv.Position = UDim2.new(0, 0, 0, 24)
iDiv.BackgroundColor3 = Color3.fromRGB(42, 53, 76)
iDiv.BorderSizePixel = 0
iDiv.Parent = itemsCard

local nameMoveBoxBtn = Instance.new("TextButton")
nameMoveBoxBtn.Size = UDim2.new(1, -16, 0, 24)
nameMoveBoxBtn.Position = UDim2.new(0, 8, 0, 28)
nameMoveBoxBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
nameMoveBoxBtn.TextColor3 = Color3.fromRGB(228, 233, 245)
nameMoveBoxBtn.Text = "Player ESP (Name/Box) : OFF"
nameMoveBoxBtn.TextSize = 10
nameMoveBoxBtn.Font = Enum.Font.GothamBold
nameMoveBoxBtn.Parent = itemsCard
Instance.new("UICorner", nameMoveBoxBtn).CornerRadius = UDim.new(0, 6)

local exitEspBtn = Instance.new("TextButton")
exitEspBtn.Size = UDim2.new(1, -16, 0, 24)
exitEspBtn.Position = UDim2.new(0, 8, 0, 56)
exitEspBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
exitEspBtn.TextColor3 = Color3.fromRGB(130, 255, 175)
exitEspBtn.Text = "ESP Exit Path : OFF"
exitEspBtn.TextSize = 10
exitEspBtn.Font = Enum.Font.GothamBold
exitEspBtn.Parent = itemsCard
Instance.new("UICorner", exitEspBtn).CornerRadius = UDim.new(0, 6)

local spectateBtn = Instance.new("TextButton")
spectateBtn.Size = UDim2.new(1, -16, 0, 24)
spectateBtn.Position = UDim2.new(0, 8, 0, 84)
spectateBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
spectateBtn.TextColor3 = Color3.fromRGB(228, 233, 245)
spectateBtn.Text = "Spectate Player : OFF"
spectateBtn.TextSize = 10
spectateBtn.Font = Enum.Font.GothamBold
spectateBtn.Parent = itemsCard
Instance.new("UICorner", spectateBtn).CornerRadius = UDim.new(0, 6)

local markKillerBtn = Instance.new("TextButton")
markKillerBtn.Size = UDim2.new(0, 134, 0, 24)
markKillerBtn.Position = UDim2.new(0, 8, 0, 112)
markKillerBtn.BackgroundColor3 = Color3.fromRGB(68, 26, 34)
markKillerBtn.TextColor3 = Color3.fromRGB(255, 155, 165)
markKillerBtn.Text = "Pin Nearest (1 Killer)"
markKillerBtn.TextSize = 10
markKillerBtn.Font = Enum.Font.GothamBold
markKillerBtn.Parent = itemsCard
Instance.new("UICorner", markKillerBtn).CornerRadius = UDim.new(0, 6)

local clearMarksBtn = Instance.new("TextButton")
clearMarksBtn.Size = UDim2.new(0, 74, 0, 24)
clearMarksBtn.Position = UDim2.new(1, -82, 0, 112)
clearMarksBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
clearMarksBtn.TextColor3 = Color3.fromRGB(205, 215, 235)
clearMarksBtn.Text = "Reset ESP"
clearMarksBtn.TextSize = 10
clearMarksBtn.Font = Enum.Font.GothamBold
clearMarksBtn.Parent = itemsCard
Instance.new("UICorner", clearMarksBtn).CornerRadius = UDim.new(0, 6)

local legendLabel = Instance.new("TextLabel")
legendLabel.Size = UDim2.new(1, -16, 0, 24)
legendLabel.Position = UDim2.new(0, 8, 0, 141)
legendLabel.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
legendLabel.BackgroundTransparency = hasBgPhoto and 0.35 or 0
legendLabel.TextColor3 = Color3.fromRGB(215, 224, 242)
legendLabel.Text = "Green = Exit Path"
legendLabel.TextSize = 10
legendLabel.Font = Enum.Font.GothamBold
legendLabel.Parent = itemsCard
Instance.new("UICorner", legendLabel).CornerRadius = UDim.new(0, 6)

local function stopSpectate()
	spectateEnabled = false
	spectateBtn.Text = "Spectate Player : OFF"
	spectateBtn.BackgroundColor3 = Color3.fromRGB(27, 33, 47)
	pcall(function()
		local cam = workspace.CurrentCamera
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if cam and hum then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = hum
		end
	end)
end

spectateBtn.MouseButton1Click:Connect(function()
	local targets = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character and p.Character:FindFirstChildOfClass("Humanoid") then
			table.insert(targets, p)
		end
	end

	if #targets == 0 then
		stopSpectate()
		notify("No other player to spectate", Color3.fromRGB(255, 110, 126))
		return
	end

	spectateEnabled = true
	spectateIndex = (spectateIndex % #targets) + 1
	local chosen = targets[spectateIndex]
	local targetHum = chosen.Character:FindFirstChildOfClass("Humanoid")
	if targetHum then
		pcall(function()
			local cam = workspace.CurrentCamera
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = targetHum
		end)
		spectateBtn.Text = "Watching: " .. chosen.DisplayName
		spectateBtn.BackgroundColor3 = Color3.fromRGB(34, 130, 68)
		notify("Spectating " .. chosen.DisplayName, Color3.fromRGB(64, 196, 255))
	end
end)

markKillerBtn.MouseButton1Click:Connect(function()
	local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local bestPlr = nil
	local bestDist = math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			if r and myRoot then
				local d = (myRoot.Position - r.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestPlr = p
				end
			elseif not bestPlr then
				bestPlr = p
			end
		end
	end

	if bestPlr then
		pinnedKillerUserId = bestPlr.UserId
		legendLabel.Text = "Pinned [K]: " .. bestPlr.DisplayName
		notify("Pinned killer: " .. bestPlr.DisplayName, Color3.fromRGB(255, 68, 82))
	end
end)

clearMarksBtn.MouseButton1Click:Connect(function()
	pinnedKillerUserId = nil
	stopSpectate()
	legendLabel.Text = "Mode: Auto Detect"
	notify("Reset ESP & Spectate", Color3.fromRGB(215, 224, 242))
end)

-- ================= SIDEBAR TABS =================
local tabHomeBtn = Instance.new("TextButton")
tabHomeBtn.Size = UDim2.new(1, -10, 0, 30)
tabHomeBtn.Position = UDim2.new(0, 5, 0, 8)
tabHomeBtn.BackgroundColor3 = Color3.fromRGB(178, 34, 52)
tabHomeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tabHomeBtn.Text = "Home"
tabHomeBtn.TextSize = 11
tabHomeBtn.Font = Enum.Font.GothamBold
tabHomeBtn.Parent = sidebar
Instance.new("UICorner", tabHomeBtn).CornerRadius = UDim.new(0, 6)

local tabGeneralBtn = Instance.new("TextButton")
tabGeneralBtn.Size = UDim2.new(1, -10, 0, 30)
tabGeneralBtn.Position = UDim2.new(0, 5, 0, 44)
tabGeneralBtn.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
tabGeneralBtn.TextColor3 = Color3.fromRGB(185, 195, 215)
tabGeneralBtn.Text = "General"
tabGeneralBtn.TextSize = 11
tabGeneralBtn.Font = Enum.Font.GothamBold
tabGeneralBtn.Parent = sidebar
Instance.new("UICorner", tabGeneralBtn).CornerRadius = UDim.new(0, 6)

local tabItemsBtn = Instance.new("TextButton")
tabItemsBtn.Size = UDim2.new(1, -10, 0, 30)
tabItemsBtn.Position = UDim2.new(0, 5, 0, 80)
tabItemsBtn.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
tabItemsBtn.TextColor3 = Color3.fromRGB(185, 195, 215)
tabItemsBtn.Text = "Items"
tabItemsBtn.TextSize = 11
tabItemsBtn.Font = Enum.Font.GothamBold
tabItemsBtn.Parent = sidebar
Instance.new("UICorner", tabItemsBtn).CornerRadius = UDim.new(0, 6)

local function applyThemeVisuals()
	local th = THEMES[currentThemeIndex] or THEMES[1]
	photoStroke.Color = th.accent
	winStroke.Color = th.accent
	accentDot.BackgroundColor3 = th.accent
	logoBrandLabel.TextColor3 = th.brandText
	copyTgBtn.BackgroundColor3 = th.btnPrimary
	saveSettingBtn.BackgroundColor3 = th.btnPrimary
	themeBtn.Text = "Theme: " .. th.name

	if OPEN_BUTTON_IMAGE_ID == "" then
		fallbackText.TextColor3 = th.brandText
	end

	local inactiveCol = Color3.fromRGB(23, 29, 41)
	tabHomeBtn.BackgroundColor3 = (currentTabName == "Home") and th.tabActive or inactiveCol
	tabGeneralBtn.BackgroundColor3 = (currentTabName == "General") and th.tabActive or inactiveCol
	tabItemsBtn.BackgroundColor3 = (currentTabName == "Items") and th.tabActive or inactiveCol

	tabHomeBtn.TextColor3 = (currentTabName == "Home") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 195, 215)
	tabGeneralBtn.TextColor3 = (currentTabName == "General") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 195, 215)
	tabItemsBtn.TextColor3 = (currentTabName == "Items") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 195, 215)
end

local function refreshVisualButtonsUI()
	nameMoveBoxBtn.Text = boxNameMoveEnabled and "Player ESP (Name/Box) : ON" or "Player ESP (Name/Box) : OFF"
	nameMoveBoxBtn.BackgroundColor3 = boxNameMoveEnabled and Color3.fromRGB(34, 130, 68) or Color3.fromRGB(27, 33, 47)

	exitEspBtn.Text = exitEspEnabled and "ESP Exit Path : ON" or "ESP Exit Path : OFF"
	exitEspBtn.BackgroundColor3 = exitEspEnabled and Color3.fromRGB(34, 130, 68) or Color3.fromRGB(27, 33, 47)

	sizeBtn.Text = compactScale and "85%" or "100%"
	uiScale.Scale = compactScale and 0.85 or 1.0
end

local function selectTab(tabName)
	currentTabName = tabName
	homeCard.Visible = (tabName == "Home")
	generalCard.Visible = (tabName == "General")
	itemsCard.Visible = (tabName == "Items")
	applyThemeVisuals()
end

resetSettingBtn.MouseButton1Click:Connect(function()
	currentThemeIndex = 1
	compactScale = false
	speedMultiplier = 1.0
	speedLockEnabled = false
	jumpMultiplier = 1.0
	jumpLockEnabled = false
	boxNameMoveEnabled = false
	exitEspEnabled = false
	pinnedKillerUserId = nil
	stopSpectate()

	refreshSpeedButtons()
	refreshJumpButtons()
	bumpBadge(false)
	refreshVisualButtonsUI()
	applyThemeVisuals()
	saveSettings()

	local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum.WalkSpeed = BASE_SPEED
			if hum.UseJumpPower then
				hum.JumpPower = BASE_JUMP_POWER
			else
				hum.JumpHeight = BASE_JUMP_HEIGHT
			end
		end)
	end
	notify("All settings reset", Color3.fromRGB(255, 215, 95))
end)

sizeBtn.MouseButton1Click:Connect(function()
	compactScale = not compactScale
	refreshVisualButtonsUI()
	saveSettings()
	notify("UI Scale: " .. (compactScale and "85%" or "100%"), Color3.fromRGB(80, 165, 255))
end)

themeBtn.MouseButton1Click:Connect(function()
	currentThemeIndex = currentThemeIndex + 1
	if currentThemeIndex > #THEMES then
		currentThemeIndex = 1
	end
	applyThemeVisuals()
	saveSettings()
	local th = THEMES[currentThemeIndex] or THEMES[1]
	notify("Theme: " .. th.name, th.accent)
end)

tabHomeBtn.MouseButton1Click:Connect(function() selectTab("Home") end)
tabGeneralBtn.MouseButton1Click:Connect(function() selectTab("General") end)
tabItemsBtn.MouseButton1Click:Connect(function() selectTab("Items") end)

refreshSpeedButtons()
refreshJumpButtons()
bumpBadge(speedLockEnabled or jumpLockEnabled)
refreshVisualButtonsUI()
applyThemeVisuals()

if OPEN_BUTTON_IMAGE_ID ~= "" then
	photoOpenBtn.Image = OPEN_BUTTON_IMAGE_ID
	fallbackText.Visible = false
end

if PANEL_BG_IMAGE_ID ~= "" then
	panelBgImage.Image = PANEL_BG_IMAGE_ID
	panelBgImage.Visible = true
end

nameMoveBoxBtn.MouseButton1Click:Connect(function()
	boxNameMoveEnabled = not boxNameMoveEnabled
	refreshVisualButtonsUI()
	saveSettings()
	notify("Player ESP " .. (boxNameMoveEnabled and "ON" or "OFF"), Color3.fromRGB(64, 196, 255))
end)

exitEspBtn.MouseButton1Click:Connect(function()
	exitEspEnabled = not exitEspEnabled
	refreshVisualButtonsUI()
	saveSettings()
	notify("Exit Path ESP " .. (exitEspEnabled and "ON" or "OFF"), Color3.fromRGB(62, 235, 130))
end)

local function setPanelVisibility(state)
	panelOpen = state
	mainFrame.Visible = panelOpen
	saveSettings()
end

closeBtn.MouseButton1Click:Connect(function()
	setPanelVisibility(false)
	notify("Menu hidden (tap QII button)", Color3.fromRGB(185, 200, 225))
end)

photoOpenBtn.MouseButton1Click:Connect(function()
	setPanelVisibility(not panelOpen)
end)

-- ================= ESP EXIT PATH ONLY =================
local function isExitObject(obj)
	if not (obj:IsA("BasePart") or obj:IsA("Model")) then return false end
	local lower = string.lower(obj.Name)
	return string.find(lower, "exit", 1, true) ~= nil or string.find(lower, "escape", 1, true) ~= nil
end

local function clearExitVisuals()
	for obj, item in pairs(exitVisuals) do
		pcall(function()
			if item.box then item.box:Destroy() end
			if item.tag then item.tag:Destroy() end
		end)
		exitVisuals[obj] = nil
	end
end

local function scanExitObjects()
	for obj, item in pairs(exitVisuals) do
		if not obj or not obj.Parent then
			pcall(function()
				if item.box then item.box:Destroy() end
				if item.tag then item.tag:Destroy() end
			end)
			exitVisuals[obj] = nil
		end
	end

	if not exitEspEnabled then
		clearExitVisuals()
		return
	end

	local foundNew = 0
	for _, desc in ipairs(workspace:GetDescendants()) do
		if not exitVisuals[desc] and isExitObject(desc) then
			local targetPart = desc:IsA("BasePart") and desc or desc:FindFirstChildWhichIsA("BasePart")
			if targetPart then
				local box = Instance.new("Highlight")
				box.Name = "ExitPathESP"
				box.Adornee = desc
				box.FillColor = EXIT_COLOR
				box.OutlineColor = EXIT_OUTLINE
				box.FillTransparency = 0.65
				box.OutlineTransparency = 0.05
				box.Parent = desc

				local tag = Instance.new("BillboardGui")
				tag.Name = "ExitPathTag"
				tag.Adornee = targetPart
				tag.Size = UDim2.new(0, 96, 0, 18)
				tag.StudsOffset = Vector3.new(0, 1.5, 0)
				tag.AlwaysOnTop = true
				tag.Parent = targetPart

				local txt = Instance.new("TextLabel")
				txt.Size = UDim2.new(1, 0, 1, 0)
				txt.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
				txt.BackgroundTransparency = 0.35
				txt.TextColor3 = EXIT_COLOR
				txt.TextSize = 10
				txt.Font = Enum.Font.GothamBold
				txt.Text = "[EXIT]"
				txt.Parent = tag
				Instance.new("UICorner", txt).CornerRadius = UDim.new(0, 4)

				exitVisuals[desc] = {
					part = targetPart,
					box = box,
					tag = tag,
					txt = txt,
				}
				foundNew = foundNew + 1
			end
		end
	end

	if foundNew > 0 then
		notify("Exit path detected (" .. tostring(foundNew) .. ")", Color3.fromRGB(62, 235, 130))
	end
end

-- ================= ESP PLAYERS =================
local function getMoveLabel(hum)
	local ok, st = pcall(function() return hum:GetState() end)
	if ok and (st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall) then
		return "Air"
	elseif hum.MoveDirection.Magnitude > 0.05 then
		return "Walk"
	else
		return "Idle"
	end
end

local function cleanupPlayer(plr)
	local item = visuals[plr]
	if item then
		pcall(function()
			if item.box then item.box:Destroy() end
			if item.tag then item.tag:Destroy() end
		end)
		visuals[plr] = nil
	end
end

local function attachPlayer(plr)
	if plr == localPlayer then return end

	local function onChar(char)
		cleanupPlayer(plr)
		task.spawn(function()
			local hum = char:WaitForChild("Humanoid", 6)
			local head = char:WaitForChild("Head", 6)
			if not hum or not head then return end

			local box = Instance.new("Highlight")
			box.Name = "RoleBoxESP"
			box.Adornee = char
			box.FillTransparency = 0.8
			box.OutlineTransparency = 0.1
			box.Enabled = boxNameMoveEnabled
			box.Parent = char

			local tag = Instance.new("BillboardGui")
			tag.Name = "RoleNameTag"
			tag.Adornee = head
			tag.Size = UDim2.new(0, 132, 0, 22)
			tag.StudsOffset = Vector3.new(0, 1.8, 0)
			tag.AlwaysOnTop = true
			tag.Enabled = boxNameMoveEnabled
			tag.Parent = head

			local txt = Instance.new("TextLabel")
			txt.Size = UDim2.new(1, 0, 1, 0)
			txt.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
			txt.BackgroundTransparency = 0.3
			txt.TextSize = 11
			txt.TextScaled = false
			txt.TextTruncate = Enum.TextTruncate.AtEnd
			txt.Font = Enum.Font.GothamBold
			txt.Text = plr.DisplayName
			txt.Parent = tag
			Instance.new("UICorner", txt).CornerRadius = UDim.new(0, 5)

			visuals[plr] = {
				char = char,
				hum = hum,
				box = box,
				tag = tag,
				txt = txt,
			}
		end)
	end

	if plr.Character then
		onChar(plr.Character)
	end
	plr.CharacterAdded:Connect(onChar)
end

for _, p in ipairs(Players:GetPlayers()) do
	attachPlayer(p)
end
Players.PlayerAdded:Connect(attachPlayer)
Players.PlayerRemoving:Connect(cleanupPlayer)

-- ================= MAIN LOOP =================
RunService.RenderStepped:Connect(function()
	pcall(function()
		local myChar = localPlayer.Character
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if myHum then
			if speedLockEnabled then
				local dSpeed = BASE_SPEED * speedMultiplier
				if myHum.WalkSpeed ~= dSpeed then
					myHum.WalkSpeed = dSpeed
				end
			end
			if jumpLockEnabled then
				applyJumpToHumanoid(myHum)
			end
		end

		local now = os.clock()
		if now - lastWorldScan >= 1.5 then
			lastWorldScan = now
			scanExitObjects()
		end

		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

		if exitEspEnabled then
			for _, eItem in pairs(exitVisuals) do
				if eItem.part and eItem.part.Parent then
					local dStr = ""
					if myRoot then
						dStr = string.format(" %dm", math.floor((myRoot.Position - eItem.part.Position).Magnitude))
					end
					eItem.txt.Text = "[EXIT]" .. dStr
				end
			end
		end

		local nearestKillerDist = math.huge
		local nearestKillerName = ""
		local aliveCount = 0

		for plr, item in pairs(visuals) do
			local char = item.char
			local hum = item.hum
			local alive = plr.Parent ~= nil and char.Parent ~= nil and hum.Health > 0
			if alive then
				aliveCount = aliveCount + 1
			end

			local isKiller = isPlayerKiller(plr)
			local mainCol = isKiller and KILLER_COLOR or SURVIVOR_COLOR
			local outCol = isKiller and KILLER_OUTLINE or SURVIVOR_OUTLINE

			item.box.FillColor = mainCol
			item.box.OutlineColor = outCol
			item.txt.TextColor3 = isKiller and Color3.fromRGB(255, 115, 125) or Color3.fromRGB(115, 215, 255)

			local showBoxTag = alive and boxNameMoveEnabled
			item.box.Enabled = showBoxTag
			item.tag.Enabled = showBoxTag

			local root = char:FindFirstChild("HumanoidRootPart")
			local distStuds = nil
			if myRoot and root then
				distStuds = (myRoot.Position - root.Position).Magnitude
			end

			if alive and isKiller and distStuds and distStuds < nearestKillerDist then
				nearestKillerDist = distStuds
				nearestKillerName = plr.DisplayName
			end

			if showBoxTag then
				local distStr = distStuds and string.format(" %dm", math.floor(distStuds)) or ""
				local roleTag = isKiller and "[KILLER]" or "[SURV]"
				item.txt.Text = string.format("%s %s • %s%s", roleTag, plr.DisplayName, getMoveLabel(hum), distStr)
			end
		end

		if nearestKillerDist <= ALERT_DISTANCE_STUDS then
			alertBanner.Visible = true
			alertBanner.Text = string.format("⚠ KILLER NEAR: %s (%dm)", nearestKillerName, math.floor(nearestKillerDist))
			winStroke.Color = Color3.fromRGB(255, 42, 62)
			winStroke.Thickness = 2.2
		else
			alertBanner.Visible = false
			local th = THEMES[currentThemeIndex] or THEMES[1]
			winStroke.Color = th.accent
			winStroke.Thickness = 1.4
		end

		legendLabel.Text = string.format("Alive: %d | Green = Exit Path", aliveCount)
	end)
end)
