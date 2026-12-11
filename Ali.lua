local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local function randomName(prefix)
	local ok, guid = pcall(function()
		return HttpService:GenerateGUID(false):gsub("-", ""):sub(1, 8)
	end)
	if ok and guid then
		return (prefix or "UI_") .. guid
	end
	return (prefix or "UI_") .. tostring(math.random(100000, 999999))
end

local connections = {}
local function trackConn(conn)
	if conn then
		table.insert(connections, conn)
	end
	return conn
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = randomName("Sys_")
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

local placed = false
pcall(function()
	local cg = game:GetService("CoreGui")
	if cg then
		ScreenGui.Parent = cg
		placed = true
	end
end)
if not placed or not ScreenGui.Parent then
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	if pg then
		ScreenGui.Parent = pg
	end
end

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.Name = randomName("C_")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function stroke(inst, col, th)
	local s = Instance.new("UIStroke")
	s.Name = randomName("S_")
	s.Color = col
	s.Thickness = th or 1.5
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- ==================== شاشة كلمة المرور (Ali - 5 محاولات) ====================
local CORRECT_KEY = "Ali"
local MAX_ATTEMPTS = 5
local attemptsLeft = MAX_ATTEMPTS
local unlocked = false
local lockedOut = false

local KeyFrame = Instance.new("Frame")
KeyFrame.Name = randomName("Key_")
KeyFrame.Size = UDim2.new(0, 300, 0, 190)
KeyFrame.Position = UDim2.new(0.5, -150, 0.5, -95)
KeyFrame.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
KeyFrame.BorderSizePixel = 0
KeyFrame.ZIndex = 100
KeyFrame.Parent = ScreenGui
round(KeyFrame, 16)
stroke(KeyFrame, Color3.fromRGB(0, 210, 255), 2)

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Name = randomName("KeyT_")
KeyTitle.Size = UDim2.new(1, -20, 0, 32)
KeyTitle.Position = UDim2.new(0, 10, 0, 8)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "أدخل كلمة المرور"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.TextSize = 16
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.ZIndex = 101
KeyTitle.Parent = KeyFrame

local AttemptsLabel = Instance.new("TextLabel")
AttemptsLabel.Name = randomName("KeyAtt_")
AttemptsLabel.Size = UDim2.new(1, -20, 0, 18)
AttemptsLabel.Position = UDim2.new(0, 10, 0, 38)
AttemptsLabel.BackgroundTransparency = 1
AttemptsLabel.Text = "المحاولات المتبقية: " .. attemptsLeft .. " / " .. MAX_ATTEMPTS
AttemptsLabel.TextColor3 = Color3.fromRGB(165, 185, 225)
AttemptsLabel.TextSize = 11
AttemptsLabel.Font = Enum.Font.GothamBold
AttemptsLabel.ZIndex = 101
AttemptsLabel.Parent = KeyFrame

local KeyBox = Instance.new("TextBox")
KeyBox.Name = randomName("KeyB_")
KeyBox.Size = UDim2.new(1, -32, 0, 38)
KeyBox.Position = UDim2.new(0, 16, 0, 62)
KeyBox.BackgroundColor3 = Color3.fromRGB(34, 42, 70)
KeyBox.PlaceholderText = "اكتب كلمة المرور هنا..."
KeyBox.PlaceholderColor3 = Color3.fromRGB(150, 165, 200)
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.TextSize = 15
KeyBox.Font = Enum.Font.GothamBold
KeyBox.ClearTextOnFocus = false
KeyBox.ZIndex = 101
KeyBox.Parent = KeyFrame
round(KeyBox, 10)
stroke(KeyBox, Color3.fromRGB(0, 180, 255), 1.2)

local KeyStatus = Instance.new("TextLabel")
KeyStatus.Name = randomName("KeyS_")
KeyStatus.Size = UDim2.new(1, -20, 0, 20)
KeyStatus.Position = UDim2.new(0, 10, 0, 104)
KeyStatus.BackgroundTransparency = 1
KeyStatus.Text = ""
KeyStatus.TextColor3 = Color3.fromRGB(255, 75, 110)
KeyStatus.TextSize = 12
KeyStatus.Font = Enum.Font.GothamBold
KeyStatus.ZIndex = 101
KeyStatus.Parent = KeyFrame

local SubmitKeyBtn = Instance.new("TextButton")
SubmitKeyBtn.Name = randomName("KeyBtn_")
SubmitKeyBtn.Size = UDim2.new(1, -32, 0, 40)
SubmitKeyBtn.Position = UDim2.new(0, 16, 0, 132)
SubmitKeyBtn.BackgroundColor3 = Color3.fromRGB(25, 145, 105)
SubmitKeyBtn.Text = "تأكيد الدخول"
SubmitKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SubmitKeyBtn.TextSize = 14
SubmitKeyBtn.Font = Enum.Font.GothamBold
SubmitKeyBtn.ZIndex = 101
SubmitKeyBtn.Parent = KeyFrame
round(SubmitKeyBtn, 10)

local function killScriptCompletely()
	if lockedOut then return end
	lockedOut = true
	KeyBox.TextEditable = false
	SubmitKeyBtn.Active = false
	AttemptsLabel.Text = "المحاولات المتبقية: 0 / " .. MAX_ATTEMPTS
	KeyStatus.TextColor3 = Color3.fromRGB(255, 55, 75)
	KeyStatus.Text = "انتهت المحاولات! إغلاق..."
	task.wait(0.8)

	for _, conn in ipairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(connections)

	pcall(function()
		if ScreenGui then
			ScreenGui:Destroy()
		end
	end)
end

