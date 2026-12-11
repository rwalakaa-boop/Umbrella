local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer

local FontFamily = "rbxasset://fonts/families/GothamSSm.json"
local Fonts = {
	Medium = Font.new(FontFamily, Enum.FontWeight.Medium),
	Bold = Font.new(FontFamily, Enum.FontWeight.Bold),
}

local Assets = {
	Logo = "rbxassetid://94183500055776",
	Shadow = "rbxassetid://86309156142449",
	Search = "rbxassetid://107141800326237",
	Check = "rbxassetid://70784285492302",
	Discord = "rbxassetid://83231319096009",
}

local function Grey(Value)
	return Color3.fromRGB(Value, Value, Value)
end

local Theme = {
	Back = Grey(15),
	Hero = Grey(12),
	Inset = Grey(12),
	Row = Grey(23),
	Line = Grey(30),
	LineSoft = Grey(24),
	Stroke = Grey(36),
	White = Grey(255),
	Text = Grey(236),
	Soft = Grey(200),
	Muted = Grey(150),
	Sub = Grey(110),
	Caption = Grey(84),
	Dark = Grey(13),
	Disabled = Grey(34),
}

local DimHex = "#6E6E6E"
local function Dim(Text)
	return string.format('<font color="%s">%s</font>', DimHex, Text)
end

local Tweens = {
	Fast = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Normal = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Slow = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Close = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
}

local Layout = {
	Width = 640,
	Height = 476,
	TopBar = 48,
	Footer = 34,
	Hero = 190,
	ProfileHero = 150,
	Segments = 20,
}

local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ Tasks = {} }, Maid)
end

function Maid:Give(Task)
	self.Tasks[#self.Tasks + 1] = Task
	return Task
end

function Maid:Take(Task)
	local Index = table.find(self.Tasks, Task)
	if Index then
		table.remove(self.Tasks, Index)
	end
	return Task
end

function Maid:Clean()
	local Tasks = self.Tasks
	for Index = #Tasks, 1, -1 do
		local Task = Tasks[Index]
		Tasks[Index] = nil
		local Kind = typeof(Task)
		if Kind == "RBXScriptConnection" then
			Task:Disconnect()
		elseif Kind == "Instance" then
			Task:Destroy()
		elseif Kind == "thread" then
			pcall(task.cancel, Task)
		elseif Kind == "function" then
			pcall(Task)
		elseif Kind == "table" and type(Task.Destroy) == "function" then
			Task:Destroy()
		end
	end
end

local function Create(Class, Props, Children)
	local Object = Instance.new(Class)
	local Parent
	if Props then
		for Key, Value in next, Props do
			if Key == "Parent" then
				Parent = Value
			else
				Object[Key] = Value
			end
		end
	end
	if Children then
		for _, Child in ipairs(Children) do
			Child.Parent = Object
		end
	end
	if Parent then
		Object.Parent = Parent
	end
	return Object
end

local function Tween(Object, Info, Goals)
	local Created = TweenService:Create(Object, Info, Goals)
	Created:Play()
	return Created
end

local function Corner(Radius)
	return Create("UICorner", { CornerRadius = UDim.new(0, Radius or 5) })
end

local function Stroke(Color, Transparency)
	return Create("UIStroke", {
		Color = Color or Theme.Stroke,
		Transparency = Transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function Padding(Top, Bottom, Left, Right)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, Top or 0),
		PaddingBottom = UDim.new(0, Bottom or 0),
		PaddingLeft = UDim.new(0, Left or 0),
		PaddingRight = UDim.new(0, Right or 0),
	})
end