local function startMainScript()
	if unlocked or lockedOut then return end
	unlocked = true
	pcall(function() KeyFrame:Destroy() end)

	local espEnabled = false
	local teamCheckEnabled = false
	local antiLagEnabled = false
	local aimbotEnabled = false
	local flyEnabled = false
	local infJumpEnabled = false
	local visibilityCheckEnabled = true
	local ignoreTeamEnabled = true
	local menuOpen = false
	local espObjects = {}
	local savedEffects = {}

	local fovRadius = 120
	local MIN_FOV = 40
	local MAX_FOV = 300
	local AIM_MAX_DISTANCE = 500
	local AIM_SMOOTHNESS = 0.85
	local BULLET_SPEED = 450
	local PREDICTION_MULTIPLIER = 1.15

	local flySpeed = 60
	local MIN_FLY_SPEED = 15
	local MAX_FLY_SPEED = 250
	local flyBodyVel = nil
	local flyBodyGyro = nil

	-- ==================== شاشة الترحيب الملونة ====================
	local WelcomeBanner = Instance.new("Frame")
	WelcomeBanner.Name = randomName("Wel_")
	WelcomeBanner.Size = UDim2.new(0, 380, 0, 80)
	WelcomeBanner.Position = UDim2.new(0.5, -190, 0.5, -40)
	WelcomeBanner.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
	WelcomeBanner.BorderSizePixel = 0
	WelcomeBanner.ZIndex = 50
	WelcomeBanner.Parent = ScreenGui
	round(WelcomeBanner, 14)
	local welcomeStroke = stroke(WelcomeBanner, Color3.fromRGB(0, 210, 255), 2)

	local WelcomeLabel = Instance.new("TextLabel")
	WelcomeLabel.Name = randomName("WelLbl_")
	WelcomeLabel.Size = UDim2.new(1, -20, 1, -10)
	WelcomeLabel.Position = UDim2.new(0, 10, 0, 5)
	WelcomeLabel.BackgroundTransparency = 1
	WelcomeLabel.Text = "أهلاً بك في سكربت المطور علي"
	WelcomeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	WelcomeLabel.TextScaled = true
	WelcomeLabel.Font = Enum.Font.GothamBold
	WelcomeLabel.ZIndex = 51
	WelcomeLabel.Parent = WelcomeBanner

	local welcomeGradient = Instance.new("UIGradient")
	welcomeGradient.Name = randomName("Grad_")
	welcomeGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 75, 110)),
		ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 185, 45)),
		ColorSequenceKeypoint.new(0.40, Color3.fromRGB(45, 230, 155)),
		ColorSequenceKeypoint.new(0.60, Color3.fromRGB(55, 175, 255)),
		ColorSequenceKeypoint.new(0.80, Color3.fromRGB(165, 85, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 85, 195)),
	})
	welcomeGradient.Parent = WelcomeLabel

	local welcomeStrokeGrad = Instance.new("UIGradient")
	welcomeStrokeGrad.Name = randomName("SGrad_")
	welcomeStrokeGrad.Color = welcomeGradient.Color
	welcomeStrokeGrad.Parent = welcomeStroke

	-- ==================== دائرة FOV ====================
	local FovCircle = Instance.new("Frame")
	FovCircle.Name = randomName("Fov_")
	FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
	FovCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
	FovCircle.BackgroundTransparency = 1
	FovCircle.Visible = false
	FovCircle.ZIndex = 2
	FovCircle.Parent = ScreenGui
	round(FovCircle, 999)
	local fovStroke = stroke(FovCircle, Color3.fromRGB(0, 225, 255), 1.6)

	-- ==================== زر علي الدائري ====================
	local ToggleCircle = Instance.new("TextButton")
	ToggleCircle.Name = randomName("Btn_")
	ToggleCircle.Size = UDim2.new(0, 62, 0, 62)
	ToggleCircle.Position = UDim2.new(-0.15, 0, 0.35, 0)
	ToggleCircle.BackgroundColor3 = Color3.fromRGB(28, 34, 58)
	ToggleCircle.Text = "علي"
	ToggleCircle.TextColor3 = Color3.fromRGB(255, 255, 255)
	ToggleCircle.TextSize = 14
	ToggleCircle.Font = Enum.Font.GothamBold
	ToggleCircle.AutoButtonColor = true
	ToggleCircle.Visible = false
	ToggleCircle.ZIndex = 10
	ToggleCircle.Parent = ScreenGui
	round(ToggleCircle, 999)
	local circleStroke = stroke(ToggleCircle, Color3.fromRGB(0, 210, 255), 2.5)

	task.spawn(function()
		local running = true
		task.spawn(function()
			local angle = 0
			while running and WelcomeBanner.Parent do
				angle = (angle + 3) % 360
				pcall(function()
					welcomeGradient.Rotation = angle
					welcomeStrokeGrad.Rotation = angle
				end)
				RunService.RenderStepped:Wait()
			end
		end)

		task.wait(2.5)
		running = false

		pcall(function()
			TweenService:Create(WelcomeBanner, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(WelcomeLabel, TweenInfo.new(0.45), { TextTransparency = 1 }):Play()
			TweenService:Create(welcomeStroke, TweenInfo.new(0.45), { Transparency = 1 }):Play()
		end)

		task.wait(0.48)
		pcall(function() WelcomeBanner:Destroy() end)

		ToggleCircle.Visible = true
		pcall(function()
			TweenService:Create(
				ToggleCircle,
				TweenInfo.new(0.75, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Position = UDim2.new(0.05, 0, 0.35, 0) }
			):Play()
		end)
	end)

	do
		local dragging = false
		local dragged = false
		local startInput, startPos

		trackConn(ToggleCircle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragged = false
				startInput = input.Position
				startPos = ToggleCircle.Position
			end
		end))

		trackConn(ToggleCircle.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))

		trackConn(UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startInput
				if delta.Magnitude > 8 then
					dragged = true
				end
				if dragged then
					ToggleCircle.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
				end
			end
		end))
	end

	-- ==================== القائمة الرئيسية المكبرة (مجلدات باليسار + محتوى باليمين) ====================
	local MainMenu = Instance.new("Frame")
	MainMenu.Name = randomName("Menu_")
	MainMenu.Size = UDim2.new(0, 430, 0, 315)
	MainMenu.Position = UDim2.new(0.5, -215, 0.5, -157.5)
	MainMenu.BackgroundColor3 = Color3.fromRGB(22, 26, 44)
	MainMenu.BorderSizePixel = 0
	MainMenu.Visible = false
	MainMenu.ZIndex = 15
	MainMenu.Parent = ScreenGui
	round(MainMenu, 18)
	local menuStroke = stroke(MainMenu, Color3.fromRGB(0, 195, 255), 2.2)

	local Header = Instance.new("Frame")
	Header.Name = randomName("Hdr_")
	Header.Size = UDim2.new(1, 0, 0, 44)
	Header.BackgroundColor3 = Color3.fromRGB(34, 42, 70)
	Header.BorderSizePixel = 0
	Header.ZIndex = 16
	Header.Parent = MainMenu
	round(Header, 18)

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Name = randomName("Lbl_")
	TitleLabel.Size = UDim2.new(1, -60, 1, 0)
	TitleLabel.Position = UDim2.new(0, 16, 0, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = "الصفحة الأساسية • المطور علي"
	TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	TitleLabel.TextSize = 14
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.ZIndex = 17
	TitleLabel.Parent = Header

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Name = randomName("Cls_")
	CloseBtn.Size = UDim2.new(0, 28, 0, 28)
	CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
	CloseBtn.BackgroundColor3 = Color3.fromRGB(210, 55, 75)
	CloseBtn.Text = "✕"
	CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	CloseBtn.TextSize = 13
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.ZIndex = 18
	CloseBtn.Parent = Header
	round(CloseBtn, 9)

	trackConn(CloseBtn.MouseButton1Click:Connect(function()
		menuOpen = false
		MainMenu.Visible = false
	end))

	local LeftSidebar = Instance.new("Frame")
	LeftSidebar.Name = randomName("Side_")
	LeftSidebar.Size = UDim2.new(0, 142, 1, -58)
	LeftSidebar.Position = UDim2.new(0, 10, 0, 50)
	LeftSidebar.BackgroundColor3 = Color3.fromRGB(28, 34, 58)
	LeftSidebar.BorderSizePixel = 0
	LeftSidebar.ZIndex = 16
	LeftSidebar.Parent = MainMenu
	round(LeftSidebar, 14)
	local sideStroke = stroke(LeftSidebar, Color3.fromRGB(0, 210, 255), 1.3)

	local ContentContainer = Instance.new("Frame")
	ContentContainer.Name = randomName("Cont_")
	ContentContainer.Size = UDim2.new(1, -168, 1, -58)
	ContentContainer.Position = UDim2.new(0, 158, 0, 50)
	ContentContainer.BackgroundTransparency = 1
	ContentContainer.ZIndex = 16
	ContentContainer.Parent = MainMenu

	local HomePage = Instance.new("Frame")
	HomePage.Name = randomName("Pg_")
	HomePage.Size = UDim2.new(1, 0, 1, 0)
	HomePage.BackgroundTransparency = 1
	HomePage.Visible = true
	HomePage.ZIndex = 17
	HomePage.Parent = ContentContainer

	local EspPage = Instance.new("Frame")
	EspPage.Name = randomName("Pg_")
	EspPage.Size = UDim2.new(1, 0, 1, 0)
	EspPage.BackgroundTransparency = 1
	EspPage.Visible = false
	EspPage.ZIndex = 17
	EspPage.Parent = ContentContainer

	local AimbotPage = Instance.new("Frame")
	AimbotPage.Name = randomName("Pg_")
	AimbotPage.Size = UDim2.new(1, 0, 1, 0)
	AimbotPage.BackgroundTransparency = 1
	AimbotPage.Visible = false
	AimbotPage.ZIndex = 17
	AimbotPage.Parent = ContentContainer

	local FlyPage = Instance.new("Frame")
	FlyPage.Name = randomName("Pg_")
	FlyPage.Size = UDim2.new(1, 0, 1, 0)
	FlyPage.BackgroundTransparency = 1
	FlyPage.Visible = false
	FlyPage.ZIndex = 17
	FlyPage.Parent = ContentContainer

	local SecondaryPage = Instance.new("Frame")
	SecondaryPage.Name = randomName("Pg_")
	SecondaryPage.Size = UDim2.new(1, 0, 1, 0)
	SecondaryPage.BackgroundTransparency = 1
	SecondaryPage.Visible = false
	SecondaryPage.ZIndex = 17
	SecondaryPage.Parent = ContentContainer

	-- ==================== تصميم احترافي لمجلد الصفحة الأساسية ====================
	local HomeCard = Instance.new("Frame")
	HomeCard.Name = randomName("HomeC_")
	HomeCard.Size = UDim2.new(1, 0, 1, 0)
	HomeCard.BackgroundColor3 = Color3.fromRGB(27, 34, 60)
	HomeCard.BorderSizePixel = 0
	HomeCard.ZIndex = 18
	HomeCard.Parent = HomePage
	round(HomeCard, 14)
	local homeCardStroke = stroke(HomeCard, Color3.fromRGB(0, 210, 255), 1.5)

	local HomeBadge = Instance.new("Frame")
	HomeBadge.Name = randomName("Badge_")
	HomeBadge.Size = UDim2.new(1, -24, 0, 32)
	HomeBadge.Position = UDim2.new(0, 12, 0, 14)
	HomeBadge.BackgroundColor3 = Color3.fromRGB(38, 48, 84)
	HomeBadge.BorderSizePixel = 0
	HomeBadge.ZIndex = 19
	HomeBadge.Parent = HomeCard
	round(HomeBadge, 10)

	local HomeBadgeText = Instance.new("TextLabel")
	HomeBadgeText.Name = randomName("BadgeLbl_")
	HomeBadgeText.Size = UDim2.new(1, -12, 1, 0)
	HomeBadgeText.Position = UDim2.new(0, 6, 0, 0)
	HomeBadgeText.BackgroundTransparency = 1
	HomeBadgeText.Text = "✦ لوحة التحكم الرئيسية ✦"
	HomeBadgeText.TextColor3 = Color3.fromRGB(90, 225, 255)
	HomeBadgeText.TextSize = 12
	HomeBadgeText.Font = Enum.Font.GothamBold
	HomeBadgeText.ZIndex = 20
	HomeBadgeText.Parent = HomeBadge

	local HomeWelcomeLabel = Instance.new("TextLabel")
	HomeWelcomeLabel.Name = randomName("HomeLbl_")
	HomeWelcomeLabel.Size = UDim2.new(1, -24, 0, 74)
	HomeWelcomeLabel.Position = UDim2.new(0, 12, 0, 58)
	HomeWelcomeLabel.BackgroundTransparency = 1
	HomeWelcomeLabel.Text = "أهلاً بك في سكربت المطور علي\nتجربة سلسة وأداء سريع ومصمم بعناية"
	HomeWelcomeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	HomeWelcomeLabel.TextSize = 15
	HomeWelcomeLabel.Font = Enum.Font.GothamBold
	HomeWelcomeLabel.ZIndex = 19
	HomeWelcomeLabel.Parent = HomeCard

	local HomeDivider = Instance.new("Frame")
	HomeDivider.Name = randomName("Div_")
	HomeDivider.Size = UDim2.new(0.75, 0, 0, 2)
	HomeDivider.Position = UDim2.new(0.125, 0, 0, 142)
	HomeDivider.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
	HomeDivider.BorderSizePixel = 0
	HomeDivider.ZIndex = 19
	HomeDivider.Parent = HomeCard

	local HomeSubInfo = Instance.new("TextLabel")
	HomeSubInfo.Name = randomName("SubLbl_")
	HomeSubInfo.Size = UDim2.new(1, -24, 0, 90)
	HomeSubInfo.Position = UDim2.new(0, 12, 0, 154)
	HomeSubInfo.BackgroundTransparency = 1
	HomeSubInfo.Text = "اختر أي مجلد من القائمة الجانبية على اليسار\nللتنقل السريع بين التفعيلات بدون إغلاق الصفحات"
	HomeSubInfo.TextColor3 = Color3.fromRGB(180, 198, 235)
	HomeSubInfo.TextSize = 12
	HomeSubInfo.Font = Enum.Font.GothamBold
	HomeSubInfo.ZIndex = 19
	HomeSubInfo.Parent = HomeCard

	-- ==================== أزرار المجلدات باليسار ====================
	local sidebarTabs = {}
	local function createSidebarTab(name, text, yPos)
		local btn = Instance.new("TextButton")
		btn.Name = randomName(name .. "_")
		btn.Size = UDim2.new(1, -10, 0, 44)
		btn.Position = UDim2.new(0, 5, 0, yPos)
		btn.BackgroundColor3 = Color3.fromRGB(40, 48, 82)
		btn.Text = text
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.TextSize = 11
		btn.Font = Enum.Font.GothamBold
		btn.ZIndex = 18
		btn.Parent = LeftSidebar
		round(btn, 10)
		return btn
	end

	local HomeTabBtn = createSidebarTab("HomeTab", "الصفحة الأساسية", 8)
	local EspTabBtn = createSidebarTab("EspTab", "مجلد الكشف", 58)
	local AimbotTabBtn = createSidebarTab("AimTab", "مجلد ايم بوت", 108)
	local FlyTabBtn = createSidebarTab("FlyTab", "مجلد الطيران", 158)
	local SecondaryTabBtn = createSidebarTab("SecTab", "التفعيلات الثانوية", 208)

	table.insert(sidebarTabs, { btn = HomeTabBtn, page = HomePage, title = "الصفحة الأساسية • المطور علي" })
	table.insert(sidebarTabs, { btn = EspTabBtn, page = EspPage, title = "مجلد الكشف" })
	table.insert(sidebarTabs, { btn = AimbotTabBtn, page = AimbotPage, title = "مجلد ايم بوت" })
	table.insert(sidebarTabs, { btn = FlyTabBtn, page = FlyPage, title = "مجلد الطيران" })
	table.insert(sidebarTabs, { btn = SecondaryTabBtn, page = SecondaryPage, title = "مجلد التفعيلات الثانوية" })

	local function selectFolder(targetPage, pageTitle, activeBtn)
		HomePage.Visible = false
		EspPage.Visible = false
		AimbotPage.Visible = false
		FlyPage.Visible = false
		SecondaryPage.Visible = false

		targetPage.Visible = true
		TitleLabel.Text = pageTitle

		for _, item in ipairs(sidebarTabs) do
			if item.btn == activeBtn then
				item.btn.BackgroundColor3 = Color3.fromRGB(0, 145, 205)
			else
				item.btn.BackgroundColor3 = Color3.fromRGB(40, 48, 82)
			end
		end
	end

	selectFolder(HomePage, "الصفحة الأساسية • المطور علي", HomeTabBtn)

	trackConn(HomeTabBtn.MouseButton1Click:Connect(function()
		selectFolder(HomePage, "الصفحة الأساسية • المطور علي", HomeTabBtn)
	end))
	trackConn(EspTabBtn.MouseButton1Click:Connect(function()
		selectFolder(EspPage, "مجلد الكشف", EspTabBtn)
	end))
	trackConn(AimbotTabBtn.MouseButton1Click:Connect(function()
		selectFolder(AimbotPage, "مجلد ايم بوت", AimbotTabBtn)
	end))
	trackConn(FlyTabBtn.MouseButton1Click:Connect(function()
		selectFolder(FlyPage, "مجلد الطيران", FlyTabBtn)
	end))
	trackConn(SecondaryTabBtn.MouseButton1Click:Connect(function()
		selectFolder(SecondaryPage, "مجلد التفعيلات الثانوية", SecondaryTabBtn)
	end))

	trackConn(ToggleCircle.MouseButton1Click:Connect(function()
		menuOpen = not menuOpen
		MainMenu.Visible = menuOpen
		if menuOpen then
			selectFolder(HomePage, "الصفحة الأساسية • المطور علي", HomeTabBtn)
		end
	end))

	-- ==================== صفحة الكشف ====================
	local EspToggleBtn = Instance.new("TextButton")
	EspToggleBtn.Name = randomName("Btn_")
	EspToggleBtn.Size = UDim2.new(1, 0, 0, 44)
	EspToggleBtn.Position = UDim2.new(0, 0, 0, 10)
	EspToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
	EspToggleBtn.Text = "تفعيل الكشف"
	EspToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	EspToggleBtn.TextSize = 13
	EspToggleBtn.Font = Enum.Font.GothamBold
	EspToggleBtn.ZIndex = 18
	EspToggleBtn.Parent = EspPage
	round(EspToggleBtn, 10)
	stroke(EspToggleBtn, Color3.fromRGB(0, 210, 255), 1.1)

	local TeamCheckBtn = Instance.new("TextButton")
	TeamCheckBtn.Name = randomName("Btn_")
	TeamCheckBtn.Size = UDim2.new(1, 0, 0, 44)
	TeamCheckBtn.Position = UDim2.new(0, 0, 0, 64)
	TeamCheckBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
	TeamCheckBtn.Text = "كشف الفريقين: إيقاف"
	TeamCheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	TeamCheckBtn.TextSize = 12
	TeamCheckBtn.Font = Enum.Font.GothamBold
	TeamCheckBtn.ZIndex = 18
	TeamCheckBtn.Parent = EspPage
	round(TeamCheckBtn, 10)
	stroke(TeamCheckBtn, Color3.fromRGB(0, 210, 255), 1.1)

	local AntiLagBtn = Instance.new("TextButton")
	AntiLagBtn.Name = randomName("Btn_")
	AntiLagBtn.Size = UDim2.new(1, 0, 0, 44)
	AntiLagBtn.Position = UDim2.new(0, 0, 0, 118)
	AntiLagBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
	AntiLagBtn.Text = "إزالة لاق: إيقاف"
	AntiLagBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	AntiLagBtn.TextSize = 12
	AntiLagBtn.Font = Enum.Font.GothamBold
	AntiLagBtn.ZIndex = 18
	AntiLagBtn.Parent = EspPage
	round(AntiLagBtn, 10)
	stroke(AntiLagBtn, Color3.fromRGB(0, 210, 255), 1.1)

	-- ==================== صفحة ايم بوت ====================
	local AimbotBtn = Instance.new("TextButton")
	AimbotBtn.Name = randomName("Btn_")
	AimbotBtn.Size = UDim2.new(1, 0, 0, 42)
	AimbotBtn.Position = UDim2.new(0, 0, 0, 8)
	AimbotBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
	AimbotBtn.Text = "ايم بوت: إيقاف"
	AimbotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	AimbotBtn.TextSize = 13
	AimbotBtn.Font = Enum.Font.GothamBold
	AimbotBtn.ZIndex = 18
	AimbotBtn.Parent = AimbotPage
	round(AimbotBtn, 10)

	local FovBar = Instance.new("Frame")
	FovBar.Name = randomName("Bar_")
	FovBar.Size = UDim2.new(1, 0, 0, 42)
	FovBar.Position = UDim2.new(0, 0, 0, 58)
	FovBar.BackgroundColor3 = Color3.fromRGB(38, 46, 76)
	FovBar.BorderSizePixel = 0
	FovBar.ZIndex = 17
	FovBar.Parent = AimbotPage
	round(FovBar, 10)

	local FovMinusBtn = Instance.new("TextButton")
	FovMinusBtn.Name = randomName("Btn_")
	FovMinusBtn.Size = UDim2.new(0, 52, 1, -6)
	FovMinusBtn.Position = UDim2.new(0, 3, 0, 3)
	FovMinusBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 75)
	FovMinusBtn.Text = "تصغير -"
	FovMinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	FovMinusBtn.TextSize = 11
	FovMinusBtn.Font = Enum.Font.GothamBold
	FovMinusBtn.ZIndex = 19
	FovMinusBtn.Parent = FovBar
	round(FovMinusBtn, 8)

	local FovLabel = Instance.new("TextLabel")
	FovLabel.Name = randomName("Lbl_")
	FovLabel.Size = UDim2.new(1, -110, 1, 0)
	FovLabel.Position = UDim2.new(0, 55, 0, 0)
	FovLabel.BackgroundTransparency = 1
	FovLabel.Text = "FOV: " .. fovRadius
	FovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	FovLabel.TextSize = 12
	FovLabel.Font = Enum.Font.GothamBold
	FovLabel.ZIndex = 18
	FovLabel.Parent = FovBar

	local FovPlusBtn = Instance.new("TextButton")
	FovPlusBtn.Name = randomName("Btn_")
	FovPlusBtn.Size = UDim2.new(0, 52, 1, -6)
	FovPlusBtn.Position = UDim2.new(1, -55, 0, 3)
	FovPlusBtn.BackgroundColor3 = Color3.fromRGB(25, 145, 105)
	FovPlusBtn.Text = "تكبير +"
	FovPlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	FovPlusBtn.TextSize = 11
	FovPlusBtn.Font = Enum.Font.GothamBold
	FovPlusBtn.ZIndex = 19
	FovPlusBtn.Parent = FovBar
	round(FovPlusBtn, 8)

	local VisCheckBtn = Instance.new("TextButton")
	VisCheckBtn.Name = randomName("Btn_")
	VisCheckBtn.Size = UDim2.new(1, 0, 0, 42)
	VisCheckBtn.Position = UDim2.new(0, 0, 0, 108)
	VisCheckBtn.BackgroundColor3 = Color3.fromRGB(22, 125, 95)
	VisCheckBtn.Text = "تحقق من رؤية: مفعل"
	VisCheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	VisCheckBtn.TextSize = 12
	VisCheckBtn.Font = Enum.Font.GothamBold
	VisCheckBtn.ZIndex = 18
	VisCheckBtn.Parent = AimbotPage
	round(VisCheckBtn, 10)

	local IgnoreTeamBtn = Instance.new("TextButton")
	IgnoreTeamBtn.Name = randomName("Btn_")
	IgnoreTeamBtn.Size = UDim2.new(1, 0, 0, 42)
	IgnoreTeamBtn.Position = UDim2.new(0, 0, 0, 158)
	IgnoreTeamBtn.BackgroundColor3 = Color3.fromRGB(28, 95, 175)
	IgnoreTeamBtn.Text = "تجاهل تيم: مفعل (الضد فقط)"
	IgnoreTeamBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	IgnoreTeamBtn.TextSize = 12
	IgnoreTeamBtn.Font = Enum.Font.GothamBold
	IgnoreTeamBtn.ZIndex = 18
	IgnoreTeamBtn.Parent = AimbotPage
	round(IgnoreTeamBtn, 10)

	-- ==================== صفحة الطيران ====================
	local FlyToggleBtn = Instance.new("TextButton")
	FlyToggleBtn.Name = randomName("Btn_")
	FlyToggleBtn.Size = UDim2.new(1, 0, 0, 46)
	FlyToggleBtn.Position = UDim2.new(0, 0, 0, 16)
	FlyToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
	FlyToggleBtn.Text = "طيران اللاعب: إيقاف"
	FlyToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	FlyToggleBtn.TextSize = 13
	FlyToggleBtn.Font = Enum.Font.GothamBold
	FlyToggleBtn.ZIndex = 18
	FlyToggleBtn.Parent = FlyPage
	round(FlyToggleBtn, 10)
	stroke(FlyToggleBtn, Color3.fromRGB(0, 210, 255), 1.1)

	local FlySpeedBar = Instance.new("Frame")
	FlySpeedBar.Name = randomName("Bar_")
	FlySpeedBar.Size = UDim2.new(1, 0, 0, 46)
	FlySpeedBar.Position = UDim2.new(0, 0, 0, 74)
	FlySpeedBar.BackgroundColor3 = Color3.fromRGB(38, 46, 76)
	FlySpeedBar.BorderSizePixel = 0
	FlySpeedBar.ZIndex = 17
	FlySpeedBar.Parent = FlyPage
	round(FlySpeedBar, 10)
	stroke(FlySpeedBar, Color3.fromRGB(0, 210, 255), 1.1)

	local FlyMinusBtn = Instance.new("TextButton")
	FlyMinusBtn.Name = randomName("Btn_")
	FlyMinusBtn.Size = UDim2.new(0, 52, 1, -6)
	FlyMinusBtn.Position = UDim2.new(0, 3, 0, 3)
	FlyMinusBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 75)
	FlyMinusBtn.Text = "تقليل -"
	FlyMinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	FlyMinusBtn.TextSize = 11
	FlyMinusBtn.Font = Enum.Font.GothamBold
	FlyMinusBtn.ZIndex = 19
	FlyMinusBtn.Parent = FlySpeedBar
	round(FlyMinusBtn, 8)

	local FlySpeedLabel = Instance.new("TextLabel")
	FlySpeedLabel.Name = randomName("Lbl_")
	FlySpeedLabel.Size = UDim2.new(1, -110, 1, 0)
	FlySpeedLabel.Position = UDim2.new(0, 55, 0, 0)
	FlySpeedLabel.BackgroundTransparency = 1
	FlySpeedLabel.Text = "سرعة الطيران: " .. flySpeed
	FlySpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	FlySpeedLabel.TextSize = 12
	FlySpeedLabel.Font = Enum.Font.GothamBold
	FlySpeedLabel.ZIndex = 18
	FlySpeedLabel.Parent = FlySpeedBar

	local FlyPlusBtn = Instance.new("TextButton")
	FlyPlusBtn.Name = randomName("Btn_")
	FlyPlusBtn.Size = UDim2.new(0, 52, 1, -6)
	FlyPlusBtn.Position = UDim2.new(1, -55, 0, 3)
	FlyPlusBtn.BackgroundColor3 = Color3.fromRGB(25, 145, 105)
	FlyPlusBtn.Text = "زيادة +"
	FlyPlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	FlyPlusBtn.TextSize = 11
	FlyPlusBtn.Font = Enum.Font.GothamBold
	FlyPlusBtn.ZIndex = 19
	FlyPlusBtn.Parent = FlySpeedBar
	round(FlyPlusBtn, 8)

	-- ==================== صفحة مجلد التفعيلات الثانوية ====================
	local InfJumpBtn = Instance.new("TextButton")
	InfJumpBtn.Name = randomName("Btn_")
	InfJumpBtn.Size = UDim2.new(1, 0, 0, 48)
	InfJumpBtn.Position = UDim2.new(0, 0, 0, 16)
	InfJumpBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
	InfJumpBtn.Text = "قفزات لانهاية: إيقاف"
	InfJumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	InfJumpBtn.TextSize = 13
	InfJumpBtn.Font = Enum.Font.GothamBold
	InfJumpBtn.ZIndex = 18
	InfJumpBtn.Parent = SecondaryPage
	round(InfJumpBtn, 10)
	stroke(InfJumpBtn, Color3.fromRGB(0, 210, 255), 1.1)

	local colors = {
		Color3.fromRGB(0, 180, 255),
		Color3.fromRGB(155, 70, 255),
		Color3.fromRGB(0, 215, 160),
		Color3.fromRGB(255, 95, 145),
		Color3.fromRGB(255, 165, 45),
		Color3.fromRGB(90, 125, 255)
	}

	task.spawn(function()
		local i = 1
		while ScreenGui and ScreenGui.Parent do
			local c = colors[i]
			local bg = Color3.fromRGB(math.floor(c.R * 60), math.floor(c.G * 60), math.floor(c.B * 70))
			local hd = Color3.fromRGB(math.floor(c.R * 90), math.floor(c.G * 90), math.floor(c.B * 105))
			local ti = TweenInfo.new(0.8)

			pcall(function()
				TweenService:Create(ToggleCircle, ti, { BackgroundColor3 = bg }):Play()
				TweenService:Create(circleStroke, ti, { Color = c }):Play()
				TweenService:Create(MainMenu, ti, { BackgroundColor3 = bg }):Play()
				TweenService:Create(menuStroke, ti, { Color = c }):Play()
				TweenService:Create(Header, ti, { BackgroundColor3 = hd }):Play()
				TweenService:Create(sideStroke, ti, { Color = c }):Play()
				TweenService:Create(homeCardStroke, ti, { Color = c }):Play()
				TweenService:Create(fovStroke, ti, { Color = c }):Play()
			end)

			i = (i % #colors) + 1
			task.wait(1.1)
		end
	end)

	-- ==================== منطق القفزات اللانهائية المضبوط ====================
	local lastJumpTime = 0
	local function triggerLightJump()
		if not infJumpEnabled then return end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				if root then
					local baseJump = (hum.JumpPower and hum.JumpPower > 0) and hum.JumpPower or 50
					local softUpVel = math.clamp(baseJump * 0.65, 22, 36)
					root.AssemblyLinearVelocity = Vector3.new(
						root.AssemblyLinearVelocity.X,
						softUpVel,
						root.AssemblyLinearVelocity.Z
					)
				end
			end)
		end
	end

	trackConn(UserInputService.JumpRequest:Connect(function()
		if not infJumpEnabled then return end
		local now = os.clock()
		if now - lastJumpTime >= 0.25 then
			lastJumpTime = now
			triggerLightJump()
		end
	end))

	-- ==================== منطق إزالة اللاق ====================
	local function optimizeInstance(obj)
		if not antiLagEnabled or not obj then return end
		pcall(function()
			if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("PostEffect") then
				if savedEffects[obj] == nil then
					savedEffects[obj] = obj.Enabled
				end
				obj.Enabled = false
			end
		end)
	end

	local function restoreAntiLag()
		pcall(function()
			if savedEffects.GlobalShadows ~= nil then
				Lighting.GlobalShadows = savedEffects.GlobalShadows
			end
			if savedEffects.StreamingMinRadius ~= nil and Workspace.StreamingEnabled then
				Workspace.StreamingMinRadius = savedEffects.StreamingMinRadius
			end
			if savedEffects.StreamingTargetRadius ~= nil and Workspace.StreamingEnabled then
				Workspace.StreamingTargetRadius = savedEffects.StreamingTargetRadius
			end
		end)

		for obj, wasEnabled in pairs(savedEffects) do
			if typeof(obj) == "Instance" and obj.Parent then
				pcall(function()
					if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("PostEffect") then
						obj.Enabled = wasEnabled
					end
				end)
			end
		end
		table.clear(savedEffects)
	end

	local function applyAntiLag()
		pcall(function()
			if savedEffects.GlobalShadows == nil then
				savedEffects.GlobalShadows = Lighting.GlobalShadows
			end
			Lighting.GlobalShadows = false

			if Workspace.StreamingEnabled then
				if savedEffects.StreamingMinRadius == nil then
					savedEffects.StreamingMinRadius = Workspace.StreamingMinRadius
				end
				if savedEffects.StreamingTargetRadius == nil then
					savedEffects.StreamingTargetRadius = Workspace.StreamingTargetRadius
				end
				Workspace.StreamingMinRadius = math.max(32, math.floor(Workspace.StreamingMinRadius * 0.75))
				Workspace.StreamingTargetRadius = math.max(128, math.floor(Workspace.StreamingTargetRadius * 0.75))
			end
		end)

		for _, obj in ipairs(Lighting:GetChildren()) do
			optimizeInstance(obj)
		end

		for _, obj in ipairs(Workspace:GetDescendants()) do
			optimizeInstance(obj)
		end
	end

	trackConn(Workspace.DescendantAdded:Connect(function(obj)
		if antiLagEnabled then
			optimizeInstance(obj)
		end
	end))

	trackConn(Lighting.ChildAdded:Connect(function(obj)
		if antiLagEnabled then
			optimizeInstance(obj)
		end
	end))

	-- ==================== منطق الطيران ====================
	local function cleanupFly()
		if flyBodyVel then
			pcall(function() flyBodyVel:Destroy() end)
			flyBodyVel = nil
		end
		if flyBodyGyro then
			pcall(function() flyBodyGyro:Destroy() end)
			flyBodyGyro = nil
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function() hum.PlatformStand = false end)
		end
	end

	local function setupFly()
		cleanupFly()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end

		pcall(function()
			hum.PlatformStand = true

			flyBodyVel = Instance.new("BodyVelocity")
			flyBodyVel.Name = randomName("BV_")
			flyBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			flyBodyVel.Velocity = Vector3.zero
			flyBodyVel.Parent = root

			flyBodyGyro = Instance.new("BodyGyro")
			flyBodyGyro.Name = randomName("BG_")
			flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
			flyBodyGyro.P = 1e4
			flyBodyGyro.CFrame = root.CFrame
			flyBodyGyro.Parent = root
		end)
	end

	local function setFlyState(state)
		flyEnabled = state
		if flyEnabled then
			FlyToggleBtn.Text = "طيران اللاعب: مفعل"
			FlyToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 145, 105)
			setupFly()
		else
			FlyToggleBtn.Text = "طيران اللاعب: إيقاف"
			FlyToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
			cleanupFly()
		end
	end

	trackConn(LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.25)
		if flyEnabled then
			setupFly()
		else
			cleanupFly()
		end
	end))

	-- ==================== منطق الكشف والفرق ====================
	local function isTeammate(plr)
		if plr == LocalPlayer then return true end
		if plr.Team ~= nil and LocalPlayer.Team ~= nil then
			return plr.Team == LocalPlayer.Team
		end
		return false
	end

	local function getEspColor(plr)
		if teamCheckEnabled and plr.Team ~= nil and LocalPlayer.Team ~= nil then
			return (plr.Team == LocalPlayer.Team) and Color3.fromRGB(0, 135, 255) or Color3.fromRGB(255, 55, 75)
		end
		return Color3.fromRGB(0, 230, 170)
	end

	local function clearEsp(plr)
		local d = espObjects[plr]
		if d then
			if d.hl then pcall(function() d.hl:Destroy() end) end
			if d.bb then pcall(function() d.bb:Destroy() end) end
			espObjects[plr] = nil
		end
	end

	local function attachEsp(plr, char)
		if plr == LocalPlayer or not espEnabled or not char then return end
		clearEsp(plr)

		local head = char:FindFirstChild("Head")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not head or not root then return end

		local col = getEspColor(plr)

		local hl = Instance.new("Highlight")
		hl.Name = randomName("HL_")
		hl.Adornee = char
		hl.FillColor = col
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.5
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = char

		local bb = Instance.new("BillboardGui")
		bb.Name = randomName("BB_")
		bb.Adornee = head
		bb.Size = UDim2.new(0, 88, 0, 20)
		bb.StudsOffset = Vector3.new(0, 1.5, 0)
		bb.AlwaysOnTop = true
		bb.Parent = head

		local lbl = Instance.new("TextLabel")
		lbl.Name = randomName("Tag_")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = col
		lbl.TextStrokeTransparency = 0.35
		lbl.TextSize = 10
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = plr.DisplayName
		lbl.Parent = bb

		espObjects[plr] = { hl = hl, bb = bb, lbl = lbl, root = root }
	end

	local function refreshEsp()
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				if espEnabled and plr.Character then
					attachEsp(plr, plr.Character)
				else
					clearEsp(plr)
				end
			end
		end
	end

	-- ==================== منطق الأيم بوت ====================
	local function isVisible(part, char)
		if not visibilityCheckEnabled then return true end
		if not Camera then return false end

		local origin = Camera.CFrame.Position
		local dir = part.Position - origin

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = LocalPlayer.Character and { LocalPlayer.Character } or {}

		local ok, res = pcall(function()
			return Workspace:Raycast(origin, dir, params)
		end)
		if not ok or not res then return true end
		return res.Instance:IsDescendantOf(char)
	end

	local function getPredictedPos(part, root)
		local pos = part.Position
		if not Camera then return pos end
		local dist = (Camera.CFrame.Position - pos).Magnitude
		local t = dist / math.max(BULLET_SPEED, 1)
		local vel = (root and root:IsA("BasePart")) and root.AssemblyLinearVelocity or Vector3.zero
		local adjVel = Vector3.new(vel.X, vel.Y * 0.35, vel.Z)
		return pos + (adjVel * t * PREDICTION_MULTIPLIER)
	end

	local function getTarget()
		if not Camera then Camera = Workspace.CurrentCamera end
		if not Camera then return nil, nil end

		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil, nil end

		local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
		local bestPart, bestRoot = nil, nil
		local bestDist = fovRadius

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				if ignoreTeamEnabled and isTeammate(plr) then
					continue
				end

				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local part = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
				local root = plr.Character:FindFirstChild("HumanoidRootPart") or part

				if hum and hum.Health > 0 and part then
					if (myRoot.Position - part.Position).Magnitude <= AIM_MAX_DISTANCE then
						local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
						if onScreen and sp.Z > 0 then
							local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
							if d <= bestDist and isVisible(part, plr.Character) then
								bestDist = d
								bestPart = part
								bestRoot = root
							end
						end
					end
				end
			end
		end

		return bestPart, bestRoot
	end

	trackConn(RunService.RenderStepped:Connect(function()
		if not Camera then Camera = Workspace.CurrentCamera end
		if not Camera then return end

		if aimbotEnabled then
			local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
			FovCircle.Visible = true
			FovCircle.Position = UDim2.new(0, center.X, 0, center.Y)

			local part, root = getTarget()
			if part then
				local aimPos = getPredictedPos(part, root)
				local goal = CFrame.lookAt(Camera.CFrame.Position, aimPos)
				Camera.CFrame = Camera.CFrame:Lerp(goal, AIM_SMOOTHNESS)
			end
		else
			FovCircle.Visible = false
		end

		if flyEnabled then
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and hum and flyBodyVel and flyBodyGyro then
				local moveDir = hum.MoveDirection
				local velocity = Vector3.zero

				if moveDir.Magnitude > 0 then
					local camLook = Camera.CFrame.LookVector
					local camRight = Camera.CFrame.RightVector
					local fVec = Vector3.new(camLook.X, 0, camLook.Z)
					local rVec = Vector3.new(camRight.X, 0, camRight.Z)
					if fVec.Magnitude > 0 and rVec.Magnitude > 0 then
						local forwardAmt = moveDir:Dot(fVec.Unit)
						local rightAmt = moveDir:Dot(rVec.Unit)
						local desiredDir = (Camera.CFrame.LookVector * forwardAmt) + (camRight * rightAmt)
						if desiredDir.Magnitude > 0 then
							velocity = desiredDir.Unit * flySpeed
						end
					end
				end

				pcall(function()
					flyBodyVel.Velocity = velocity
					flyBodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + Camera.CFrame.LookVector)
				end)
			end
		end
	end))

	local acc = 0
	trackConn(RunService.Heartbeat:Connect(function(dt)
		if not espEnabled then return end
		acc += dt
		if acc < 0.12 then return end
		acc = 0

		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		for plr, d in pairs(espObjects) do
			if plr.Parent and plr.Character and d.root and d.root.Parent then
				local col = getEspColor(plr)
				if d.hl and d.hl.Parent then pcall(function() d.hl.FillColor = col end) end
				if d.lbl and d.lbl.Parent then
					pcall(function()
						d.lbl.TextColor3 = col
						if myRoot then
							local dist = math.floor((myRoot.Position - d.root.Position).Magnitude)
							d.lbl.Text = plr.DisplayName .. " • " .. dist .. "m"
						end
					end)
				end
			else
				clearEsp(plr)
			end
		end
	end))

	trackConn(Players.PlayerAdded:Connect(function(plr)
		trackConn(plr.CharacterAdded:Connect(function(char)
			if espEnabled then
				task.wait(0.25)
				attachEsp(plr, char)
			end
		end))
	end))

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			trackConn(plr.CharacterAdded:Connect(function(char)
				if espEnabled then
					task.wait(0.25)
					attachEsp(plr, char)
				end
			end))
		end
	end

	trackConn(Players.PlayerRemoving:Connect(clearEsp))

	trackConn(LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
		if espEnabled then refreshEsp() end
	end))

	trackConn(EspToggleBtn.MouseButton1Click:Connect(function()
		espEnabled = not espEnabled
		EspToggleBtn.Text = espEnabled and "تعطيل الكشف" or "تفعيل الكشف"
		EspToggleBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(180, 45, 65) or Color3.fromRGB(45, 55, 90)
		refreshEsp()
	end))

	trackConn(TeamCheckBtn.MouseButton1Click:Connect(function()
		teamCheckEnabled = not teamCheckEnabled
		TeamCheckBtn.Text = teamCheckEnabled and "كشف الفريقين: مفعل" or "كشف الفريقين: إيقاف"
		TeamCheckBtn.BackgroundColor3 = teamCheckEnabled and Color3.fromRGB(28, 88, 165) or Color3.fromRGB(45, 55, 90)
		if espEnabled then refreshEsp() end
	end))

	trackConn(AntiLagBtn.MouseButton1Click:Connect(function()
		antiLagEnabled = not antiLagEnabled
		if antiLagEnabled then
			AntiLagBtn.Text = "إزالة لاق: مفعل"
			AntiLagBtn.BackgroundColor3 = Color3.fromRGB(20, 145, 105)
			applyAntiLag()
		else
			AntiLagBtn.Text = "إزالة لاق: إيقاف"
			AntiLagBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
			restoreAntiLag()
		end
	end))

	trackConn(AimbotBtn.MouseButton1Click:Connect(function()
		aimbotEnabled = not aimbotEnabled
		FovCircle.Visible = aimbotEnabled
		AimbotBtn.Text = aimbotEnabled and "ايم بوت: مفعل" or "ايم بوت: إيقاف"
		AimbotBtn.BackgroundColor3 = aimbotEnabled and Color3.fromRGB(20, 145, 105) or Color3.fromRGB(45, 55, 90)
	end))

	trackConn(FovMinusBtn.MouseButton1Click:Connect(function()
		fovRadius = math.max(MIN_FOV, fovRadius - 15)
		FovLabel.Text = "FOV: " .. fovRadius
		FovCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
	end))

	trackConn(FovPlusBtn.MouseButton1Click:Connect(function()
		fovRadius = math.min(MAX_FOV, fovRadius + 15)
		FovLabel.Text = "FOV: " .. fovRadius
		FovCircle.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
	end))

	trackConn(VisCheckBtn.MouseButton1Click:Connect(function()
		visibilityCheckEnabled = not visibilityCheckEnabled
		VisCheckBtn.Text = visibilityCheckEnabled and "تحقق من رؤية: مفعل" or "تحقق من رؤية: إيقاف"
		VisCheckBtn.BackgroundColor3 = visibilityCheckEnabled and Color3.fromRGB(22, 125, 95) or Color3.fromRGB(45, 55, 90)
	end))

	trackConn(IgnoreTeamBtn.MouseButton1Click:Connect(function()
		ignoreTeamEnabled = not ignoreTeamEnabled
		IgnoreTeamBtn.Text = ignoreTeamEnabled and "تجاهل تيم: مفعل (الضد فقط)" or "تجاهل تيم: إيقاف"
		IgnoreTeamBtn.BackgroundColor3 = ignoreTeamEnabled and Color3.fromRGB(28, 95, 175) or Color3.fromRGB(45, 55, 90)
	end))

	trackConn(FlyToggleBtn.MouseButton1Click:Connect(function()
		setFlyState(not flyEnabled)
	end))

	trackConn(FlyMinusBtn.MouseButton1Click:Connect(function()
		flySpeed = math.max(MIN_FLY_SPEED, flySpeed - 10)
		FlySpeedLabel.Text = "سرعة الطيران: " .. flySpeed
	end))

	trackConn(FlyPlusBtn.MouseButton1Click:Connect(function()
		flySpeed = math.min(MAX_FLY_SPEED, flySpeed + 10)
		FlySpeedLabel.Text = "سرعة الطيران: " .. flySpeed
	end))

	trackConn(InfJumpBtn.MouseButton1Click:Connect(function()
		infJumpEnabled = not infJumpEnabled
		if infJumpEnabled then
			InfJumpBtn.Text = "قفزات لانهاية: مفعل"
			InfJumpBtn.BackgroundColor3 = Color3.fromRGB(20, 145, 105)
		else
			InfJumpBtn.Text = "قفزات لانهاية: إيقاف"
			InfJumpBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 90)
		end
	end))

	trackConn(ScreenGui.Destroying:Connect(function()
		if antiLagEnabled then
			restoreAntiLag()
		end
		cleanupFly()
		for plr in pairs(espObjects) do
			clearEsp(plr)
		end
		for _, conn in ipairs(connections) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(connections)
	end))
end

local function checkKey()
	if unlocked or lockedOut then return end
	local entered = (KeyBox.Text or ""):gsub("%s+", "")
	if entered == CORRECT_KEY then
		KeyStatus.TextColor3 = Color3.fromRGB(45, 230, 155)
		KeyStatus.Text = "تم التحقق بنجاح!"
		task.wait(0.2)
		local ok, err = pcall(startMainScript)
		if not ok then
			warn("Script Error: " .. tostring(err))
		end
	else
		attemptsLeft = attemptsLeft - 1
		if attemptsLeft <= 0 then
			killScriptCompletely()
		else
			AttemptsLabel.Text = "المحاولات المتبقية: " .. attemptsLeft .. " / " .. MAX_ATTEMPTS
			KeyStatus.TextColor3 = Color3.fromRGB(255, 75, 110)
			KeyStatus.Text = "كلمة المرور غير صحيحة"
		end
	end
end

trackConn(SubmitKeyBtn.MouseButton1Click:Connect(checkKey))
trackConn(KeyBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		checkKey()
	end
end))