local function List(Direction, Gap, HAlign, VAlign)
	return Create("UIListLayout", {
		FillDirection = Direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, Gap or 0),
		HorizontalAlignment = HAlign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = VAlign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function Text(Props)
	local Base = {
		BackgroundTransparency = 1,
		FontFace = Fonts.Medium,
		TextColor3 = Theme.Text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}
	for Key, Value in next, Props do
		Base[Key] = Value
	end
	return Create("TextLabel", Base)
end

local function Caption(Props)
	Props.TextSize = Props.TextSize or 8
	Props.FontFace = Fonts.Bold
	Props.TextColor3 = Props.TextColor3 or Theme.Caption
	return Text(Props)
end

local function HLine(Props)
	Props.BackgroundColor3 = Props.BackgroundColor3 or Theme.Line
	Props.BorderSizePixel = 0
	Props.Size = Props.Size or UDim2.new(1, 0, 0, 1)
	return Create("Frame", Props)
end

local function GameIcon(Id, Size)
	return string.format("rbxthumb://type=Asset&id=%d&w=%d&h=%d", Id, Size, Size)
end

local function MaskKey(Key)
	if #Key <= 8 then
		return Key
	end
	local Middle = Key:sub(5, -5):gsub("[^%-]", "X")
	return Key:sub(1, 4) .. Dim(Middle) .. Key:sub(-4)
end

local InvisibleCharacters = { 0x200B, 0x200C, 0x200D, 0x2060, 0xFEFF }

local function HiddenName()
	local Parts = table.create(16)
	for Index = 1, 16 do
		Parts[Index] = utf8.char(InvisibleCharacters[math.random(#InvisibleCharacters)])
	end
	return table.concat(Parts)
end

local function ProtectGui(Gui)
	local Protect = (syn and syn.protect_gui) or protect_gui or protectgui
	if Protect then
		pcall(Protect, Gui)
	end
end

local function Mount(Gui)
	Gui.Name = HiddenName()
	ProtectGui(Gui)
	local Candidates = {
		function()
			return game:GetService("CoreGui")
		end,
		function()
			return gethui()
		end,
		function()
			return LocalPlayer:WaitForChild("PlayerGui")
		end,
	}
	for _, Resolve in ipairs(Candidates) do
		local Ok, Parent = pcall(Resolve)
		if Ok and typeof(Parent) == "Instance" and pcall(function()
			Gui.Parent = Parent
		end) and Gui.Parent == Parent then
			return Parent
		end
	end
	return nil
end

local SetClipboard = setclipboard or toclipboard or (Clipboard and Clipboard.set)

local Defaults = {
	Title = "Umbrella",
	Invite = "discord.gg/umbrella",
	ToggleKey = Enum.KeyCode.RightShift,
	Plan = "Lifetime",
	Executions = "0",
	PolSec = nil,
	KeyFile = "Umbrella/key.txt",
	KeyExpires = "29 days",
	LastLogin = "Today",
	License = "UMB-A1B2-C3D4-7F3A",
	HWIDResets = 2,
	Games = {},
	Changelog = {},
	Sessions = {},
	Preferences = {
		{ Id = "AutoLoad", Text = "Auto-load last game", Default = false },
		{ Id = "CloseAfterLoad", Text = "Close loader after load", Default = true },
		{ Id = "RememberKey", Text = "Remember key", Default = true },
		{ Id = "Beta", Text = "Beta builds", Default = false },
	},
	Intro = true,
	IntroDuration = 1.2,
	OnLoad = nil,
	OnResetHWID = nil,
	OnPreferenceChanged = nil,
}

local Loader = {}
Loader.__index = Loader

function Loader.new(Config)
	Config = Config or {}
	for Key, Value in next, Defaults do
		if Config[Key] == nil then
			Config[Key] = Value
		end
	end

	local Previous = rawget(_G, "UmbrellaLoader")
	if type(Previous) == "table" and type(Previous.Destroy) == "function" then
		pcall(Previous.Destroy, Previous)
	end

	local self = setmetatable({}, Loader)
	self.Config = Config
	self.Maid = Maid.new()
	self.Visible = false
	self.Destroyed = false
	self.Loading = false
	self.Lit = 0
	self.GameRows = {}
	self.GameOrder = {}
	self.Entries = {}
	self.Preferences = {}
	self.Flashes = {}
	self.Pages = {}
	self.Tabs = {}
	self.Drag = { Active = false }
	self.Locked = Config.PolSec ~= nil
	self.Key = Config.License
	if self.Locked then
		self.Key = nil
	end

	self:_Build()
	self:_BindInput()

	_G.UmbrellaLoader = self
	if self.Locked then
		self:_PaintKey()
		self:_BuildKeyPage()
		self:_ResumeSavedKey()
	end
	if Config.Intro then
		self:_PlayIntro()
	else
		self:Show()
	end
	return self
end

function Loader:_Connect(Signal, Callback)
	return self.Maid:Give(Signal:Connect(Callback))
end

function Loader:_Build()
	local Config = self.Config

	local Gui = Create("ScreenGui", {
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 100,
		Enabled = false,
	})
	self.Gui = self.Maid:Give(Gui)

	local Window = Create("Frame", {
		Name = "Window",
		Parent = Gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(Layout.Width, Layout.Height),
		BackgroundTransparency = 1,
	})
	self.Window = Window
	self.Scale = Create("UIScale", { Parent = Window, Scale = 0.95 })

	self.Shadow = Create("ImageLabel", {
		Name = "Shadow",
		Parent = Window,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 90, 1, 90),
		BackgroundTransparency = 1,
		Image = Assets.Shadow,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(110, 110, 146, 146),
		ZIndex = 0,
	})

	local Main = Create("CanvasGroup", {
		Name = "Main",
		Parent = Window,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Back,
		GroupTransparency = 1,
	}, { Corner(7) })
	self.Main = Main

	local Border = Create("Frame", {
		Name = "Border",
		Parent = Window,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, { Corner(7) })
	self.BorderStroke = Create("UIStroke", {
		Parent = Border,
		Color = Theme.White,
		Transparency = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, {
		Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Grey(56), Grey(28)),
		}),
	})

	self:_BuildTopBar()

	self.PageHolder = Create("Frame", {
		Name = "Pages",
		Parent = Main,
		Position = UDim2.fromOffset(0, Layout.TopBar + 1),
		Size = UDim2.new(1, 0, 1, -(Layout.TopBar + 1 + Layout.Footer)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	})

	self:_BuildGamesPage()
	self:_BuildChangelogPage()
	self:_BuildAccountPage()
	self:_BuildFooter()
	self:_BuildDragOutline()

	Mount(Gui)
	self:_BuildNotifications()

	task.spawn(function()
		local Images = {}
		for _, Object in ipairs(Gui:GetDescendants()) do
			if Object:IsA("ImageLabel") then
				Images[#Images + 1] = Object
			end
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, Images)
	end)

	local Current
	for _, Row in ipairs(self.GameOrder) do
		if Row.Data.PlaceId == game.PlaceId then
			Current = Row
			break
		end
	end
	Current = Current or self.GameOrder[1]
	if Current then
		self:SelectGame(Current.Data.Name, true)
	end
	self:SelectTab("Games", true)
	self.AutoLoadTarget = Current and Current.Data.PlaceId == game.PlaceId and Current or nil
end

function Loader:_BuildTopBar()
	local Config = self.Config

	local Top = Create("Frame", {
		Name = "TopBar",
		Parent = self.Main,
		Size = UDim2.new(1, 0, 0, Layout.TopBar),
		BackgroundTransparency = 1,
		Active = true,
	})
	self.TopBar = Top

	Create("ImageLabel", {
		Name = "Logo",
		Parent = Top,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
	})
	Text({
		Name = "Title",
		Parent = Top,
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.fromOffset(80, Layout.TopBar),
		Text = Config.Title,
		TextSize = 13,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
	})
	Create("Frame", {
		Name = "Sep",
		Parent = Top,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 128, 0.5, 0),
		Size = UDim2.fromOffset(1, 16),
		BackgroundColor3 = Grey(40),
		BorderSizePixel = 0,
	})

	local Tabs = Create("Frame", {
		Name = "Tabs",
		Parent = Top,
		Position = UDim2.fromOffset(146, 0),
		Size = UDim2.fromOffset(260, Layout.TopBar),
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 20) })
	self.TabHolder = Tabs

	self.Underline = Create("Frame", {
		Name = "Underline",
		Parent = Top,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 146, 1, 0),
		Size = UDim2.fromOffset(0, 2),
		BackgroundColor3 = Theme.White,
		BorderSizePixel = 0,
	})

	for Index, Name in ipairs({ "Games", "Changelog", "Account" }) do
		local Button = Create("TextButton", {
			Name = Name,
			Parent = Tabs,
			LayoutOrder = Index,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = Name,
			TextSize = 11,
			FontFace = Fonts.Medium,
			TextColor3 = Grey(105),
		})
		self.Tabs[Name] = Button
		self:_Connect(Button.MouseEnter, function()
			if self.ActiveTab ~= Name then
				Tween(Button, Tweens.Fast, { TextColor3 = Grey(170) })
			end
		end)
		self:_Connect(Button.MouseLeave, function()
			if self.ActiveTab ~= Name then
				Tween(Button, Tweens.Fast, { TextColor3 = Grey(105) })
			end
		end)
		self:_Connect(Button.Activated, function()
			self:SelectTab(Name)
		end)
	end

	local Account = Create("Frame", {
		Name = "Account",
		Parent = Top,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, 0.5, 0),
		Size = UDim2.fromOffset(180, 26),
		BackgroundTransparency = 1,
	})
	Create("ImageLabel", {
		Name = "Avatar",
		Parent = Account,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = Theme.Dark,
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId),
	}, { Corner(13), Stroke(Grey(44)) })
	Text({
		Name = "Username",
		Parent = Account,
		Size = UDim2.new(1, -36, 0, 14),
		Text = LocalPlayer.DisplayName,
		TextSize = 11,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self.PlanLabel = Text({
		Name = "Plan",
		Parent = Account,
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, -36, 0, 12),
		Text = Config.Plan,
		TextSize = 9,
		TextColor3 = Grey(98),
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	HLine({ Name = "Line", Parent = self.Main, Position = UDim2.fromOffset(0, Layout.TopBar) })
end

function Loader:_NewPage(Name)
	local Page = Create("Frame", {
		Name = Name .. "Page",
		Parent = self.PageHolder,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	})
	self.Pages[Name] = Page
	return Page
end

local function StatColumn(Parent, Key, Value, Order, Width)
	local Column = Create("Frame", {
		Name = Key,
		Parent = Parent,
		LayoutOrder = Order,
		Size = UDim2.fromOffset(Width or 64, 32),
		BackgroundTransparency = 1,
	})
	Caption({ Name = "Key", Parent = Column, Size = UDim2.new(1, 0, 0, 12), Text = Key:upper(), TextColor3 = Grey(96) })
	return Text({
		Name = "Value",
		Parent = Column,
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, 16),
		Text = Value,
		TextSize = 13,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

local function StatSeparator(Parent, Order)
	Create("Frame", {
		Name = "Sep",
		Parent = Parent,
		LayoutOrder = Order,
		Size = UDim2.fromOffset(1, 24),
		BackgroundColor3 = Grey(44),
		BorderSizePixel = 0,
	})
end

function Loader:_BuildHeroBackdrop(Hero, ShadeKeys)
	Create("Frame", {
		Name = "Shade",
		Parent = Hero,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Hero,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, {
		Create("UIGradient", { Transparency = NumberSequence.new(ShadeKeys) }),
	})
	Create("Frame", {
		Name = "BottomShade",
		Parent = Hero,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundColor3 = Theme.Back,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, {
		Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	HLine({ Name = "Line", Parent = Hero, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), ZIndex = 2 })
end

function Loader:_BuildGamesPage()
	local Page = self:_NewPage("Games")

	local Hero = Create("Frame", {
		Name = "Hero",
		Parent = Page,
		Size = UDim2.new(1, 0, 0, Layout.Hero),
		BackgroundColor3 = Theme.Hero,
		ClipsDescendants = true,
	})

	local ArtFade = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.55),
		NumberSequenceKeypoint.new(1, 0),
	})
	self.Art = {}
	for Index = 1, 2 do
		self.Art[Index] = Create("ImageLabel", {
			Name = "Art",
			Parent = Hero,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(400, 400),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop,
			ImageTransparency = 1,
			ZIndex = 1,
		}, { Create("UIGradient", { Transparency = ArtFade }) })
	end
	self.ArtIndex = 1

	self:_BuildHeroBackdrop(Hero, {
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.42, 0.15),
		NumberSequenceKeypoint.new(1, 0.75),
	})

	local Info = Create("Frame", {
		Name = "Info",
		Parent = Hero,
		Position = UDim2.fromOffset(24, 24),
		Size = UDim2.new(1, -48, 1, -48),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})

	local Hud = {}
	Hud.Icon = Create("ImageLabel", {
		Name = "Icon",
		Parent = Info,
		Size = UDim2.fromOffset(46, 46),
		BackgroundColor3 = Grey(20),
		ZIndex = 3,
	}, { Corner(7), Stroke(Grey(60)) })
	Caption({
		Name = "Caption",
		Parent = Info,
		Position = UDim2.fromOffset(60, 2),
		Size = UDim2.fromOffset(200, 12),
		Text = "SELECTED GAME",
		TextColor3 = Theme.Sub,
		ZIndex = 3,
	})
	Hud.Name = Text({
		Name = "Name",
		Parent = Info,
		Position = UDim2.fromOffset(60, 14),
		Size = UDim2.fromOffset(300, 32),
		TextSize = 26,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	Hud.Meta = Text({
		Name = "Meta",
		Parent = Info,
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.fromOffset(300, 14),
		RichText = true,
		TextSize = 10,
		TextColor3 = Grey(175),
		ZIndex = 3,
	})

	local Stats = Create("Frame", {
		Name = "Stats",
		Parent = Info,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromOffset(300, 32),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { List(Enum.FillDirection.Horizontal, 16, nil, Enum.VerticalAlignment.Center) })
	Hud.Status = StatColumn(Stats, "Status", "", 1)
	StatSeparator(Stats, 2)
	Hud.Updated = StatColumn(Stats, "Updated", "", 3)
	StatSeparator(Stats, 4)
	Hud.Features = StatColumn(Stats, "Features", "", 5)

	local Launch = Create("Frame", {
		Name = "Launch",
		Parent = Info,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(170, 62),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	self.State = Text({
		Name = "State",
		Parent = Launch,
		Size = UDim2.new(1, 0, 0, 12),
		RichText = true,
		TextSize = 9,
		FontFace = Fonts.Bold,
		ZIndex = 3,
	})
	local Progress = Create("Frame", {
		Name = "Progress",
		Parent = Launch,
		Position = UDim2.fromOffset(0, 16),
		Size = UDim2.new(1, 0, 0, 5),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	self.Segments = table.create(Layout.Segments)
	for Index = 1, Layout.Segments do
		self.Segments[Index] = Create("Frame", {
			Name = "Segment",
			Parent = Progress,
			Position = UDim2.new((Index - 1) / Layout.Segments, 1, 0, 0),
			Size = UDim2.new(1 / Layout.Segments, -2, 1, 0),
			BackgroundColor3 = Theme.White,
			BackgroundTransparency = 0.82,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { Corner(1) })
	end

	local LoadButton = Create("TextButton", {
		Name = "Load",
		Parent = Launch,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Theme.White,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
	}, { Corner(5) })
	self.LoadGradient = Create("UIGradient", {
		Parent = LoadButton,
		Rotation = 90,
		Color = ColorSequence.new(Theme.White, Grey(218)),
	})
	self.LoadScale = Create("UIScale", { Parent = LoadButton })
	self.LoadLabel = Text({
		Name = "Label",
		Parent = LoadButton,
		Size = UDim2.fromScale(1, 1),
		TextSize = 12,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.Dark,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	self.LoadButton = LoadButton

	self:_Connect(LoadButton.MouseEnter, function()
		if self:_CanLoad() then
			Tween(self.LoadGradient, Tweens.Fast, { Offset = Vector2.new(0, -0.25) })
		end
	end)
	self:_Connect(LoadButton.MouseLeave, function()
		Tween(self.LoadGradient, Tweens.Fast, { Offset = Vector2.zero })
		Tween(self.LoadScale, Tweens.Fast, { Scale = 1 })
	end)
	self:_Connect(LoadButton.MouseButton1Down, function()
		if self:_CanLoad() then
			Tween(self.LoadScale, Tweens.Fast, { Scale = 0.97 })
		end
	end)
	self:_Connect(LoadButton.MouseButton1Up, function()
		Tween(self.LoadScale, Tweens.Pop, { Scale = 1 })
	end)
	self:_Connect(LoadButton.Activated, function()
		self:Load()
	end)

	self.Hud = Hud

	local Library = Create("Frame", {
		Name = "Library",
		Parent = Page,
		Position = UDim2.fromOffset(0, Layout.Hero),
		Size = UDim2.new(1, 0, 1, -Layout.Hero),
		BackgroundTransparency = 1,
	}, { Padding(14, 8, 16, 16) })

	self.LibraryCount = Text({
		Name = "Caption",
		Parent = Library,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.fromOffset(120, 24),
		RichText = true,
		TextSize = 9,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.Soft,
	})

	local Search = Create("Frame", {
		Name = "Search",
		Parent = Library,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(190, 24),
		BackgroundColor3 = Theme.Dark,
	}, { Corner(4) })
	local SearchStroke = Stroke(Theme.Stroke)
	SearchStroke.Parent = Search
	Create("ImageLabel", {
		Name = "Icon",
		Parent = Search,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Image = Assets.Search,
		ImageColor3 = Grey(98),
		ScaleType = Enum.ScaleType.Fit,
	})
	local Input = Create("TextBox", {
		Name = "Input",
		Parent = Search,
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -38, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Fonts.Medium,
		PlaceholderText = "Search games...",
		PlaceholderColor3 = Grey(68),
		Text = "",
		TextColor3 = Theme.Text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	self:_Connect(Input.Focused, function()
		Tween(SearchStroke, Tweens.Fast, { Color = Grey(70) })
	end)
	self:_Connect(Input.FocusLost, function()
		Tween(SearchStroke, Tweens.Fast, { Color = Theme.Stroke })
	end)
	self:_Connect(Input:GetPropertyChangedSignal("Text"), function()
		self:_FilterGames(Input.Text)
	end)

	local Header = Create("Frame", {
		Name = "Header",
		Parent = Library,
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
	})
	Caption({ Parent = Header, Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(100, 18), Text = "GAME", TextColor3 = Grey(78) })
	Caption({ Parent = Header, Position = UDim2.fromOffset(330, 0), Size = UDim2.fromOffset(100, 18), Text = "STATUS", TextColor3 = Grey(78) })
	Caption({
		Parent = Header,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.fromOffset(100, 18),
		Text = "UPDATED",
		TextColor3 = Grey(78),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	HLine({ Parent = Library, Position = UDim2.fromOffset(0, 52), BackgroundColor3 = Grey(28) })

	local Rows = Create("ScrollingFrame", {
		Name = "List",
		Parent = Library,
		Position = UDim2.fromOffset(0, 57),
		Size = UDim2.new(1, 0, 1, -57),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Grey(60),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, { List(nil, 2) })

	for Index, Data in ipairs(self.Config.Games) do
		self:_BuildGameRow(Rows, Data, Index)
	end
	self.LibraryCount.Text = "LIBRARY  " .. Dim(tostring(#self.GameOrder))
end

function Loader:_BuildGameRow(Parent, Data, Order)
	local Row = Create("TextButton", {
		Name = "GameEntry",
		Parent = Parent,
		LayoutOrder = Order,
		Size = UDim2.new(1, -4, 0, 36),
		BackgroundColor3 = Theme.Row,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
	}, { Corner(5) })
	local RowStroke = Stroke(Grey(40), 1)
	RowStroke.Parent = Row

	local Working = Data.Status == "Working"
	local Record = {
		Data = Data,
		Row = Row,
		Stroke = RowStroke,
		Selected = false,
		Hovered = false,
		Icon = Create("ImageLabel", {
			Name = "Icon",
			Parent = Row,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = Grey(20),
			Image = GameIcon(Data.Icon, 150),
			ImageTransparency = 0.25,
		}, { Corner(4) }),
		Name = Text({
			Name = "Name",
			Parent = Row,
			Position = UDim2.fromOffset(42, 0),
			Size = UDim2.fromOffset(260, 36),
			Text = Data.Name,
			TextColor3 = Grey(170),
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
	}
	Text({
		Name = "Status",
		Parent = Row,
		Position = UDim2.fromOffset(330, 0),
		Size = UDim2.fromOffset(100, 36),
		Text = Data.Status or "",
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextColor3 = Working and Grey(235) or Grey(120),
	})
	Text({
		Name = "Updated",
		Parent = Row,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.fromOffset(80, 36),
		Text = Data.Updated or "",
		TextSize = 10,
		TextColor3 = Theme.Sub,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	self:_Connect(Row.MouseEnter, function()
		Record.Hovered = true
		self:_PaintRow(Record)
	end)
	self:_Connect(Row.MouseLeave, function()
		Record.Hovered = false
		self:_PaintRow(Record)
	end)
	self:_Connect(Row.Activated, function()
		self:SelectGame(Data.Name)
	end)

	self.GameRows[Data.Name] = Record
	self.GameOrder[#self.GameOrder + 1] = Record
end

function Loader:_PaintRow(Record)
	local Selected = Record.Selected
	Tween(Record.Row, Tweens.Fast, {
		BackgroundTransparency = Selected and 0 or (Record.Hovered and 0.55 or 1),
	})
	Tween(Record.Stroke, Tweens.Fast, { Transparency = Selected and 0 or 1 })
	Tween(Record.Icon, Tweens.Fast, { ImageTransparency = (Selected or Record.Hovered) and 0 or 0.25 })
	Tween(Record.Name, Tweens.Fast, { TextColor3 = Selected and Theme.White or (Record.Hovered and Theme.Soft or Grey(170)) })
	Record.Name.FontFace = Selected and Fonts.Bold or Fonts.Medium
end

function Loader:_FilterGames(Query)
	Query = Query:lower()
	for _, Record in ipairs(self.GameOrder) do
		Record.Row.Visible = Query == "" or Record.Data.Name:lower():find(Query, 1, true) ~= nil
	end
end

function Loader:_BuildChangelogPage()
	local Page = self:_NewPage("Changelog")
	local Body = Create("Frame", {
		Name = "Body",
		Parent = Page,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, { Padding(18, 14, 22, 22) })

	Text({
		Name = "Title",
		Parent = Body,
		Size = UDim2.fromOffset(200, 18),
		Text = "Changelog",
		TextSize = 15,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
	})
	Text({
		Name = "Sub",
		Parent = Body,
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.fromOffset(260, 13),
		Text = "Every update across your games",
		TextSize = 10,
		TextColor3 = Grey(105),
	})

	local Filters = { "All" }
	for _, Record in ipairs(self.GameOrder) do
		Filters[#Filters + 1] = Record.Data.Name
	end
	local Count = #Filters

	local Filter = Create("Frame", {
		Name = "Filter",
		Parent = Body,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.fromOffset(math.min(90 * Count, 380), 26),
		BackgroundColor3 = Theme.Inset,
	}, { Corner(5), Stroke(Grey(32)) })
	local Track = Create("Frame", {
		Name = "Track",
		Parent = Filter,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		BackgroundTransparency = 1,
	})
	self.FilterPill = Create("Frame", {
		Name = "Pill",
		Parent = Track,
		Size = UDim2.fromScale(1 / Count, 1),
		BackgroundColor3 = Theme.White,
	}, { Corner(4) })
	self.FilterButtons = {}
	for Index, Name in ipairs(Filters) do
		local Button = Create("TextButton", {
			Name = Name,
			Parent = Track,
			Position = UDim2.fromScale((Index - 1) / Count, 0),
			Size = UDim2.fromScale(1 / Count, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = Name,
			TextSize = 10,
			FontFace = Fonts.Medium,
			TextColor3 = Theme.Sub,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})
		self.FilterButtons[Name] = { Button = Button, Index = Index }
		self:_Connect(Button.Activated, function()
			self:_SetFilter(Name)
		end)
	end
	self.FilterCount = Count

	HLine({ Parent = Body, Position = UDim2.fromOffset(0, 46), BackgroundColor3 = Grey(28) })

	local Scroll = Create("ScrollingFrame", {
		Name = "Entries",
		Parent = Body,
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 1, -56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Grey(60),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, { List() })

	local LineHeight = 18
	for Index, Entry in ipairs(self.Config.Changelog) do
		local Lines = Entry.Lines or {}
		local Newest = Index == 1
		local Frame = Create("Frame", {
			Name = "Entry",
			Parent = Scroll,
			LayoutOrder = Index,
			Size = UDim2.new(1, -8, 0, 24 + #Lines * LineHeight + 18),
			BackgroundTransparency = 1,
		})
		Text({
			Name = "Date",
			Parent = Frame,
			Position = UDim2.fromOffset(0, 3),
			Size = UDim2.fromOffset(70, 14),
			Text = Entry.Date or "",
			FontFace = Fonts.Bold,
			TextColor3 = Newest and Theme.White or Theme.Soft,
		})
		Text({
			Name = "Ago",
			Parent = Frame,
			Position = UDim2.fromOffset(0, 18),
			Size = UDim2.fromOffset(80, 12),
			Text = Entry.Ago or "",
			TextSize = 9,
			TextColor3 = Grey(90),
		})
		Create("Frame", {
			Name = "Guide",
			Parent = Frame,
			Position = UDim2.fromOffset(84, 0),
			Size = UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = Theme.Line,
			BorderSizePixel = 0,
		})
		Create("Frame", {
			Name = "Mark",
			Parent = Frame,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromOffset(84, 5),
			Size = UDim2.fromOffset(1, 12),
			BackgroundColor3 = Newest and Theme.White or Grey(120),
			BorderSizePixel = 0,
		})

		local Content = Create("Frame", {
			Name = "Body",
			Parent = Frame,
			Position = UDim2.fromOffset(102, 0),
			Size = UDim2.new(1, -102, 1, 0),
			BackgroundTransparency = 1,
		})
		local GameRecord = self.GameRows[Entry.Game]
		Create("ImageLabel", {
			Name = "Icon",
			Parent = Content,
			Position = UDim2.fromOffset(0, 1),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = Grey(20),
			Image = GameRecord and GameIcon(GameRecord.Data.Icon, 150) or "",
		}, { Corner(4) })
		Text({
			Name = "Game",
			Parent = Content,
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -26, 0, 20),
			RichText = true,
			Text = (Entry.Game or "") .. Dim(string.format("   %d change%s", #Lines, #Lines == 1 and "" or "s")),
			FontFace = Fonts.Bold,
			TextColor3 = Theme.White,
		})
		for LineIndex, Line in ipairs(Lines) do
			local Y = 24 + (LineIndex - 1) * LineHeight
			local Tag = Line[1] or ""
			Caption({
				Name = "Tag",
				Parent = Content,
				Position = UDim2.fromOffset(0, Y),
				Size = UDim2.fromOffset(40, LineHeight),
				Text = Tag,
				TextColor3 = Tag == "NEW" and Grey(235) or Grey(105),
			})
			Text({
				Name = "Line",
				Parent = Content,
				Position = UDim2.fromOffset(46, Y),
				Size = UDim2.new(1, -46, 0, LineHeight),
				Text = Line[2] or "",
				TextSize = 10,
				TextColor3 = Grey(185),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		end
		self.Entries[#self.Entries + 1] = { Frame = Frame, Game = Entry.Game }
	end

	self:_SetFilter("All", true)
end

function Loader:_SetFilter(Name, Instant)
	local Target = self.FilterButtons[Name]
	if not Target then
		return
	end
	self.ActiveFilter = Name
	local Goal = { Position = UDim2.fromScale((Target.Index - 1) / self.FilterCount, 0) }
	if Instant then
		self.FilterPill.Position = Goal.Position
	else
		Tween(self.FilterPill, Tweens.Normal, Goal)
	end
	for ButtonName, Entry in next, self.FilterButtons do
		local Active = ButtonName == Name
		Entry.Button.FontFace = Active and Fonts.Bold or Fonts.Medium
		Tween(Entry.Button, Tweens.Fast, { TextColor3 = Active and Theme.Dark or Theme.Sub })
	end
	for _, Entry in ipairs(self.Entries) do
		Entry.Frame.Visible = Name == "All" or Entry.Game == Name
	end
end

function Loader:_BuildCheckbox(Parent, Preference, Order)
	local Value = Preference.Default == true
	local Row = Create("TextButton", {
		Name = Preference.Id,
		Parent = Parent,
		LayoutOrder = Order,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
	})
	local Label = Text({
		Name = "Label",
		Parent = Row,
		Size = UDim2.new(1, -40, 1, 0),
		Text = Preference.Text,
		TextColor3 = Value and Theme.Text or Grey(122),
	})
	local Box = Create("Frame", {
		Name = "Box",
		Parent = Row,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(15, 15),
		BackgroundColor3 = Value and Theme.White or Theme.Dark,
	}, { Corner(4) })
	local BoxStroke = Stroke(Grey(50), Value and 1 or 0)
	BoxStroke.Parent = Box
	local Check = Create("ImageLabel", {
		Name = "Check",
		Parent = Box,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Image = Assets.Check,
		ImageColor3 = Theme.Dark,
		ScaleType = Enum.ScaleType.Fit,
	})
	local CheckScale = Create("UIScale", { Parent = Check, Scale = Value and 1 or 0 })

	self.Preferences[Preference.Id] = Value

	self:_Connect(Row.Activated, function()
		Value = not Value
		self.Preferences[Preference.Id] = Value
		Tween(Box, Tweens.Fast, { BackgroundColor3 = Value and Theme.White or Theme.Dark })
		Tween(BoxStroke, Tweens.Fast, { Transparency = Value and 1 or 0 })
		Tween(CheckScale, Value and Tweens.Pop or Tweens.Fast, { Scale = Value and 1 or 0 })
		Tween(Label, Tweens.Fast, { TextColor3 = Value and Theme.Text or Grey(122) })
		if Preference.Id == "RememberKey" then
			self:_StoreKey(Value and self.Key or nil)
		end
		local Callback = self.Config.OnPreferenceChanged
		if Callback then
			task.spawn(Callback, Preference.Id, Value)
		end
	end)
	self:_Connect(Row.MouseEnter, function()
		if not Value then
			Tween(BoxStroke, Tweens.Fast, { Color = Grey(80) })
		end
	end)
	self:_Connect(Row.MouseLeave, function()
		Tween(BoxStroke, Tweens.Fast, { Color = Grey(50) })
	end)
end

local function TextAction(Parent, Name, Label, Order, Bold)
	return Create("TextButton", {
		Name = Name,
		Parent = Parent,
		LayoutOrder = Order,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = Label,
		TextSize = 10,
		FontFace = Bold and Fonts.Bold or Fonts.Medium,
		TextColor3 = Bold and Theme.White or Grey(130),
	})
end

function Loader:_BuildAccountPage()
	local Config = self.Config
	local Page = self:_NewPage("Account")

	local Hero = Create("Frame", {
		Name = "Hero",
		Parent = Page,
		Size = UDim2.new(1, 0, 0, Layout.ProfileHero),
		BackgroundColor3 = Theme.Hero,
		ClipsDescendants = true,
	})
	Create("ImageLabel", {
		Name = "Art",
		Parent = Hero,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, -30),
		Size = UDim2.fromOffset(300, 300),
		BackgroundTransparency = 1,
		Image = string.format("rbxthumb://type=Avatar&id=%d&w=420&h=420", LocalPlayer.UserId),
		ImageTransparency = 0.15,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 1,
	}, {
		Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.5),
				NumberSequenceKeypoint.new(1, 0.1),
			}),
		}),
	})
	self:_BuildHeroBackdrop(Hero, {
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0.2),
		NumberSequenceKeypoint.new(1, 0.85),
	})

	local Info = Create("Frame", {
		Name = "Info",
		Parent = Hero,
		Position = UDim2.fromOffset(24, 22),
		Size = UDim2.new(1, -48, 1, -44),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	Create("ImageLabel", {
		Name = "Avatar",
		Parent = Info,
		Size = UDim2.fromOffset(48, 48),
		BackgroundColor3 = Grey(20),
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId),
		ZIndex = 3,
	}, { Corner(24), Stroke(Grey(64)) })
	Caption({
		Name = "Caption",
		Parent = Info,
		Position = UDim2.fromOffset(62, 4),
		Size = UDim2.fromOffset(200, 12),
		Text = "SIGNED IN AS",
		TextColor3 = Theme.Sub,
		ZIndex = 3,
	})
	Text({
		Name = "Username",
		Parent = Info,
		Position = UDim2.fromOffset(62, 16),
		Size = UDim2.fromOffset(320, 28),
		Text = LocalPlayer.DisplayName,
		TextSize = 22,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})

	local Stats = Create("Frame", {
		Name = "Stats",
		Parent = Info,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { List(Enum.FillDirection.Horizontal, 16, nil, Enum.VerticalAlignment.Center) })
	local AccountStats = {}
	AccountStats.Plan = StatColumn(Stats, "Plan", Config.Plan, 1, 70)
	StatSeparator(Stats, 2)
	AccountStats.Expires = StatColumn(Stats, "Key expires", Config.KeyExpires, 3, 80)
	StatSeparator(Stats, 4)
	AccountStats.Executions = StatColumn(Stats, "Executions", Config.Executions, 5, 74)
	StatSeparator(Stats, 6)
	AccountStats.LastLogin = StatColumn(Stats, "Last login", Config.LastLogin, 7, 70)
	self.AccountStats = AccountStats

	self:_BuildActionButton(Info, "Unload", Vector2.new(1, 1), UDim2.new(1, 0, 1, -3), function()
		self:Unload()
	end)
	if Config.PolSec then
		self:_BuildActionButton(Info, "Unload key", Vector2.new(1, 1), UDim2.new(1, -92, 1, -3), function()
			self:UnloadKey()
		end)
	end

	local Body = Create("Frame", {
		Name = "Body",
		Parent = Page,
		Position = UDim2.fromOffset(0, Layout.ProfileHero),
		Size = UDim2.new(1, 0, 1, -Layout.ProfileHero),
		BackgroundTransparency = 1,
	}, { Padding(16, 12, 22, 22) })
	local Left = Create("Frame", { Name = "Left", Parent = Body, Size = UDim2.new(0.5, -14, 1, 0), BackgroundTransparency = 1 })
	Create("Frame", {
		Name = "ColLine",
		Parent = Body,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Grey(26),
		BorderSizePixel = 0,
	})
	local Right = Create("Frame", {
		Name = "Right",
		Parent = Body,
		Position = UDim2.new(0.5, 14, 0, 0),
		Size = UDim2.new(0.5, -14, 1, 0),
		BackgroundTransparency = 1,
	})

	Caption({ Parent = Left, Size = UDim2.new(1, 0, 0, 12), Text = "LICENSE KEY" })
	local KeyBox = Create("Frame", {
		Name = "Key",
		Parent = Left,
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Theme.Inset,
	}, { Corner(5), Stroke(Grey(34)) })
	self.KeyLabel = Text({
		Name = "Value",
		Parent = KeyBox,
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -120, 1, 0),
		RichText = true,
		Text = MaskKey(Config.License),
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local KeyActions = Create("Frame", {
		Name = "Actions",
		Parent = KeyBox,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.new(0, 110, 1, 0),
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 12, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	local Reveal = TextAction(KeyActions, "Reveal", "Reveal", 1)
	local Copy = TextAction(KeyActions, "Copy", "Copy", 2, true)
	self.RevealButton = Reveal
	self.KeyRevealed = false

	self:_Connect(Reveal.Activated, function()
		self.KeyRevealed = not self.KeyRevealed
		self:_PaintKey()
	end)
	self:_Connect(Copy.Activated, function()
		self:_Copy(Config.License, Copy, "Copy")
	end)

	Caption({ Parent = Left, Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 12), Text = "RECENT SESSIONS" })
	local Sessions = Create("Frame", {
		Name = "Sessions",
		Parent = Left,
		Position = UDim2.fromOffset(0, 80),
		Size = UDim2.new(1, 0, 1, -80),
		BackgroundTransparency = 1,
	}, { List() })
	local SessionCount = #Config.Sessions
	for Index, Session in ipairs(Config.Sessions) do
		local Row = Create("Frame", {
			Name = "Session",
			Parent = Sessions,
			LayoutOrder = Index,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
		})
		if Index < SessionCount then
			HLine({ Parent = Row, Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.LineSoft })
		end
		local GameRecord = self.GameRows[Session.Game]
		Create("ImageLabel", {
			Name = "Icon",
			Parent = Row,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = Grey(20),
			Image = GameRecord and GameIcon(GameRecord.Data.Icon, 150) or "",
		}, { Corner(4) })
		Text({
			Name = "Game",
			Parent = Row,
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(0.5, -28, 1, 0),
			Text = Session.Game or "",
			TextSize = 10,
			FontFace = Fonts.Bold,
			TextColor3 = Index == 1 and Theme.White or Theme.Soft,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Text({
			Name = "When",
			Parent = Row,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.new(0.3, 0, 1, 0),
			Text = Session.When or "",
			TextSize = 10,
			TextColor3 = Theme.Sub,
		})
		Text({
			Name = "Duration",
			Parent = Row,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.2, 0, 1, 0),
			Text = Session.Duration or "",
			TextSize = 10,
			FontFace = Fonts.Bold,
			TextColor3 = Theme.Soft,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
	end

	Caption({ Parent = Right, Size = UDim2.new(1, 0, 0, 12), Text = "PREFERENCES" })
	local Options = Create("Frame", {
		Name = "Options",
		Parent = Right,
		Position = UDim2.fromOffset(0, 14),
		Size = UDim2.new(1, 0, 0, #Config.Preferences * 26),
		BackgroundTransparency = 1,
	}, { List() })
	for Index, Preference in ipairs(Config.Preferences) do
		self:_BuildCheckbox(Options, Preference, Index)
	end

	local ExecutorY = 14 + #Config.Preferences * 26 + 12
	Caption({ Parent = Right, Position = UDim2.fromOffset(0, ExecutorY), Size = UDim2.new(1, 0, 0, 12), Text = "EXECUTOR" })
	local Hwid = Create("Frame", {
		Name = "HWID",
		Parent = Right,
		Position = UDim2.fromOffset(0, ExecutorY + 18),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = Theme.Inset,
	}, { Corner(5), Stroke(Grey(34)) })
	local HwidLabel = Text({
		Name = "Value",
		Parent = Hwid,
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -80, 1, 0),
		RichText = true,
		TextSize = 10,
		FontFace = Fonts.Bold,
	})
	local Resets = Config.HWIDResets
	local function PaintResets()
		HwidLabel.Text = string.format("%d reset%s left", Resets, Resets == 1 and "" or "s") .. Dim("   executor linked")
	end
	PaintResets()
	local Reset = Create("TextButton", {
		Name = "Reset",
		Parent = Hwid,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -11, 0, 0),
		Size = UDim2.new(0, 70, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "Reset",
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextColor3 = Resets > 0 and Theme.White or Grey(90),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	self:_Connect(Reset.Activated, function()
		if Resets <= 0 or self.Resetting then
			return
		end
		local Callback = Config.OnResetHWID
		if not Callback then
			local Link = Config.Invite:find("^https?://") and Config.Invite or ("https://" .. Config.Invite)
			if SetClipboard then
				pcall(SetClipboard, Link)
			end
			self:Notify({
				Title = "Reset in Discord",
				Text = "Use the bot in our Discord to reset your HWID." .. (SetClipboard and " Invite copied." or ""),
				Duration = 5,
			})
			return
		end
		self.Resetting = true
		self:_Flash(Reset, "Resetting", "Reset", 30)
		task.spawn(function()
			local Ok, Result = pcall(Callback)
			self.Resetting = false
			if self.Destroyed then
				return
			end
			if Ok then
				Resets = type(Result) == "number" and Result or math.max(Resets - 1, 0)
				PaintResets()
				Reset.TextColor3 = Resets > 0 and Theme.White or Grey(90)
				self:_Flash(Reset, "Done", "Reset", 1.4)
				self:Notify({
					Title = "Executor reset",
					Text = string.format("%d reset%s left.", Resets, Resets == 1 and "" or "s"),
					Type = "Success",
				})
			else
				warn("[Umbrella] HWID reset failed:", Result)
				self:_Flash(Reset, "Failed", "Reset", 1.4)
				self:Notify({ Title = "Reset failed", Text = tostring(Result):sub(1, 140), Type = "Error" })
			end
		end)
	end)
end

function Loader:_BuildFooter()
	local Config = self.Config
	local Footer = Create("Frame", {
		Name = "Footer",
		Parent = self.Main,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, Layout.Footer),
		BackgroundColor3 = Theme.Hero,
		BorderSizePixel = 0,
	})
	HLine({ Parent = Footer, BackgroundColor3 = Grey(28) })
	self.FooterLeft = Text({
		Name = "Left",
		Parent = Footer,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		RichText = true,
		Text = Dim("Key  ") .. "expires in " .. Config.KeyExpires,
		TextSize = 10,
		TextColor3 = Grey(175),
	})

	local Discord = Create("TextButton", {
		Name = "Discord",
		Parent = Footer,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -20, 0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
	}, { List(Enum.FillDirection.Horizontal, 8, nil, Enum.VerticalAlignment.Center) })
	local Logo = Create("ImageLabel", {
		Name = "Logo",
		Parent = Discord,
		LayoutOrder = 1,
		Size = UDim2.fromOffset(17, 17),
		BackgroundTransparency = 1,
		Image = Assets.Discord,
		ImageColor3 = Grey(220),
		ScaleType = Enum.ScaleType.Fit,
	})
	local Slug = Config.Invite:match("discord%.gg/(.+)$") or Config.Invite
	local Label = Text({
		Name = "Label",
		Parent = Discord,
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		RichText = true,
		Text = '<font color="#7A7A7A">discord.gg/</font>' .. Slug,
		FontFace = Fonts.Bold,
		TextColor3 = Grey(220),
	})
	Create("Frame", {
		Name = "Sep",
		Parent = Discord,
		LayoutOrder = 3,
		Size = UDim2.fromOffset(1, 12),
		BackgroundColor3 = Grey(44),
		BorderSizePixel = 0,
	})
	local Join = Text({
		Name = "Join",
		Parent = Discord,
		LayoutOrder = 4,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 1, 0),
		Text = "Join",
		FontFace = Fonts.Bold,
		TextColor3 = Grey(220),
	})

	self:_Connect(Discord.MouseEnter, function()
		Tween(Logo, Tweens.Fast, { ImageColor3 = Theme.White })
		Tween(Label, Tweens.Fast, { TextColor3 = Theme.White })
		Tween(Join, Tweens.Fast, { TextColor3 = Theme.White })
	end)
	self:_Connect(Discord.MouseLeave, function()
		Tween(Logo, Tweens.Fast, { ImageColor3 = Grey(220) })
		Tween(Label, Tweens.Fast, { TextColor3 = Grey(220) })
		Tween(Join, Tweens.Fast, { TextColor3 = Grey(220) })
	end)
	self:_Connect(Discord.Activated, function()
		local Link = Config.Invite:find("^https?://") and Config.Invite or ("https://" .. Config.Invite)
		self:_Copy(Link, Join, "Join")
	end)
end

function Loader:_BuildDragOutline()
	local Outline = Create("Frame", {
		Name = "DragOutline",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme.White,
		BackgroundTransparency = 0.97,
		Visible = false,
		ZIndex = 50,
	}, { Corner(6), Stroke(Theme.White, 0.75) })

	local Length, Thickness = 18, 2
	for _, Anchor in ipairs({ Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(1, 1) }) do
		local Holder = Create("Frame", {
			Parent = Outline,
			AnchorPoint = Anchor,
			Position = UDim2.fromScale(Anchor.X, Anchor.Y),
			Size = UDim2.fromOffset(Length, Length),
			BackgroundTransparency = 1,
			ZIndex = 51,
		})
		for _, Size in ipairs({ UDim2.fromOffset(Length, Thickness), UDim2.fromOffset(Thickness, Length) }) do
			Create("Frame", {
				Parent = Holder,
				AnchorPoint = Anchor,
				Position = UDim2.fromScale(Anchor.X, Anchor.Y),
				Size = Size,
				BackgroundColor3 = Theme.White,
				BorderSizePixel = 0,
				ZIndex = 51,
			})
		end
	end

	local Center = Create("Frame", {
		Parent = Outline,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(160, 34),
		BackgroundTransparency = 1,
		ZIndex = 51,
	})
	Create("ImageLabel", {
		Parent = Center,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
		ImageTransparency = 0.3,
		ZIndex = 51,
	})
	Text({
		Parent = Center,
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Release to move",
		TextSize = 10,
		TextColor3 = Grey(170),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 51,
	})
	self.DragCoords = Text({
		Name = "Position",
		Parent = Outline,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 0, -6),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 18),
		BackgroundColor3 = Theme.Dark,
		BackgroundTransparency = 0,
		RichText = true,
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextColor3 = Grey(240),
		ZIndex = 52,
	}, nil)
	Corner(4).Parent = self.DragCoords
	Stroke(Grey(40)).Parent = self.DragCoords
	Padding(0, 0, 7, 7).Parent = self.DragCoords

	self.Outline = Outline
end

local PointerTypes = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
}
local MoveTypes = {
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.Touch] = true,
}

function Loader:_ClampOffset(Offset)
	local Camera = workspace.CurrentCamera
	if not Camera then
		return Offset
	end
	local Viewport = Camera.ViewportSize
	local Scale = self.Scale.Scale
	local HalfW = Layout.Width * Scale / 2
	local HalfH = Layout.Height * Scale / 2
	local MaxX = math.max(Viewport.X / 2 - HalfW, 0)
	local MaxY = math.max(Viewport.Y / 2 - HalfH, 0)
	return Vector2.new(math.clamp(Offset.X, -MaxX, MaxX), math.clamp(Offset.Y, -MaxY, MaxY))
end

function Loader:_BindInput()
	local Drag = self.Drag

	self:_Connect(self.TopBar.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] or not self.Visible then
			return
		end

		local Point = Input.Position
		for _, Tab in next, self.Tabs do
			local Pos, Size = Tab.AbsolutePosition, Tab.AbsoluteSize
			if Point.X >= Pos.X and Point.X <= Pos.X + Size.X and Point.Y >= Pos.Y and Point.Y <= Pos.Y + Size.Y then
				return
			end
		end
		local Current = self.Window.Position
		Drag.Active = true
		Drag.Start = Vector2.new(Point.X, Point.Y)
		Drag.Origin = Vector2.new(Current.X.Offset, Current.Y.Offset)
		Drag.Offset = Drag.Origin

		local Scale = self.Scale.Scale
		local Outline = self.Outline
		Outline.Size = UDim2.fromOffset(Layout.Width * Scale, Layout.Height * Scale)
		Outline.Position = Current
		Outline.Visible = true
		self:_PaintCoords()
	end)

	self:_Connect(UserInputService.InputChanged, function(Input)
		if not Drag.Active or not MoveTypes[Input.UserInputType] then
			return
		end
		local Delta = Vector2.new(Input.Position.X, Input.Position.Y) - Drag.Start
		local Offset = self:_ClampOffset(Drag.Origin + Delta)
		if Offset ~= Drag.Offset then
			Drag.Offset = Offset
			self.Outline.Position = UDim2.new(0.5, Offset.X, 0.5, Offset.Y)
			self:_PaintCoords()
		end
	end)

	self:_Connect(UserInputService.InputEnded, function(Input)
		if not Drag.Active or not PointerTypes[Input.UserInputType] then
			return
		end
		Drag.Active = false
		self.Outline.Visible = false
		local Offset = Drag.Offset
		if Offset ~= Drag.Origin then
			Tween(self.Window, Tweens.Normal, { Position = UDim2.new(0.5, Offset.X, 0.5, Offset.Y) })
		end
	end)

	self:_Connect(UserInputService.InputBegan, function(Input, Processed)
		if Processed or Input.KeyCode ~= self.Config.ToggleKey then
			return
		end
		self:Toggle()
	end)
end

function Loader:_PaintCoords()
	local Abs = self.Outline.AbsolutePosition
	self.DragCoords.Text = string.format("%s %d   %s %d", Dim("X"), math.floor(Abs.X), Dim("Y"), math.floor(Abs.Y))
end

function Loader:_Flash(Button, Text, Restore, Duration)
	local Pending = self.Flashes[Button]
	if Pending then
		pcall(task.cancel, Pending)
	end
	Button.Text = Text
	self.Flashes[Button] = task.delay(Duration or 1.4, function()
		self.Flashes[Button] = nil
		if not self.Destroyed then
			Button.Text = Restore
		end
	end)
end

function Loader:_Copy(Value, Feedback, Restore)
	if SetClipboard then
		local Ok = pcall(SetClipboard, Value)
		self:_Flash(Feedback, Ok and "Copied" or "Failed", Restore)
		if Ok then
			self:Notify({ Title = "Copied", Text = "Saved to your clipboard.", Duration = 2.5 })
		else
			self:Notify({ Title = "Copy failed", Text = "The clipboard could not be written.", Type = "Error" })
		end
	else
		self:_Flash(Feedback, "Unavailable", Restore)
		self:Notify({ Title = "Clipboard unavailable", Text = "Your executor has no clipboard access.", Type = "Warning" })
	end
end

function Loader:_MoveUnderline(Instant)
	task.defer(function()
		local Button = self.Tabs[self.ActiveTab]
		if self.Destroyed or not Button then
			return
		end
		local Scale = self.Scale.Scale
		local Holder = self.TabHolder
		local X = Holder.Position.X.Offset + (Button.AbsolutePosition.X - Holder.AbsolutePosition.X) / Scale
		local Goal = {
			Position = UDim2.new(0, X, 1, 0),
			Size = UDim2.fromOffset(Button.AbsoluteSize.X / Scale, 2),
		}
		if Instant then
			self.Underline.Position = Goal.Position
			self.Underline.Size = Goal.Size
		else
			Tween(self.Underline, Tweens.Normal, Goal)
		end
	end)
end

function Loader:SelectTab(Name, Instant)
	local Button = self.Tabs[Name]
	if not Button or (self.ActiveTab == Name and not Instant) then
		return
	end
	local Previous = self.ActiveTab
	self.ActiveTab = Name

	for TabName, Tab in next, self.Tabs do
		local Active = TabName == Name
		Tab.FontFace = Active and Fonts.Bold or Fonts.Medium
		Tween(Tab, Tweens.Fast, { TextColor3 = Active and Theme.White or Grey(105) })
	end

	self:_MoveUnderline(Instant)

	local Page = self.Pages[Name]
	for PageName, Other in next, self.Pages do
		if PageName ~= Name then
			Other.Visible = false
		end
	end
	Page.Visible = true
	if not Instant and Previous then
		Page.Position = UDim2.fromOffset(0, 10)
		Tween(Page, Tweens.Normal, { Position = UDim2.fromOffset(0, 0) })
	else
		Page.Position = UDim2.new()
	end
end

function Loader:SelectGame(Name, Instant)
	local Record = self.GameRows[Name]
	if not Record or (Record == self.Selected and not Instant) then
		return
	end
	if self.Loading then
		return
	end

	local Previous = self.Selected
	self.Selected = Record
	if Previous then
		Previous.Selected = false
		self:_PaintRow(Previous)
	end
	Record.Selected = true
	self:_PaintRow(Record)

	local Incoming = self.Art[self.ArtIndex == 1 and 2 or 1]
	local Outgoing = self.Art[self.ArtIndex]
	self.ArtIndex = self.ArtIndex == 1 and 2 or 1
	Incoming.Image = GameIcon(Record.Data.Icon, 420)
	if Instant then
		Incoming.ImageTransparency = 0.25
		Outgoing.ImageTransparency = 1
	else
		Incoming.ImageTransparency = 1
		Incoming.Position = UDim2.new(1, 16, 0.5, 0)
		Tween(Incoming, Tweens.Slow, { ImageTransparency = 0.25, Position = UDim2.new(1, 0, 0.5, 0) })
		Tween(Outgoing, Tweens.Normal, { ImageTransparency = 1 })
	end

	local Hud = self.Hud
	local Data = Record.Data
	local function Apply()
		Hud.Icon.Image = GameIcon(Data.Icon, 420)
		Hud.Name.Text = Data.Name
		Hud.Meta.Text = Dim("Place ") .. tostring(Data.PlaceId)
		Hud.Status.Text = Data.Status or ""
		Hud.Status.TextColor3 = Data.Status == "Working" and Theme.White or Theme.Muted
		Hud.Updated.Text = Data.Updated or ""
		Hud.Features.Text = tostring(Data.Features or "")
		self:_PaintLoad()
	end

	if Instant then
		Apply()
		return
	end

	local Fading = {
		{ Hud.Icon, "ImageTransparency" },
		{ Hud.Name, "TextTransparency" },
		{ Hud.Meta, "TextTransparency" },
		{ Hud.Status, "TextTransparency" },
		{ Hud.Updated, "TextTransparency" },
		{ Hud.Features, "TextTransparency" },
		{ self.LoadLabel, "TextTransparency" },
	}
	local Last
	for _, Pair in ipairs(Fading) do
		Last = Tween(Pair[1], Tweens.Fast, { [Pair[2]] = 1 })
	end
	Last.Completed:Once(function(State)
		if State ~= Enum.PlaybackState.Completed or self.Destroyed or self.Selected ~= Record then
			return
		end
		Apply()
		Hud.Name.Position = UDim2.fromOffset(66, 14)
		Tween(Hud.Name, Tweens.Normal, { Position = UDim2.fromOffset(60, 14) })
		for _, Pair in ipairs(Fading) do
			Tween(Pair[1], Tweens.Normal, { [Pair[2]] = 0 })
		end
	end)
end

function Loader:_CanLoad()
	local Record = self.Selected
	return Record ~= nil and Record.Data.Status == "Working" and not self.Loading and not self.Locked
end

function Loader:_PaintLoad()
	local Record = self.Selected
	local Available = Record ~= nil and Record.Data.Status == "Working"
	if self.Loading then
		self.LoadLabel.Text = "Loading..."
	elseif Available then
		self.LoadLabel.Text = "Load " .. Record.Data.Name
	else
		self.LoadLabel.Text = "Unavailable"
	end
	self.LoadGradient.Enabled = Available and not self.Loading
	Tween(self.LoadButton, Tweens.Fast, {
		BackgroundColor3 = (Available and not self.Loading) and Theme.White or Theme.Disabled,
	})
	Tween(self.LoadLabel, Tweens.Fast, {
		TextColor3 = (Available and not self.Loading) and Theme.Dark or Grey(120),
	})
	if not self.Loading and self.Lit == 0 then
		self.State.Text = Available and ("Ready" .. Dim("   waiting")) or ("Paused" .. Dim("   game updating"))
	end
end

function Loader:SetProgress(Alpha, Label)
	Alpha = math.clamp(Alpha, 0, 1)
	local Target = math.floor(Alpha * Layout.Segments + 0.5)
	if Target ~= self.Lit then
		local From, To, Step = self.Lit + 1, Target, 1
		if Target < self.Lit then
			From, To, Step = self.Lit, Target + 1, -1
		end
		for Index = From, To, Step do
			Tween(self.Segments[Index], Tweens.Fast, { BackgroundTransparency = Target >= Index and 0 or 0.82 })
		end
		self.Lit = Target
	end
	self.State.Text = Label or (string.format("Loading%s", Dim(string.format("   %d%%", math.floor(Alpha * 100)))))
end

function Loader:Load()
	if not self:_CanLoad() then
		local Record = self.Selected
		if Record and not self.Loading then
			self:Notify({
				Title = Record.Data.Name .. " is unavailable",
				Text = "This game is " .. string.lower(Record.Data.Status or "offline") .. ". Check the changelog for updates.",
				Type = "Warning",
			})
		end
		Tween(self.LoadScale, Tweens.Fast, { Scale = 0.98 }).Completed:Once(function()
			if not self.Destroyed then
				Tween(self.LoadScale, Tweens.Pop, { Scale = 1 })
			end
		end)
		return
	end

	local Record = self.Selected
	self.Loading = true
	self:_PaintLoad()
	self:SetProgress(0)

	local Driver = Instance.new("NumberValue")
	local DriverConnection = Driver.Changed:Connect(function(Value)
		if self.Destroyed then
			return
		end
		self:SetProgress(Value)
	end)
	local Run = Tween(Driver, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), { Value = 1 })

	Run.Completed:Once(function()
		DriverConnection:Disconnect()
		Driver:Destroy()
		if self.Destroyed then
			return
		end

		local Ok, Error = pcall(self._RunGame, self, Record.Data)
		if self.Destroyed then
			return
		end

		self.Loading = false
		if Ok then
			self:SetProgress(1, "Loaded" .. Dim("   running"))
			self:Notify({ Title = "Loaded", Text = Record.Data.Name .. " is running.", Type = "Success" })
		else
			warn("[Umbrella] Load failed:", Error)
			self:SetProgress(0, "Failed" .. Dim("   check console"))
			self:Notify({ Title = "Load failed", Text = tostring(Error):sub(1, 140), Type = "Error", Duration = 6 })
		end
		self:_PaintLoad()

		if Ok and self.Preferences.CloseAfterLoad then
			self.Maid:Give(task.delay(0.6, function()
				if not self.Destroyed then
					self:Hide()
				end
			end))
		end
	end)
end

local PolSecUrls = {
	Sdk = "https://api.polsec.net/sdk",
	Loader = "https://api.polsec.net/loader/%s/%s",
}

local KeyMessages = {
	key_blacklisted = "This key is blacklisted.",
	invalid_key = "That key doesn't exist.",
	invalid_fingerprint = "This key is linked to another device. Reset your HWID in Discord.",
	key_expired = "This key has expired.",
	invalid_script_id = "The loader is misconfigured. Contact support.",
	error = "Couldn't reach the key server. Try again.",
}

local FileApi = {
	Read = readfile,
	Write = writefile,
	Exists = isfile,
	Delete = delfile,
	MakeFolder = makefolder,
	IsFolder = isfolder,
}

local function GlobalEnv()
	return (getgenv and getgenv()) or _G
end

local StartupGrace = 1.5
local LifetimeThreshold = 5 * 365 * 86400

local function FormatExpiry(Expires)
	if not Expires or Expires - os.time() > LifetimeThreshold then
		return "Never", "Lifetime"
	end
	local Left = Expires - os.time()
	if Left <= 0 then
		return "Expired", "Expired"
	end
	local Days = math.floor(Left / 86400)
	if Days >= 1 then
		return string.format("%d day%s", Days, Days == 1 and "" or "s"), "Timed"
	end
	local Hours = math.max(math.floor(Left / 3600), 1)
	return string.format("%d hour%s", Hours, Hours == 1 and "" or "s"), "Timed"
end

function Loader:_ReadSavedKey()
	local Path = self.Config.KeyFile
	if not (Path and FileApi.Read and FileApi.Exists) then
		return nil
	end
	local Ok, Exists = pcall(FileApi.Exists, Path)
	if not Ok or not Exists then
		return nil
	end
	local ReadOk, Key = pcall(FileApi.Read, Path)
	if not ReadOk or type(Key) ~= "string" then
		return nil
	end
	Key = Key:gsub("%s+", "")
	return Key ~= "" and Key or nil
end

function Loader:_StoreKey(Key)
	local Path = self.Config.KeyFile
	if not Path then
		return
	end
	if Key then
		if not FileApi.Write then
			return
		end
		local Folder = Path:match("^(.*)[/\\]")
		if Folder and FileApi.MakeFolder and FileApi.IsFolder then
			local Ok, Exists = pcall(FileApi.IsFolder, Folder)
			if Ok and not Exists then
				pcall(FileApi.MakeFolder, Folder)
			end
		end
		pcall(FileApi.Write, Path, Key)
	elseif FileApi.Delete and FileApi.Exists then
		local Ok, Exists = pcall(FileApi.Exists, Path)
		if Ok and Exists then
			pcall(FileApi.Delete, Path)
		end
	end
end

function Loader:_CheckScript()
	local PolSec = self.Config.PolSec
	if PolSec.CheckScript then
		return PolSec.CheckScript
	end
	for _, Record in ipairs(self.GameOrder) do
		if Record.Data.Script then
			return Record.Data.Script
		end
	end
	return nil
end

function Loader:_CheckKey(Key)
	if not self.Sdk then
		local Ok, Sdk = pcall(function()
			return loadstring(game:HttpGet(PolSecUrls.Sdk, true))()
		end)
		if not Ok or type(Sdk) ~= "table" then
			return { status = "error" }
		end
		self.Sdk = Sdk
	end
	local ScriptId = self:_CheckScript()
	if not ScriptId then
		return { status = "invalid_script_id" }
	end
	self.Sdk.script_id = ScriptId
	local Ok, Result = pcall(self.Sdk.check_key, Key)
	if not Ok or type(Result) ~= "table" then
		return { status = "error" }
	end
	return Result
end

function Loader:_PaintKey()
	local Key = self.Key or ""
	self.KeyLabel.Text = self.KeyRevealed and Key or MaskKey(Key)
	self.RevealButton.Text = self.KeyRevealed and "Hide" or "Reveal"
end

function Loader:_ApplyLicense(Key, User)
	self.Key = Key
	self.Config.License = Key
	self:_PaintKey()

	local ExpiresText, Plan = FormatExpiry(User.key_expires)
	local Stats = self.AccountStats
	Stats.Plan.Text = Plan
	Stats.Expires.Text = ExpiresText
	Stats.Executions.Text = tostring(User.executions or 0)
	self.PlanLabel.Text = Plan
	if Plan == "Lifetime" then
		self.FooterLeft.Text = Dim("Key  ") .. "lifetime"
	else
		self.FooterLeft.Text = Dim("Key  ") .. "expires in " .. ExpiresText
	end
end

function Loader:_RunGame(Data)
	local PolSec = self.Config.PolSec
	if PolSec and Data.Script then
		GlobalEnv().script_key = self.Key
		local Source = game:HttpGet(string.format(PolSecUrls.Loader, PolSec.Project, Data.Script), true)
		local Chunk, CompileError = loadstring(Source)
		if not Chunk then
			error(CompileError or "The script failed to compile.", 0)
		end

		local Finished, RunError = false, nil
		task.spawn(function()
			local Ok, Error = pcall(Chunk)
			Finished = true
			if not Ok then
				RunError = Error
			end
		end)
		local Deadline = os.clock() + StartupGrace
		while not Finished and os.clock() < Deadline do
			task.wait()
		end
		if RunError then
			error(RunError, 0)
		end
	end
	if self.Config.OnLoad then
		self.Config.OnLoad(Data)
	end
end

function Loader:_BuildKeyPage(Animate)
	local Config = self.Config
	local Ui = {}
	self.KeyUi = Ui

	local Page = Create("CanvasGroup", {
		Name = "KeyPage",
		Parent = self.Window,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Back,
		ZIndex = 4,
	}, { Corner(7) })
	Ui.Page = Page

	Create("TextButton", {
		Name = "Blocker",
		Parent = Page,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 0,
	})

	local Column = Create("Frame", {
		Name = "Column",
		Parent = Page,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -10),
		Size = UDim2.fromOffset(300, 184),
		BackgroundTransparency = 1,
	})

	local Mark = Create("Frame", {
		Name = "Mark",
		Parent = Column,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 10, nil, Enum.VerticalAlignment.Center) })
	Create("ImageLabel", {
		Name = "Logo",
		Parent = Mark,
		LayoutOrder = 1,
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
	})
	Text({
		Name = "Title",
		Parent = Mark,
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		Text = Config.Title,
		TextSize = 15,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
	})
	Text({
		Name = "Sub",
		Parent = Column,
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Enter your license key to continue",
		TextSize = 10,
		TextColor3 = Theme.Sub,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	Caption({ Parent = Column, Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 0, 12), Text = "LICENSE KEY" })
	local Box = Create("Frame", {
		Name = "Box",
		Parent = Column,
		Position = UDim2.fromOffset(0, 82),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Theme.Inset,
	}, { Corner(5) })
	local BoxStroke = Stroke(Theme.Stroke)
	BoxStroke.Parent = Box
	local Input = Create("TextBox", {
		Name = "Input",
		Parent = Box,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		BackgroundTransparency = 1,
		ClearTextOnFocus = false,
		FontFace = Fonts.Bold,
		PlaceholderText = "Paste your key",
		PlaceholderColor3 = Grey(68),
		Text = "",
		TextColor3 = Theme.Text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Ui.Box = Box
	Ui.Input = Input

	Ui.Status = Text({
		Name = "Status",
		Parent = Column,
		Position = UDim2.fromOffset(0, 122),
		Size = UDim2.new(1, 0, 0, 14),
		TextSize = 10,
		TextColor3 = Theme.Sub,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local Button = Create("TextButton", {
		Name = "Continue",
		Parent = Column,
		Position = UDim2.fromOffset(0, 148),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = Theme.White,
		AutoButtonColor = false,
		Text = "",
	}, { Corner(5) })
	local Gradient = Create("UIGradient", {
		Parent = Button,
		Rotation = 90,
		Color = ColorSequence.new(Theme.White, Grey(218)),
	})
	local ButtonScale = Create("UIScale", { Parent = Button })
	Ui.Label = Text({
		Name = "Label",
		Parent = Button,
		Size = UDim2.fromScale(1, 1),
		Text = "Continue",
		TextSize = 12,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.Dark,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	local GetKey = Create("TextButton", {
		Name = "GetKey",
		Parent = Page,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -20),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 16),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		RichText = true,
		Text = Dim("Don't have a key?   ") .. "Get one in Discord",
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextColor3 = Grey(220),
	})

	self:_BuildActionButton(Page, "Unload", Vector2.new(1, 0), UDim2.new(1, -18, 0, 18), function()
		self:Unload()
	end)

	self:_Connect(Input.Focused, function()
		Tween(BoxStroke, Tweens.Fast, { Color = Grey(70) })
	end)
	self:_Connect(Input.FocusLost, function(EnterPressed)
		Tween(BoxStroke, Tweens.Fast, { Color = Theme.Stroke })
		if EnterPressed then
			self:_SubmitKey(Input.Text)
		end
	end)
	self:_Connect(Button.MouseEnter, function()
		Tween(Gradient, Tweens.Fast, { Offset = Vector2.new(0, -0.25) })
	end)
	self:_Connect(Button.MouseLeave, function()
		Tween(Gradient, Tweens.Fast, { Offset = Vector2.zero })
		Tween(ButtonScale, Tweens.Fast, { Scale = 1 })
	end)
	self:_Connect(Button.MouseButton1Down, function()
		Tween(ButtonScale, Tweens.Fast, { Scale = 0.98 })
	end)
	self:_Connect(Button.MouseButton1Up, function()
		Tween(ButtonScale, Tweens.Pop, { Scale = 1 })
	end)
	self:_Connect(Button.Activated, function()
		self:_SubmitKey(Input.Text)
	end)
	self:_Connect(GetKey.MouseEnter, function()
		Tween(GetKey, Tweens.Fast, { TextColor3 = Theme.White })
	end)
	self:_Connect(GetKey.MouseLeave, function()
		Tween(GetKey, Tweens.Fast, { TextColor3 = Grey(220) })
	end)
	self:_Connect(GetKey.Activated, function()
		local Link = Config.Invite:find("^https?://") and Config.Invite or ("https://" .. Config.Invite)
		self:_Copy(Link, GetKey, GetKey.Text)
	end)

	if Animate then
		Page.GroupTransparency = 1
		Tween(Page, Tweens.Slow, { GroupTransparency = 0 })
	end
end

function Loader:_SetKeyStatus(Message, IsError)
	local Status = self.KeyUi and self.KeyUi.Status
	if not Status then
		return
	end
	Status.Text = Message
	Status.TextColor3 = IsError and Grey(220) or Theme.Sub
end

function Loader:_ShakeKeyBox()
	local Box = self.KeyUi and self.KeyUi.Box
	if not Box then
		return
	end
	task.spawn(function()
		for _, Offset in ipairs({ 6, -5, 4, -2, 0 }) do
			if self.Destroyed then
				return
			end
			Tween(Box, TweenInfo.new(0.05, Enum.EasingStyle.Sine), { Position = UDim2.fromOffset(Offset, 82) })
			task.wait(0.05)
		end
	end)
end

function Loader:_SubmitKey(Key, Silent)
	local Ui = self.KeyUi
	if self.Checking or not self.Locked or not Ui then
		return
	end
	Key = (Key or ""):gsub("%s+", "")
	if Key == "" then
		self:_SetKeyStatus("Paste your key first.", true)
		self:_ShakeKeyBox()
		return
	end

	self.Checking = true
	Ui.Input.TextEditable = false
	Ui.Label.Text = "Checking..."
	self:_SetKeyStatus(Silent and "Checking your saved key..." or "Checking key...", false)

	task.spawn(function()
		local Result = self:_CheckKey(Key)
		self.Checking = false
		if self.Destroyed or self.KeyUi ~= Ui then
			return
		end
		Ui.Input.TextEditable = true
		Ui.Label.Text = "Continue"

		if Result.status == "key_valid" then
			self:_ApplyLicense(Key, type(Result.user) == "table" and Result.user or {})
			if self.Preferences.RememberKey then
				self:_StoreKey(Key)
			end
			self:_Unlock()
			self:Notify({ Title = "Key accepted", Text = "Pick a game and press Load.", Type = "Success" })
			return
		end

		local Message = KeyMessages[Result.status] or KeyMessages.error
		local User = Result.user
		if Result.status == "key_blacklisted" and type(User) == "table" and User.blacklist_reason then
			Message = Message .. " " .. tostring(User.blacklist_reason)
		end
		if Silent and Result.status ~= "error" then
			self:_StoreKey(nil)
		end
		self:_SetKeyStatus(Message, true)
		if not Silent then
			self:_ShakeKeyBox()
		end
	end)
end

function Loader:_ResumeSavedKey()
	local Preset = self.Config.PolSec.Key or GlobalEnv().script_key
	if type(Preset) ~= "string" or Preset:gsub("%s+", "") == "" then
		Preset = nil
	end
	local Saved = Preset or self:_ReadSavedKey()
	if Saved then
		self.KeyUi.Input.Text = Saved
		self:_SubmitKey(Saved, true)
	end
end

function Loader:_Unlock()
	local Ui = self.KeyUi
	self.Locked = false
	self.KeyUi = nil
	self:_PaintLoad()
	if Ui then
		Tween(Ui.Page, Tweens.Slow, { GroupTransparency = 1 }).Completed:Once(function()
			Ui.Page:Destroy()
		end)
	end
	self:_TryAutoLoad()
end

function Loader:_PlayIntro()
	local Splash = Create("CanvasGroup", {
		Name = "Splash",
		Parent = self.Window,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Back,
		GroupTransparency = 1,
		ZIndex = 5,
	}, { Corner(7) })

	local Blocker = Create("TextButton", {
		Name = "Blocker",
		Parent = Splash,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
	})

	local Mark = Create("Frame", {
		Name = "Mark",
		Parent = Splash,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -6),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 10, nil, Enum.VerticalAlignment.Center) })
	local Logo = Create("ImageLabel", {
		Name = "Logo",
		Parent = Mark,
		LayoutOrder = 1,
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
		ImageTransparency = 1,
	})
	local Title = Text({
		Name = "Title",
		Parent = Mark,
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		Text = self.Config.Title,
		TextSize = 15,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
		TextTransparency = 1,
	})

	local Track = Create("Frame", {
		Name = "Track",
		Parent = Splash,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, 18),
		Size = UDim2.fromOffset(120, 1),
		BackgroundColor3 = Grey(32),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	})
	local Fill = Create("Frame", {
		Name = "Fill",
		Parent = Track,
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.White,
		BorderSizePixel = 0,
	})

	local Skip = false
	local Connection = Blocker.Activated:Connect(function()
		Skip = true
	end)
	self.Maid:Give(Connection)

	local function Hold(Seconds)
		local Ends = os.clock() + Seconds
		while not Skip and os.clock() < Ends do
			task.wait()
		end
	end

	self:Show()
	Tween(Splash, Tweens.Normal, { GroupTransparency = 0 })

	self.Maid:Give(task.spawn(function()
		Hold(0.15)
		Tween(Logo, Tweens.Slow, { ImageTransparency = 0 })
		Tween(Title, Tweens.Slow, { TextTransparency = 0 })
		Tween(Mark, Tweens.Slow, { Position = UDim2.new(0.5, 0, 0.5, -10) })
		Tween(Track, Tweens.Slow, { BackgroundTransparency = 0 })
		Hold(0.2)

		local Duration = math.max(tonumber(self.Config.IntroDuration) or 1.2, 0.2)
		local Progress = Tween(Fill, TweenInfo.new(Duration, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
			Size = UDim2.fromScale(1, 1),
		})
		Hold(Duration)
		Progress:Cancel()
		Fill.Size = UDim2.fromScale(1, 1)
		Hold(0.15)

		Connection:Disconnect()
		Tween(Mark, Tweens.Normal, { Position = UDim2.new(0.5, 0, 0.5, -14) })
		Tween(Splash, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 1 })
		task.wait(0.35)
		Splash:Destroy()
	end))
end

function Loader:GetPreference(Id)
	return self.Preferences[Id]
end

local Notify = {
	Width = 280,
	Limit = 5,
	Gap = 8,
	TextSize = 10,
	Tags = {
		Info = { "INFO", Grey(105) },
		Success = { "DONE", Grey(235) },
		Warning = { "WARN", Grey(150) },
		Error = { "ERROR", Grey(235) },
	},
}

function Loader:_BuildNotifications()
	local Gui = Create("ScreenGui", {
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 103,
	})
	self.NotifyGui = self.Maid:Give(Gui)
	self.NotifyHolder = Create("Frame", {
		Name = "Holder",
		Parent = Gui,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.new(0, Notify.Width, 1, -40),
		BackgroundTransparency = 1,
	}, { List(nil, 0, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom) })
	self.Toasts = {}
	self.ToastCount = 0
	Mount(Gui)
end

function Loader:Notify(Options)
	if self.Destroyed then
		return
	end
	if type(Options) == "string" then
		Options = { Text = Options }
	end

	local Title = tostring(Options.Title or self.Config.Title)
	local Body = tostring(Options.Text or "")
	local Tag = Notify.Tags[Options.Type] or Notify.Tags.Info
	local Duration = math.max(tonumber(Options.Duration) or 4, 0.5)

	while #self.Toasts >= Notify.Limit do
		self.Toasts[1]:Dismiss()
	end

	local TextWidth = Notify.Width - 28
	local BodyHeight = 0
	if Body ~= "" then
		BodyHeight = TextService:GetTextSize(Body, Notify.TextSize, Enum.Font.GothamMedium, Vector2.new(TextWidth, 1000)).Y
	end
	local CardHeight = BodyHeight > 0 and (32 + BodyHeight + 14) or 40
	local SlotHeight = CardHeight + Notify.Gap

	self.ToastCount += 1
	local Slot = Create("Frame", {
		Name = "Toast",
		Parent = self.NotifyHolder,
		LayoutOrder = self.ToastCount,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
	})
	local Card = Create("CanvasGroup", {
		Name = "Card",
		Parent = Slot,
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, 0, 0, CardHeight),
		BackgroundColor3 = Theme.Back,
		GroupTransparency = 1,
	}, { Corner(6) })
	Create("Frame", {
		Name = "Edge",
		Parent = Card,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1,
	}, {
		Corner(5),
		Create("UIStroke", {
			Color = Theme.White,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, {
			Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Grey(52), Grey(26)) }),
		}),
	})

	Text({
		Name = "Title",
		Parent = Card,
		Position = UDim2.fromOffset(14, 12),
		Size = UDim2.new(1, -80, 0, 14),
		Text = Title,
		FontFace = Fonts.Bold,
		TextColor3 = Theme.White,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Caption({
		Name = "Tag",
		Parent = Card,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 12),
		Size = UDim2.fromOffset(60, 14),
		Text = Tag[1],
		TextColor3 = Tag[2],
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	if BodyHeight > 0 then
		Text({
			Name = "Body",
			Parent = Card,
			Position = UDim2.fromOffset(14, 32),
			Size = UDim2.new(1, -28, 0, BodyHeight),
			Text = Body,
			TextSize = Notify.TextSize,
			TextColor3 = Grey(165),
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
		})
	end

	local Track = Create("Frame", {
		Name = "Track",
		Parent = Card,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = Grey(26),
		BorderSizePixel = 0,
	})
	local Bar = Create("Frame", {
		Name = "Bar",
		Parent = Track,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.White,
		BorderSizePixel = 0,
	})
	local Hitbox = Create("TextButton", {
		Name = "Hitbox",
		Parent = Card,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
	})

	local Timer = TweenService:Create(Bar, TweenInfo.new(Duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
	local Connections = {}
	local Closed = false
	local Toast = {}

	function Toast:Dismiss()
		if Closed then
			return
		end
		Closed = true
		local List = Toast.Owner.Toasts
		local Index = table.find(List, Toast)
		if Index then
			table.remove(List, Index)
		end
		for _, Connection in ipairs(Connections) do
			Connection:Disconnect()
		end
		table.clear(Connections)
		Timer:Cancel()
		if Toast.Owner.Destroyed or not Slot.Parent then
			Slot:Destroy()
			return
		end
		Tween(Card, Tweens.Close, { Position = UDim2.fromOffset(40, 0), GroupTransparency = 1 })
		Tween(Slot, Tweens.Normal, { Size = UDim2.new(1, 0, 0, 0) }).Completed:Once(function()
			Slot:Destroy()
		end)
	end
	Toast.Owner = self

	Connections[1] = Timer.Completed:Connect(function(State)
		if State == Enum.PlaybackState.Completed then
			Toast:Dismiss()
		end
	end)
	Connections[2] = Hitbox.MouseEnter:Connect(function()
		Timer:Pause()
	end)
	Connections[3] = Hitbox.MouseLeave:Connect(function()
		if not Closed then
			Timer:Play()
		end
	end)
	Connections[4] = Hitbox.Activated:Connect(function()
		Toast:Dismiss()
	end)

	self.Toasts[#self.Toasts + 1] = Toast
	Tween(Slot, Tweens.Normal, { Size = UDim2.new(1, 0, 0, SlotHeight) })
	Tween(Card, Tweens.Slow, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 })
	Timer:Play()
	return Toast
end

function Loader:Show()
	if self.Destroyed or self.Visible or self.Unloading then
		return
	end
	self.Visible = true
	self.Gui.Enabled = true
	self:_MoveUnderline(true)

	Tween(self.Scale, Tweens.Slow, { Scale = 1 })
	Tween(self.Main, Tweens.Normal, { GroupTransparency = 0 })
	Tween(self.BorderStroke, Tweens.Normal, { Transparency = 0 })
	Tween(self.Shadow, Tweens.Slow, { ImageTransparency = 0.15 })

	self:_TryAutoLoad()
end

function Loader:_TryAutoLoad()
	local Target = self.AutoLoadTarget
	if not Target or self.Locked or not self.Preferences.AutoLoad then
		return
	end
	self.AutoLoadTarget = nil
	self.Maid:Give(task.delay(0.5, function()
		if not self.Destroyed and self.Selected == Target then
			self:Load()
		end
	end))
end

function Loader:Hide()
	if self.Destroyed or not self.Visible then
		return
	end
	self.Visible = false
	self.Drag.Active = false
	self.Outline.Visible = false

	Tween(self.Scale, Tweens.Close, { Scale = 0.96 })
	Tween(self.BorderStroke, Tweens.Close, { Transparency = 1 })
	Tween(self.Shadow, Tweens.Close, { ImageTransparency = 1 })
	Tween(self.Main, Tweens.Close, { GroupTransparency = 1 }).Completed:Once(function(State)
		if State == Enum.PlaybackState.Completed and not self.Visible and not self.Destroyed then
			self.Gui.Enabled = false
		end
	end)
end

function Loader:_BuildActionButton(Parent, Label, AnchorPoint, Position, Callback)
	local Button = Create("TextButton", {
		Name = Label,
		Parent = Parent,
		AnchorPoint = AnchorPoint,
		Position = Position,
		Size = UDim2.fromOffset(84, 26),
		BackgroundColor3 = Theme.Inset,
		AutoButtonColor = false,
		Text = Label,
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextColor3 = Grey(200),
		ZIndex = 3,
	}, { Corner(5) })
	local ButtonStroke = Stroke(Grey(40))
	ButtonStroke.Parent = Button

	self:_Connect(Button.MouseEnter, function()
		Tween(Button, Tweens.Fast, { TextColor3 = Theme.White, BackgroundColor3 = Grey(20) })
		Tween(ButtonStroke, Tweens.Fast, { Color = Grey(70) })
	end)
	self:_Connect(Button.MouseLeave, function()
		Tween(Button, Tweens.Fast, { TextColor3 = Grey(200), BackgroundColor3 = Theme.Inset })
		Tween(ButtonStroke, Tweens.Fast, { Color = Grey(40) })
	end)
	self:_Connect(Button.Activated, Callback)
	return Button
end

function Loader:Unload()
	if self.Destroyed or self.Unloading then
		return
	end
	self.Unloading = true
	self:Notify({ Title = "Unloaded", Text = "Umbrella was closed. Run the script again to reopen it.", Duration = 3 })

	local Notices = self.Maid:Take(self.NotifyGui)
	task.delay(3.6, function()
		Notices:Destroy()
	end)

	if not self.Visible then
		self:Destroy()
		return
	end
	self:Hide()
	task.delay(Tweens.Close.Time + 0.05, function()
		self:Destroy()
	end)
end

function Loader:UnloadKey()
	if self.Destroyed or self.Unloading or self.Locked or not self.Config.PolSec then
		return
	end
	if self.Loading then
		self:Notify({ Title = "Please wait", Text = "A game is still loading.", Type = "Warning" })
		return
	end

	local Env = GlobalEnv()
	if Env.script_key == self.Key then
		Env.script_key = nil
	end
	self:_StoreKey(nil)
	self.Key = nil
	self.KeyRevealed = false
	self:_PaintKey()

	self.Locked = true
	self:SetProgress(0, "")
	self:_PaintLoad()
	self:_BuildKeyPage(true)
	self:SelectTab("Games", true)
	self:Notify({ Title = "Key unloaded", Text = "Your key was removed from this device. Enter a key to continue.", Type = "Warning" })
end

function Loader:Toggle()
	if self.Visible then
		self:Hide()
	else
		self:Show()
	end
end

function Loader:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	self.Visible = false
	if not self.Unloading then
		for _, Toast in ipairs(table.clone(self.Toasts)) do
			Toast:Dismiss()
		end
	end
	table.clear(self.Toasts)
	for _, Pending in next, self.Flashes do
		pcall(task.cancel, Pending)
	end
	table.clear(self.Flashes)
	self.Maid:Clean()
	table.clear(self.GameRows)
	table.clear(self.GameOrder)
	table.clear(self.Entries)
	table.clear(self.Pages)
	table.clear(self.Tabs)
	if rawget(_G, "UmbrellaLoader") == self then
		_G.UmbrellaLoader = nil
	end
end

return Loader
