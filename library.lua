local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

local FontFamilies = {
	Gotham = "rbxasset://fonts/families/GothamSSm.json",
	Inter = "rbxasset://fonts/families/Inter.json",
	Montserrat = "rbxasset://fonts/families/Montserrat.json",
	Roboto = "rbxasset://fonts/families/Roboto.json",
	Builder = "rbxasset://fonts/families/BuilderSans.json",
}
local FontOrder = { "Gotham", "Inter", "Montserrat", "Roboto", "Builder" }

local Fonts = {
	Family = FontFamilies.Gotham,
	Regular = Font.new(FontFamilies.Gotham, Enum.FontWeight.Regular),
	Medium = Font.new(FontFamilies.Gotham, Enum.FontWeight.Medium),
	Bold = Font.new(FontFamilies.Gotham, Enum.FontWeight.Bold),
}

local function SetFontFamily(Family)
	Fonts.Family = Family
	Fonts.Regular = Font.new(Family, Enum.FontWeight.Regular)
	Fonts.Medium = Font.new(Family, Enum.FontWeight.Medium)
	Fonts.Bold = Font.new(Family, Enum.FontWeight.Bold)
end

local Assets = {
	Logo = "rbxassetid://94183500055776",
	Shadow = "rbxassetid://86309156142449",
	Search = "rbxassetid://107141800326237",
	Check = "rbxassetid://70784285492302",
	Chevron = "rbxassetid://118661329651655",
	Settings = "rbxassetid://86640974564993",
	Click = "rbxassetid://15675059323",
	Notify = "rbxassetid://17208361335",
}

local ShadowSlice = Rect.new(110, 110, 146, 146)

local function Grey(Value)
	return Color3.fromRGB(Value, Value, Value)
end

local Presets = {
	Default = {
		Accent = Grey(255), Background = Grey(16), Main = Grey(22), Outline = Grey(46), Font = Grey(236),
		Subtext = Grey(130), Inline = Grey(13), Hover = Grey(30), Divider = Grey(34), Shadow = Grey(0),
	},
	Midnight = {
		Accent = Grey(235), Background = Grey(8), Main = Grey(13), Outline = Grey(34), Font = Grey(228),
		Subtext = Grey(118), Inline = Grey(6), Hover = Grey(22), Divider = Grey(26), Shadow = Grey(0),
	},
	Graphite = {
		Accent = Grey(220), Background = Grey(28), Main = Grey(35), Outline = Grey(60), Font = Grey(232),
		Subtext = Grey(140), Inline = Grey(22), Hover = Grey(44), Divider = Grey(48), Shadow = Grey(0),
	},
	Paper = {
		Accent = Grey(24), Background = Grey(238), Main = Grey(248), Outline = Grey(206), Font = Grey(28),
		Subtext = Grey(110), Inline = Grey(232), Hover = Grey(226), Divider = Grey(220), Shadow = Grey(120),
	},
}
local PresetOrder = { "Default", "Midnight", "Graphite", "Paper" }
local Slots = { "Accent", "Background", "Main", "Outline", "Font", "Subtext", "Inline", "Hover", "Divider", "Shadow" }

local function Lift(Color, Amount)
	return Color3.fromRGB(
		math.clamp(math.floor(Color.R * 255 + 0.5) + Amount, 0, 255),
		math.clamp(math.floor(Color.G * 255 + 0.5) + Amount, 0, 255),
		math.clamp(math.floor(Color.B * 255 + 0.5) + Amount, 0, 255)
	)
end

local function Luma(Color)
	return Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114
end

local function Contrast(Color, Theme)
	if Luma(Color) > 0.5 then
		return Luma(Theme.Inline) < 0.5 and Theme.Inline or Grey(13)
	end
	return Luma(Theme.Font) > 0.5 and Theme.Font or Grey(240)
end

local function Emphasis(Theme)
	if Luma(Theme.Font) >= Luma(Theme.Background) then
		return Theme.Font:Lerp(Grey(255), 0.8)
	end
	return Theme.Font:Lerp(Grey(0), 0.8)
end

local function Faint(Theme, Amount)
	return Theme.Subtext:Lerp(Theme.Background, Amount)
end

local function Sequence(Top, Bottom)
	return ColorSequence.new(Top, Bottom)
end

local function ToHex(Color)
	return string.format("#%02X%02X%02X", math.floor(Color.R * 255 + 0.5), math.floor(Color.G * 255 + 0.5), math.floor(Color.B * 255 + 0.5))
end

local function FromHex(Text)
	local Hex = tostring(Text):gsub("#", ""):gsub("%s", "")
	if #Hex == 3 then
		Hex = Hex:sub(1, 1):rep(2) .. Hex:sub(2, 2):rep(2) .. Hex:sub(3, 3):rep(2)
	end
	if #Hex ~= 6 or Hex:find("[^%x]") then
		return nil
	end
	return Color3.fromRGB(tonumber(Hex:sub(1, 2), 16), tonumber(Hex:sub(3, 4), 16), tonumber(Hex:sub(5, 6), 16))
end

local function Dim(Text, Hex)
	return string.format('<font color="%s">%s</font>', Hex or "#6E6E6E", Text)
end

local KeyNames = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backspace = "Back", CapsLock = "Caps",
	PageUp = "PgUp", PageDown = "PgDn", Insert = "Ins", Delete = "Del", Escape = "Esc",
	MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3",
	One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
}

local function KeyName(Key)
	if not Key then
		return "None"
	end
	return KeyNames[Key.Name] or Key.Name
end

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
			pcall(Task.Destroy, Task)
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

local Motion = { Enabled = true, Speed = 0.25, Easing = "Quad", Direction = "Out", Style = "Scale" }

local function MotionInfo(Multiplier, Style, Direction)
	return TweenInfo.new(
		Motion.Enabled and Motion.Speed * (Multiplier or 1) or 0,
		Enum.EasingStyle[Style or Motion.Easing] or Enum.EasingStyle.Quad,
		Enum.EasingDirection[Direction or Motion.Direction] or Enum.EasingDirection.Out
	)
end

local function Tween(Object, Info, Goals)
	if type(Info) == "number" then
		Info = MotionInfo(Info)
	end
	local Created = TweenService:Create(Object, Info, Goals)
	Created:Play()
	return Created
end

local Rounding = { Value = 5 }

local function Corner(Radius, Fixed)
	local Object = Create("UICorner", { CornerRadius = UDim.new(0, Fixed and Radius or math.max(Rounding.Value + Radius - 5, 0)) })
	if not Fixed then
		Object:SetAttribute("UmbRound", Radius - 5)
	end
	return Object
end

local function Pill()
	return Create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function Stroke(Color, Thickness)
	return Create("UIStroke", {
		Color = Color or Grey(36),
		Thickness = Thickness or 1,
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

local function Text(Props, Children)
	local Base = {
		BackgroundTransparency = 1,
		FontFace = Fonts.Medium,
		TextColor3 = Grey(236),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}
	for Key, Value in next, Props do
		Base[Key] = Value
	end
	local Class = Base.Class or "TextLabel"
	Base.Class = nil
	return Create(Class, Base, Children)
end

local function Button(Props, Children)
	Props.Class = "TextButton"
	Props.AutoButtonColor = false
	if Props.Text == nil then
		Props.Text = ""
	end
	if Props.TextXAlignment == nil then
		Props.TextXAlignment = Enum.TextXAlignment.Center
	end
	return Text(Props, Children)
end

local function Line(Props)
	Props.BorderSizePixel = 0
	Props.Size = Props.Size or UDim2.new(1, 0, 0, 1)
	return Create("Frame", Props)
end

local function Shadow(Parent, Grow, Offset, Transparency, ZIndex)
	return Create("ImageLabel", {
		Name = "Shadow",
		Parent = Parent,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, Offset or 6),
		Size = UDim2.new(1, Grow, 1, Grow),
		BackgroundTransparency = 1,
		ZIndex = ZIndex or 0,
		Image = Assets.Shadow,
		ImageColor3 = Grey(0),
		ImageTransparency = Transparency or 0.5,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = ShadowSlice,
	})
end

local function TextHeight(Content, Size, Width)
	local Ok, Bounds = pcall(TextService.GetTextSize, TextService, Content, Size, Enum.Font.GothamMedium, Vector2.new(Width, 10000))
	return Ok and Bounds.Y or Size
end

local InvisibleCharacters = { 0x200B, 0x200C, 0x200D, 0x2060, 0xFEFF }

local function HiddenName()
	local Parts = table.create(16)
	for Index = 1, 16 do
		Parts[Index] = utf8.char(InvisibleCharacters[math.random(#InvisibleCharacters)])
	end
	return table.concat(Parts)
end

local function Mount(Gui)
	Gui.Name = HiddenName()
	local Protect = (syn and syn.protect_gui) or protect_gui or protectgui
	if Protect then
		pcall(Protect, Gui)
	end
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

local function GlobalEnv()
	return (getgenv and getgenv()) or _G
end

local SetClipboard = setclipboard or toclipboard or (Clipboard and Clipboard.set)

local Files = {
	Read = readfile,
	Write = writefile,
	Exists = isfile,
	Delete = delfile,
	List = listfiles,
	MakeFolder = makefolder,
	IsFolder = isfolder,
}

local function EnsureFolder(Path)
	if not (Files.MakeFolder and Files.IsFolder) then
		return
	end
	local Built = ""
	for Part in Path:gmatch("[^/\\]+") do
		Built = Built == "" and Part or (Built .. "/" .. Part)
		local Ok, Exists = pcall(Files.IsFolder, Built)
		if Ok and not Exists then
			pcall(Files.MakeFolder, Built)
		end
	end
end

local function ReadJson(Path)
	if not (Files.Read and Files.Exists) then
		return nil
	end
	local Ok, Exists = pcall(Files.Exists, Path)
	if not Ok or not Exists then
		return nil
	end
	local ReadOk, Source = pcall(Files.Read, Path)
	if not ReadOk then
		return nil
	end
	local DecodeOk, Data = pcall(HttpService.JSONDecode, HttpService, Source)
	return DecodeOk and Data or nil
end

local function WriteJson(Path, Data)
	if not Files.Write then
		return false
	end
	local Folder = Path:match("^(.*)[/\\]")
	if Folder then
		EnsureFolder(Folder)
	end
	local Ok, Source = pcall(HttpService.JSONEncode, HttpService, Data)
	return Ok and pcall(Files.Write, Path, Source) or false
end

local function Encode(Value)
	local Kind = typeof(Value)
	if Kind == "Color3" then
		return { __Color = ToHex(Value) }
	elseif Kind == "EnumItem" then
		return { __Enum = tostring(Value.EnumType), Name = Value.Name }
	elseif Kind == "table" then
		local Out = {}
		for Key, Item in next, Value do
			Out[Key] = Encode(Item)
		end
		return Out
	end
	return Value
end

local function Decode(Value)
	if type(Value) ~= "table" then
		return Value
	end
	if Value.__Color then
		return FromHex(Value.__Color)
	elseif Value.__Enum then
		local Ok, Item = pcall(function()
			return Enum[Value.__Enum][Value.Name]
		end)
		return Ok and Item or nil
	end
	local Out = {}
	for Key, Item in next, Value do
		Out[Key] = Decode(Item)
	end
	return Out
end

local PointerTypes = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
}

local MoveTypes = {
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.Touch] = true,
}

local GuiService = game:GetService("GuiService")

local function Viewport()
	local Camera = workspace.CurrentCamera
	local Size = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
	local TopLeft, BottomRight = GuiService:GetGuiInset()
	return Size - TopLeft - BottomRight
end

local function Inside(Object, Point)
	if not Object or not Object.Parent then
		return false
	end
	local Pos, Size = Object.AbsolutePosition, Object.AbsoluteSize
	return Point.X >= Pos.X and Point.X <= Pos.X + Size.X and Point.Y >= Pos.Y and Point.Y <= Pos.Y + Size.Y
end

local function MousePoint()
	return UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
end

local function InputPoint(Input)
	return Vector2.new(Input.Position.X, Input.Position.Y)
end

local function ScaleOf(Object)
	local Scale = 1
	local Ancestor = Object.Parent
	while Ancestor and not Ancestor:IsA("LayerCollector") do
		local Scaler = Ancestor:FindFirstChildOfClass("UIScale")
		if Scaler then
			Scale *= Scaler.Scale
		end
		Ancestor = Ancestor.Parent
	end
	return Scale
end

local DragOutline = {}
DragOutline.__index = DragOutline

function DragOutline.new(Parent)
	local self = setmetatable({}, DragOutline)

	local Frame = Create("Frame", {
		Name = "DragOutline",
		Parent = Parent,
		BackgroundColor3 = Grey(255),
		BackgroundTransparency = 0.97,
		Visible = false,
		ZIndex = 50,
	}, { Corner(6, true), Create("UIStroke", { Color = Grey(255), Transparency = 0.75, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })

	local Length, Thickness = 18, 2
	for _, Anchor in ipairs({ Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(1, 1) }) do
		local Holder = Create("Frame", {
			Name = "Bracket",
			Parent = Frame,
			AnchorPoint = Anchor,
			Position = UDim2.fromScale(Anchor.X, Anchor.Y),
			Size = UDim2.fromOffset(Length, Length),
			BackgroundTransparency = 1,
			ZIndex = 51,
		})
		for _, Size in ipairs({ UDim2.fromOffset(Length, Thickness), UDim2.fromOffset(Thickness, Length) }) do
			Line({
				Parent = Holder,
				AnchorPoint = Anchor,
				Position = UDim2.fromScale(Anchor.X, Anchor.Y),
				Size = Size,
				BackgroundColor3 = Grey(255),
				ZIndex = 51,
			})
		end
	end

	local Center = Create("Frame", {
		Name = "Center",
		Parent = Frame,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(160, 34),
		BackgroundTransparency = 1,
		ZIndex = 51,
	})
	Create("ImageLabel", {
		Name = "Logo",
		Parent = Center,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
		ImageTransparency = 0.3,
		ZIndex = 51,
	})
	self.Hint = Text({
		Name = "Hint",
		Parent = Center,
		Position = UDim2.fromOffset(0, 20),
		Size = UDim2.new(1, 0, 0, 14),
		Text = "Release to move",
		TextSize = 10,
		TextColor3 = Grey(170),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 51,
	})

	self.Coords = Text({
		Name = "Position",
		Parent = Frame,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 0, -6),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 18),
		BackgroundColor3 = Grey(13),
		BackgroundTransparency = 0,
		RichText = true,
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextColor3 = Grey(240),
		ZIndex = 52,
	}, { Corner(4, true), Stroke(Grey(40)), Padding(0, 0, 7, 7) })

	self.Frame = Frame
	self.Active = false
	return self
end

function DragOutline:_Place(Point)
	self.Corner = Point
	self.Frame.Position = UDim2.fromOffset(Point.X, Point.Y)
	self.Coords.Text = string.format("%s %d   %s %d", Dim("X"), math.floor(Point.X), Dim("Y"), math.floor(Point.Y))
end

function DragOutline:Begin(Window, Point, Limits)
	self.Active = true
	self.Window = Window
	self.Start = Point
	self.Origin = Window.AbsolutePosition
	self.Size = Window.AbsoluteSize
	self.Limits = Limits
	self.Mode = Limits and "Resize" or "Move"
	self.Hint.Text = Limits and "Release to resize" or "Release to move"
	self.Frame.Size = UDim2.fromOffset(self.Size.X, self.Size.Y)
	self:_Place(self.Origin)
	if Limits then
		self:_Stretch(self.Size)
	end
	self.Frame.Visible = true
end

function DragOutline:_Stretch(Size)
	self.Target = Size
	self.Frame.Size = UDim2.fromOffset(Size.X, Size.Y)
	local Units = Size / self.Limits.Scale
	self.Coords.Text = string.format("%s %d   %s %d", Dim("W"), math.floor(Units.X + 0.5), Dim("H"), math.floor(Units.Y + 0.5))
end

function DragOutline:Move(Point)
	if not self.Active then
		return
	end
	if self.Mode == "Resize" then
		local Limits, Screen = self.Limits, Viewport()
		local Wanted = self.Size + (Point - self.Start)
		local Max = Vector2.new(math.min(Limits.Max.X, Screen.X - self.Origin.X), math.min(Limits.Max.Y, Screen.Y - self.Origin.Y))
		local Size = Vector2.new(
			math.floor(math.clamp(Wanted.X, Limits.Min.X, math.max(Max.X, Limits.Min.X))),
			math.floor(math.clamp(Wanted.Y, Limits.Min.Y, math.max(Max.Y, Limits.Min.Y)))
		)
		if Size ~= self.Target then
			self:_Stretch(Size)
		end
		return
	end
	local Screen, Size = Viewport(), self.Size
	local Target = self.Origin + (Point - self.Start)
	Target = Vector2.new(
		math.clamp(Target.X, 0, math.max(Screen.X - Size.X, 0)),
		math.clamp(Target.Y, 0, math.max(Screen.Y - Size.Y, 0))
	)
	if Target ~= self.Corner then
		self:_Place(Target)
	end
end

function DragOutline:Finish(Info)
	if not self.Active then
		return
	end
	self.Active = false
	self.Frame.Visible = false
	local Window = self.Window
	self.Window = nil
	if not Window or not Window.Parent then
		return
	end
	if self.Mode == "Resize" then
		local Grow = self.Target - self.Size
		local Limits = self.Limits
		self.Limits = nil
		if Grow.Magnitude < 1 then
			return
		end
		local Outer = math.max(ScaleOf(Window), 0.01)
		local Units = self.Target / Limits.Scale
		local Current = Window.Position
		Tween(Window, Info, {
			Size = UDim2.fromOffset(math.floor(Units.X + 0.5), math.floor(Units.Y + 0.5)),
			Position = UDim2.new(Current.X.Scale, Current.X.Offset + Grow.X / 2 / Outer, Current.Y.Scale, Current.Y.Offset + Grow.Y / 2 / Outer),
		})
		if Limits.Done then
			Limits.Done(Units)
		end
		return
	end
	local Delta = self.Corner - self.Origin
	if Delta.Magnitude < 1 then
		return
	end
	local Ratio = 1 / math.max(ScaleOf(Window), 0.01)
	local Current = Window.Position
	Tween(Window, Info, {
		Position = UDim2.new(Current.X.Scale, Current.X.Offset + Delta.X * Ratio, Current.Y.Scale, Current.Y.Offset + Delta.Y * Ratio),
	})
end

function DragOutline:Cancel()
	self.Active = false
	self.Window = nil
	self.Limits = nil
	self.Frame.Visible = false
end

function DragOutline:Destroy()
	self:Cancel()
	self.Frame:Destroy()
end

local Library = {}
Library.__index = Library

local Tab = {}
Tab.__index = Tab

local Container = {}
Container.__index = Container

local Section = setmetatable({}, { __index = Container })
Section.__index = Section

local Group = setmetatable({}, { __index = Container })
Group.__index = Group

Library.Presets = Presets
Library.Fonts = FontFamilies

local Layout = {
	Width = 604,
	Height = 546,
	MinWidth = 500,
	MinHeight = 340,
	TopBar = 48,
	Footer = 34,
	Column = 280,
	Gutter = 12,
	Margin = 16,
}

local Fast = 0.6

local Defaults = {
	Title = "Umbrella",
	ToggleKey = Enum.KeyCode.RightShift,
	Folder = "Umbrella",
	FooterLeft = "",
	FooterRight = "",
	Theme = nil,
	Watermark = true,
	KeybindList = true,
	Notifications = true,
	Settings = true,
}

function Library.new(Config)
	Config = Config or {}
	for Key, Value in next, Defaults do
		if Config[Key] == nil then
			Config[Key] = Value
		end
	end

	local Env = GlobalEnv()
	local Previous = rawget(Env, "UmbrellaLibrary")
	if type(Previous) == "table" and type(Previous.Destroy) == "function" then
		pcall(Previous.Destroy, Previous)
	end

	local self = setmetatable({}, Library)
	self.Config = Config
	self.Maid = Maid.new()
	self.Destroyed = false
	self.Visible = false
	self.Painters = {}
	self.Tabs = {}
	self.Flags = {}
	self.Elements = {}
	self.Keybinds = {}
	self.Toasts = {}
	self.Theme = table.clone(Presets.Default)
	self.Rounding = 5
	self.FontName = "Gotham"
	Motion.Enabled, Motion.Speed, Motion.Easing, Motion.Direction, Motion.Style = true, 0.25, "Quad", "Out", "Scale"
	self.Anim = Motion
	self.Presented = setmetatable({}, { __mode = "k" })
	self.Settings = {
		Draggable = true,
		Blur = false,
		Sounds = Config.Sounds ~= false,
		NotifySide = "Right",
		Scale = tonumber(Config.Scale) or 1,
		Width = Layout.Width,
		Height = Layout.Height,
		Weather = Config.Weather or "Off",
		WeatherColor = typeof(Config.WeatherColor) == "Color3" and Config.WeatherColor or nil,
	}

	SetFontFamily(FontFamilies.Gotham)

	local SavedTheme = ReadJson(self:_Path("theme.json"))
	if type(SavedTheme) == "table" then
		self:_ApplyThemeData(Decode(SavedTheme), true)
	end
	if type(Config.Theme) == "table" then
		for Slot, Color in next, Config.Theme do
			if typeof(Color) == "Color3" and self.Theme[Slot] then
				self.Theme[Slot] = Color
			end
		end
	end

	self.Gui = self.Maid:Give(Create("ScreenGui", {
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 100,
	}))

	self.Popups = Create("Frame", {
		Name = "Popups",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 20,
	})
	self.PopupScale = Create("UIScale", { Parent = self.Popups })

	self.Outline = self.Maid:Give(DragOutline.new(self.Gui))

	self:_BuildWeather()
	self:_BuildWindow()
	self:_BuildTooltip()
	self:_BuildNotifications()
	self:_BuildWatermark()
	self:_BuildKeybindList()
	self:_BindInput()

	Mount(self.Gui)

	if Config.Settings then
		self:_BuildSettings()
	end

	Env.UmbrellaLibrary = self

	task.defer(function()
		if not self.Destroyed then
			self:_LoadSettings()
			self:Show()
		end
	end)
	return self
end

function Library:_Path(Name)
	return self.Config.Folder .. "/" .. Name
end

function Library:_Connect(Signal, Callback)
	return self.Maid:Give(Signal:Connect(Callback))
end

function Library:_Painter(Paint)
	self.Painters[#self.Painters + 1] = Paint
	Paint(true)
	return Paint
end

function Library:_Skin(Object, Map)
	return self:_Painter(function()
		local Theme = self.Theme
		for Property, Value in next, Map do
			if type(Value) == "function" then
				Object[Property] = Value(Theme)
			else
				Object[Property] = Theme[Value]
			end
		end
	end)
end

function Library:_Set(Object, Instant, Goals)
	if Instant then
		for Property, Value in next, Goals do
			Object[Property] = Value
		end
	else
		Tween(Object, Fast, Goals)
	end
end

function Library:_Info(Multiplier, Style, Direction)
	return MotionInfo(Multiplier, Style, Direction)
end

function Library:_Flatten(Canvas, Flat)
	self.Twins = self.Twins or setmetatable({}, { __mode = "k" })
	local Twin = self.Twins[Canvas]
	if not Twin then
		if not Flat then
			return
		end
		Twin = Create("Frame", {
			Name = "Static",
			Parent = Canvas.Parent,
			AnchorPoint = Canvas.AnchorPoint,
			Position = Canvas.Position,
			Size = Canvas.Size,
			ZIndex = Canvas.ZIndex,
			LayoutOrder = Canvas.LayoutOrder,
			BackgroundColor3 = Canvas.BackgroundColor3,
			BackgroundTransparency = Canvas.BackgroundTransparency,
			BorderSizePixel = 0,
			Visible = false,
		})
		local Corner = Canvas:FindFirstChildOfClass("UICorner")
		if Corner then
			Corner:Clone().Parent = Twin
			Twin.ClipsDescendants = true
		end
		Canvas:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			Twin.BackgroundColor3 = Canvas.BackgroundColor3
		end)
		self.Twins[Canvas] = Twin
	end
	if Twin.Visible == Flat then
		return
	end
	local From, To = Flat and Canvas or Twin, Flat and Twin or Canvas
	for _, Child in ipairs(From:GetChildren()) do
		if not Child:IsA("UICorner") then
			Child.Parent = To
		end
	end
	if not Flat then
		Canvas.GroupTransparency = 0
	end
	Canvas.Visible = not Flat
	Twin.Visible = Flat
end

function Library:_Present(Root, Canvas, Glow, GlowTransparency, Visible)
	local Token = {}
	self.Presented[Root] = Token
	local Info = self:_Info(Visible and 1.2 or 0.9, nil, Visible and "Out" or "In")
	if Visible then
		if not Root.Visible then
			self:_Flatten(Canvas, false)
			Canvas.GroupTransparency = 1
			if Glow then
				Glow.ImageTransparency = 1
			end
			Root.Visible = true
		elseif self.Twins and self.Twins[Canvas] and self.Twins[Canvas].Visible then
			return
		end
		Tween(Canvas, Info, { GroupTransparency = 0 })
		if Glow then
			Tween(Glow, Info, { ImageTransparency = GlowTransparency })
		end
		task.delay(Info.Time, function()
			if self.Presented[Root] == Token and not self.Destroyed then
				self:_Flatten(Canvas, true)
			end
		end)
		return
	end
	if not Root.Visible then
		return
	end
	self:_Flatten(Canvas, false)
	Tween(Canvas, Info, { GroupTransparency = 1 })
	if Glow then
		Tween(Glow, Info, { ImageTransparency = 1 })
	end
	task.delay(Info.Time, function()
		if self.Presented[Root] == Token then
			Root.Visible = false
		end
	end)
end

local SoundVolumes = { Click = 0.35, Notify = 0.5 }

function Library:_Play(Name)
	if not self.Settings.Sounds or self.Destroyed then
		return
	end
	self.SoundCache = self.SoundCache or {}
	local Sound = self.SoundCache[Name]
	if not Sound then
		Sound = Create("Sound", { Name = Name, SoundId = Assets[Name], Volume = SoundVolumes[Name] or 0.4, Parent = self.Gui })
		self.SoundCache[Name] = Sound
	end
	pcall(function()
		game:GetService("SoundService"):PlayLocalSound(Sound)
	end)
end

function Library:_Click()
	self:_Play("Click")
end

function Library:_Surface(Parent, Props)
	local Surface = Create("Frame", {
		Name = "Surface",
		Parent = Parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Grey(255),
		ZIndex = Props and Props.ZIndex or 1,
	}, { Corner(5) })
	local Fill = Create("UIGradient", { Rotation = 90, Parent = Surface })
	local Border = Stroke(Grey(255))
	Border.Parent = Surface
	local BorderGradient = Create("UIGradient", { Rotation = 90, Parent = Border })
	self:_Painter(function()
		local Theme = self.Theme
		Fill.Color = Sequence(Lift(Theme.Main, 1), Theme.Main:Lerp(Theme.Background, 0.95))
		BorderGradient.Color = Sequence(Lift(Theme.Outline, 4), Lift(Theme.Outline, -14))
	end)
	return Surface
end

function Library:_Shadow(Parent, Grow, Offset, Transparency, ZIndex)
	local Holder = Create("Frame", {
		Name = "Backdrop",
		Parent = Parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = ZIndex or 0,
	})
	local Image = Shadow(Holder, Grow, Offset, Transparency, ZIndex)
	self:_Skin(Image, { ImageColor3 = "Shadow" })
	return Image
end

function Library:_Fit(Frame, Source, Extra)
	local function Update()
		local Height = Source.AbsoluteSize.Y / math.max(ScaleOf(Source), 0.01)
		local Size = Frame.Size
		Frame.Size = UDim2.new(Size.X.Scale, Size.X.Offset, 0, math.floor(Extra + Height + 0.5))
	end
	self:_Connect(Source:GetPropertyChangedSignal("AbsoluteSize"), Update)
	Update()
end

function Library:_Header(Surface, Title, ZIndex)
	local Label = Text({
		Name = "Title",
		Parent = Surface,
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -60, 0, 16),
		Text = Title,
		TextSize = 12,
		FontFace = Fonts.Bold,
		ZIndex = ZIndex,
	})
	local Divider = Line({ Name = "Line", Parent = Surface, Position = UDim2.fromOffset(12, 33), Size = UDim2.new(1, -24, 0, 1), ZIndex = ZIndex })
	self:_Skin(Label, { TextColor3 = Emphasis })
	self:_Skin(Divider, { BackgroundColor3 = "Divider" })
	return Label, Divider
end

function Library:_BuildWindow()
	local Window = Create("Frame", {
		Name = "Window",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(Layout.Width, Layout.Height),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 1,
	})
	self.Window = Window
	self.WindowScale = Create("UIScale", { Parent = Window })

	local Body = Create("Frame", {
		Name = "Body",
		Parent = Window,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
	self.Body = Body
	self.PopScale = Create("UIScale", { Parent = Body })

	self.WindowShadow = Shadow(Body, 130, 12, 0.1, 0)
	self:_Skin(self.WindowShadow, { ImageColor3 = "Shadow" })

	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Body,
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, { Corner(7) })
	self.Canvas = Canvas
	self:_Skin(Canvas, { BackgroundColor3 = "Background" })

	local Border = Create("Frame", {
		Name = "Border",
		Parent = Body,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, { Corner(7) })
	self.BorderStroke = Stroke(Grey(255))
	self.BorderStroke.Parent = Border
	local BorderGradient = Create("UIGradient", { Rotation = 90, Parent = self.BorderStroke })
	self:_Painter(function()
		BorderGradient.Color = Sequence(Lift(self.Theme.Outline, 4), Lift(self.Theme.Outline, -20))
	end)

	local TopBar = Create("Frame", {
		Name = "TopBar",
		Parent = Canvas,
		Size = UDim2.new(1, 0, 0, Layout.TopBar),
		BackgroundTransparency = 1,
		Active = true,
	})
	self.TopBar = TopBar

	local Logo = Create("ImageLabel", {
		Name = "Logo",
		Parent = TopBar,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Image = Assets.Logo,
		ScaleType = Enum.ScaleType.Fit,
	})
	self:_Skin(Logo, { ImageColor3 = Emphasis })

	local Title = Text({
		Name = "Title",
		Parent = TopBar,
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.fromOffset(80, Layout.TopBar),
		Text = self.Config.Title,
		TextSize = 13,
		FontFace = Fonts.Bold,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self:_Skin(Title, { TextColor3 = Emphasis })

	local Sep = Line({ Name = "Sep", Parent = TopBar, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 124, 0.5, 0), Size = UDim2.fromOffset(1, 16) })
	self:_Skin(Sep, { BackgroundColor3 = "Divider" })

	self.TabBar = Create("Frame", {
		Name = "Tabs",
		Parent = TopBar,
		Position = UDim2.fromOffset(132, 0),
		Size = UDim2.new(1, -370, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, { List(Enum.FillDirection.Horizontal, 2) })

	self.Underline = Line({
		Name = "Underline",
		Parent = TopBar,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 132, 1, 0),
		Size = UDim2.fromOffset(0, 2),
		ZIndex = 2,
	}, nil)
	Pill().Parent = self.Underline
	self:_Skin(self.Underline, { BackgroundColor3 = "Accent" })

	local SearchBox = Create("Frame", {
		Name = "Search",
		Parent = TopBar,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -44, 0.5, 0),
		Size = UDim2.fromOffset(180, 26),
	}, { Corner(4) })
	local SearchStroke = Stroke()
	SearchStroke.Parent = SearchBox
	local SearchIcon = Create("ImageLabel", {
		Name = "Icon",
		Parent = SearchBox,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Image = Assets.Search,
		ScaleType = Enum.ScaleType.Fit,
	})
	local SearchInput = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = SearchBox,
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -38, 1, 0),
		PlaceholderText = "Search...",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
	self.SearchBox = SearchBox
	self.SearchInput = SearchInput
	self:_Skin(SearchBox, { BackgroundColor3 = "Inline" })
	self:_Skin(SearchIcon, { ImageColor3 = function(Theme)
		return Faint(Theme, 0.28)
	end })
	self:_Skin(SearchInput, { TextColor3 = "Font", PlaceholderColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self:_Painter(function()
		SearchStroke.Color = Lift(self.Theme.Outline, -10)
	end)
	self:_Connect(SearchInput.Focused, function()
		Tween(SearchStroke, Fast, { Color = Lift(self.Theme.Outline, 20) })
	end)
	self:_Connect(SearchInput.FocusLost, function()
		Tween(SearchStroke, Fast, { Color = Lift(self.Theme.Outline, -10) })
	end)
	self:_Connect(SearchInput:GetPropertyChangedSignal("Text"), function()
		self:_Filter(SearchInput.Text)
	end)

	local SettingsButton = Create("ImageButton", {
		Name = "Settings",
		Parent = TopBar,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(15, 15),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Image = Assets.Settings,
		ScaleType = Enum.ScaleType.Fit,
		Visible = self.Config.Settings,
	})
	self.SettingsButton = SettingsButton
	local function PaintSettings(Instant)
		local Active = self.ActiveTab == "__Settings"
		self:_Set(SettingsButton, Instant, { ImageColor3 = Active and self.Theme.Accent or Faint(self.Theme, 0.28) })
	end
	self.PaintSettings = PaintSettings
	self:_Painter(PaintSettings)
	self:_Connect(SettingsButton.MouseEnter, function()
		if self.ActiveTab ~= "__Settings" then
			Tween(SettingsButton, Fast, { ImageColor3 = self.Theme.Font })
		end
	end)
	self:_Connect(SettingsButton.MouseLeave, function()
		PaintSettings(false)
	end)
	self:_Connect(SettingsButton.Activated, function()
		self:_Click()
		if self.ActiveTab == "__Settings" then
			self:SelectTab(self.LastTab or (self.Tabs[1] and self.Tabs[1].Name))
		else
			self:SelectTab("__Settings")
		end
	end)

	local TopLine = Line({ Name = "Line", Parent = Canvas, Position = UDim2.fromOffset(0, Layout.TopBar) })
	local BottomLine = Line({ Name = "Line", Parent = Canvas, Position = UDim2.new(0, 0, 1, -Layout.Footer) })
	self:_Skin(TopLine, { BackgroundColor3 = function(Theme)
		return Theme.Divider:Lerp(Theme.Background, 0.3)
	end })
	self:_Skin(BottomLine, { BackgroundColor3 = function(Theme)
		return Theme.Divider:Lerp(Theme.Background, 0.3)
	end })

	self.Pages = Create("Frame", {
		Name = "Pages",
		Parent = Canvas,
		Position = UDim2.fromOffset(0, Layout.TopBar + 1),
		Size = UDim2.new(1, 0, 1, -(Layout.TopBar + 1 + Layout.Footer)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	})

	self.FooterLeft = Text({
		Name = "FooterLeft",
		Parent = Canvas,
		Position = UDim2.new(0, 16, 1, -Layout.Footer),
		Size = UDim2.fromOffset(300, Layout.Footer),
		Text = self.Config.FooterLeft,
		TextSize = 10,
		RichText = true,
	})
	self.FooterRight = Text({
		Name = "FooterRight",
		Parent = Canvas,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -16, 1, -Layout.Footer),
		Size = UDim2.fromOffset(300, Layout.Footer),
		Text = self.Config.FooterRight,
		TextSize = 10,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	self:_Skin(self.FooterLeft, { TextColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self:_Skin(self.FooterRight, { TextColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self.FooterRight.Position = UDim2.new(1, -30, 1, -Layout.Footer)

	self:_BuildGrip(Canvas)
end

function Library:_BuildGrip(Parent)
	local Grip = Create("Frame", {
		Name = "Grip",
		Parent = Parent,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -5, 1, -5),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 3,
	})
	local Bracket = Create("Frame", {
		Name = "Bracket",
		Parent = Grip,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(9, 9),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	local Bars = {
		Line({ Name = "Bottom", Parent = Bracket, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(1, 0, 0, 2), ZIndex = 3 }),
		Line({ Name = "Right", Parent = Bracket, AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.new(0, 2, 1, 0), ZIndex = 3 }),
	}
	local Hovered, Held = false, false
	local function Paint(Instant)
		local Theme = self.Theme
		local Color = Held and Theme.Accent or (Hovered and Theme.Font or Faint(Theme, 0.4))
		for _, Bar in ipairs(Bars) do
			self:_Set(Bar, Instant, { BackgroundColor3 = Color })
		end
		self:_Set(Bracket, Instant, { Size = (Hovered or Held) and UDim2.fromOffset(11, 11) or UDim2.fromOffset(9, 9) })
	end
	self:_Painter(Paint)

	self:_Connect(Grip.MouseEnter, function()
		Hovered = true
		Paint(false)
	end)
	self:_Connect(Grip.MouseLeave, function()
		Hovered = false
		Paint(false)
	end)

	local LastPress = 0
	self:_Connect(Grip.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] or not self.Visible or self.Outline.Active then
			return
		end
		local Now = os.clock()
		if Now - LastPress < 0.3 then
			LastPress = 0
			self:SetSize(Layout.Width, Layout.Height)
			return
		end
		LastPress = Now
		self:ClosePopups()
		local Scale = math.max(ScaleOf(self.Window) * self.WindowScale.Scale, 0.01)
		Held = true
		Paint(false)
		self.Outline:Begin(self.Window, InputPoint(Input), {
			Scale = Scale,
			Min = Vector2.new(Layout.MinWidth, Layout.MinHeight) * Scale,
			Max = Viewport(),
			Done = function(Units)
				self.Settings.Width = math.floor(Units.X + 0.5)
				self.Settings.Height = math.floor(Units.Y + 0.5)
				self:_SaveSettings()
			end,
		})
	end)
	self.ReleaseGrip = function()
		Held = false
		Paint(false)
	end
	self.Grip = Grip
end

function Library:SetFooter(Left, Right)
	if Left ~= nil then
		self.FooterLeft.Text = Left
	end
	if Right ~= nil then
		self.FooterRight.Text = Right
	end
end

function Library:_CanvasScale()
	return math.max(ScaleOf(self.TopBar), 0.01)
end

function Library:_MoveUnderline(Instant)
	local Current = self.ActiveTab and self.TabMap and self.TabMap[self.ActiveTab]
	if not Current then
		Tween(self.Underline, Fast, { Size = UDim2.fromOffset(0, 2) })
		return
	end
	local Scale = self:_CanvasScale()
	local X = (Current.Button.AbsolutePosition.X - self.TopBar.AbsolutePosition.X) / Scale
	local Width = Current.Button.AbsoluteSize.X / Scale
	local Goals = { Position = UDim2.new(0, X, 1, 0), Size = UDim2.fromOffset(Width, 2) }
	if Instant then
		self.Underline.Position = Goals.Position
		self.Underline.Size = Goals.Size
	else
		Tween(self.Underline, self:_Info(1, "Quint", "Out"), Goals)
	end
end

function Library:_NewPage(Name)
	local Page = Create("ScrollingFrame", {
		Name = Name,
		Parent = self.Pages,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
	})
	self:_Skin(Page, { ScrollBarImageColor3 = function(Theme)
		return Lift(Theme.Outline, 18)
	end })

	local Columns = {}
	for Index, Side in ipairs({ "Left", "Right" }) do
		Columns[Side] = Create("Frame", {
			Name = Side,
			Parent = Page,
			Position = Index == 1 and UDim2.fromOffset(Layout.Margin, Layout.Margin) or UDim2.new(0.5, Layout.Gutter / 2, 0, Layout.Margin),
			Size = UDim2.new(0.5, -(Layout.Margin + Layout.Gutter / 2), 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, { List(nil, 16), Padding(0, Layout.Margin, 0, 0) })
	end
	return Page, Columns
end

function Library:AddTab(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	local Name = Options.Name or Options.Title or ("Tab " .. (#self.Tabs + 1))

	local TabObject = setmetatable({}, Tab)
	TabObject.Library = self
	TabObject.Name = Name
	TabObject.Sections = {}
	TabObject.Order = 0

	local TabButton = Button({
		Name = Name,
		Parent = self.TabBar,
		Size = UDim2.fromOffset(0, Layout.TopBar),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = Name,
		TextSize = 11,
		LayoutOrder = #self.Tabs + 1,
	}, { Padding(0, 0, 10, 10) })
	TabObject.Button = TabButton

	TabObject.Page, TabObject.Columns = self:_NewPage(Name)

	local function Paint(Instant)
		local Active = self.ActiveTab == Name
		TabButton.FontFace = Active and Fonts.Bold or Fonts.Medium
		self:_Set(TabButton, Instant, { TextColor3 = Active and Emphasis(self.Theme) or Faint(self.Theme, 0.28) })
	end
	TabObject.Paint = Paint
	self:_Painter(Paint)

	self:_Connect(TabButton.MouseEnter, function()
		if self.ActiveTab ~= Name then
			Tween(TabButton, Fast, { TextColor3 = self.Theme.Subtext:Lerp(self.Theme.Font, 0.5) })
		end
	end)
	self:_Connect(TabButton.MouseLeave, function()
		Paint(false)
	end)
	self:_Connect(TabButton.Activated, function()
		self:_Click()
		self:SelectTab(Name)
	end)
	self:_Connect(TabButton:GetPropertyChangedSignal("AbsoluteSize"), function()
		if self.ActiveTab == Name then
			self:_MoveUnderline(true)
		end
	end)

	self.Tabs[#self.Tabs + 1] = TabObject
	self.TabMap = self.TabMap or {}
	self.TabMap[Name] = TabObject

	if not self.ActiveTab then
		self:SelectTab(Name, true)
	end
	return TabObject
end

function Library:SelectTab(Name, Instant)
	local Target
	if Name == "__Settings" then
		Target = self.SettingsTab
	else
		Target = self.TabMap and self.TabMap[Name]
	end
	if not Target or self.ActiveTab == Name then
		return
	end
	self:ClosePopups()

	local Previous = self.ActiveTab
	if Previous and Previous ~= "__Settings" then
		self.LastTab = Previous
	end
	self.ActiveTab = Name

	for _, Other in ipairs(self.Tabs) do
		Other.Paint(Instant)
		Other.Page.Visible = false
	end
	if self.SettingsTab then
		self.SettingsTab.Page.Visible = false
	end
	if self.PaintSettings then
		self.PaintSettings(Instant)
	end

	local Page = Target.Page
	Page.Visible = true
	if Instant then
		Page.Position = UDim2.new()
	else
		Page.Position = UDim2.fromOffset(0, 10)
		Tween(Page, self:_Info(1.2, "Quint", "Out"), { Position = UDim2.new() })
	end

	if self.SearchInput.Text ~= "" then
		self:_Filter(self.SearchInput.Text)
	end
	self:_MoveUnderline(Instant)
end

function Library:_Register(Element)
	self.Elements[#self.Elements + 1] = Element
	if Element.Flag then
		self.Flags[Element.Flag] = Element
	end
	return Element
end

function Library:_Filter(Query)
	Query = string.lower(Query or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local Current = self.ActiveTab
	local Shown = {}
	for _, Element in ipairs(self.Elements) do
		local SectionObject = Element.Section
		if SectionObject and SectionObject.Tab and SectionObject.Tab.Name == Current and Element.Frame and not Element.Inline then
			local Match = Query == "" or (Element.Name and string.find(string.lower(Element.Name), Query, 1, true) ~= nil)
			Element.Frame.Visible = Match and not Element.Hidden
			if Match then
				Shown[SectionObject] = true
			end
		end
	end
	local TabObject = Current and ((Current == "__Settings" and self.SettingsTab) or (self.TabMap and self.TabMap[Current]))
	if TabObject then
		for _, SectionObject in ipairs(TabObject.Sections) do
			local TitleMatch = Query ~= "" and string.find(string.lower(SectionObject.Title), Query, 1, true) ~= nil
			if TitleMatch then
				for _, Element in ipairs(SectionObject.Elements) do
					if Element.Frame and not Element.Inline then
						Element.Frame.Visible = not Element.Hidden
					end
				end
			end
			SectionObject.Frame.Visible = not SectionObject.Hidden and (Query == "" or TitleMatch or Shown[SectionObject] == true)
		end
	end
end

function Library:_BindInput()
	local Outline = self.Outline

	self:_Connect(self.TopBar.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] or not self.Visible or not self.Settings.Draggable or Outline.Active then
			return
		end
		local Point = InputPoint(Input)
		if Inside(self.TabBar, Point) or Inside(self.SearchBox, Point) or Inside(self.SettingsButton, Point) then
			return
		end
		self:ClosePopups()
		Outline:Begin(self.Window, Point)
	end)

	self:_Connect(UserInputService.InputChanged, function(Input)
		if MoveTypes[Input.UserInputType] then
			if Outline.Active then
				Outline:Move(InputPoint(Input))
			end
			if self.Dragging then
				self.Dragging(InputPoint(Input))
			end
		end
	end)

	self:_Connect(UserInputService.InputEnded, function(Input)
		if PointerTypes[Input.UserInputType] then
			if Outline.Active then
				Outline:Finish(self:_Info(1.1, "Quint", "Out"))
				if self.ReleaseGrip then
					self.ReleaseGrip()
				end
			end
			if self.Dragging then
				local OnEnd = self.DragEnd
				self.Dragging = nil
				self.DragEnd = nil
				if OnEnd then
					OnEnd()
				end
			end
		end
	end)

	self:_Connect(UserInputService.InputBegan, function(Input, Processed)
		if PointerTypes[Input.UserInputType] or Input.UserInputType == Enum.UserInputType.MouseButton2 then
			local Point = InputPoint(Input)
			local Popup = self.Popup
			if Popup and not Inside(Popup.Frame, Point) and not (Popup.Anchor and Inside(Popup.Anchor, Point)) then
				self:ClosePopups()
			end
		end
		if Processed or self.Binding then
			return
		end
		if Input.KeyCode == self.Config.ToggleKey then
			self:Toggle()
		end
	end)

	self:_Connect(self.Window:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:_MoveUnderline(true)
	end)

	local Camera = workspace.CurrentCamera
	if Camera then
		self:_Connect(Camera:GetPropertyChangedSignal("ViewportSize"), function()
			self:ClosePopups()
		end)
	end
end

function Library:_Drag(Callback, OnEnd)
	self.Dragging = Callback
	self.DragEnd = OnEnd
end

function Library:_MakeMovable(Frame, Handle)
	Handle = Handle or Frame
	self:_Connect(Handle.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] then
			return
		end
		local Start = InputPoint(Input)
		local Origin = Frame.Position
		local Ratio = 1 / math.max(ScaleOf(Frame), 0.01)
		self:_Drag(function(Point)
			local Delta = (Point - Start) * Ratio
			Frame.Position = UDim2.new(Origin.X.Scale, Origin.X.Offset + Delta.X, Origin.Y.Scale, Origin.Y.Offset + Delta.Y)
		end)
	end)
end

function Library:_OpenPopup(Frame, Anchor, OnClose)
	self:ClosePopups()
	self.Popup = { Frame = Frame, Anchor = Anchor, OnClose = OnClose }
end

function Library:ClosePopups()
	local Popup = self.Popup
	if not Popup then
		return
	end
	self.Popup = nil
	if Popup.OnClose then
		Popup.OnClose()
	end
end

function Library:_PlacePopup(Frame, Anchor, Width, Height, Gap)
	local Scale = math.max(self.PopupScale.Scale, 0.01)
	local Screen = Viewport()
	local Pos, Size = Anchor.AbsolutePosition, Anchor.AbsoluteSize
	local W, H = Width * Scale, Height * Scale
	local X = math.clamp(Pos.X + Size.X - W, 4, math.max(Screen.X - W - 4, 4))
	local Y = Pos.Y + Size.Y + (Gap or 4) * Scale
	if Y + H > Screen.Y - 4 then
		Y = Pos.Y - H - (Gap or 4) * Scale
	end
	Frame.Position = UDim2.fromOffset(X / Scale, Y / Scale)
	Frame.Size = UDim2.fromOffset(Width, Height)
end

function Library:_Reveal(Instant)
	local Canvas, Border, Body = self.Canvas, self.BorderStroke, self.Body
	local Style = self.Anim.Style
	self.RevealToken = {}
	local Token = self.RevealToken
	if Instant or not self.Anim.Enabled then
		self:_Flatten(Canvas, false)
		Canvas.GroupTransparency = 0
		Border.Transparency = 0
		self.WindowShadow.ImageTransparency = 0.1
		self.PopScale.Scale = 1
		Body.Position = UDim2.new()
		self:_Flatten(Canvas, true)
		return
	end
	self:_Flatten(Canvas, false)
	Canvas.GroupTransparency = 1
	Border.Transparency = 1
	self.WindowShadow.ImageTransparency = 1
	self.PopScale.Scale = Style == "Scale" and 0.94 or 1
	Body.Position = Style == "Slide" and UDim2.fromOffset(0, 18) or UDim2.new()
	local Info = self:_Info(1.4)
	Tween(Canvas, Info, { GroupTransparency = 0 })
	Tween(Border, Info, { Transparency = 0 })
	Tween(self.WindowShadow, Info, { ImageTransparency = 0.1 })
	Tween(self.PopScale, Info, { Scale = 1 })
	Tween(Body, Info, { Position = UDim2.new() })
	task.delay(Info.Time, function()
		if self.RevealToken == Token and self.Visible and not self.Destroyed then
			self:_Flatten(Canvas, true)
		end
	end)
end

function Library:Show()
	if self.Destroyed or self.Visible then
		return
	end
	self.Visible = true
	self.Window.Visible = true
	self:_Reveal(false)
	self:_UpdateBlur()
	task.defer(function()
		if not self.Destroyed then
			self:_MoveUnderline(true)
		end
	end)
end

function Library:Hide()
	if self.Destroyed or not self.Visible then
		return
	end
	self.Visible = false
	self:ClosePopups()
	self.Outline:Cancel()
	self:_HideTooltip()
	self:_UpdateBlur()
	self.RevealToken = nil
	if not self.Anim.Enabled then
		self.Window.Visible = false
		return
	end
	self:_Flatten(self.Canvas, false)
	local Style = self.Anim.Style
	local Info = self:_Info(1, nil, "In")
	Tween(self.Canvas, Info, { GroupTransparency = 1 })
	Tween(self.BorderStroke, Info, { Transparency = 1 })
	Tween(self.WindowShadow, Info, { ImageTransparency = 1 })
	if Style == "Scale" then
		Tween(self.PopScale, Info, { Scale = 0.94 })
	elseif Style == "Slide" then
		Tween(self.Body, Info, { Position = UDim2.fromOffset(0, 18) })
	end
	local Token = {}
	self.HideToken = Token
	task.delay(Info.Time, function()
		if not self.Destroyed and not self.Visible and self.HideToken == Token then
			self.Window.Visible = false
		end
	end)
end

function Library:Toggle()
	if self.Visible then
		self:Hide()
	else
		self:Show()
	end
end

function Library:_UpdateBlur()
	local Wanted = self.Visible and self.Settings.Blur
	if Wanted and not self.Blur then
		self.Blur = self.Maid:Give(Create("BlurEffect", { Size = 0, Parent = Lighting }))
	end
	local Blur = self.Blur
	if Blur then
		local Info = self:_Info(1.2)
		if Wanted then
			Blur.Enabled = true
		end
		Tween(Blur, Info, { Size = Wanted and 14 or 0 })
		if not Wanted then
			task.delay(Info.Time, function()
				if self.Blur == Blur and not (self.Visible and self.Settings.Blur) then
					Blur.Enabled = false
				end
			end)
		end
	end
end

function Library:SetSize(Width, Height, Instant)
	Width = math.max(math.floor(tonumber(Width) or Layout.Width), Layout.MinWidth)
	Height = math.max(math.floor(tonumber(Height) or Layout.Height), Layout.MinHeight)
	self.Settings.Width, self.Settings.Height = Width, Height
	self:ClosePopups()
	local Goal = UDim2.fromOffset(Width, Height)
	if Instant then
		self.Window.Size = Goal
	else
		Tween(self.Window, self:_Info(1.2, "Quint", "Out"), { Size = Goal })
	end
	self:_SaveSettings()
end

function Library:SetScale(Scale)
	Scale = math.clamp(Scale, 0.5, 1.5)
	self.Settings.Scale = Scale
	self.WindowScale.Scale = Scale
	self.PopupScale.Scale = Scale
	self:ClosePopups()
	task.defer(function()
		if not self.Destroyed then
			self:_MoveUnderline(true)
		end
	end)
end

local function Fire(Callback, ...)
	if type(Callback) == "function" then
		task.spawn(Callback, ...)
	end
end

local function Round(Value, Decimals)
	local Factor = 10 ^ (Decimals or 0)
	return math.floor(Value * Factor + 0.5) / Factor
end

function Tab:AddSection(Options)
	if type(Options) == "string" then
		Options = { Title = Options }
	end
	local Library = self.Library
	local Title = Options.Title or Options.Name or "Section"
	local Side = Options.Side
	if Side ~= "Left" and Side ~= "Right" then
		Side = (#self.Sections % 2 == 0) and "Left" or "Right"
	end
	self.Order += 1

	local SectionObject = setmetatable({}, Section)
	SectionObject.Library = Library
	SectionObject.Tab = self
	SectionObject.Title = Title
	SectionObject.Elements = {}
	SectionObject.Order = 0
	SectionObject.Section = SectionObject

	local Frame = Create("Frame", {
		Name = Title,
		Parent = self.Columns[Side],
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		LayoutOrder = self.Order,
	})
	SectionObject.Frame = Frame
	Library:_Shadow(Frame, 34, 6, 0.5, 0)
	local Surface = Library:_Surface(Frame)
	Library:_Header(Surface, Title)

	if Options.Description then
		local Help = Text({
			Name = "Help",
			Parent = Surface,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -11, 0, 12),
			Size = UDim2.fromOffset(12, 14),
			Text = "?",
			FontFace = Fonts.Bold,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		Library:_Skin(Help, { TextColor3 = function(Theme)
			return Faint(Theme, 0.24)
		end })
		Library:_Tooltip(Help, { Title = Title, Text = Options.Description })
	end

	SectionObject.Items = Create("Frame", {
		Name = "Items",
		Parent = Frame,
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, { List(nil, 4), Padding(0, 8, 0, 0) })
	Library:_Fit(Frame, SectionObject.Items, 40)

	self.Sections[#self.Sections + 1] = SectionObject
	return SectionObject
end

function Tab:AddParagraph(Options)
	local Library = self.Library
	local Side = Options.Side
	if Side ~= "Left" and Side ~= "Right" then
		Side = (#self.Sections % 2 == 0) and "Left" or "Right"
	end
	self.Order += 1

	local Frame = Create("Frame", {
		Name = "Paragraph",
		Parent = self.Columns[Side],
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		LayoutOrder = self.Order,
	})
	Library:_Shadow(Frame, 34, 6, 0.5, 0)
	local Surface = Library:_Surface(Frame)
	local Title = Text({
		Name = "Title",
		Parent = Frame,
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -24, 0, 16),
		Text = Options.Title or "Paragraph",
		TextSize = 12,
		FontFace = Fonts.Bold,
		ZIndex = 2,
	})
	local Body = Text({
		Name = "Body",
		Parent = Frame,
		Position = UDim2.fromOffset(12, 30),
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = Options.Text or "",
		TextSize = 10,
		TextWrapped = true,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 2,
	}, { Padding(0, 12, 0, 0) })
	Library:_Skin(Title, { TextColor3 = Emphasis })
	Library:_Skin(Body, { TextColor3 = "Subtext" })
	Surface.ZIndex = 1
	Library:_Fit(Frame, Body, 30)

	local Paragraph = { Frame = Frame }
	function Paragraph:Set(NewTitle, NewText)
		if NewTitle then
			Title.Text = NewTitle
		end
		if NewText then
			Body.Text = NewText
		end
	end
	self.Sections[#self.Sections + 1] = { Frame = Frame, Title = Options.Title or "", Elements = {} }
	return Paragraph
end

function Container:_Next()
	self.Order += 1
	return self.Order
end

function Container:_Add(Element, Options)
	local Library = self.Library
	Element.Library = Library
	Element.Section = self.Section
	Element.Name = Element.Name or Options.Name or Options.Text
	Element.Frame.LayoutOrder = self:_Next()
	if Options.Flag ~= false and Element.Value ~= nil then
		Element.Flag = Options.Flag
			or (self.Section.Tab and (self.Section.Tab.Name .. "/" .. self.Section.Title .. "/" .. tostring(Element.Name)))
	end
	self.Section.Elements[#self.Section.Elements + 1] = Element
	Library:_Register(Element)
	if Options.Description then
		Library:_Tooltip(Element.Frame, {
			Title = Element.Name,
			Text = Options.Description,
			Left = Options.MetaLeft,
			Right = Options.MetaRight,
		})
	end
	function Element:SetVisible(Visible)
		self.Hidden = not Visible
		self.Frame.Visible = Visible
	end
	return Element
end

function Container:_Label(Parent, Name, Width, Y)
	local Label = Text({
		Name = "Label",
		Parent = Parent,
		Position = UDim2.fromOffset(0, Y or 0),
		Size = Y and UDim2.new(1, Width or 0, 0, 14) or UDim2.new(1, Width or -40, 1, 0),
		Text = Name,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self.Library:_Skin(Label, { TextColor3 = "Font" })
	return Label
end

function Container:_Inline(Parent, Props)
	local Library = self.Library
	local Class = Props.Class or "Frame"
	Props.Class = nil
	Props.Parent = Parent
	local Frame = Create(Class, Props, { Corner(4) })
	local Border = Stroke()
	Border.Parent = Frame
	Library:_Painter(function()
		Frame.BackgroundColor3 = Library.Theme.Inline
		Border.Color = Lift(Library.Theme.Outline, -10)
	end)
	return Frame, Border
end

function Container:AddButton(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	local Library = self.Library
	local Primary = Options.Primary == true

	local Frame = Button({
		Name = Options.Name or "Button",
		Parent = self.Items,
		Size = UDim2.new(1, 0, 0, 28),
		Text = Options.Name or "Button",
		FontFace = Fonts.Bold,
		BackgroundTransparency = 0,
	}, { Corner(4) })
	local Border, BorderGradient
	if not Primary then
		Border = Stroke(Grey(255))
		Border.Parent = Frame
		BorderGradient = Create("UIGradient", { Rotation = 90, Parent = Border })
	end

	local Hovered = false
	local function Paint(Instant)
		local Theme = Library.Theme
		if Primary then
			Library:_Set(Frame, Instant, {
				BackgroundColor3 = Hovered and Theme.Accent or Theme.Accent:Lerp(Theme.Background, 0.07),
				TextColor3 = Contrast(Theme.Accent, Theme),
			})
		else
			Library:_Set(Frame, Instant, {
				BackgroundColor3 = Hovered and Lift(Theme.Hover, 6) or Lift(Theme.Hover, -2),
				TextColor3 = Theme.Font,
			})
			BorderGradient.Color = Sequence(Lift(Theme.Outline, 4), Lift(Theme.Outline, -12))
		end
	end
	Library:_Painter(Paint)

	Library:_Connect(Frame.MouseEnter, function()
		Hovered = true
		Paint(false)
	end)
	Library:_Connect(Frame.MouseLeave, function()
		Hovered = false
		Paint(false)
	end)
	Library:_Connect(Frame.Activated, function()
		Library:_Click()
		local Scale = Frame:FindFirstChildOfClass("UIScale") or Create("UIScale", { Parent = Frame })
		Scale.Scale = 0.97
		Tween(Scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		Fire(Options.Callback)
	end)

	local Element = { Frame = Frame, Name = Options.Name }
	function Element:SetText(Value)
		Frame.Text = Value
	end
	return self:_Add(Element, Options)
end

function Container:AddPrimaryButton(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	Options.Primary = true
	return self:AddButton(Options)
end

function Container:AddToggle(Options)
	if type(Options) == "string" then
		Options = { Name = Options }
	end
	local Library = self.Library
	local Name = Options.Name or "Toggle"

	local Frame = Button({ Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, 28) })
	local Label = Text({
		Name = "Label",
		Parent = Frame,
		Size = UDim2.new(1, -40, 1, 0),
		Text = Name,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local Box = Create("Frame", {
		Name = "Box",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(15, 15),
	}, { Corner(4) })
	local BoxStroke = Stroke()
	BoxStroke.Parent = Box
	local Gradient = Create("UIGradient", { Rotation = 90, Color = Sequence(Grey(255), Grey(212)), Parent = Box })
	local BoxScale = Create("UIScale", { Parent = Box })
	local Check = Create("ImageLabel", {
		Name = "Check",
		Parent = Box,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		Image = Assets.Check,
		ScaleType = Enum.ScaleType.Fit,
	})

	local Element = { Frame = Frame, Name = Name, Value = Options.Default == true, Type = "Toggle" }
	local Hovered = false

	local function Paint(Instant)
		local Theme = Library.Theme
		local On = Element.Value
		Gradient.Enabled = On
		Library:_Set(Box, Instant, { BackgroundColor3 = On and Theme.Accent or Theme.Inline })
		Library:_Set(BoxStroke, Instant, {
			Color = Hovered and Lift(Theme.Outline, 16) or Lift(Theme.Outline, 4),
			Transparency = On and 1 or 0,
		})
		Check.ImageColor3 = Contrast(Theme.Accent, Theme)
		Library:_Set(Check, Instant, {
			ImageTransparency = On and 0 or 1,
			Size = On and UDim2.fromOffset(10, 10) or UDim2.fromOffset(6, 6),
		})
		local Idle = On and Theme.Font or Theme.Subtext:Lerp(Theme.Background, 0.07)
		Library:_Set(Label, Instant, { TextColor3 = (Hovered and not On) and Theme.Subtext:Lerp(Theme.Font, 0.5) or Idle })
	end
	Element.Paint = Paint
	Library:_Painter(Paint)

	function Element:Set(Value, Silent)
		Value = Value == true
		if Value == self.Value then
			return
		end
		self.Value = Value
		Paint(false)
		if Library.Anim.Enabled then
			BoxScale.Scale = Value and 0.8 or 0.9
			Tween(BoxScale, Library:_Info(1.4, "Back", "Out"), { Scale = 1 })
		end
		if self.OnChanged then
			self.OnChanged(Value)
		end
		if not Silent then
			Fire(Options.Callback, Value)
		end
	end
	function Element:Get()
		return self.Value
	end
	function Element:SetText(Value)
		Label.Text = Value
	end

	Library:_Connect(Frame.MouseEnter, function()
		Hovered = true
		Paint(false)
	end)
	Library:_Connect(Frame.MouseLeave, function()
		Hovered = false
		Paint(false)
	end)
	Library:_Connect(Frame.Activated, function()
		Library:_Click()
		Element:Set(not Element.Value)
	end)

	local Addons
	local function Addon()
		if not Addons then
			Addons = Create("Frame", {
				Name = "Addons",
				Parent = Frame,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -23, 0.5, 0),
				Size = UDim2.fromOffset(0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
			}, { List(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
			Library:_Connect(Addons:GetPropertyChangedSignal("AbsoluteSize"), function()
				Label.Size = UDim2.new(1, -(46 + Addons.AbsoluteSize.X / ScaleOf(Addons)), 1, 0)
			end)
		end
		return setmetatable({ Library = Library, Section = Element.Section, Order = 0, Items = Addons }, { __index = Container })
	end
	function Element:AddKeybind(KeyOptions)
		KeyOptions = KeyOptions or {}
		KeyOptions.Inline = true
		KeyOptions.Name = KeyOptions.Name or Name
		if KeyOptions.Toggle == nil then
			KeyOptions.Toggle = Element
		elseif KeyOptions.Toggle == false then
			KeyOptions.Toggle = nil
		end
		return Addon():AddKeybind(KeyOptions)
	end
	function Element:AddColorPicker(ColorOptions)
		ColorOptions = ColorOptions or {}
		ColorOptions.Inline = true
		ColorOptions.Name = ColorOptions.Name or (Name .. " color")
		return Addon():AddColorPicker(ColorOptions)
	end

	return self:_Add(Element, Options)
end

Container.AddCheckbox = Container.AddToggle

function Container:AddSlider(Options)
	local Library = self.Library
	local Name = Options.Name or "Slider"
	local Min, Max = Options.Min or 0, Options.Max or 100
	local Increment = Options.Increment
	local Decimals = Options.Decimals
	if Decimals == nil then
		Decimals = Increment and math.max(0, math.ceil(-math.log10(Increment) - 1e-9)) or 0
	end
	local Suffix = Options.Suffix or ""
	local Count = Options.Segments or 24

	local Frame = Create("Frame", { Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 })
	self:_Label(Frame, Name, -60, 2).Size = UDim2.new(1, -60, 0, 18)
	local ValueBox = Text({
		Name = "Value",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(46, 19),
		BackgroundTransparency = 0,
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Center,
	}, { Corner(4) })
	local ValueStroke = Stroke()
	ValueStroke.Parent = ValueBox

	local Track = Button({
		Name = "Track",
		Parent = Frame,
		Position = UDim2.fromOffset(0, 27),
		Size = UDim2.new(1, 0, 0, 9),
		BackgroundTransparency = 1,
	})
	local Segments = {}
	for Index = 1, Count do
		Segments[Index] = Line({
			Name = "Segment",
			Parent = Track,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new((Index - 1) / Count, 1, 0.5, 0),
			Size = UDim2.new(1 / Count, -2, 0.7, 0),
		})
		Corner(2, true).Parent = Segments[Index]
	end

	local Element = { Frame = Frame, Name = Name, Value = Options.Default or Min, Type = "Slider", Min = Min, Max = Max }
	local Lit = -1

	local function Format(Value)
		if Options.Format then
			return Options.Format(Value)
		end
		return string.format("%." .. Decimals .. "f", Value) .. Suffix
	end

	local function Paint(Instant)
		local Theme = Library.Theme
		ValueBox.BackgroundColor3 = Theme.Inline
		ValueBox.TextColor3 = Emphasis(Theme):Lerp(Theme.Font, 0.6)
		ValueStroke.Color = Lift(Theme.Outline, -10)
		ValueBox.Text = Format(Element.Value)
		local Alpha = (Max == Min) and 0 or (Element.Value - Min) / (Max - Min)
		local Filled = math.clamp(math.floor(Alpha * Count + 0.5), 0, Count)
		if Filled == Lit and not Instant then
			return
		end
		Lit = Filled
		local Base = Theme.Accent:Lerp(Theme.Background, 0.53)
		for Index, Segment in ipairs(Segments) do
			local Color, Height
			if Index < Filled then
				Color, Height = Base:Lerp(Theme.Accent, (Index - 1) / math.max(Filled - 1, 1) * 0.9), 0.7
			elseif Index == Filled then
				Color, Height = Theme.Accent, 1
			else
				Color, Height = Theme.Hover, 0.7
			end
			Library:_Set(Segment, Instant or Library.Dragging ~= nil, {
				BackgroundColor3 = Color,
				Size = UDim2.new(1 / Count, -2, Height, 0),
			})
		end
	end
	Library:_Painter(Paint)

	function Element:Set(Value, Silent)
		Value = tonumber(Value) or Min
		if Increment then
			Value = Min + math.floor((Value - Min) / Increment + 0.5) * Increment
		end
		Value = Round(math.clamp(Value, Min, Max), Decimals)
		if Value == self.Value then
			return
		end
		self.Value = Value
		Paint(false)
		if not Silent then
			Fire(Options.Callback, Value)
		end
	end
	function Element:Get()
		return self.Value
	end

	local function FromPoint(Point)
		local Left, Width = Track.AbsolutePosition.X, Track.AbsoluteSize.X
		local Alpha = Width > 0 and math.clamp((Point.X - Left) / Width, 0, 1) or 0
		Element:Set(Min + (Max - Min) * Alpha)
	end
	Library:_Connect(Track.InputBegan, function(Input)
		if not PointerTypes[Input.UserInputType] then
			return
		end
		FromPoint(InputPoint(Input))
		Library:_Drag(FromPoint)
	end)

	Element.Value = Round(math.clamp(Element.Value, Min, Max), Decimals)
	Paint(true)
	Options.MetaLeft = Options.MetaLeft or ("Range  " .. Format(Min) .. " – " .. Format(Max))
	Options.MetaRight = Options.MetaRight or ("Default  " .. Format(Element.Value))
	return self:_Add(Element, Options)
end

function Container:AddTextbox(Options)
	local Library = self.Library
	local Name = Options.Name or "Textbox"

	local Frame = Create("Frame", { Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1 })
	self:_Label(Frame, Name, 0, 3)
	local Box = Create("Frame", { Name = "Box", Parent = Frame, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 26) }, { Corner(4) })
	local BoxStroke = Stroke()
	BoxStroke.Parent = Box
	local Input = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = Box,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = Options.Default or "",
		PlaceholderText = Options.Placeholder or "",
		ClearTextOnFocus = Options.ClearOnFocus == true,
		ClipsDescendants = true,
	})
	local Focused = false
	Library:_Painter(function()
		local Theme = Library.Theme
		Box.BackgroundColor3 = Theme.Inline
		BoxStroke.Color = Focused and Lift(Theme.Outline, 20) or Lift(Theme.Outline, -10)
		Input.TextColor3 = Theme.Font
		Input.PlaceholderColor3 = Faint(Theme, 0.55)
	end)

	local Element = { Frame = Frame, Name = Name, Value = Input.Text, Type = "Textbox" }
	function Element:Set(Value, Silent)
		Value = tostring(Value or "")
		Input.Text = Value
		self.Value = Value
		if not Silent then
			Fire(Options.Callback, Value, false)
		end
	end
	function Element:Get()
		return self.Value
	end

	Library:_Connect(Input.Focused, function()
		Focused = true
		Tween(BoxStroke, Fast, { Color = Lift(Library.Theme.Outline, 20) })
	end)
	Library:_Connect(Input.FocusLost, function(Enter)
		Focused = false
		Tween(BoxStroke, Fast, { Color = Lift(Library.Theme.Outline, -10) })
		local Value = Input.Text
		if Options.Numeric then
			local Number = tonumber(Value)
			if not Number then
				Input.Text = Element.Value
				return
			end
		end
		Element.Value = Value
		Fire(Options.Callback, Value, Enter)
	end)
	if Options.Numeric then
		Library:_Connect(Input:GetPropertyChangedSignal("Text"), function()
			local Clean = Input.Text:gsub("[^%d%.%-]", "")
			if Clean ~= Input.Text then
				Input.Text = Clean
			end
		end)
	end
	return self:_Add(Element, Options)
end

function Container:AddLabel(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	local Library = self.Library
	local Label = Text({
		Name = "Label",
		Parent = self.Items,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = Options.Text or "",
		TextSize = 10,
		TextWrapped = true,
		RichText = true,
	}, { Padding(5, 5, 0, 0) })
	Library:_Skin(Label, { TextColor3 = "Subtext" })
	local Element = { Frame = Label, Name = Options.Text }
	function Element:Set(Value)
		Label.Text = Value
		self.Name = Value
	end
	return self:_Add(Element, Options)
end

function Container:AddCaption(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	local Library = self.Library
	local First = self.Order == 0
	local Frame = Create("Frame", { Name = "Caption", Parent = self.Items, Size = UDim2.new(1, 0, 0, First and 14 or 22), BackgroundTransparency = 1 })
	local Label = Text({
		Name = "Label",
		Parent = Frame,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 12),
		Text = string.upper(Options.Text or ""),
		TextSize = 9,
		FontFace = Fonts.Bold,
	})
	Library:_Skin(Label, { TextColor3 = function(Theme)
		return Faint(Theme, 0.42)
	end })
	return self:_Add({ Frame = Frame, Name = Options.Text }, Options)
end

function Container:AddDivider()
	local Library = self.Library
	local Frame = Create("Frame", { Name = "Divider", Parent = self.Items, Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1 })
	local Rule = Line({ Name = "Line", Parent = Frame, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	Library:_Skin(Rule, { BackgroundColor3 = "Divider" })
	return self:_Add({ Frame = Frame }, {})
end

local function SegmentSlot(Index, Count)
	return UDim2.new((Index - 1) / Count, (Index - 1) * 2 / Count, 0, 0), UDim2.new(1 / Count, -2 * (Count - 1) / Count, 1, 0)
end

function Container:_Segmented(Parent, Values, Default, TextSize, OnChange)
	local Library = self.Library
	local Count = #Values
	local Buttons = {}
	local State = { Value = Default }

	local Thumb = Create("Frame", { Name = "Thumb", Parent = Parent, BorderSizePixel = 0, ZIndex = 1 }, { Corner(3) })
	local Shine = Create("UIGradient", { Rotation = 90, Parent = Thumb })

	for Index, Value in ipairs(Values) do
		local Position, Size = SegmentSlot(Index, Count)
		Buttons[Index] = {
			Value = Value,
			Index = Index,
			Button = Button({
				Name = tostring(Value),
				Parent = Parent,
				Position = Position,
				Size = Size,
				Text = tostring(Value),
				TextSize = TextSize or 10,
				ZIndex = 2,
			}),
		}
	end

	local Hovered
	local function Paint(Instant)
		local Theme = Library.Theme
		local ActiveIndex = table.find(Values, State.Value)
		Thumb.BackgroundColor3 = Theme.Accent
		Shine.Color = Sequence(Grey(255), Grey(222))
		if ActiveIndex then
			local Position, Size = SegmentSlot(ActiveIndex, Count)
			Library:_Set(Thumb, Instant, { Position = Position, Size = Size, BackgroundTransparency = 0 })
		else
			Library:_Set(Thumb, Instant, { BackgroundTransparency = 1 })
		end
		for _, Entry in ipairs(Buttons) do
			local Active = Entry.Index == ActiveIndex
			Entry.Button.FontFace = Active and Fonts.Bold or Fonts.Medium
			local Color = Active and Contrast(Theme.Accent, Theme)
				or (Hovered == Entry and Theme.Subtext:Lerp(Theme.Font, 0.45) or Faint(Theme, 0.28))
			Library:_Set(Entry.Button, Instant, { TextColor3 = Color })
		end
	end
	Library:_Painter(Paint)

	function State:Set(Value, Silent)
		if Value == self.Value then
			return
		end
		self.Value = Value
		Paint(false)
		if not Silent and OnChange then
			OnChange(Value)
		end
	end

	for _, Entry in ipairs(Buttons) do
		Library:_Connect(Entry.Button.MouseEnter, function()
			Hovered = Entry
			Paint(false)
		end)
		Library:_Connect(Entry.Button.MouseLeave, function()
			if Hovered == Entry then
				Hovered = nil
			end
			Paint(false)
		end)
		Library:_Connect(Entry.Button.Activated, function()
			Library:_Click()
			State:Set(Entry.Value)
		end)
	end
	return State
end

function Container:_SegmentBar(Parent, Props)
	local Bar = self:_Inline(Parent, Props)
	Padding(2, 2, 2, 2).Parent = Bar
	return Bar
end

function Container:AddMiniTabs(Options)
	local Library = self.Library
	local Values = Options.Tabs or Options.Options or {}
	local Frame = Create("Frame", { Name = "MiniTabs", Parent = self.Items, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 })
	local Bar = self:_SegmentBar(Frame, { Name = "Bar", Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 26) })
	local Element = { Frame = Frame, Name = Options.Name or "Tabs", Type = "MiniTabs" }
	local State = self:_Segmented(Bar, Values, Options.Default or Values[1], 10, function(Value)
		Element.Value = Value
		Fire(Options.Callback, Value)
	end)
	Element.Value = State.Value
	function Element:Set(Value, Silent)
		self.Value = Value
		State:Set(Value, Silent)
	end
	function Element:Get()
		return self.Value
	end
	if Options.Flag == nil then
		Options.Flag = false
	end
	return self:_Add(Element, Options)
end

function Container:AddChoice(Options)
	local Values = Options.Options or Options.Values or {}
	local Width = Options.Width or 168
	local Frame = Create("Frame", { Name = Options.Name or "Choice", Parent = self.Items, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 })
	self:_Label(Frame, Options.Name or "Choice", -(Width + 8))
	local Bar = self:_SegmentBar(Frame, {
		Name = "Options",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(Width, 24),
	})
	local Element = { Frame = Frame, Name = Options.Name, Type = "Choice" }
	local State = self:_Segmented(Bar, Values, Options.Default or Values[1], 10, function(Value)
		Element.Value = Value
		Fire(Options.Callback, Value)
	end)
	Element.Value = State.Value
	function Element:Set(Value, Silent)
		if not table.find(Values, Value) then
			return
		end
		self.Value = Value
		local Changed = State.Value ~= Value
		State:Set(Value, true)
		if Changed and not Silent then
			Fire(Options.Callback, Value)
		end
	end
	function Element:Get()
		return self.Value
	end
	return self:_Add(Element, Options)
end

function Container:AddSearch(Options)
	Options = Options or {}
	local Library = self.Library
	local Frame = Create("Frame", { Name = "Search", Parent = self.Items, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 })
	local Box, BoxStroke = self:_Inline(Frame, {
		Name = "Box",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 26),
	})
	local Icon = Create("ImageLabel", {
		Name = "Icon",
		Parent = Box,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		Image = Assets.Search,
		ScaleType = Enum.ScaleType.Fit,
	})
	local Input = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = Box,
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -38, 1, 0),
		PlaceholderText = Options.Placeholder or "Search...",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
	Library:_Painter(function()
		local Theme = Library.Theme
		Icon.ImageColor3 = Faint(Theme, 0.28)
		Input.TextColor3 = Theme.Font
		Input.PlaceholderColor3 = Faint(Theme, 0.55)
	end)
	Library:_Connect(Input.Focused, function()
		Tween(BoxStroke, Fast, { Color = Lift(Library.Theme.Outline, 20) })
	end)
	Library:_Connect(Input.FocusLost, function()
		Tween(BoxStroke, Fast, { Color = Lift(Library.Theme.Outline, -10) })
	end)
	Library:_Connect(Input:GetPropertyChangedSignal("Text"), function()
		Fire(Options.Callback, Input.Text)
	end)
	local Element = { Frame = Frame, Name = Options.Name or "Search" }
	function Element:Get()
		return Input.Text
	end
	return self:_Add(Element, Options)
end

function Container:AddProgressBar(Options)
	local Library = self.Library
	local Name = Options.Name or "Progress"
	local Max = Options.Max or 100
	local Suffix = Options.Suffix

	local Frame = Create("Frame", { Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 })
	self:_Label(Frame, Name, -50, 4)
	local ValueLabel = Text({
		Name = "Value",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 4),
		Size = UDim2.fromOffset(50, 14),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local TrackFrame = Line({ Name = "Track", Parent = Frame, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 3) })
	Pill().Parent = TrackFrame
	local Fill = Line({ Name = "Fill", Parent = TrackFrame, Size = UDim2.fromScale(0, 1) })
	Pill().Parent = Fill

	local Element = { Frame = Frame, Name = Name, Value = Options.Default or 0, Type = "Progress" }
	local function Paint(Instant)
		local Theme = Library.Theme
		TrackFrame.BackgroundColor3 = Theme.Inline
		Fill.BackgroundColor3 = Theme.Accent:Lerp(Theme.Background, 0.1)
		ValueLabel.TextColor3 = Theme.Subtext
		local Alpha = math.clamp(Element.Value / Max, 0, 1)
		ValueLabel.Text = Suffix and (Round(Element.Value, 1) .. Suffix) or (math.floor(Alpha * 100 + 0.5) .. "%")
		Library:_Set(Fill, Instant, { Size = UDim2.fromScale(Alpha, 1) })
	end
	Library:_Painter(Paint)
	function Element:Set(Value)
		self.Value = tonumber(Value) or 0
		Paint(not Library.Anim.Enabled)
	end
	function Element:Get()
		return self.Value
	end
	Options.Flag = false
	return self:_Add(Element, Options)
end

function Container:AddButtonRow(Options)
	local Library = self.Library
	local Buttons = Options.Buttons or Options
	local Frame = Create("Frame", { Name = "ButtonRow", Parent = self.Items, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, {
		List(Enum.FillDirection.Horizontal, 4),
	})
	for Index, Data in ipairs(Buttons) do
		local Item = Button({
			Name = Data.Name,
			Parent = Frame,
			LayoutOrder = Index,
			Size = UDim2.new(1 / #Buttons, -4 * (#Buttons - 1) / #Buttons, 1, 0),
			Text = Data.Name,
			FontFace = Fonts.Bold,
			BackgroundTransparency = 0,
		}, { Corner(4) })
		local Border = Stroke(Grey(255))
		Border.Parent = Item
		local Gradient = Create("UIGradient", { Rotation = 90, Parent = Border })
		local Hovered = false
		local function Paint(Instant)
			local Theme = Library.Theme
			Library:_Set(Item, Instant, { BackgroundColor3 = Hovered and Lift(Theme.Hover, 6) or Lift(Theme.Hover, -2), TextColor3 = Theme.Font })
			Gradient.Color = Sequence(Lift(Theme.Outline, 4), Lift(Theme.Outline, -12))
		end
		Library:_Painter(Paint)
		Library:_Connect(Item.MouseEnter, function()
			Hovered = true
			Paint(false)
		end)
		Library:_Connect(Item.MouseLeave, function()
			Hovered = false
			Paint(false)
		end)
		Library:_Connect(Item.Activated, function()
			Library:_Click()
			Fire(Data.Callback)
		end)
	end
	return self:_Add({ Frame = Frame, Name = Options.Name }, type(Options.Buttons) == "table" and Options or {})
end

function Container:AddActionBar(Options)
	local Library = self.Library
	local Actions = Options.Actions or Options
	local Frame = self:_SegmentBar(self.Items, { Name = "ActionBar", Size = UDim2.new(1, 0, 0, 28) })
	local PrimaryIndex = Options.Primary or 1
	for Index, Data in ipairs(Actions) do
		local Primary = Index == PrimaryIndex
		local Item = Button({
			Name = Data.Name,
			Parent = Frame,
			Position = (SegmentSlot(Index, #Actions)),
			Size = select(2, SegmentSlot(Index, #Actions)),
			Text = Data.Name,
			TextSize = 10,
			FontFace = Primary and Fonts.Bold or Fonts.Medium,
			BackgroundTransparency = Primary and 0 or 1,
		}, { Corner(3) })
		local Hovered = false
		local function Paint(Instant)
			local Theme = Library.Theme
			if Primary then
				Library:_Set(Item, Instant, { BackgroundColor3 = Hovered and Theme.Accent or Theme.Accent:Lerp(Theme.Background, 0.07), TextColor3 = Contrast(Theme.Accent, Theme) })
			else
				Library:_Set(Item, Instant, {
					BackgroundColor3 = Theme.Hover,
					BackgroundTransparency = Hovered and 0 or 1,
					TextColor3 = Hovered and Theme.Font or Theme.Subtext:Lerp(Theme.Font, 0.35),
				})
			end
		end
		Library:_Painter(Paint)
		Library:_Connect(Item.MouseEnter, function()
			Hovered = true
			Paint(false)
		end)
		Library:_Connect(Item.MouseLeave, function()
			Hovered = false
			Paint(false)
		end)
		Library:_Connect(Item.Activated, function()
			Library:_Click()
			Fire(Data.Callback)
		end)
	end
	return self:_Add({ Frame = Frame, Name = Options.Name }, type(Options.Actions) == "table" and Options or {})
end

function Library:_CreatePopup(Name)
	local Root = Create("Frame", {
		Name = Name,
		Parent = self.Popups,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 21,
	})
	local Glow = self:_Shadow(Root, 40, 6, 0.3, 20)
	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Root,
		Position = UDim2.fromOffset(-1, -1),
		Size = UDim2.new(1, 2, 1, 2),
		BackgroundTransparency = 1,
		ZIndex = 21,
	})
	local Surface = self:_Surface(Canvas, { ZIndex = 21 })
	Surface.Position = UDim2.fromOffset(1, 1)
	Surface.Size = UDim2.new(1, -2, 1, -2)

	local Popup = { Root = Root, Canvas = Canvas, Surface = Surface, Glow = Glow }

	function Popup.Open(Anchor, Width, Height, OnClose)
		self:_OpenPopup(Root, Anchor, function()
			Popup.Close()
			if OnClose then
				OnClose()
			end
		end)
		self:_PlacePopup(Root, Anchor, Width, Height)
		Popup.Token = nil
		Root.Visible = true
		local Info = self:_Info(0.9, "Quint", "Out")
		Canvas.GroupTransparency = 1
		Glow.ImageTransparency = 1
		Canvas.Position = UDim2.fromOffset(-1, -5)
		Tween(Canvas, Info, { GroupTransparency = 0, Position = UDim2.fromOffset(-1, -1) })
		Tween(Glow, Info, { ImageTransparency = 0.3 })
	end

	function Popup.Close()
		local Info = self:_Info(0.6, "Quint", "In")
		Tween(Canvas, Info, { GroupTransparency = 1 })
		Tween(Glow, Info, { ImageTransparency = 1 })
		local Token = {}
		Popup.Token = Token
		task.delay(Info.Time, function()
			if Popup.Token == Token and not Popup.IsOpen() then
				Root.Visible = false
			end
		end)
	end

	function Popup.IsOpen()
		return self.Popup ~= nil and self.Popup.Frame == Root
	end

	return Popup
end

function Container:AddDropdown(Options)
	local Library = self.Library
	local Name = Options.Name or "Dropdown"
	local Multi = Options.Multi == true
	local Compact = Options.Compact == true
	local Values = table.clone(Options.Options or Options.Values or {})

	local Frame = Create("Frame", {
		Name = Name,
		Parent = self.Items,
		Size = UDim2.new(1, 0, 0, Compact and 28 or 50),
		BackgroundTransparency = 1,
	})
	if Compact then
		self:_Label(Frame, Name, 0).Size = UDim2.new(0.4, 0, 1, 0)
	else
		self:_Label(Frame, Name, 0, 3)
	end
	local Box, BoxStroke = self:_Inline(Frame, {
		Class = "TextButton",
		Name = "Box",
		AnchorPoint = Compact and Vector2.new(1, 0.5) or Vector2.new(0, 0),
		Position = Compact and UDim2.new(1, 0, 0.5, 0) or UDim2.fromOffset(0, 22),
		Size = Compact and UDim2.fromOffset(Options.Width or 150, 26) or UDim2.new(1, 0, 0, 26),
		AutoButtonColor = false,
		Text = "",
	})
	local Selected = Text({
		Name = "Selected",
		Parent = Box,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, Multi and -60 or -36, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local CountLabel
	if Multi then
		CountLabel = Text({
			Name = "Count",
			Parent = Box,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -24, 0.5, 0),
			Size = UDim2.fromOffset(40, 14),
			TextSize = 10,
			FontFace = Fonts.Bold,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
	end
	local Chevron = Create("ImageLabel", {
		Name = "Chevron",
		Parent = Box,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(8, 8),
		BackgroundTransparency = 1,
		Image = Assets.Chevron,
		ScaleType = Enum.ScaleType.Fit,
	})

	local Element = { Frame = Frame, Name = Name, Type = Multi and "MultiDropdown" or "Dropdown" }
	if Multi then
		Element.Value = {}
		for _, Value in ipairs(type(Options.Default) == "table" and Options.Default or {}) do
			if table.find(Values, Value) then
				table.insert(Element.Value, Value)
			end
		end
	else
		Element.Value = Options.Default
		if Element.Value == nil then
			Element.Value = Values[1]
		end
	end

	local function Summary()
		if Multi then
			if #Element.Value == 0 then
				return Options.Placeholder or "None"
			end
			local Ordered = {}
			for _, Value in ipairs(Values) do
				if table.find(Element.Value, Value) then
					Ordered[#Ordered + 1] = tostring(Value)
				end
			end
			return table.concat(Ordered, ", ")
		end
		return Element.Value ~= nil and tostring(Element.Value) or (Options.Placeholder or "None")
	end

	local function PaintBox()
		local Theme = Library.Theme
		Selected.Text = Summary()
		Selected.TextColor3 = Theme.Subtext
		Chevron.ImageColor3 = Theme.Subtext:Lerp(Theme.Font, 0.05)
		if CountLabel then
			CountLabel.Text = tostring(#Element.Value)
			CountLabel.TextColor3 = Theme.Font
			CountLabel.Visible = #Element.Value > 0
		end
	end
	Library:_Painter(PaintBox)

	local Popup, Holder, SearchInput, SearchFrame, Empty
	local Rows = {}
	local Searchable = Options.Search == true or (Options.Search == nil and #Values > 10)
	local Query = ""

	local function Filter()
		local Needle = Query:lower()
		local Shown = 0
		for _, Row in ipairs(Rows) do
			local Match = Needle == "" or tostring(Row.Value):lower():find(Needle, 1, true) ~= nil
			Row.Button.Visible = Match
			if Match then
				Shown += 1
			end
		end
		if Empty then
			Empty.Visible = Shown == 0
		end
		if Holder then
			Holder.CanvasPosition = Vector2.zero
		end
	end

	local function IsSelected(Value)
		if Multi then
			return table.find(Element.Value, Value) ~= nil
		end
		return Element.Value == Value
	end

	local function PaintRow(Row, Hovered)
		local Theme = Library.Theme
		local Active = IsSelected(Row.Value)
		Row.Label.FontFace = Active and Fonts.Bold or Fonts.Medium
		Tween(Row.Button, Fast, {
			BackgroundColor3 = Active and Lift(Theme.Hover, 6) or Theme.Hover,
			BackgroundTransparency = (Active or Hovered) and 0 or 1,
		})
		Tween(Row.Label, Fast, { TextColor3 = Active and Emphasis(Theme) or (Hovered and Theme.Font or Theme.Subtext) })
	end

	local function Choose(Value)
		if Multi then
			local Index = table.find(Element.Value, Value)
			if Index then
				table.remove(Element.Value, Index)
			else
				table.insert(Element.Value, Value)
			end
			for _, Row in ipairs(Rows) do
				PaintRow(Row, false)
			end
			PaintBox()
			Fire(Options.Callback, table.clone(Element.Value))
		else
			Element.Value = Value
			PaintBox()
			Library:ClosePopups()
			Fire(Options.Callback, Value)
		end
	end

	local function BuildRows()
		for _, Row in ipairs(Rows) do
			Row.Button:Destroy()
		end
		table.clear(Rows)
		for Index, Value in ipairs(Values) do
			local Row = Button({
				Name = "Option",
				Parent = Holder,
				LayoutOrder = Index,
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				ZIndex = 22,
			}, { Corner(3) })
			local Label = Text({
				Name = "Label",
				Parent = Row,
				Position = UDim2.fromOffset(9, 0),
				Size = UDim2.new(1, -18, 1, 0),
				Text = tostring(Value),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 23,
			})
			local Entry = { Button = Row, Label = Label, Value = Value }
			Rows[Index] = Entry
			Row.MouseEnter:Connect(function()
				PaintRow(Entry, true)
			end)
			Row.MouseLeave:Connect(function()
				PaintRow(Entry, false)
			end)
			Row.Activated:Connect(function()
				Library:_Click()
				Choose(Value)
			end)
		end
		Filter()
	end

	local function Open()
		if not Popup then
			Popup = Library:_CreatePopup("DropdownList")
			if Searchable then
				SearchFrame = Create("Frame", {
					Name = "Search",
					Parent = Popup.Surface,
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.new(1, -8, 0, 24),
					ZIndex = 22,
				}, { Corner(3) })
				local SearchStroke = Stroke()
				SearchStroke.Parent = SearchFrame
				local Icon = Create("ImageLabel", {
					Name = "Icon",
					Parent = SearchFrame,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 8, 0.5, 0),
					Size = UDim2.fromOffset(10, 10),
					BackgroundTransparency = 1,
					Image = Assets.Search,
					ScaleType = Enum.ScaleType.Fit,
					ZIndex = 23,
				})
				SearchInput = Text({
					Class = "TextBox",
					Name = "Input",
					Parent = SearchFrame,
					Position = UDim2.fromOffset(24, 0),
					Size = UDim2.new(1, -30, 1, 0),
					PlaceholderText = Options.SearchPlaceholder or "Search...",
					ClearTextOnFocus = false,
					ClipsDescendants = true,
					ZIndex = 23,
				})
				Empty = Text({
					Name = "Empty",
					Parent = Popup.Surface,
					Position = UDim2.fromOffset(0, 32),
					Size = UDim2.new(1, 0, 0, 24),
					Text = "No results",
					TextXAlignment = Enum.TextXAlignment.Center,
					Visible = false,
					ZIndex = 22,
				})
				Library:_Skin(SearchFrame, { BackgroundColor3 = "Inline" })
				Library:_Skin(SearchStroke, { Color = "Outline" })
				Library:_Skin(Icon, { ImageColor3 = "Subtext" })
				Library:_Skin(SearchInput, { TextColor3 = "Font", PlaceholderColor3 = "Subtext" })
				Library:_Skin(Empty, { TextColor3 = "Subtext" })
				SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
					Query = SearchInput.Text
					Filter()
				end)
			end
			Holder = Create("ScrollingFrame", {
				Name = "Options",
				Parent = Popup.Surface,
				Position = UDim2.fromOffset(0, Searchable and 30 or 0),
				Size = UDim2.new(1, 0, 1, Searchable and -30 or 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 2,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ZIndex = 21,
			}, { Padding(3, 3, 3, 3), List(nil, 2) })
			BuildRows()
		end
		Holder.ScrollBarImageColor3 = Lift(Library.Theme.Outline, 18)
		for _, Row in ipairs(Rows) do
			PaintRow(Row, false)
		end
		local Visible = math.min(#Values, Options.MaxVisible or 7)
		local Height = math.max(Visible, 1) * 26 + 4 + (Searchable and 30 or 0)
		if SearchInput then
			SearchInput.Text = ""
			Query = ""
			Filter()
			task.defer(function()
				if Popup.IsOpen() then
					SearchInput:CaptureFocus()
				end
			end)
		end
		local Width = Box.AbsoluteSize.X / math.max(Library.PopupScale.Scale, 0.01)
		Popup.Open(Box, Width, Height, function()
			Tween(Chevron, Fast, { Rotation = 0 })
			Tween(BoxStroke, Fast, { Color = Lift(Library.Theme.Outline, -10) })
		end)
		Tween(Chevron, Fast, { Rotation = 180 })
		Tween(BoxStroke, Fast, { Color = Lift(Library.Theme.Outline, 20) })
	end

	Library:_Connect(Box.Activated, function()
		Library:_Click()
		if Popup and Popup.IsOpen() then
			Library:ClosePopups()
		else
			Open()
		end
	end)

	function Element:Set(Value, Silent)
		if Multi then
			local Clean = {}
			for _, Item in ipairs(type(Value) == "table" and Value or {}) do
				if table.find(Values, Item) then
					Clean[#Clean + 1] = Item
				end
			end
			self.Value = Clean
		else
			if Value ~= nil and not table.find(Values, Value) then
				return
			end
			self.Value = Value
		end
		PaintBox()
		for _, Row in ipairs(Rows) do
			PaintRow(Row, false)
		end
		if not Silent then
			Fire(Options.Callback, Multi and table.clone(self.Value) or self.Value)
		end
	end
	function Element:Get()
		return Multi and table.clone(self.Value) or self.Value
	end
	function Element:Refresh(NewValues, Keep)
		Values = table.clone(NewValues or {})
		if Popup then
			Library:ClosePopups()
			BuildRows()
		end
		if Keep then
			self:Set(self.Value, true)
		else
			self:Set(Multi and {} or Values[1], true)
		end
	end

	Options.MetaRight = Options.MetaRight or (#Values .. " options")
	return self:_Add(Element, Options)
end

function Container:AddMultiDropdown(Options)
	Options.Multi = true
	return self:AddDropdown(Options)
end

function Library:_ColorEditor(BodyParent, InputsParent, OnChange)
	local Editor = { Hue = 0, Sat = 0, Val = 1 }

	local Saturation = Create("Frame", {
		Name = "Saturation",
		Parent = BodyParent,
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundColor3 = Color3.fromHSV(0, 1, 1),
		Active = true,
	}, { Corner(4) })
	Create("Frame", {
		Name = "White",
		Parent = Saturation,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Grey(255),
		BorderSizePixel = 0,
	}, {
		Corner(4),
		Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	Create("Frame", {
		Name = "Black",
		Parent = Saturation,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Grey(0),
		BorderSizePixel = 0,
	}, {
		Corner(4),
		Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
	})
	local SatBorder = Create("Frame", { Name = "Border", Parent = Saturation, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, { Corner(4) })
	local SatStroke = Stroke()
	SatStroke.Parent = SatBorder
	local Cursor = Create("Frame", {
		Name = "Cursor",
		Parent = Saturation,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, { Pill(), Stroke(Grey(255), 2) })

	local HueBar = Create("Frame", {
		Name = "Hue",
		Parent = BodyParent,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 10, 1, 0),
		BackgroundColor3 = Grey(255),
		Active = true,
	}, { Corner(3, true) })
	local HueStroke = Stroke()
	HueStroke.Parent = HueBar
	local Keys = {}
	for Index = 0, 6 do
		Keys[#Keys + 1] = ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV((Index / 6) % 1, 1, 1))
	end
	Create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Keys), Parent = HueBar })
	local Knob = Create("Frame", {
		Name = "Knob",
		Parent = HueBar,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 4, 0, 4),
		BackgroundColor3 = Grey(255),
		ZIndex = 3,
	}, { Pill(), Stroke(Grey(13)) })

	local Fields = {}
	local Preview
	if InputsParent then
		List(Enum.FillDirection.Horizontal, 5).Parent = InputsParent
		Preview = Create("Frame", { Name = "Preview", Parent = InputsParent, LayoutOrder = 1, Size = UDim2.fromOffset(24, 24) }, { Corner(4) })
		local PreviewStroke = Stroke()
		PreviewStroke.Parent = Preview
		local function Field(Key, Width, Order, Caption)
			local Box = Create("Frame", { Name = Key, Parent = InputsParent, LayoutOrder = Order, Size = UDim2.fromOffset(Width, 24) }, { Corner(4) })
			local BoxStroke = Stroke()
			BoxStroke.Parent = Box
			local CaptionLabel
			if Caption then
				CaptionLabel = Text({
					Name = "Label",
					Parent = Box,
					Position = UDim2.fromOffset(7, 0),
					Size = UDim2.new(0, 10, 1, 0),
					Text = Caption,
					TextSize = 9,
					FontFace = Fonts.Bold,
				})
			end
			local Input = Text({
				Class = "TextBox",
				Name = "Input",
				Parent = Box,
				Position = Caption and UDim2.fromOffset(16, 0) or UDim2.new(),
				Size = Caption and UDim2.new(1, -22, 1, 0) or UDim2.fromScale(1, 1),
				TextSize = 10,
				FontFace = Caption and Fonts.Medium or Fonts.Bold,
				TextXAlignment = Caption and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center,
				ClearTextOnFocus = false,
			})
			Fields[Key] = Input
			self:_Painter(function()
				local Theme = self.Theme
				Box.BackgroundColor3 = Theme.Inline
				BoxStroke.Color = Lift(Theme.Outline, -10)
				Input.TextColor3 = Caption and Theme.Font:Lerp(Theme.Subtext, 0.35) or Theme.Font
				if CaptionLabel then
					CaptionLabel.TextColor3 = Faint(Theme, 0.47)
				end
			end)
			return Input
		end
		Field("Hex", 84, 2)
		Field("R", 43, 3, "R")
		Field("G", 43, 4, "G")
		Field("B", 43, 5, "B")
		self:_Painter(function()
			PreviewStroke.Color = Lift(self.Theme.Outline, 24)
		end)
	end

	self:_Painter(function()
		SatStroke.Color = Lift(self.Theme.Outline, -6)
		HueStroke.Color = Lift(self.Theme.Outline, -6)
	end)

	local function Paint()
		local Color = Color3.fromHSV(Editor.Hue, Editor.Sat, Editor.Val)
		Saturation.BackgroundColor3 = Color3.fromHSV(Editor.Hue, 1, 1)
		Cursor.Position = UDim2.fromScale(Editor.Sat, 1 - Editor.Val)
		Knob.Position = UDim2.fromScale(0.5, Editor.Hue)
		if Preview then
			Preview.BackgroundColor3 = Color
			Fields.Hex.Text = ToHex(Color)
			Fields.R.Text = tostring(math.floor(Color.R * 255 + 0.5))
			Fields.G.Text = tostring(math.floor(Color.G * 255 + 0.5))
			Fields.B.Text = tostring(math.floor(Color.B * 255 + 0.5))
		end
		return Color
	end

	function Editor:Set(Color, Silent)
		local H, S, V = Color:ToHSV()
		if S > 0 and V > 0 then
			self.Hue = H
		end
		self.Sat, self.Val = S, V
		local Result = Paint()
		if not Silent and OnChange then
			OnChange(Result)
		end
	end

	function Editor:Get()
		return Color3.fromHSV(self.Hue, self.Sat, self.Val)
	end

	local function Changed()
		local Color = Paint()
		if OnChange then
			OnChange(Color)
		end
	end

	local function DragSaturation(Point)
		local Pos, Size = Saturation.AbsolutePosition, Saturation.AbsoluteSize
		Editor.Sat = math.clamp((Point.X - Pos.X) / math.max(Size.X, 1), 0, 1)
		Editor.Val = 1 - math.clamp((Point.Y - Pos.Y) / math.max(Size.Y, 1), 0, 1)
		Changed()
	end
	local function DragHue(Point)
		local Pos, Size = HueBar.AbsolutePosition, HueBar.AbsoluteSize
		Editor.Hue = math.clamp((Point.Y - Pos.Y) / math.max(Size.Y, 1), 0, 0.999)
		Changed()
	end
	self:_Connect(Saturation.InputBegan, function(Input)
		if PointerTypes[Input.UserInputType] then
			DragSaturation(InputPoint(Input))
			self:_Drag(DragSaturation)
		end
	end)
	self:_Connect(HueBar.InputBegan, function(Input)
		if PointerTypes[Input.UserInputType] then
			DragHue(InputPoint(Input))
			self:_Drag(DragHue)
		end
	end)

	if Preview then
		self:_Connect(Fields.Hex.FocusLost, function()
			local Color = FromHex(Fields.Hex.Text)
			if Color then
				Editor:Set(Color)
			else
				Paint()
			end
		end)
		for _, Key in ipairs({ "R", "G", "B" }) do
			self:_Connect(Fields[Key].FocusLost, function()
				local R = tonumber(Fields.R.Text) or 0
				local G = tonumber(Fields.G.Text) or 0
				local B = tonumber(Fields.B.Text) or 0
				Editor:Set(Color3.fromRGB(math.clamp(R, 0, 255), math.clamp(G, 0, 255), math.clamp(B, 0, 255)))
			end)
		end
	end

	Paint()
	return Editor
end

function Container:AddColorPicker(Options)
	local Library = self.Library
	local Name = Options.Name or "Color"

	local Inline = Options.Inline == true
	local Frame = Button({ Name = Name, Parent = self.Items, Size = Inline and UDim2.fromOffset(28, 18) or UDim2.new(1, 0, 0, 28) })
	local Hex
	if not Inline then
		self:_Label(Frame, Name, -100)
		Hex = Text({
			Name = "Hex",
			Parent = Frame,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -36, 0.5, 0),
			Size = UDim2.fromOffset(60, 14),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
	end
	local Swatch = Create("Frame", {
		Name = "Swatch",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 14),
	}, { Corner(3) })
	local SwatchStroke = Stroke()
	SwatchStroke.Parent = Swatch

	local Element = { Frame = Frame, Name = Name, Value = Options.Default or Grey(255), Type = "ColorPicker", Inline = Inline }

	local function Paint()
		local Theme = Library.Theme
		if Hex then
			Hex.Text = ToHex(Element.Value)
			Hex.TextColor3 = Faint(Theme, 0.55)
		end
		Swatch.BackgroundColor3 = Element.Value
		SwatchStroke.Color = Lift(Theme.Outline, 24)
	end
	Library:_Painter(Paint)

	local Popup, Editor
	local function Open()
		if not Popup then
			Popup = Library:_CreatePopup("ColorPickerMenu")
			Library:_Header(Popup.Surface, Name, 22)
			local Body = Create("Frame", { Name = "Body", Parent = Popup.Surface, Position = UDim2.fromOffset(12, 42), Size = UDim2.new(1, -24, 0, 130), BackgroundTransparency = 1, ZIndex = 22 })
			local Inputs = Create("Frame", { Name = "Inputs", Parent = Popup.Surface, Position = UDim2.fromOffset(12, 180), Size = UDim2.new(1, -24, 0, 24), BackgroundTransparency = 1, ZIndex = 22 })
			Editor = Library:_ColorEditor(Body, Inputs, function(Color)
				Element.Value = Color
				Paint()
				Fire(Options.Callback, Color)
			end)
		end
		Editor:Set(Element.Value, true)
		Popup.Open(Swatch, 280, 216)
	end

	Library:_Connect(Frame.Activated, function()
		Library:_Click()
		if Popup and Popup.IsOpen() then
			Library:ClosePopups()
		else
			Open()
		end
	end)

	function Element:Set(Color, Silent)
		if typeof(Color) ~= "Color3" then
			return
		end
		self.Value = Color
		Paint()
		if Editor then
			Editor:Set(Color, true)
		end
		if not Silent then
			Fire(Options.Callback, Color)
		end
	end
	function Element:Get()
		return self.Value
	end
	return self:_Add(Element, Options)
end

local Modes = { "Toggle", "Hold", "Always" }

function Container:AddKeybind(Options)
	local Library = self.Library
	local Name = Options.Name or "Keybind"

	local Inline = Options.Inline == true
	local Frame = Create("Frame", {
		Name = Name,
		Parent = self.Items,
		Size = Inline and UDim2.fromOffset(0, 18) or UDim2.new(1, 0, 0, 28),
		AutomaticSize = Inline and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
	})
	if not Inline then
		self:_Label(Frame, Name, -80)
	end
	local Key, KeyStroke = self:_Inline(Frame, {
		Class = "TextButton",
		Name = "Key",
		AnchorPoint = Inline and Vector2.new(0, 0.5) or Vector2.new(1, 0.5),
		Position = Inline and UDim2.fromScale(0, 0.5) or UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		AutoButtonColor = false,
		TextSize = 10,
		FontFace = Fonts.Bold,
	})
	Key:FindFirstChildOfClass("UICorner"):SetAttribute("UmbRound", -2)
	Key:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 3)
	Padding(0, 0, 7, 7).Parent = Key

	local Element = {
		Frame = Frame,
		Name = Name,
		Type = "Keybind",
		Inline = Inline,
		Value = { Key = Options.Default, Mode = Options.Mode or "Toggle" },
		Active = (Options.Mode == "Always"),
		NoList = Options.NoList == true,
		Target = Options.Toggle,
	}

	local function Paint()
		local Theme = Library.Theme
		Key.TextColor3 = Library.Binding == Element and Theme.Subtext or Theme.Font
		Key.Text = Library.Binding == Element and "..." or KeyName(Element.Value.Key)
	end
	Library:_Painter(Paint)

	function Element:SetActive(Active)
		if self.Active == Active then
			return
		end
		self.Active = Active
		if self.Target and self.Target.Set then
			self.Target:Set(Active)
		end
		Fire(Options.Callback, Active)
		Library:_RefreshKeybinds()
	end

	function Element:Set(Value, Silent)
		if typeof(Value) == "EnumItem" then
			Value = { Key = Value, Mode = self.Value.Mode }
		end
		if type(Value) ~= "table" then
			return
		end
		self.Value = { Key = Value.Key, Mode = table.find(Modes, Value.Mode) and Value.Mode or self.Value.Mode }
		if self.Value.Mode == "Always" then
			self:SetActive(true)
		elseif self.Value.Mode == "Hold" then
			self:SetActive(false)
		end
		Paint()
		Library:_RefreshKeybinds()
		if not Silent then
			Fire(Options.Changed, self.Value.Key, self.Value.Mode)
		end
	end
	function Element:Get()
		return self.Value
	end
	function Element:GetKey()
		return self.Value.Key
	end

	local Menu, MenuRows
	local function OpenMenu()
		if not Menu then
			Menu = Library:_CreatePopup("KeybindModeMenu")
			local Title = Text({
				Name = "Title",
				Parent = Menu.Surface,
				Position = UDim2.fromOffset(9, 0),
				Size = UDim2.new(1, -18, 0, 20),
				Text = "MODE",
				TextSize = 9,
				FontFace = Fonts.Bold,
				ZIndex = 22,
			})
			local Rule = Line({ Name = "Line", Parent = Menu.Surface, Position = UDim2.fromOffset(8, 20), Size = UDim2.new(1, -16, 0, 1), ZIndex = 22 })
			local Holder = Create("Frame", {
				Name = "Options",
				Parent = Menu.Surface,
				Position = UDim2.fromOffset(0, 21),
				Size = UDim2.new(1, 0, 1, -21),
				BackgroundTransparency = 1,
				ZIndex = 21,
			}, { Padding(3, 3, 3, 3), List(nil, 1) })
			MenuRows = {}
			for Index, Mode in ipairs(Modes) do
				local Row = Button({ Name = Mode, Parent = Holder, LayoutOrder = Index, Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1, ZIndex = 22 }, { Corner(3) })
				local Label = Text({ Name = "Label", Parent = Row, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -18, 1, 0), Text = Mode, TextSize = 10, ZIndex = 23 })
				MenuRows[Index] = { Button = Row, Label = Label, Mode = Mode }
				Row.Activated:Connect(function()
					Library:_Click()
					Element:Set({ Key = Element.Value.Key, Mode = Mode })
					Library:ClosePopups()
				end)
			end
			Menu.Paint = function()
				local Theme = Library.Theme
				Title.TextColor3 = Faint(Theme, 0.47)
				Rule.BackgroundColor3 = Theme.Divider
				for _, Row in ipairs(MenuRows) do
					local Active = Row.Mode == Element.Value.Mode
					Row.Button.BackgroundColor3 = Lift(Theme.Hover, 6)
					Row.Button.BackgroundTransparency = Active and 0 or 1
					Row.Label.FontFace = Active and Fonts.Bold or Fonts.Medium
					Row.Label.TextColor3 = Active and Emphasis(Theme) or Faint(Theme, 0.28)
				end
			end
		end
		Menu.Paint()
		Menu.Open(Key, 100, 92)
	end

	Library:_Connect(Key.MouseButton1Click, function()
		Library:_Click()
		if Library.Binding == Element then
			return
		end
		Library:ClosePopups()
		Library.Binding = Element
		Paint()
		Tween(KeyStroke, Fast, { Color = Lift(Library.Theme.Outline, 20) })
	end)
	Library:_Connect(Key.MouseButton2Click, function()
		if Options.Modes == false then
			return
		end
		Library:_Click()
		OpenMenu()
	end)

	Element.FinishBinding = function(NewKey)
		Library.Binding = nil
		Tween(KeyStroke, Fast, { Color = Lift(Library.Theme.Outline, -10) })
		Element:Set({ Key = NewKey, Mode = Element.Value.Mode })
	end

	Library.Keybinds[#Library.Keybinds + 1] = Element
	Library:_RefreshKeybinds()
	return self:_Add(Element, Options)
end

function Container:AddToggleGroup(Options)
	local Library = self.Library
	local Name = Options.Name or "Group"

	local Frame = Create("Frame", { Name = Name, Parent = self.Items, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 })
	local GroupObject = setmetatable({}, Group)
	GroupObject.Library = Library
	GroupObject.Section = self.Section
	GroupObject.Order = 0

	local Header = Create("Frame", { Name = "Header", Parent = Frame, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 })
	local HeaderContainer = setmetatable({ Library = Library, Section = { Elements = {}, Tab = self.Section.Tab, Title = self.Section.Title }, Order = 0, Items = Header }, { __index = Container })
	local Toggle = HeaderContainer:AddToggle({
		Name = Name,
		Default = Options.Default,
		Flag = Options.Flag or (self.Section.Tab and (self.Section.Tab.Name .. "/" .. self.Section.Title .. "/" .. Name)),
		Callback = Options.Callback,
		Description = Options.Description,
	})
	Toggle.Frame.Label.Size = UDim2.new(1, -90, 1, 0)
	local CountLabel = Text({
		Name = "Count",
		Parent = Toggle.Frame,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, 0),
		Size = UDim2.fromOffset(60, 14),
		TextSize = 9,
		FontFace = Fonts.Regular,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	Library:_Skin(CountLabel, { TextColor3 = function(Theme)
		return Faint(Theme, 0.4)
	end })

	local OptionsFrame = Create("Frame", { Name = "Options", Parent = Frame, Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 2, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true })
	local Guide = Line({ Name = "Guide", Parent = OptionsFrame, Position = UDim2.fromOffset(3, 0), Size = UDim2.new(0, 1, 0, 0) })
	Library:_Skin(Guide, { BackgroundColor3 = function(Theme)
		return Lift(Theme.Outline, 0)
	end })
	local Items = Create("Frame", {
		Name = "Items",
		Parent = OptionsFrame,
		Position = UDim2.fromOffset(14, 1),
		Size = UDim2.new(1, -16, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	})
	local ItemsList = List(nil, 4)
	ItemsList.Parent = Items
	GroupObject.Items = Items
	GroupObject.Frame = Frame
	GroupObject.Toggle = Toggle
	GroupObject.Value = Toggle.Value

	local function Content()
		return ItemsList.AbsoluteContentSize.Y / math.max(ScaleOf(Items), 0.01)
	end

	local function Resize(Instant)
		local Open = Toggle.Value
		if Options.AlwaysOpen then
			Open = true
		end
		local Inner = Content()
		local Count = 0
		for _, Child in ipairs(Items:GetChildren()) do
			if Child:IsA("GuiObject") then
				Count += 1
			end
		end
		CountLabel.Text = Count == 1 and "1 option" or (Count .. " options")
		local Height = Open and (30 + Inner + 4) or 28
		local Reveal = Open and (Inner + 4) or 0
		Guide.Size = UDim2.new(0, 1, 0, math.max(Inner - 2, 0))
		if Instant then
			Frame.Size = UDim2.new(1, 0, 0, Height)
			OptionsFrame.Size = UDim2.new(1, 2, 0, Reveal)
		else
			local Info = Library:_Info(1.2, "Quint", "Out")
			Tween(Frame, Info, { Size = UDim2.new(1, 0, 0, Height) })
			Tween(OptionsFrame, Info, { Size = UDim2.new(1, 2, 0, Reveal) })
		end
	end

	Toggle.OnChanged = function(Value)
		GroupObject.Value = Value
		Resize(false)
	end
	Library:_Connect(ItemsList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Resize(true)
	end)
	task.defer(Resize, true)

	Frame.LayoutOrder = self:_Next()
	Toggle.Section = self.Section
	Toggle.Frame = Frame
	self.Section.Elements[#self.Section.Elements + 1] = Toggle
	GroupObject.Resize = Resize
	function GroupObject:Set(Value, Silent)
		Toggle:Set(Value, Silent)
	end
	function GroupObject:Get()
		return Toggle.Value
	end
	return GroupObject
end

function Library:_Card(Parent, Width, Name, ZIndex)
	local Root = Create("Frame", {
		Name = Name,
		Parent = Parent,
		Size = UDim2.fromOffset(Width, 0),
		BackgroundTransparency = 1,
		ZIndex = ZIndex or 1,
	})
	local Glow = self:_Shadow(Root, 50, 6, 0.3, 0)
	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Root,
		Position = UDim2.fromOffset(-1, -1),
		Size = UDim2.new(1, 2, 1, 2),
		BackgroundTransparency = 1,
	})
	local Surface = self:_Surface(Canvas)
	Surface.Position = UDim2.fromOffset(1, 1)
	Surface.Size = UDim2.new(1, -2, 1, -2)
	return Root, Canvas, Surface, Glow
end

function Library:_BuildTooltip()
	local Root, Canvas, Surface, Glow = self:_Card(self.Gui, 284, "InfoCard", 40)
	Root.Visible = false
	local Title = self:_Header(Surface, "")
	local Body = Text({
		Name = "Body",
		Parent = Surface,
		Position = UDim2.fromOffset(12, 41),
		Size = UDim2.new(1, -24, 0, 26),
		TextSize = 10,
		TextWrapped = true,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local MetaLeft = Text({ Name = "MetaLeft", Parent = Surface, Position = UDim2.new(0, 12, 1, -22), Size = UDim2.new(0.5, -12, 0, 14), TextSize = 10 })
	local MetaRight = Text({
		Name = "MetaRight",
		Parent = Surface,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 1, -22),
		Size = UDim2.new(0.5, -12, 0, 14),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	self:_Skin(Body, { TextColor3 = "Subtext" })
	self:_Skin(MetaLeft, { TextColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self:_Skin(MetaRight, { TextColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self.TooltipCard = { Root = Root, Canvas = Canvas, Glow = Glow, Title = Title, Body = Body, Left = MetaLeft, Right = MetaRight }
	self.TooltipScale = Create("UIScale", { Parent = Root })
end

function Library:_Tooltip(Target, Data)
	local Pending
	self:_Connect(Target.MouseEnter, function()
		if Pending then
			pcall(task.cancel, Pending)
		end
		Pending = task.delay(0.45, function()
			Pending = nil
			if not self.Destroyed and self.Visible then
				self:_ShowTooltip(Data)
			end
		end)
	end)
	self:_Connect(Target.MouseLeave, function()
		if Pending then
			pcall(task.cancel, Pending)
			Pending = nil
		end
		self:_HideTooltip()
	end)
end

function Library:_ShowTooltip(Data)
	local Card = self.TooltipCard
	local HasMeta = Data.Left ~= nil or Data.Right ~= nil
	Card.Title.Text = Data.Title or ""
	Card.Body.Text = Data.Text or ""
	Card.Left.Text = Data.Left or ""
	Card.Right.Text = Data.Right or ""
	local BodyHeight = math.max(TextHeight(Data.Text or "", 10, 260), 12)
	Card.Body.Size = UDim2.new(1, -24, 0, BodyHeight)
	local Height = 41 + BodyHeight + (HasMeta and 31 or 12)
	Card.Root.Size = UDim2.fromOffset(284, Height)

	local Scale = self.Settings.Scale
	self.TooltipScale.Scale = Scale
	local Screen, Mouse = Viewport(), MousePoint()
	local X = Mouse.X + 18
	local Y = Mouse.Y + 14
	if X + 284 * Scale > Screen.X - 8 then
		X = Mouse.X - 284 * Scale - 12
	end
	if Y + Height * Scale > Screen.Y - 8 then
		Y = Screen.Y - Height * Scale - 8
	end
	Card.Root.Position = UDim2.fromOffset(X, Y)
	Card.Root.Visible = true
	self.TooltipToken = nil
	Card.Canvas.GroupTransparency = 1
	Card.Glow.ImageTransparency = 1
	local Info = self:_Info(0.8, "Quint", "Out")
	Tween(Card.Canvas, Info, { GroupTransparency = 0 })
	Tween(Card.Glow, Info, { ImageTransparency = 0.3 })
end

function Library:_HideTooltip()
	local Card = self.TooltipCard
	if not Card or not Card.Root.Visible then
		return
	end
	local Info = self:_Info(0.5, "Quint", "In")
	Tween(Card.Canvas, Info, { GroupTransparency = 1 })
	Tween(Card.Glow, Info, { ImageTransparency = 1 })
	local Token = {}
	self.TooltipToken = Token
	task.delay(Info.Time, function()
		if self.TooltipToken == Token then
			Card.Root.Visible = false
		end
	end)
end

function Library:_BuildNotifications()
	self.NotifyHolder = Create("Frame", {
		Name = "Notifications",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 30,
	})
end

function Library:_LayoutToasts()
	local Scale = self.Settings.Scale
	local Screen = Viewport()
	local Right = self.Settings.NotifySide ~= "Left"
	local Y = Screen.Y - 16
	for Index = #self.Toasts, 1, -1 do
		local Toast = self.Toasts[Index]
		Y -= Toast.Height * Scale
		local X = Right and (Screen.X - 16 - 284 * Scale) or 16
		Toast.Target = Vector2.new(X, Y)
		if Toast.Placed then
			Tween(Toast.Root, self:_Info(1.2, "Quint", "Out"), { Position = UDim2.fromOffset(X, Y) })
		else
			Toast.Placed = true
			Toast.Root.Position = UDim2.fromOffset(X + (Right and 40 or -40), Y)
			Tween(Toast.Root, self:_Info(1.4, "Quint", "Out"), { Position = UDim2.fromOffset(X, Y) })
		end
		Y -= 10 * Scale
	end
end

function Library:Notify(Options)
	if type(Options) == "string" then
		Options = { Text = Options }
	end
	if self.Destroyed or self.NotificationsEnabled == false then
		return nil
	end
	local Duration = Options.Duration or 5
	if Options.Sound ~= false then
		self:_Play("Notify")
	end
	local BodyHeight = math.max(TextHeight(((Options.Text or ""):gsub("<[^>]+>", "")), 10, 260), 12)
	local Height = 41 + BodyHeight + 17

	local Root, Canvas, Surface, Glow = self:_Card(self.NotifyHolder, 284, "Notification", 1)
	Root.Size = UDim2.fromOffset(284, Height)
	Create("UIScale", { Parent = Root, Scale = self.Settings.Scale })
	local TitleLabel = self:_Header(Surface, Options.Title or self.Config.Title)
	if Options.Icon then
		local IconImage = self:_Icon(Options.Icon)
		if IconImage ~= "" then
			TitleLabel.Position = UDim2.fromOffset(31, 10)
			TitleLabel.Size = UDim2.new(1, -80, 0, 16)
			Create("ImageLabel", {
				Name = "Icon",
				Parent = Surface,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(12, 18),
				Size = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				Image = IconImage,
				ImageColor3 = Options.IconColor or Emphasis(self.Theme),
				ScaleType = Enum.ScaleType.Fit,
			})
		end
	end
	local Time = Text({
		Name = "Time",
		Parent = Surface,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(60, 16),
		Text = "now",
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local Body = Text({
		Name = "Body",
		Parent = Surface,
		Position = UDim2.fromOffset(12, 41),
		Size = UDim2.new(1, -24, 0, BodyHeight),
		Text = Options.Text or "",
		TextSize = 10,
		TextWrapped = true,
		RichText = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local Track = Line({ Name = "Progress", Parent = Surface, Position = UDim2.new(0, 12, 1, -9), Size = UDim2.new(1, -24, 0, 2) })
	Pill().Parent = Track
	local Fill = Line({ Name = "Fill", Parent = Track, Size = UDim2.fromScale(1, 1) })
	Pill().Parent = Fill

	local Theme = self.Theme
	Time.TextColor3 = Faint(Theme, 0.55)
	Body.TextColor3 = Theme.Subtext
	Track.BackgroundColor3 = Theme.Inline
	Fill.BackgroundColor3 = Theme.Accent

	local Toast = { Root = Root, Height = Height }
	Canvas.GroupTransparency = 1
	Glow.ImageTransparency = 1
	Tween(Canvas, self:_Info(1.2), { GroupTransparency = 0 })
	Tween(Glow, self:_Info(1.2), { ImageTransparency = 0.3 })
	task.delay(self:_Info(1.2).Time, function()
		if not Toast.Gone and Root.Parent then
			self:_Flatten(Canvas, true)
		end
	end)

	table.insert(self.Toasts, Toast)
	while #self.Toasts > 5 do
		self.Toasts[1]:Dismiss()
	end
	self:_LayoutToasts()

	local Remaining, Hovered, Started = Duration, false, os.clock()
	local Timer = Tween(Fill, TweenInfo.new(Duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })

	function Toast:Dismiss()
		if self.Gone then
			return
		end
		self.Gone = true
		Timer:Cancel()
		local Owner = self.Owner
		local Index = table.find(Owner.Toasts, self)
		if Index then
			table.remove(Owner.Toasts, Index)
		end
		if Owner.Destroyed then
			Root:Destroy()
			return
		end
		Owner:_LayoutToasts()
		local Info = Owner:_Info(1, "Quint", "In")
		Owner:_Flatten(Canvas, false)
		Tween(Canvas, Info, { GroupTransparency = 1 })
		Tween(Glow, Info, { ImageTransparency = 1 })
		task.delay(Info.Time, function()
			Root:Destroy()
		end)
	end
	Toast.Owner = self

	local Hitbox = Create("TextButton", {
		Name = "Hitbox",
		Parent = Root,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 5,
	})
	Hitbox.MouseEnter:Connect(function()
		if Toast.Gone or Hovered then
			return
		end
		Hovered = true
		Remaining -= os.clock() - Started
		Timer:Pause()
	end)
	Hitbox.MouseLeave:Connect(function()
		if Toast.Gone or not Hovered then
			return
		end
		Hovered = false
		Started = os.clock()
		Timer = Tween(Fill, TweenInfo.new(math.max(Remaining, 0.05), Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
		Timer.Completed:Once(function(State)
			if State == Enum.PlaybackState.Completed then
				Toast:Dismiss()
			end
		end)
	end)
	Hitbox.Activated:Connect(function()
		Toast:Dismiss()
	end)
	Timer.Completed:Once(function(State)
		if State == Enum.PlaybackState.Completed then
			Toast:Dismiss()
		end
	end)
	return Toast
end

function Library:_Icon(Icon)
	if type(Icon) == "number" then
		return "rbxassetid://" .. Icon
	end
	if type(Icon) == "string" and Icon ~= "" then
		if Icon:match("^%d+$") then
			return "rbxassetid://" .. Icon
		end
		return Icon
	end
	return ""
end
local function PlayerLabel(Target)
	if typeof(Target) == "Instance" and Target:IsA("Player") then
		if Target.DisplayName ~= Target.Name then
			return "<b>" .. Target.DisplayName .. "</b> " .. Dim("@" .. Target.Name, "#7A7A7A")
		end
		return "<b>" .. Target.Name .. "</b>"
	end
	return "<b>" .. tostring(Target or "Unknown") .. "</b>"
end

local function Number(Value)
	Value = tonumber(Value) or 0
	if Value == math.floor(Value) then
		return tostring(Value)
	end
	return string.format("%.1f", Value)
end

function Library:_BuildFeed()
	local Holder = Create("Frame", {
		Name = "HitFeed",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 72),
		Size = UDim2.fromOffset(600, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 30,
	}, { List(nil, 4, Enum.HorizontalAlignment.Center) })
	Create("UIScale", { Parent = Holder, Scale = self.Settings.Scale })
	self.Feed = { Holder = Holder, Entries = {}, Order = 0 }
	return self.Feed
end

function Library:NotifyDamage(Options)
	Options = Options or {}
	if self.Destroyed or self.NotificationsEnabled == false then
		return nil
	end
	local Feed = self.Feed or self:_BuildFeed()
	local Holder = Feed.Holder
	local Theme = self.Theme
	if Options.Sound == true then
		self:_Play("Notify")
	end

	local function Describe(Who, Fallback, Color)
		local IsPlayer = typeof(Who) == "Instance" and Who:IsA("Player")
		local Name = IsPlayer and Who.Name or tostring(Who or "Unknown")
		if not Color and IsPlayer and Who.Team then
			Color = Who.TeamColor.Color
		end
		return Name, Color or Fallback
	end
	local AttackerName, AttackerColor = Describe(Options.Attacker or LocalPlayer, Theme.Font, Options.AttackerColor)
	local TargetName, TargetColor = Describe(Options.Target, Theme.Font, Options.TargetColor)

	Feed.Order += 1
	local Root = Create("Frame", {
		Name = "Hit",
		Parent = Feed.Holder,
		LayoutOrder = Feed.Order,
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	})
	local Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Root,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		GroupTransparency = 1,
	}, { Corner(4), Padding(0, 0, 10, 10), List(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center) })
	local Border = Stroke(Lift(Theme.Outline, 6))
	Border.Parent = Canvas

	local function Label(Text, Color, Font, Order)
		return Text and Create("TextLabel", {
			Name = "Label",
			Parent = Canvas,
			LayoutOrder = Order,
			Size = UDim2.fromOffset(0, 26),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Text = Text,
			TextSize = 12,
			FontFace = Font,
			TextColor3 = Color,
		})
	end
	Label(AttackerName, AttackerColor, Fonts.Bold, 1)
	local IconImage = self:_Icon(Options.Icon)
	if IconImage ~= "" then
		Create("ImageLabel", {
			Name = "Icon",
			Parent = Canvas,
			LayoutOrder = 2,
			Size = UDim2.fromOffset(Options.IconWidth or 18, 16),
			BackgroundTransparency = 1,
			Image = IconImage,
			ImageColor3 = Options.IconColor or Emphasis(Theme),
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	local Middle = Options.Damage and (Number(Options.Damage) .. " dmg") or (Options.Killed and IconImage == "" and "killed") or nil
	Label(Middle, Options.Killed and Emphasis(Theme) or Faint(Theme, 0.2), Options.Killed and Fonts.Bold or Fonts.Medium, 3)
	Label(TargetName, TargetColor, Fonts.Bold, 4)

	local Entry = { Root = Root }
	table.insert(Feed.Entries, Entry)
	local function Remove(Item)
		if Item.Gone then
			return
		end
		Item.Gone = true
		local Index = table.find(Feed.Entries, Item)
		if Index then
			table.remove(Feed.Entries, Index)
		end
		local Info = self:_Info(1, "Quint", "In")
		self:_Flatten(Item.Canvas, false)
		Tween(Item.Canvas, Info, { GroupTransparency = 1 })
		task.delay(Info.Time, function()
			Item.Root:Destroy()
		end)
	end
	Entry.Canvas = Canvas
	while #Feed.Entries > (Options.Max or 6) do
		Remove(Feed.Entries[1])
	end

	Canvas.Position = UDim2.fromOffset(24, 0)
	local Info = self:_Info(1.2, "Quint", "Out")
	Tween(Canvas, Info, { GroupTransparency = 0, Position = UDim2.new() })
	task.delay(Info.Time, function()
		if not Entry.Gone and Root.Parent then
			local Width = Canvas.AbsoluteSize.X / math.max(Holder.AbsoluteSize.X / 600, 0.01)
			Canvas.AutomaticSize = Enum.AutomaticSize.None
			Canvas.Size = UDim2.new(0, math.ceil(Width), 1, 0)
			Root.AutomaticSize = Enum.AutomaticSize.None
			Root.Size = UDim2.fromOffset(math.ceil(Width), 26)
			self:_Flatten(Canvas, true)
		end
	end)
	task.delay(Options.Duration or 4, function()
		if not self.Destroyed then
			Remove(Entry)
		end
	end)
	return Entry
end
function Library:NotifyMod(Options)
	Options = Options or {}
	local Left = Options.Left == true
	local Lines = { PlayerLabel(Options.Player) .. (Left and " left your server" or (Options.Existing and " is in your server" or " joined your server")) }
	if Options.Role then
		Lines[2] = Dim(tostring(Options.Role), "#7A7A7A")
	end
	return self:Notify({
		Title = Options.Title or (Left and "Moderator left" or "Moderator detected"),
		Text = table.concat(Lines, "\n"),
		Icon = Options.Icon,
		IconColor = Options.Color,
		Duration = Options.Duration or (Left and 5 or 10),
		Sound = Options.Sound,
	})
end

function Library:WatchMods(Options)
	Options = Options or {}
	local Watch = { Mods = {}, Connections = {} }
	local UserIds = {}
	for _, Id in ipairs(Options.UserIds or {}) do
		UserIds[tonumber(Id) or Id] = true
	end
	local Groups = Options.Groups or (Options.GroupId and { { GroupId = Options.GroupId, MinRank = Options.MinRank } }) or {}
	local Notify = Options.Notify ~= false

	local function Check(Player, Existing)
		if Player == LocalPlayer then
			return
		end
		task.spawn(function()
			local Role
			if UserIds[Player.UserId] then
				Role = Options.Role or "Staff"
			end
			for _, Group in ipairs(Groups) do
				if Role then
					break
				end
				local Ok, Rank = pcall(Player.GetRankInGroup, Player, Group.GroupId)
				if Ok and Rank >= (Group.MinRank or 1) then
					local Named, Name = pcall(Player.GetRoleInGroup, Player, Group.GroupId)
					Role = Named and Name or ("Rank " .. Rank)
				end
			end
			if not Role or Watch.Stopped or self.Destroyed or not Player.Parent then
				return
			end
			Watch.Mods[Player] = Role
			if Notify then
				self:NotifyMod({ Player = Player, Role = Role, Existing = Existing })
			end
			if Options.OnJoin then
				task.spawn(Options.OnJoin, Player, Role, Existing == true)
			end
		end)
	end

	Watch.Connections[1] = self:_Connect(Players.PlayerAdded, Check)
	Watch.Connections[2] = self:_Connect(Players.PlayerRemoving, function(Player)
		local Role = Watch.Mods[Player]
		if not Role then
			return
		end
		Watch.Mods[Player] = nil
		if Notify and Options.NotifyLeave ~= false then
			self:NotifyMod({ Player = Player, Role = Role, Left = true })
		end
		if Options.OnLeave then
			task.spawn(Options.OnLeave, Player, Role)
		end
	end)
	if Options.CheckExisting ~= false then
		for _, Player in ipairs(Players:GetPlayers()) do
			Check(Player, true)
		end
	end

	function Watch:Stop()
		self.Stopped = true
		for _, Connection in ipairs(self.Connections) do
			Connection:Disconnect()
		end
		table.clear(self.Mods)
	end
	function Watch:GetMods()
		local List = {}
		for Player, Role in pairs(self.Mods) do
			List[#List + 1] = { Player = Player, Role = Role }
		end
		return List
	end
	return Watch
end

function Library:_BuildWatermark()
	local Root, Canvas, Surface, Glow = self:_Card(self.Gui, 200, "Watermark", 5)
	Root.Position = UDim2.fromOffset(16, 16)
	Root.Size = UDim2.fromOffset(200, 30)
	Root.Visible = self.Config.Watermark
	Glow.ImageTransparency = 0.35
	Create("UIScale", { Parent = Root, Scale = 0.85 })
	self.WatermarkUi = { Canvas = Canvas, Glow = Glow }
	self.WatermarkShown = self.Config.Watermark
	local Highlight = Line({ Name = "Highlight", Parent = Surface, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 0, 1), BackgroundColor3 = Grey(255) })
	Create("UIGradient", { Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.88),
		NumberSequenceKeypoint.new(1, 1),
	}), Parent = Highlight })

	local Content = Create("Frame", {
		Name = "Content",
		Parent = Surface,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 9, nil, Enum.VerticalAlignment.Center), Padding(0, 0, 11, 12) })

	local Order = 0
	local function Item(Class, Props)
		Order += 1
		Props.Parent = Content
		Props.LayoutOrder = Order
		if Class == "Text" then
			return Text(Props)
		end
		return Create(Class, Props)
	end
	local function Sep()
		local Rule = Item("Frame", { Name = "Sep", Size = UDim2.fromOffset(1, 12), BorderSizePixel = 0 })
		self:_Skin(Rule, { BackgroundColor3 = function(Theme)
			return Lift(Theme.Outline, -4)
		end })
	end

	local Logo = Item("ImageLabel", { Name = "Logo", Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, Image = Assets.Logo, ScaleType = Enum.ScaleType.Fit })
	local Title = Item("Text", { Name = "Title", Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, Text = self.Config.Title, TextSize = 12, FontFace = Fonts.Bold, RichText = true })
	Sep()
	local User = Item("Text", { Name = "User", Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, Text = LocalPlayer.Name, RichText = true })
	Sep()
	local Fps = Item("Text", { Name = "Fps", Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, RichText = true })
	Sep()
	local Ping = Item("Text", { Name = "Ping", Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, RichText = true })
	Sep()
	local Clock = Item("Text", { Name = "Time", Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, RichText = true })

	local DimColor = "#5C5C5C"
	self:_Painter(function()
		local Theme = self.Theme
		Logo.ImageColor3 = Emphasis(Theme)
		Title.TextColor3 = Emphasis(Theme)
		User.TextColor3 = Theme.Font:Lerp(Theme.Subtext, 0.1)
		Fps.TextColor3 = User.TextColor3
		Ping.TextColor3 = User.TextColor3
		Clock.TextColor3 = Theme.Subtext:Lerp(Theme.Font, 0.2)
		DimColor = ToHex(Faint(Theme, 0.6))
	end)

	for _, Label in ipairs({ Title, User, Fps, Ping, Clock }) do
		Label.TextSize = Label == Title and 12 or 11
	end

	self:_Connect(Content:GetPropertyChangedSignal("AbsoluteSize"), function()
		local Scale = math.max(ScaleOf(Content), 0.01)
		Root.Size = UDim2.fromOffset(Content.AbsoluteSize.X / Scale, 30)
	end)

	local Frames, Elapsed = 0, 0
	self:_Connect(RunService.RenderStepped, function(Delta)
		Frames += 1
		Elapsed += Delta
		if Elapsed < 0.5 or not Root.Visible then
			return
		end
		local Rate = math.floor(Frames / Elapsed + 0.5)
		Frames, Elapsed = 0, 0
		local Network = 0
		pcall(function()
			Network = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)
		end)
		Fps.Text = Rate .. Dim(" fps", DimColor)
		Ping.Text = Network .. Dim(" ms", DimColor)
		Clock.Text = os.date("%I:%M %p"):gsub("^0", "")
	end)

	self.WatermarkFrame = Root
	self.WatermarkTitle = Title
	self:_MakeMovable(Root)
end

function Library:SetWatermark(Visible, Title)
	if Visible ~= nil then
		self.WatermarkShown = Visible == true
		self:_Present(self.WatermarkFrame, self.WatermarkUi.Canvas, self.WatermarkUi.Glow, 0.35, self.WatermarkShown)
	end
	if Title then
		self.WatermarkTitle.Text = Title
	end
end

function Library:_BuildKeybindList()
	local Root, Canvas, Surface, Glow = self:_Card(self.Gui, 214, "KeybindList", 5)
	Root.AnchorPoint = Vector2.new(0, 0.5)
	Root.Position = UDim2.new(0, 16, 0.45, 0)
	Root.Visible = false
	Create("UIScale", { Parent = Root, Scale = 0.85 })
	self:_Header(Surface, "Keybind List")
	local Entries = Create("Frame", {
		Name = "Entries",
		Parent = Surface,
		Position = UDim2.fromOffset(12, 41),
		Size = UDim2.new(1, -24, 0, 0),
		BackgroundTransparency = 1,
	}, { List(nil, 2) })
	local MetaLeft = Text({ Name = "MetaLeft", Parent = Surface, Position = UDim2.new(0, 12, 1, -22), Size = UDim2.new(0.5, -12, 0, 14), TextSize = 10 })
	local MetaRight = Text({
		Name = "MetaRight",
		Parent = Surface,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 1, -22),
		Size = UDim2.new(0.5, -12, 0, 14),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	self:_Skin(MetaLeft, { TextColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self:_Skin(MetaRight, { TextColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self.KeybindListUi = { Root = Root, Canvas = Canvas, Glow = Glow, Entries = Entries, Left = MetaLeft, Right = MetaRight, Rows = {} }
	self.KeybindListEnabled = self.Config.KeybindList
	self:_MakeMovable(Root)
	self:_Painter(function()
		self:_RefreshKeybinds()
	end)
	self:_BindKeybinds()
end

function Library:_RefreshKeybinds()
	local Ui = self.KeybindListUi
	if not Ui then
		return
	end
	for _, Row in ipairs(Ui.Rows) do
		Row:Destroy()
	end
	table.clear(Ui.Rows)

	local Theme = self.Theme
	local Bound, Active = 0, 0
	for _, Bind in ipairs(self.Keybinds) do
		if Bind.Value.Key and not Bind.NoList then
			Bound += 1
			if Bind.Active then
				Active += 1
			end
			local Row = Create("Frame", { Name = "Entry", Parent = Ui.Entries, LayoutOrder = Bound, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1 })
			Text({
				Name = "Name",
				Parent = Row,
				Size = UDim2.new(1, -90, 1, 0),
				Text = Bind.Name,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = Bind.Active and Theme.Font or Theme.Subtext,
			})
			Text({
				Name = "Mode",
				Parent = Row,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(44, 18),
				Text = Bind.Value.Mode,
				TextSize = 10,
				TextColor3 = Faint(Theme, 0.55),
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			Text({
				Name = "Key",
				Parent = Row,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -50, 0, 0),
				Size = UDim2.fromOffset(40, 18),
				Text = KeyName(Bind.Value.Key),
				TextSize = 10,
				FontFace = Fonts.Bold,
				TextColor3 = Bind.Active and Theme.Font or Theme.Subtext,
				TextXAlignment = Enum.TextXAlignment.Right,
			})
			Ui.Rows[#Ui.Rows + 1] = Row
		end
	end
	Ui.Left.Text = Active .. " active"
	Ui.Right.Text = Bound .. " bound"
	local Height = 41 + math.max(Bound * 20 - 2, 0) + 31
	Ui.Entries.Size = UDim2.new(1, -24, 0, math.max(Bound * 20 - 2, 0))
	if Ui.Root.Visible then
		Tween(Ui.Root, self:_Info(1, "Quint", "Out"), { Size = UDim2.fromOffset(214, Height) })
	else
		Ui.Root.Size = UDim2.fromOffset(214, Height)
	end
	self:_Present(Ui.Root, Ui.Canvas, Ui.Glow, 0.3, self.KeybindListEnabled and Bound > 0)
end

local MouseKeys = {
	[Enum.UserInputType.MouseButton2] = Enum.KeyCode.Unknown,
	[Enum.UserInputType.MouseButton3] = Enum.KeyCode.Unknown,
}

local function InputKey(Input)
	if Input.UserInputType == Enum.UserInputType.Keyboard then
		return Input.KeyCode
	elseif MouseKeys[Input.UserInputType] then
		return Input.UserInputType
	end
	return nil
end

function Library:_BindKeybinds()
	self:_Connect(UserInputService.InputBegan, function(Input, Processed)
		local Binding = self.Binding
		if Binding then
			local Key = InputKey(Input)
			if not Key then
				return
			end
			if Key == Enum.KeyCode.Escape or Key == Enum.KeyCode.Backspace then
				Key = nil
			end
			task.defer(Binding.FinishBinding, Key)
			return
		end
		if Processed then
			return
		end
		local Key = InputKey(Input)
		if not Key then
			return
		end
		for _, Bind in ipairs(self.Keybinds) do
			if Bind.Value.Key == Key then
				local Mode = Bind.Value.Mode
				if Mode == "Toggle" then
					local Current = Bind.Active
					if Bind.Target and Bind.Target.Value ~= nil then
						Current = Bind.Target.Value == true
						Bind.Active = Current
					end
					Bind:SetActive(not Current)
				elseif Mode == "Hold" then
					Bind:SetActive(true)
				end
			end
		end
	end)
	self:_Connect(UserInputService.InputEnded, function(Input)
		local Key = InputKey(Input)
		if not Key then
			return
		end
		for _, Bind in ipairs(self.Keybinds) do
			if Bind.Value.Key == Key and Bind.Value.Mode == "Hold" then
				Bind:SetActive(false)
			end
		end
	end)
end

function Library:SetKeybindList(Visible)
	self.KeybindListEnabled = Visible
	self:_RefreshKeybinds()
end

local TargetHUD = {}
TargetHUD.__index = TargetHUD

local SessionPanel = {}
SessionPanel.__index = SessionPanel

local function Clock(Seconds)
	Seconds = math.max(math.floor(Seconds), 0)
	local Hours = Seconds // 3600
	local Minutes = (Seconds % 3600) // 60
	if Hours > 0 then
		return string.format("%dh %02dm", Hours, Minutes)
	end
	return string.format("%dm %02ds", Minutes, Seconds % 60)
end

local function Compact(Value)
	if type(Value) ~= "number" then
		return tostring(Value)
	end
	local Size = math.abs(Value)
	if Size >= 1e9 then
		return string.format("%.1fB", Value / 1e9)
	elseif Size >= 1e6 then
		return string.format("%.1fM", Value / 1e6)
	elseif Size >= 1e4 then
		return string.format("%.1fK", Value / 1e3)
	elseif Value == math.floor(Value) then
		return tostring(Value)
	end
	return string.format("%.1f", Value)
end

function Library:AddSession(Options)
	Options = Options or {}
	local Session = setmetatable({ Library = self, Stats = {}, Items = {}, Start = os.clock(), Paused = 0 }, SessionPanel)

	local Root = Create("Frame", {
		Name = "Session",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = Options.Position or UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(Options.Width or 230, 0),
		BackgroundTransparency = 1,
		Visible = Options.Visible ~= false,
		ZIndex = 5,
	})
	Session.Scale = Create("UIScale", { Parent = Root, Scale = Options.Scale or 1 })
	local Glow = self:_Shadow(Root, 60, 0, 0.35, 0)
	local Surface = Create("Frame", {
		Name = "Surface",
		Parent = Root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Grey(255),
	}, { Corner(5), Padding(9, 10, 12, 12), List(nil, 8) })
	local Fill = Create("UIGradient", { Rotation = 90, Parent = Surface })
	local Border = Stroke(Grey(255))
	Border.Parent = Surface
	local BorderGradient = Create("UIGradient", { Rotation = 90, Parent = Border })

	local Header = Create("Frame", { Name = "Header", Parent = Surface, LayoutOrder = 10, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1 })
	local Title = Text({ Name = "Title", Parent = Header, Size = UDim2.fromScale(0.6, 1), Text = Options.Title or "SESSION", TextSize = 11, FontFace = Fonts.Bold })
	local Timer = Text({
		Name = "Time",
		Parent = Header,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.4, 1),
		TextSize = 10,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local SubTitle = Text({ Name = "Game", Parent = Surface, LayoutOrder = 15, Size = UDim2.new(1, 0, 0, 12), TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Text = Options.Subtitle or "" })
	SubTitle.Visible = (Options.Subtitle or "") ~= ""
	local TopLine = Line({ Name = "Line", Parent = Surface, LayoutOrder = 20 })

	local Grid = Create("Frame", { Name = "Stats", Parent = Surface, LayoutOrder = 30, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, {
		Create("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 34), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local ItemsLine = Line({ Name = "Line", Parent = Surface, LayoutOrder = 40 })
	local ItemsHeader = Create("Frame", { Name = "ItemsHeader", Parent = Surface, LayoutOrder = 50, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1 })
	local ItemsTitle = Text({ Name = "Title", Parent = ItemsHeader, Size = UDim2.fromScale(0.6, 1), Text = Options.ItemsTitle or "ITEMS", TextSize = 9, FontFace = Fonts.Bold })
	local ItemsCount = Text({ Name = "Count", Parent = ItemsHeader, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.4, 1), TextSize = 9, FontFace = Fonts.Bold, TextXAlignment = Enum.TextXAlignment.Right })
	local ItemList = Create("Frame", { Name = "Items", Parent = Surface, LayoutOrder = 60, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, { List(nil, 3) })

	Session.Root = Root
	Session.Ui = {
		Timer = Timer, Grid = Grid, ItemList = ItemList, ItemsLine = ItemsLine, ItemsHeader = ItemsHeader, ItemsCount = ItemsCount, SubTitle = SubTitle,
	}
	Session.MaxItems = Options.MaxItems or 8

	Session.Painter = self:_Painter(function()
		local Theme = self.Theme
		Fill.Color = Sequence(Lift(Theme.Main, 1), Theme.Main:Lerp(Theme.Background, 0.95))
		BorderGradient.Color = Sequence(Lift(Theme.Outline, 4), Lift(Theme.Outline, -14))
		Title.TextColor3 = Faint(Theme, 0.4)
		Timer.TextColor3 = Theme.Font
		SubTitle.TextColor3 = Faint(Theme, 0.25)
		TopLine.BackgroundColor3 = Lift(Theme.Divider, -2)
		ItemsLine.BackgroundColor3 = Lift(Theme.Divider, -2)
		ItemsTitle.TextColor3 = Faint(Theme, 0.4)
		ItemsCount.TextColor3 = Faint(Theme, 0.25)
		for _, Stat in ipairs(Session.Stats) do
			Stat.Label.TextColor3 = Faint(Theme, 0.3)
			Stat.Value.TextColor3 = Stat.Color or Emphasis(Theme)
		end
		for _, Item in ipairs(Session.Items) do
			Item.Name.TextColor3 = Theme.Font
			Item.Count.TextColor3 = Faint(Theme, 0.2)
		end
	end)

	for _, Stat in ipairs(Options.Stats or { { "Wins", 0 }, { "Losses", 0 } }) do
		Session:AddStat(Stat[1] or Stat.Name, Stat[2] or Stat.Value or 0, Stat.Color)
	end
	if Options.WinRate ~= false and Session:_Find("Wins") and Session:_Find("Losses") then
		Session:AddStat("Win rate", "0%")
		Session.AutoRate = true
		Session:_Rate()
	end
	for _, Item in ipairs(Options.Items or {}) do
		Session:SetItem(Item[1] or Item.Name, Item[2] or Item.Count or 1)
	end
	Session:_LayoutItems()

	self:_Fit(Root, Surface, 0)
	if Options.Draggable ~= false then
		self:_MakeMovable(Root)
	end
	self.Maid:Give(Root)

	local function Tick()
		Timer.Text = Clock(Session:GetTime())
	end
	Tick()
	task.spawn(function()
		while Root.Parent and not self.Destroyed do
			task.wait(1)
			if Root.Visible then
				Tick()
			end
		end
	end)
	Glow.Visible = true
	return Session
end

function SessionPanel:_Find(Name)
	for _, Stat in ipairs(self.Stats) do
		if Stat.Key == Name then
			return Stat
		end
	end
end

function SessionPanel:_Rate()
	if not self.AutoRate then
		return
	end
	local Wins, Losses = self:_Find("Wins"), self:_Find("Losses")
	local Total = (tonumber(Wins.Raw) or 0) + (tonumber(Losses.Raw) or 0)
	local Rate = Total > 0 and math.floor((tonumber(Wins.Raw) or 0) / Total * 100 + 0.5) or 0
	local Stat = self:_Find("Win rate")
	Stat.Raw = Rate
	Stat.Value.Text = Rate .. "%"
end

function SessionPanel:AddStat(Name, Value, Color)
	local Existing = self:_Find(Name)
	if Existing then
		self:Set(Name, Value)
		return Existing
	end
	local Cell = Create("Frame", { Name = Name, Parent = self.Ui.Grid, LayoutOrder = #self.Stats + 1, BackgroundTransparency = 1 })
	local Label = Text({ Name = "Label", Parent = Cell, Size = UDim2.new(1, 0, 0, 12), Text = Name, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd })
	local ValueLabel = Text({ Name = "Value", Parent = Cell, Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 18), Text = Compact(Value), TextSize = 15, FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	local Theme = self.Library.Theme
	Label.TextColor3 = Faint(Theme, 0.3)
	ValueLabel.TextColor3 = Color or Emphasis(Theme)
	local Stat = { Key = Name, Raw = Value, Frame = Cell, Label = Label, Value = ValueLabel, Color = Color }
	self.Stats[#self.Stats + 1] = Stat
	return Stat
end

function SessionPanel:Set(Name, Value)
	local Stat = self:_Find(Name) or self:AddStat(Name, Value)
	Stat.Raw = Value
	Stat.Value.Text = Compact(Value)
	if Name == "Wins" or Name == "Losses" then
		self:_Rate()
	end
	return self
end

function SessionPanel:Increment(Name, Amount)
	local Stat = self:_Find(Name)
	return self:Set(Name, (Stat and tonumber(Stat.Raw) or 0) + (Amount or 1))
end

function SessionPanel:Get(Name)
	local Stat = self:_Find(Name)
	return Stat and Stat.Raw
end

function SessionPanel:RemoveStat(Name)
	for Index, Stat in ipairs(self.Stats) do
		if Stat.Key == Name then
			Stat.Frame:Destroy()
			table.remove(self.Stats, Index)
			return self
		end
	end
	return self
end

function SessionPanel:SetItem(Name, Count)
	Count = Count or 1
	for Index, Item in ipairs(self.Items) do
		if Item.Key == Name then
			if Count <= 0 then
				Item.Frame:Destroy()
				table.remove(self.Items, Index)
			else
				Item.Raw = Count
				Item.Count.Text = "x" .. Compact(Count)
			end
			self:_LayoutItems()
			return self
		end
	end
	if Count <= 0 then
		return self
	end
	local Row = Create("Frame", { Name = Name, Parent = self.Ui.ItemList, LayoutOrder = #self.Items + 1, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1 })
	local NameLabel = Text({ Name = "Name", Parent = Row, Size = UDim2.new(1, -50, 1, 0), Text = Name, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd })
	local CountLabel = Text({ Name = "Count", Parent = Row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 50, 1, 0), Text = "x" .. Compact(Count), TextSize = 10, FontFace = Fonts.Bold, TextXAlignment = Enum.TextXAlignment.Right })
	local Theme = self.Library.Theme
	NameLabel.TextColor3 = Theme.Font
	CountLabel.TextColor3 = Faint(Theme, 0.2)
	self.Items[#self.Items + 1] = { Key = Name, Raw = Count, Frame = Row, Name = NameLabel, Count = CountLabel }
	self:_LayoutItems()
	return self
end

function SessionPanel:AddItem(Name, Amount)
	for _, Item in ipairs(self.Items) do
		if Item.Key == Name then
			return self:SetItem(Name, Item.Raw + (Amount or 1))
		end
	end
	return self:SetItem(Name, Amount or 1)
end

function SessionPanel:RemoveItem(Name)
	return self:SetItem(Name, 0)
end

function SessionPanel:_LayoutItems()
	local Ui = self.Ui
	local Has = #self.Items > 0
	Ui.ItemsLine.Visible = Has
	Ui.ItemsHeader.Visible = Has
	Ui.ItemList.Visible = Has
	local Total = 0
	for Index, Item in ipairs(self.Items) do
		Total += Item.Raw
		Item.Frame.Visible = Index > #self.Items - self.MaxItems
	end
	Ui.ItemsCount.Text = tostring(Compact(Total))
end

function SessionPanel:GetTime()
	return os.clock() - self.Start
end

function SessionPanel:SetSubtitle(Value)
	self.Ui.SubTitle.Text = Value or ""
	self.Ui.SubTitle.Visible = (Value or "") ~= ""
	return self
end

function SessionPanel:Reset()
	self.Start = os.clock()
	for _, Stat in ipairs(self.Stats) do
		if type(Stat.Raw) == "number" then
			Stat.Raw = 0
			Stat.Value.Text = "0"
		end
	end
	self:_Rate()
	for _, Item in ipairs(self.Items) do
		Item.Frame:Destroy()
	end
	table.clear(self.Items)
	self:_LayoutItems()
	self.Ui.Timer.Text = Clock(0)
	return self
end

function SessionPanel:SetVisible(Visible)
	self.Root.Visible = Visible
	return self
end

function SessionPanel:Toggle()
	return self:SetVisible(not self.Root.Visible)
end

function SessionPanel:Destroy()
	self.Root:Destroy()
	local Index = table.find(self.Library.Painters, self.Painter)
	if Index then
		table.remove(self.Library.Painters, Index)
	end
end
function Library:AddTargetHUD(Options)
	Options = Options or {}
	local Hud = setmetatable({ Library = self, Bars = {}, Stats = {}, Order = 0 }, TargetHUD)

	local Root = Create("Frame", {
		Name = "TargetHUD",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = Options.Position or UDim2.new(0.5, 0, 0.62, 0),
		Size = UDim2.fromOffset(264, 0),
		BackgroundTransparency = 1,
		Visible = Options.Visible ~= false,
		ZIndex = 5,
	})
	Hud.Scale = Create("UIScale", { Parent = Root, Scale = Options.Scale or 1 })
	Hud.Glow = self:_Shadow(Root, 60, 0, 0.35, 0)
	Hud.Canvas = Create("CanvasGroup", {
		Name = "Canvas",
		Parent = Root,
		Position = UDim2.fromOffset(-1, -1),
		Size = UDim2.new(1, 2, 1, 2),
		BackgroundTransparency = 1,
	})
	local Surface = Create("Frame", {
		Name = "Surface",
		Parent = Hud.Canvas,
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Grey(255),
	}, { Corner(5), Padding(8, 9, 12, 12), List(nil, 8) })
	local Fill = Create("UIGradient", { Rotation = 90, Parent = Surface })
	local Border = Stroke(Grey(255))
	Border.Parent = Surface
	local BorderGradient = Create("UIGradient", { Rotation = 90, Parent = Border })

	local Header = Create("Frame", { Name = "Header", Parent = Surface, LayoutOrder = 10, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1 })
	local Title = Text({ Name = "Title", Parent = Header, Size = UDim2.fromScale(0.5, 1), Text = Options.Title or "TARGET", TextSize = 11, FontFace = Fonts.Bold })
	local State = Text({
		Name = "State",
		Parent = Header,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.5, 1),
		Text = "none",
		TextSize = 9,
		FontFace = Fonts.Bold,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local PlayerRow = Create("Frame", { Name = "Player", Parent = Surface, LayoutOrder = 20, Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1 })
	local Avatar = Create("ImageLabel", { Name = "Avatar", Parent = PlayerRow, Size = UDim2.fromOffset(38, 38) }, { Corner(5) })
	local AvatarStroke = Stroke()
	AvatarStroke.Parent = Avatar
	local DisplayName = Text({ Name = "DisplayName", Parent = PlayerRow, Position = UDim2.fromOffset(48, 2), Size = UDim2.new(1, -138, 0, 16), Text = "No target", TextSize = 12, FontFace = Fonts.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	local Username = Text({ Name = "Username", Parent = PlayerRow, Position = UDim2.fromOffset(48, 20), Size = UDim2.new(1, -138, 0, 14), TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd })
	local Distance = Text({ Name = "Distance", Parent = PlayerRow, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(86, 16), TextSize = 12, FontFace = Fonts.Bold, RichText = true, TextXAlignment = Enum.TextXAlignment.Right })
	local Team = Text({ Name = "Team", Parent = PlayerRow, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 20), Size = UDim2.fromOffset(86, 14), TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right })

	local Bars = Create("Frame", { Name = "Bars", Parent = Surface, LayoutOrder = 30, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, { List(nil, 6) })
	local ScoreLine = Line({ Name = "Line", Parent = Surface, LayoutOrder = 40 })

	local Score = Create("Frame", { Name = "Score", Parent = Surface, LayoutOrder = 50, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 })
	local Me = Text({ Name = "Me", Parent = Score, Size = UDim2.new(0.4, 0, 0, 18), TextSize = 13, FontFace = Fonts.Bold, RichText = true })
	local ScoreLabel = Text({ Name = "Label", Parent = Score, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.3, 0, 0, 18), Text = "KILLS", FontFace = Fonts.Bold, TextXAlignment = Enum.TextXAlignment.Center })
	local Them = Text({ Name = "Them", Parent = Score, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.4, 0, 0, 18), TextSize = 13, FontFace = Fonts.Bold, RichText = true, TextXAlignment = Enum.TextXAlignment.Right })
	local Split = Create("Frame", { Name = "Split", Parent = Score, Position = UDim2.new(0, 0, 1, -4), Size = UDim2.new(1, 0, 0, 4), BackgroundTransparency = 1 })
	local MeFill = Line({ Name = "MeFill", Parent = Split, Size = UDim2.new(0.5, -1, 1, 0) })
	Corner(2, true).Parent = MeFill
	local ThemFill = Line({ Name = "ThemFill", Parent = Split, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, -1, 1, 0) })
	Corner(2, true).Parent = ThemFill
	local StatsLine = Line({ Name = "Line", Parent = Surface, LayoutOrder = 60 })

	local Stats = Create("Frame", { Name = "Stats", Parent = Surface, LayoutOrder = 70, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1 }, {
		List(Enum.FillDirection.Horizontal, 9, nil, Enum.VerticalAlignment.Center),
	})

	Hud.Root = Root
	Hud.Ui = {
		State = State, Avatar = Avatar, DisplayName = DisplayName, Username = Username, Distance = Distance, Team = Team,
		BarHolder = Bars, Score = Score, ScoreLine = ScoreLine, Me = Me, Them = Them, ScoreLabel = ScoreLabel,
		MeFill = MeFill, ThemFill = ThemFill, StatsHolder = Stats, StatsLine = StatsLine,
	}
	Hud.ScoreData = { Me = 0, Them = 0, MeColor = nil, ThemColor = nil, Visible = Options.Score ~= false }

	Hud.Painter = self:_Painter(function()
		local Theme = self.Theme
		Fill.Color = Sequence(Lift(Theme.Main, 1), Theme.Main:Lerp(Theme.Background, 0.95))
		BorderGradient.Color = Sequence(Lift(Theme.Outline, 4), Lift(Theme.Outline, -14))
		Title.TextColor3 = Faint(Theme, 0.4)
		State.TextColor3 = Theme.Font
		Avatar.BackgroundColor3 = Theme.Inline
		AvatarStroke.Color = Lift(Theme.Outline, -10)
		DisplayName.TextColor3 = Emphasis(Theme)
		Username.TextColor3 = Faint(Theme, 0.18)
		Distance.TextColor3 = Emphasis(Theme)
		Team.TextColor3 = Faint(Theme, 0.18)
		ScoreLine.BackgroundColor3 = Lift(Theme.Divider, -2)
		StatsLine.BackgroundColor3 = Lift(Theme.Divider, -2)
		ScoreLabel.TextColor3 = Faint(Theme, 0.4)
		Hud:_PaintScore()
		for _, Bar in ipairs(Hud.Bars) do
			Bar:_Paint(true)
		end
		for _, Stat in ipairs(Hud.Stats) do
			Stat:_Paint()
		end
	end)

	for _, Bar in ipairs(Options.Bars or { { Name = "Health", Max = 100, Value = 100 } }) do
		Hud:AddBar(Bar.Name, Bar)
	end
	for _, Stat in ipairs(Options.Stats or {}) do
		Hud:AddStat(Stat[1] or Stat.Key, Stat[2] or Stat.Value)
	end
	Hud:_PaintScore()
	Hud:_Layout()
	self:_Fit(Root, Surface, 0)
	if Options.Draggable ~= false then
		self:_MakeMovable(Root)
	end
	self.Maid:Give(Root)
	if Root.Visible then
		self:_Flatten(Hud.Canvas, true)
	end
	return Hud
end

function TargetHUD:_Layout()
	local Ui = self.Ui
	Ui.Score.Visible = self.ScoreData.Visible
	Ui.ScoreLine.Visible = self.ScoreData.Visible
	Ui.StatsHolder.Visible = #self.Stats > 0
	Ui.StatsLine.Visible = #self.Stats > 0
	Ui.BarHolder.Visible = #self.Bars > 0
end

function TargetHUD:SetTarget(Player)
	local Ui = self.Ui
	if typeof(Player) ~= "Instance" or not Player:IsA("Player") then
		self.Target = nil
		Ui.DisplayName.Text = "No target"
		Ui.Username.Text = ""
		Ui.Avatar.Image = ""
		Ui.Team.Text = ""
		Ui.Distance.Text = ""
		self:SetState("none")
		return
	end
	if self.Target ~= Player then
		self.Target = Player
		local Info = self.Library:_Info(1.4, "Quint", "Out")
		for _, Label in ipairs({ Ui.DisplayName, Ui.Username, Ui.Team }) do
			Label.TextTransparency = 1
			Tween(Label, Info, { TextTransparency = 0 })
		end
		Ui.Avatar.ImageTransparency = 1
		Tween(Ui.Avatar, Info, { ImageTransparency = 0 })
	end
	Ui.DisplayName.Text = Player.DisplayName
	Ui.Username.Text = "@" .. Player.Name
	Ui.Avatar.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", Player.UserId)
	Ui.Team.Text = Player.Team and Player.Team.Name or ""
	self:SetState("locked")
end

function TargetHUD:SetState(Value)
	self.Ui.State.Text = tostring(Value)
end

function TargetHUD:SetDistance(Studs)
	if not Studs then
		self.Ui.Distance.Text = ""
		return
	end
	self.Ui.Distance.Text = string.format("%.1f", Studs) .. Dim(" studs")
end

function TargetHUD:SetTeam(Value)
	self.Ui.Team.Text = tostring(Value or "")
end

local Bar = {}
Bar.__index = Bar

function TargetHUD:AddBar(Name, Options)
	Options = Options or {}
	local Library = self.Library
	self.Order += 1
	local Count = Options.Segments or 24
	local Frame = Create("Frame", { Name = Name, Parent = self.Ui.BarHolder, LayoutOrder = Options.Order or self.Order, Size = UDim2.new(1, 0, 0, 25), BackgroundTransparency = 1 })
	local Label = Text({ Name = "Label", Parent = Frame, Size = UDim2.new(0.5, 0, 0, 14), Text = Name, TextSize = 10 })
	local Value = Text({
		Name = "Value",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.5, 0, 0, 14),
		TextSize = 10,
		FontFace = Fonts.Bold,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local Track = Create("Frame", { Name = "Bar", Parent = Frame, Position = UDim2.new(0, 0, 1, -7), Size = UDim2.new(1, 0, 0, 7), BackgroundTransparency = 1 })
	local Segments = {}
	for Index = 1, Count do
		Segments[Index] = Line({
			Name = "Segment",
			Parent = Track,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new((Index - 1) / Count, 1, 0.5, 0),
			Size = UDim2.new(1 / Count, -2, 0.72, 0),
		})
		Corner(2, true).Parent = Segments[Index]
	end
	local Object = setmetatable({
		Hud = self,
		Library = Library,
		Name = Name,
		Frame = Frame,
		LabelText = Label,
		ValueText = Value,
		Segments = Segments,
		Value = Options.Value or 0,
		Max = Options.Max or 100,
		Color = Options.Color,
		Lit = -1,
	}, Bar)
	self.Bars[#self.Bars + 1] = Object
	Object:_Paint(true)
	self:_Layout()
	return Object
end

function Bar:_Paint(Instant)
	local Theme = self.Library.Theme
	local Color = self.Color or Theme.Accent
	local Count = #self.Segments
	self.LabelText.TextColor3 = Theme.Subtext:Lerp(Theme.Font, 0.2)
	self.ValueText.TextColor3 = Emphasis(Theme)
	self.ValueText.Text = tostring(math.floor(self.Value + 0.5)) .. Dim(" / " .. tostring(math.floor(self.Max + 0.5)))
	local Alpha = self.Max > 0 and math.clamp(self.Value / self.Max, 0, 1) or 0
	local Filled = math.clamp(math.floor(Alpha * Count + 0.5), 0, Count)
	if Filled == 0 and Alpha > 0 then
		Filled = 1
	end
	self.Lit = Filled
	local Base = Color:Lerp(Theme.Background, 0.53)
	for Index, Segment in ipairs(self.Segments) do
		local Target, Height
		if Index < Filled then
			Target, Height = Base:Lerp(Color, (Index - 1) / math.max(Filled - 1, 1) * 0.9), 0.72
		elseif Index == Filled then
			Target, Height = Color, 1
		else
			Target, Height = Theme.Hover, 0.72
		end
		self.Library:_Set(Segment, Instant, { BackgroundColor3 = Target, Size = UDim2.new(1 / Count, -2, Height, 0) })
	end
end

function Bar:Set(Value, Max)
	self.Value = tonumber(Value) or 0
	if Max then
		self.Max = tonumber(Max) or self.Max
	end
	self:_Paint(false)
end

function Bar:SetColor(Color)
	self.Color = Color
	self:_Paint(false)
end

function Bar:SetName(Name)
	self.Name = Name
	self.LabelText.Text = Name
end

function Bar:SetVisible(Visible)
	self.Frame.Visible = Visible
end

function Bar:Remove()
	local Bars = self.Hud.Bars
	local Index = table.find(Bars, self)
	if Index then
		table.remove(Bars, Index)
	end
	self.Frame:Destroy()
	self.Hud:_Layout()
end

function TargetHUD:GetBar(Name)
	for _, Item in ipairs(self.Bars) do
		if Item.Name == Name then
			return Item
		end
	end
	return nil
end

function TargetHUD:SetBar(Name, Value, Max)
	local Item = self:GetBar(Name)
	if Item then
		Item:Set(Value, Max)
	end
	return Item
end

function TargetHUD:SetBarColor(Name, Color)
	local Item = self:GetBar(Name)
	if Item then
		Item:SetColor(Color)
	end
	return Item
end

function TargetHUD:_PaintScore()
	local Ui, Data = self.Ui, self.ScoreData
	local Theme = self.Library.Theme
	local MeColor = Data.MeColor or Theme.Accent
	local ThemColor = Data.ThemColor or Lift(Theme.Outline, 6)
	Ui.Me.TextColor3 = Emphasis(Theme)
	Ui.Them.TextColor3 = Theme.Subtext:Lerp(Theme.Font, 0.4)
	Ui.Me.Text = Dim(Data.MeLabel or "You") .. "  " .. tostring(Data.Me)
	Ui.Them.Text = tostring(Data.Them) .. "  " .. Dim(Data.ThemLabel or "Them")
	local Total = Data.Me + Data.Them
	local Share = Total > 0 and Data.Me / Total or 0.5
	Tween(Ui.MeFill, Fast, { Size = UDim2.new(Share, -1, 1, 0), BackgroundColor3 = MeColor })
	Tween(Ui.ThemFill, Fast, { Size = UDim2.new(1 - Share, -1, 1, 0), BackgroundColor3 = ThemColor })
end

function TargetHUD:SetScore(Me, Them)
	self.ScoreData.Me = tonumber(Me) or 0
	self.ScoreData.Them = tonumber(Them) or 0
	self:_PaintScore()
end

function TargetHUD:SetScoreColors(MeColor, ThemColor)
	self.ScoreData.MeColor = MeColor
	self.ScoreData.ThemColor = ThemColor
	self:_PaintScore()
end

function TargetHUD:SetScoreLabels(Label, MeLabel, ThemLabel)
	if Label then
		self.Ui.ScoreLabel.Text = Label
	end
	self.ScoreData.MeLabel = MeLabel or self.ScoreData.MeLabel
	self.ScoreData.ThemLabel = ThemLabel or self.ScoreData.ThemLabel
	self:_PaintScore()
end

function TargetHUD:ShowScore(Visible)
	self.ScoreData.Visible = Visible
	self:_Layout()
end

local Stat = {}
Stat.__index = Stat

function TargetHUD:AddStat(Key, Value)
	local Library = self.Library
	local Holder = self.Ui.StatsHolder
	local Index = #self.Stats + 1
	local Separator
	if Index > 1 then
		Separator = Line({ Name = "Sep", Parent = Holder, LayoutOrder = Index * 2 - 1, Size = UDim2.fromOffset(1, 10) })
	end
	local Label = Text({
		Name = Key,
		Parent = Holder,
		LayoutOrder = Index * 2,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		TextSize = 10,
		FontFace = Fonts.Bold,
		RichText = true,
	})
	local Object = setmetatable({ Hud = self, Library = Library, Key = Key, Value = Value, Label = Label, Separator = Separator }, Stat)
	self.Stats[Index] = Object
	Object:_Paint()
	self:_Layout()
	return Object
end

function Stat:_Paint()
	local Theme = self.Library.Theme
	self.Label.TextColor3 = Theme.Font
	self.Label.Text = Dim(self.Key) .. "  " .. tostring(self.Value)
	if self.Separator then
		self.Separator.BackgroundColor3 = Lift(Theme.Outline, -6)
	end
end

function Stat:Set(Value)
	self.Value = Value
	self:_Paint()
end

function Stat:Remove()
	local Stats = self.Hud.Stats
	local Index = table.find(Stats, self)
	if Index then
		table.remove(Stats, Index)
	end
	self.Label:Destroy()
	if self.Separator then
		self.Separator:Destroy()
	elseif Stats[1] and Stats[1].Separator then
		Stats[1].Separator:Destroy()
		Stats[1].Separator = nil
	end
	self.Hud:_Layout()
end

function TargetHUD:GetStat(Key)
	for _, Item in ipairs(self.Stats) do
		if Item.Key == Key then
			return Item
		end
	end
	return nil
end

function TargetHUD:SetStat(Key, Value)
	local Item = self:GetStat(Key) or self:AddStat(Key, Value)
	Item:Set(Value)
	return Item
end

function TargetHUD:Show()
	self.Library:_Present(self.Root, self.Canvas, self.Glow, 0.35, true)
end

function TargetHUD:Hide()
	self.Library:_Present(self.Root, self.Canvas, self.Glow, 0.35, false)
end

function TargetHUD:SetScale(Scale)
	self.Scale.Scale = Scale
end

function TargetHUD:Destroy()
	local Painters = self.Library.Painters
	local Index = table.find(Painters, self.Painter)
	if Index then
		table.remove(Painters, Index)
	end
	self.Library.Maid:Take(self.Root)
	self.Root:Destroy()
	table.clear(self.Bars)
	table.clear(self.Stats)
end

local WeatherRoles = {
	Snow = { Speed = { 28, 70 }, Size = { 2, 5 }, Fade = { 0.25, 0.7 } },
	Rain = { Speed = { 650, 950 }, Size = { 12, 20 }, Fade = { 0.55, 0.8 } },
	Star = { Speed = { 3, 9 }, Size = { 1, 3 }, Fade = { 0.1, 0.55 } },
	Meteor = { Speed = { 900, 1400 }, Size = { 90, 170 }, Fade = { 0, 0.15 } },
}

local WeatherKinds = {
	Snow = { { "Snow", 70 } },
	Rain = { { "Rain", 90 } },
	["Shooting stars"] = { { "Star", 40 }, { "Meteor", 14 } },
}

local WeatherOrder = { "Off", "Snow", "Rain", "Shooting stars" }
local RainSlant = 0.16
local MeteorTail = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.75, 0.65),
	NumberSequenceKeypoint.new(1, 0),
})

function Library:_BuildWeather()
	self.WeatherLayer = Create("Frame", {
		Name = "Weather",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 0,
	})
	self.Particles = {}
	self.WeatherAlpha = 0
	self.WeatherCount = 0
	self:_Connect(RunService.RenderStepped, function(Delta)
		self:_StepWeather(math.min(Delta, 0.1))
	end)
end

function Library:_SpawnParticle(Particle, Screen, Anywhere)
	local Role = Particle.Role
	local Spec = WeatherRoles[Role]
	local Random = math.random
	local Object = Particle.Object
	Particle.Speed = Spec.Speed[1] + Random() * (Spec.Speed[2] - Spec.Speed[1])
	Particle.Size = Spec.Size[1] + Random() * (Spec.Size[2] - Spec.Size[1])
	Particle.Fade = Spec.Fade[1] + Random() * (Spec.Fade[2] - Spec.Fade[1])
	Particle.Phase = Random() * math.pi * 2
	Particle.Sway = 8 + Random() * 18
	Particle.Rate = 0.6 + Random() * 1.4
	Particle.Wait = 0
	Particle.X = Random() * (Screen.X + 80) - 40
	Particle.Y = Anywhere and Random() * Screen.Y or -Particle.Size - Random() * 60
	Particle.Tail.Enabled = Role == "Meteor"
	Object.AnchorPoint = Vector2.zero
	if Role == "Snow" or Role == "Star" then
		local Size = Role == "Star" and math.floor(Particle.Size + 0.5) or Particle.Size
		Object.Size = UDim2.fromOffset(Size, Size)
		Object.Rotation = 0
		Particle.Corner.CornerRadius = UDim.new(1, 0)
	elseif Role == "Rain" then
		Object.Size = UDim2.fromOffset(1, Particle.Size)
		Object.Rotation = -math.deg(math.atan(RainSlant))
		Particle.Corner.CornerRadius = UDim.new(0, 0)
	else
		local Angle = math.rad(24 + Random() * 16)
		Particle.Direction = Vector2.new(math.cos(Angle), math.sin(Angle))
		Particle.X = Random() * Screen.X * 0.9 - Screen.X * 0.2
		Particle.Y = -20 - Random() * 160
		Particle.Wait = Anywhere and Random() * 2.5 or 0.3 + Random() * 2.2
		Object.AnchorPoint = Vector2.new(0.5, 0.5)
		Object.Size = UDim2.fromOffset(Particle.Size, 2)
		Object.Rotation = math.deg(Angle)
		Particle.Corner.CornerRadius = UDim.new(1, 0)
		Particle.Tail.Transparency = MeteorTail
	end
end

function Library:SetWeather(Kind, Color)
	if not WeatherKinds[Kind] then
		Kind = "Off"
	end
	self.Settings.Weather = Kind
	if Color ~= nil then
		self.Settings.WeatherColor = typeof(Color) == "Color3" and Color or nil
	end
	if Kind == "Off" then
		return
	end
	self.WeatherDrawn = Kind
	self.WeatherTint = nil
	local Screen, Index = Viewport(), 0
	for _, Group in ipairs(WeatherKinds[Kind]) do
		for _ = 1, Group[2] do
			Index += 1
			local Particle = self.Particles[Index]
			if not Particle then
				local Object = Line({ Name = "Particle", Parent = self.WeatherLayer, BackgroundColor3 = Grey(255), BackgroundTransparency = 1 })
				Particle = {
					Object = Object,
					Corner = Create("UICorner", { Parent = Object }),
					Tail = Create("UIGradient", { Parent = Object, Enabled = false }),
				}
				self.Particles[Index] = Particle
			end
			Particle.Role = Group[1]
			Particle.Object.Visible = true
			self:_SpawnParticle(Particle, Screen, true)
		end
	end
	for Extra = Index + 1, #self.Particles do
		self.Particles[Extra].Object.Visible = false
	end
	self.WeatherCount = Index
end

function Library:SetWeatherColor(Color)
	self.Settings.WeatherColor = typeof(Color) == "Color3" and Color or nil
end

function Library:_StepWeather(Delta)
	local Active = self.Visible and WeatherKinds[self.Settings.Weather] ~= nil
	local Target = Active and 1 or 0
	local Alpha = self.WeatherAlpha
	if Alpha == Target then
		if Target == 0 then
			if self.WeatherLayer.Visible then
				self.WeatherLayer.Visible = false
			end
			return
		end
	else
		local Rate = Delta / math.max(self.Anim.Enabled and self.Anim.Speed * 2.4 or 0, 0.001)
		Alpha = Target > Alpha and math.min(Alpha + Rate, 1) or math.max(Alpha - Rate, 0)
		self.WeatherAlpha = Alpha
	end
	if self.WeatherCount == 0 then
		return
	end
	self.WeatherLayer.Visible = true
	local Screen, Clock = Viewport(), os.clock()
	local Color = self.Settings.WeatherColor or self.Theme.Font
	local Recolor = Color ~= self.WeatherTint
	self.WeatherTint = Color
	for Index = 1, self.WeatherCount do
		local Particle = self.Particles[Index]
		local Object, Role = Particle.Object, Particle.Role
		local X, Strength = Particle.X, 1
		if Role == "Meteor" then
			if Particle.Wait > 0 then
				Particle.Wait -= Delta
				if Object.Visible then
					Object.Visible = false
				end
				continue
			else
				if not Object.Visible then
					Object.Visible = true
				end
				local Step = Particle.Direction * Particle.Speed * Delta
				Particle.X += Step.X
				Particle.Y += Step.Y
				X = Particle.X
				if Particle.Y > Screen.Y + Particle.Size or X > Screen.X + Particle.Size then
					self:_SpawnParticle(Particle, Screen, false)
					Strength = 0
				end
			end
		else
			Particle.Y += Particle.Speed * Delta
			if Role == "Snow" then
				X += math.sin(Clock * 0.9 + Particle.Phase) * Particle.Sway
			elseif Role == "Rain" then
				Particle.X += Particle.Speed * RainSlant * Delta
				X = Particle.X
			else
				Strength = 0.55 + 0.45 * math.sin(Clock * Particle.Rate + Particle.Phase)
			end
			if Particle.Y > Screen.Y + 20 or X > Screen.X + 60 then
				self:_SpawnParticle(Particle, Screen, false)
			end
		end
		Object.Position = UDim2.fromOffset(X, Particle.Y)
		if Recolor then
			Object.BackgroundColor3 = Color
		end
		Object.BackgroundTransparency = 1 - (1 - Particle.Fade) * Alpha * Strength
	end
end

function Library:_RunPainters()
	for _, Paint in ipairs(self.Painters) do
		Paint(true)
	end
end

function Library:SetTheme(Slot, Color)
	if type(Slot) == "string" and Presets[Slot] and Color == nil then
		self.Preset = Slot
		for Key, Value in next, Presets[Slot] do
			self.Theme[Key] = Value
		end
	elseif type(Slot) == "table" then
		for Key, Value in next, Slot do
			if typeof(Value) == "Color3" and self.Theme[Key] then
				self.Theme[Key] = Value
			end
		end
	elseif type(Slot) == "string" and typeof(Color) == "Color3" and self.Theme[Slot] then
		self.Theme[Slot] = Color
	else
		return
	end
	self:ClosePopups()
	self:_RunPainters()
	if self.OnThemeChanged then
		self.OnThemeChanged()
	end
end

function Library:GetTheme()
	return table.clone(self.Theme)
end

function Library:SetRounding(Radius)
	Radius = math.clamp(tonumber(Radius) or 5, 0, 12)
	self.Rounding = Radius
	Rounding.Value = Radius
	if not self.Gui then
		return
	end
	for _, Object in ipairs(self.Gui:GetDescendants()) do
		if Object:IsA("UICorner") then
			local Offset = Object:GetAttribute("UmbRound")
			if Offset then
				Object.CornerRadius = UDim.new(0, math.max(Radius + Offset, 0))
			end
		end
	end
end

function Library:SetFont(Name)
	local Family = FontFamilies[Name]
	if not Family then
		return
	end
	self.FontName = Name
	SetFontFamily(Family)
	if not self.Gui then
		return
	end
	for _, Object in ipairs(self.Gui:GetDescendants()) do
		if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
			local Current = Object.FontFace
			Object.FontFace = Font.new(Family, Current.Weight, Current.Style)
		end
	end
end

function Library:_ThemeData()
	return {
		Theme = Encode(self.Theme),
		Rounding = self.Rounding,
		Font = self.FontName,
		Preset = self.Preset,
	}
end

function Library:_ApplyThemeData(Data, Initial)
	if type(Data) ~= "table" then
		return false
	end
	local Colors = type(Data.Theme) == "table" and Data.Theme or Data
	for _, Slot in ipairs(Slots) do
		if typeof(Colors[Slot]) == "Color3" then
			self.Theme[Slot] = Colors[Slot]
		end
	end
	if type(Data.Preset) == "string" and Presets[Data.Preset] then
		self.Preset = Data.Preset
	end
	if Initial then
		if tonumber(Data.Rounding) then
			self.Rounding = math.clamp(tonumber(Data.Rounding), 0, 12)
			Rounding.Value = self.Rounding
		end
		if FontFamilies[Data.Font] then
			self.FontName = Data.Font
			SetFontFamily(FontFamilies[Data.Font])
		end
		return true
	end
	if tonumber(Data.Rounding) then
		self:SetRounding(Data.Rounding)
	end
	if FontFamilies[Data.Font] then
		self:SetFont(Data.Font)
	end
	self:SetTheme(self.Theme)
	return true
end

function Library:SaveTheme()
	return WriteJson(self:_Path("theme.json"), self:_ThemeData())
end

function Library:ExportTheme()
	local Ok, Source = pcall(HttpService.JSONEncode, HttpService, self:_ThemeData())
	return Ok and Source or nil
end

function Library:ImportTheme(Source)
	local Ok, Data = pcall(HttpService.JSONDecode, HttpService, Source)
	if not Ok or type(Data) ~= "table" then
		return false
	end
	return self:_ApplyThemeData(Decode(Data), false)
end

function Library:_ConfigFolder()
	return self:_Path("configs")
end

function Library:_ConfigPath(Name)
	return self:_ConfigFolder() .. "/" .. Name .. ".json"
end

local function CleanName(Name)
	Name = tostring(Name or ""):gsub("[^%w%s%-_%.]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	return Name
end

function Library:SaveConfig(Name)
	Name = CleanName(Name)
	if Name == "" then
		return false, "Enter a config name"
	end
	local Values = {}
	for Flag, Element in next, self.Flags do
		if Element.Get then
			Values[Flag] = Encode(Element:Get())
		end
	end
	local Ok = WriteJson(self:_ConfigPath(Name), { Saved = os.time(), Flags = Values })
	return Ok, Ok and nil or "Your executor can't write files"
end

function Library:LoadConfig(Name)
	Name = CleanName(Name)
	local Data = ReadJson(self:_ConfigPath(Name))
	if type(Data) ~= "table" or type(Data.Flags) ~= "table" then
		return false, "Config not found"
	end
	for Flag, Value in next, Data.Flags do
		local Element = self.Flags[Flag]
		if Element and Element.Set then
			pcall(Element.Set, Element, Decode(Value))
		end
	end
	return true
end

function Library:DeleteConfig(Name)
	Name = CleanName(Name)
	if not Files.Delete then
		return false
	end
	local Ok = pcall(Files.Delete, self:_ConfigPath(Name))
	if Ok and self:GetAutoload() == Name then
		self:SetAutoload(nil)
	end
	return Ok
end

function Library:ListConfigs()
	local Result = {}
	if not (Files.List and Files.IsFolder) then
		return Result
	end
	local Folder = self:_ConfigFolder()
	local Ok, Exists = pcall(Files.IsFolder, Folder)
	if not Ok or not Exists then
		return Result
	end
	local ListOk, Paths = pcall(Files.List, Folder)
	if not ListOk then
		return Result
	end
	for _, Path in ipairs(Paths) do
		local Name = tostring(Path):match("([^/\\]+)%.json$")
		if Name then
			local Data = ReadJson(self:_ConfigPath(Name))
			Result[#Result + 1] = { Name = Name, Saved = type(Data) == "table" and tonumber(Data.Saved) or 0 }
		end
	end
	table.sort(Result, function(A, B)
		return A.Saved > B.Saved
	end)
	return Result
end

function Library:GetAutoload()
	if not (Files.Read and Files.Exists) then
		return nil
	end
	local Path = self:_Path("autoload.txt")
	local Ok, Exists = pcall(Files.Exists, Path)
	if not Ok or not Exists then
		return nil
	end
	local ReadOk, Name = pcall(Files.Read, Path)
	Name = ReadOk and CleanName(Name) or ""
	return Name ~= "" and Name or nil
end

function Library:SetAutoload(Name)
	local Path = self:_Path("autoload.txt")
	if Name then
		if Files.Write then
			EnsureFolder(self.Config.Folder)
			pcall(Files.Write, Path, CleanName(Name))
		end
	elseif Files.Delete and Files.Exists then
		local Ok, Exists = pcall(Files.Exists, Path)
		if Ok and Exists then
			pcall(Files.Delete, Path)
		end
	end
end

function Library:_SaveSettings()
	local Token = {}
	self.SaveToken = Token
	task.delay(0.4, function()
		if self.SaveToken ~= Token or self.Destroyed then
			return
		end
		WriteJson(self:_Path("settings.json"), Encode({
			Settings = self.Settings,
			Anim = self.Anim,
			ToggleKey = self.Config.ToggleKey,
			Watermark = self.WatermarkShown,
			KeybindList = self.KeybindListEnabled,
			Notifications = self.NotificationsEnabled ~= false,
		}))
	end)
end

function Library:SetNotifySide(Side)
	self.Settings.NotifySide = Side == "Left" and "Left" or "Right"
	self:_LayoutToasts()
end

function Library:_LoadSettings()
	local Data = ReadJson(self:_Path("settings.json"))
	Data = type(Data) == "table" and Decode(Data) or {}
	if type(Data.Settings) == "table" then
		for Key, Value in next, Data.Settings do
			if Key ~= "Scale" and Key ~= "Sounds" and self.Settings[Key] ~= nil and type(Value) == type(self.Settings[Key]) then
				self.Settings[Key] = Value
			end
		end
	end
	if type(Data.Settings) == "table" and typeof(Data.Settings.WeatherColor) == "Color3" then
		self.Settings.WeatherColor = Data.Settings.WeatherColor
	end
	if type(Data.Anim) == "table" then
		for Key, Value in next, Data.Anim do
			if self.Anim[Key] ~= nil and type(Value) == type(self.Anim[Key]) then
				self.Anim[Key] = Value
			end
		end
	end
	if typeof(Data.ToggleKey) == "EnumItem" then
		self.Config.ToggleKey = Data.ToggleKey
	end
	if type(Data.Watermark) == "boolean" then
		self:SetWatermark(Data.Watermark)
	end
	if type(Data.KeybindList) == "boolean" then
		self.KeybindListEnabled = Data.KeybindList
	end
	if type(Data.Notifications) == "boolean" then
		self.NotificationsEnabled = Data.Notifications
	end

	self:SetScale(self.Settings.Scale)
	self:SetSize(self.Settings.Width, self.Settings.Height, true)
	self:SetWeather(self.Settings.Weather)
	self:SetRounding(self.Rounding)
	self:_RefreshKeybinds()

	local Ui = self.SettingsUi
	if Ui then
		Ui.Key:Set({ Key = self.Config.ToggleKey, Mode = "Toggle" }, true)
		Ui.Draggable:Set(self.Settings.Draggable, true)
		Ui.Blur:Set(self.Settings.Blur, true)
		Ui.Weather:Set(self.Settings.Weather, true)
		Ui.WeatherColor:Set(self.Settings.WeatherColor or self.Theme.Font, true)
		Ui.Animations:Set(self.Anim.Enabled, true)
		Ui.Speed:Set(self.Anim.Speed, true)
		Ui.Easing:Set(self.Anim.Easing, true)
		Ui.Style:Set(self.Anim.Style, true)
		Ui.Direction:Set(self.Anim.Direction, true)
		Ui.Watermark:Set(self.WatermarkShown, true)
		Ui.KeybindList:Set(self.KeybindListEnabled, true)
		Ui.Notifications:Set(self.NotificationsEnabled ~= false, true)
		Ui.Side:Set(self.Settings.NotifySide, true)
	end

	local Autoload = self:GetAutoload()
	if Autoload then
		task.delay(1, function()
			if self.Destroyed then
				return
			end
			if self:LoadConfig(Autoload) then
				self:Notify({ Title = "Config", Text = "Autoloaded " .. Autoload .. "." })
			end
		end)
	end
end

function Library:_BuildPreview(Parent)
	local Preview = Create("Frame", {
		Name = "Preview",
		Parent = Parent,
		Size = UDim2.new(1, 0, 0, 74),
		ClipsDescendants = true,
	}, { Corner(5) })
	local PreviewStroke = Stroke()
	PreviewStroke.Parent = Preview
	local Bar = Create("Frame", { Name = "TopBar", Parent = Preview, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1 })
	local Title = Text({ Name = "Title", Parent = Bar, Position = UDim2.fromOffset(9, 0), Size = UDim2.fromOffset(60, 20), Text = self.Config.Title, TextSize = 9, FontFace = Fonts.Bold })
	local TabA = Text({ Name = "Tab", Parent = Bar, Position = UDim2.fromOffset(78, 0), Size = UDim2.fromOffset(30, 20), Text = "Main", TextSize = 8, FontFace = Fonts.Bold })
	local TabB = Text({ Name = "Tab", Parent = Bar, Position = UDim2.fromOffset(110, 0), Size = UDim2.fromOffset(30, 20), Text = "Misc", TextSize = 8 })
	local Underline = Line({ Name = "Underline", Parent = Bar, Position = UDim2.new(0, 78, 1, -1), Size = UDim2.fromOffset(20, 1) })
	local TopLine = Line({ Name = "Line", Parent = Preview, Position = UDim2.fromOffset(0, 20) })

	local Card = Create("Frame", { Name = "Card", Parent = Preview, Position = UDim2.fromOffset(9, 29), Size = UDim2.new(0.5, -13, 0, 36) }, { Corner(4) })
	local CardStroke = Stroke()
	CardStroke.Parent = Card
	local CardText = Text({ Name = "Label", Parent = Card, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -30, 0.5, 0), Text = "Enabled", TextSize = 8 })
	local Box = Create("Frame", { Name = "Box", Parent = Card, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.25, 0), Size = UDim2.fromOffset(8, 8) }, { Corner(2, true) })
	local Track = Line({ Name = "Track", Parent = Card, Position = UDim2.new(0, 8, 0.75, -1), Size = UDim2.new(1, -16, 0, 3) })
	Pill().Parent = Track
	local Fill = Line({ Name = "Fill", Parent = Track, Size = UDim2.fromScale(0.62, 1) })
	Pill().Parent = Fill

	local Other = Create("Frame", { Name = "Card", Parent = Preview, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 29), Size = UDim2.new(0.5, -13, 0, 36) }, { Corner(4) })
	local OtherStroke = Stroke()
	OtherStroke.Parent = Other
	local OtherText = Text({ Name = "Label", Parent = Other, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 0.5, 0), Text = "Disabled", TextSize = 8 })
	local Button_ = Create("Frame", { Name = "Button", Parent = Other, Position = UDim2.new(0, 8, 0.5, 2), Size = UDim2.new(1, -16, 0, 11) }, { Corner(3) })

	self:_Painter(function()
		local Theme = self.Theme
		Preview.BackgroundColor3 = Theme.Background
		PreviewStroke.Color = Theme.Outline
		Title.TextColor3 = Emphasis(Theme)
		TabA.TextColor3 = Emphasis(Theme)
		TabB.TextColor3 = Faint(Theme, 0.28)
		Underline.BackgroundColor3 = Theme.Accent
		TopLine.BackgroundColor3 = Theme.Divider
		Card.BackgroundColor3 = Theme.Main
		Other.BackgroundColor3 = Theme.Main
		CardStroke.Color = Theme.Outline
		OtherStroke.Color = Theme.Outline
		CardText.TextColor3 = Theme.Font
		OtherText.TextColor3 = Theme.Subtext
		Box.BackgroundColor3 = Theme.Accent
		Track.BackgroundColor3 = Theme.Inline
		Fill.BackgroundColor3 = Theme.Accent
		Button_.BackgroundColor3 = Theme.Hover
	end)
	return Preview
end

function Library:_Raw(SectionObject, Height, Name)
	SectionObject.Order += 1
	return Create("Frame", {
		Name = Name or "Row",
		Parent = SectionObject.Items,
		LayoutOrder = SectionObject.Order,
		Size = UDim2.new(1, 0, 0, Height),
		BackgroundTransparency = 1,
	})
end

function Library:_Link(Parent, Label, Order, Callback)
	local Link = Button({
		Name = Label,
		Parent = Parent,
		LayoutOrder = Order,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = Label,
		TextSize = 10,
	})
	local Hovered = false
	local function Paint()
		Link.TextColor3 = Hovered and self.Theme.Font or Faint(self.Theme, 0.3)
	end
	Link.MouseEnter:Connect(function()
		Hovered = true
		Paint()
	end)
	Link.MouseLeave:Connect(function()
		Hovered = false
		Paint()
	end)
	Link.Activated:Connect(function()
		self:_Click()
		Callback()
	end)
	Paint()
	return Link, Paint
end

function Library:_BuildSettings()
	local SettingsTab = setmetatable({}, Tab)
	SettingsTab.Library = self
	SettingsTab.Name = "__Settings"
	SettingsTab.Sections = {}
	SettingsTab.Order = 0
	SettingsTab.Page, SettingsTab.Columns = self:_NewPage("__Settings")
	SettingsTab.Paint = function() end
	self.SettingsTab = SettingsTab

	local function Save()
		self:_SaveSettings()
	end
	local Ui = {}
	self.SettingsUi = Ui

	local Menu = SettingsTab:AddSection({ Title = "Menu", Side = "Left" })
	Menu:AddCaption("General")
	Ui.Key = Menu:AddKeybind({
		Name = "Menu keybind",
		Default = self.Config.ToggleKey,
		NoList = true,
		Modes = false,
		Flag = false,
		Changed = function(Key)
			if Key and typeof(Key) == "EnumItem" and Key.EnumType == Enum.KeyCode then
				self.Config.ToggleKey = Key
				Save()
			else
				Ui.Key:Set({ Key = self.Config.ToggleKey, Mode = "Toggle" }, true)
			end
		end,
	})
	Ui.Draggable = Menu:AddToggle({ Name = "Draggable", Default = true, Flag = false, Callback = function(Value)
		self.Settings.Draggable = Value
		Save()
	end })
	Ui.Blur = Menu:AddToggle({ Name = "Blur background", Flag = false, Callback = function(Value)
		self.Settings.Blur = Value
		self:_UpdateBlur()
		Save()
	end })
	Ui.Weather = Menu:AddDropdown({ Name = "Weather", Options = WeatherOrder, Default = "Off", Compact = true, Width = 150, Flag = false, Callback = function(Value)
		self:SetWeather(Value)
		Save()
	end })
	Ui.WeatherColor = Menu:AddColorPicker({ Name = "Weather color", Default = self.Theme.Font, Flag = false, Callback = function(Color)
		self:SetWeatherColor(Color)
		Save()
	end })


	Menu:AddCaption("Animation")
	Ui.Animations = Menu:AddToggle({ Name = "Animations", Default = true, Flag = false, Callback = function(Value)
		self.Anim.Enabled = Value
		Save()
	end })
	Ui.Speed = Menu:AddSlider({ Name = "Tween speed", Min = 0.05, Max = 1, Default = 0.25, Increment = 0.05, Decimals = 2, Suffix = "s", Flag = false, Callback = function(Value)
		self.Anim.Speed = Value
		Save()
	end })
	Ui.Easing = Menu:AddDropdown({ Name = "Easing", Options = { "Quad", "Sine", "Back", "Expo", "Quint" }, Default = "Quad", Compact = true, Width = 120, Flag = false, Callback = function(Value)
		self.Anim.Easing = Value
		Save()
	end })
	Ui.Style = Menu:AddChoice({ Name = "Open style", Options = { "Fade", "Slide", "Scale" }, Default = "Scale", Flag = false, Callback = function(Value)
		self.Anim.Style = Value
		Save()
	end })
	Ui.Direction = Menu:AddChoice({ Name = "Direction", Options = { "In", "Out", "InOut" }, Default = "Out", Flag = false, Callback = function(Value)
		self.Anim.Direction = Value
		Save()
	end })

	Menu:AddCaption("Overlays")
	Ui.Watermark = Menu:AddToggle({ Name = "Watermark", Default = self.Config.Watermark, Flag = false, Callback = function(Value)
		self:SetWatermark(Value)
		Save()
	end })
	Ui.KeybindList = Menu:AddToggle({ Name = "Keybind list", Default = self.Config.KeybindList, Flag = false, Callback = function(Value)
		self:SetKeybindList(Value)
		Save()
	end })
	self.NotificationsEnabled = self.Config.Notifications
	Ui.Notifications = Menu:AddToggle({ Name = "Notifications", Default = self.Config.Notifications, Flag = false, Callback = function(Value)
		self.NotificationsEnabled = Value
		Save()
	end })
	Ui.Side = Menu:AddChoice({ Name = "Notify side", Options = { "Left", "Right" }, Default = "Right", Flag = false, Callback = function(Value)
		self:SetNotifySide(Value)
		Save()
	end })
	Menu:AddDivider()
	Menu:AddButton({ Name = "Unload", Callback = function()
		self:Destroy()
	end })

	local Helper = setmetatable({ Library = self, Order = 0 }, Container)
	local Switch = Create("Frame", {
		Name = "SectionTabs",
		Parent = SettingsTab.Columns.Right,
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
	})
	local SwitchBar = Helper:_SegmentBar(Switch, { Name = "Bar", Size = UDim2.fromScale(1, 1) })

	local ThemeSection = SettingsTab:AddSection({ Title = "Theme", Side = "Right" })
	local ConfigSection = SettingsTab:AddSection({ Title = "Configs", Side = "Right" })
	ConfigSection.Hidden = true
	ConfigSection.Frame.Visible = false

	Helper:_Segmented(SwitchBar, { "Theme", "Config" }, "Theme", 11, function(Value)
		ThemeSection.Hidden = Value ~= "Theme"
		ConfigSection.Hidden = Value ~= "Config"
		self:ClosePopups()
		self:_Filter(self.SearchInput.Text)
		local Shown = Value == "Theme" and ThemeSection.Frame or ConfigSection.Frame
		Shown.Position = UDim2.fromOffset(0, 8)
		Tween(Shown, self:_Info(1.2, "Quint", "Out"), { Position = UDim2.new() })
		if Value == "Config" and self.RefreshConfigs then
			self.RefreshConfigs()
		end
	end)

	self:_BuildPreview(self:_Raw(ThemeSection, 74, "Preview"))

	local PresetDropdown = ThemeSection:AddDropdown({ Name = "Preset", Options = PresetOrder, Default = self.Preset or "Default", Placeholder = "Custom", Compact = true, Flag = false, Callback = function(Value)
		self:SetTheme(Value)
	end })

	local ActiveSlot = "Accent"
	local CaptionRow = ThemeSection:AddCaption("Colors").Frame
	local Editing = Text({
		Name = "Editing",
		Parent = CaptionRow,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.new(0.6, 0, 0, 12),
		TextSize = 9,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local Grid = self:_Raw(ThemeSection, 136, "Palette")
	Create("UIGridLayout", {
		Parent = Grid,
		CellSize = UDim2.new(0.5, -2, 0, 24),
		CellPadding = UDim2.fromOffset(4, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local Cells = {}
	local Editor

	local function PaintCells()
		local Theme = self.Theme
		Editing.Text = Dim("editing ", ToHex(Faint(Theme, 0.5))) .. ActiveSlot
		Editing.TextColor3 = Theme.Font
		for _, Cell in ipairs(Cells) do
			local Active = Cell.Slot == ActiveSlot
			Cell.Button.BackgroundColor3 = Theme.Hover
			Cell.Button.BackgroundTransparency = Active and 0 or 1
			Cell.Label.TextColor3 = Active and Theme.Font or Theme.Subtext
			Cell.Label.FontFace = Active and Fonts.Bold or Fonts.Medium
			Cell.Swatch.BackgroundColor3 = Theme[Cell.Slot]
			Cell.Stroke.Color = Lift(Theme.Outline, 20)
		end
	end

	for Index, Slot in ipairs(Slots) do
		local Cell = Button({ Name = Slot, Parent = Grid, LayoutOrder = Index, BackgroundTransparency = 1 }, { Corner(4) })
		local Label = Text({ Name = "Label", Parent = Cell, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -40, 1, 0), Text = Slot, TextSize = 10 })
		local Swatch = Create("Frame", {
			Name = "Swatch",
			Parent = Cell,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(22, 12),
		}, { Corner(3) })
		local SwatchStroke = Stroke()
		SwatchStroke.Parent = Swatch
		Cells[Index] = { Slot = Slot, Button = Cell, Label = Label, Swatch = Swatch, Stroke = SwatchStroke }
		self:_Connect(Cell.Activated, function()
			self:_Click()
			ActiveSlot = Slot
			if Editor then
				Editor:Set(self.Theme[Slot], true)
			end
			PaintCells()
		end)
	end
	self:_Painter(PaintCells)

	local EditorBody = self:_Raw(ThemeSection, 92, "Editor")
	local EditorInputs = self:_Raw(ThemeSection, 24, "Inputs")
	local Pending, Latest = false, nil
	Editor = self:_ColorEditor(EditorBody, EditorInputs, function(Color)
		Latest = Color
		if Pending then
			return
		end
		Pending = true
		task.defer(function()
			Pending = false
			if not self.Destroyed and Latest then
				self.Preset = nil
				self:SetTheme(ActiveSlot, Latest)
			end
		end)
	end)
	Editor:Set(self.Theme[ActiveSlot], true)

	ThemeSection:AddDivider()
	local RoundingChoice = ThemeSection:AddChoice({ Name = "Rounding", Options = { 0, 3, 5, 8 }, Default = table.find({ 0, 3, 5, 8 }, self.Rounding) and self.Rounding or 5, Width = 150, Flag = false, Callback = function(Value)
		self:SetRounding(Value)
	end })
	local FontDropdown = ThemeSection:AddDropdown({ Name = "Font", Options = FontOrder, Default = self.FontName, Compact = true, Flag = false, Callback = function(Value)
		self:SetFont(Value)
	end })
	ThemeSection:AddActionBar({
		Primary = 3,
		Actions = {
			{ Name = "Import", Callback = function()
				local Reader = getclipboard or (Clipboard and Clipboard.get)
				if not Reader then
					self:Notify({ Title = "Theme", Text = "Your executor can't read the clipboard." })
					return
				end
				local Ok, Source = pcall(Reader)
				if Ok and type(Source) == "string" and self:ImportTheme(Source) then
					self:Notify({ Title = "Theme", Text = "Theme imported from clipboard." })
				else
					self:Notify({ Title = "Theme", Text = "Clipboard doesn't contain a valid theme." })
				end
			end },
			{ Name = "Export", Callback = function()
				local Source = self:ExportTheme()
				if Source and SetClipboard then
					pcall(SetClipboard, Source)
					self:Notify({ Title = "Theme", Text = "Theme copied to clipboard." })
				else
					self:Notify({ Title = "Theme", Text = "Your executor can't write to the clipboard." })
				end
			end },
			{ Name = "Save", Callback = function()
				if self:SaveTheme() then
					self:Notify({ Title = "Theme", Text = "Theme saved. It loads automatically next time." })
				else
					self:Notify({ Title = "Theme", Text = "Your executor can't write files." })
				end
			end },
		},
	})

	self.OnThemeChanged = function()
		PresetDropdown:Set(self.Preset, true)
		Editor:Set(self.Theme[ActiveSlot], true)
		RoundingChoice:Set(self.Rounding, true)
		FontDropdown:Set(self.FontName, true)
	end

	local CreateRow = self:_Raw(ConfigSection, 26, "NewConfig")
	local NameBox, NameStroke = Helper:_Inline(CreateRow, { Name = "Box", Size = UDim2.new(1, -72, 1, 0) })
	local NameInput = Text({
		Class = "TextBox",
		Name = "Input",
		Parent = NameBox,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 1, 0),
		PlaceholderText = "Config name...",
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
	self:_Skin(NameInput, { TextColor3 = "Font", PlaceholderColor3 = function(Theme)
		return Faint(Theme, 0.55)
	end })
	self:_Connect(NameInput.Focused, function()
		Tween(NameStroke, Fast, { Color = Lift(self.Theme.Outline, 20) })
	end)
	self:_Connect(NameInput.FocusLost, function()
		Tween(NameStroke, Fast, { Color = Lift(self.Theme.Outline, -10) })
	end)
	local CreateButton = Button({
		Name = "Create",
		Parent = CreateRow,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 66, 1, 0),
		Text = "Create",
		TextSize = 10,
		FontFace = Fonts.Bold,
		BackgroundTransparency = 0,
	}, { Corner(4) })
	self:_Skin(CreateButton, { BackgroundColor3 = "Accent", TextColor3 = function(Theme)
		return Contrast(Theme.Accent, Theme)
	end })

	local HeaderRow = self:_Raw(ConfigSection, 18, "Header")
	local NameHeader = Text({ Name = "Name", Parent = HeaderRow, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(0.5, 0, 1, 0), Text = "NAME", TextSize = 9, FontFace = Fonts.Bold })
	local DateHeader = Text({ Name = "Modified", Parent = HeaderRow, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 0), Size = UDim2.new(0.5, 0, 1, 0), Text = "MODIFIED", TextSize = 9, FontFace = Fonts.Bold, TextXAlignment = Enum.TextXAlignment.Right })
	self:_Skin(NameHeader, { TextColor3 = function(Theme)
		return Faint(Theme, 0.42)
	end })
	self:_Skin(DateHeader, { TextColor3 = function(Theme)
		return Faint(Theme, 0.42)
	end })

	ConfigSection.Order += 1
	local ListFrame = Create("Frame", {
		Name = "ConfigList",
		Parent = ConfigSection.Items,
		LayoutOrder = ConfigSection.Order,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, { List(nil, 2) })

	local Selected
	local Rows = {}
	local Autoload
	local Footer, Count

	local function Feedback(Ok, Success, Failure)
		self:Notify({ Title = "Config", Text = Ok and Success or (Failure or "Something went wrong.") })
	end

	local function Refresh()
		for _, Row in ipairs(Rows) do
			Row:Destroy()
		end
		table.clear(Rows)
		local Configs = self:ListConfigs()
		local Found = false
		for _, Entry in ipairs(Configs) do
			if Entry.Name == Selected then
				Found = true
			end
		end
		if not Found then
			Selected = nil
		end
		local Theme = self.Theme
		if #Configs == 0 then
			local Empty = Text({
				Name = "Empty",
				Parent = ListFrame,
				Size = UDim2.new(1, 0, 0, 40),
				Text = "No configs yet",
				TextSize = 10,
				TextColor3 = Faint(Theme, 0.45),
				TextXAlignment = Enum.TextXAlignment.Center,
			})
			Rows[1] = Empty
		end
		for Index, Entry in ipairs(Configs) do
			local Active = Entry.Name == Selected
			local Row = Button({
				Name = Entry.Name,
				Parent = ListFrame,
				LayoutOrder = Index,
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = Lift(Theme.Hover, -3),
				BackgroundTransparency = Active and 0 or 1,
			}, { Corner(4) })
			Text({
				Name = "Name",
				Parent = Row,
				Position = UDim2.fromOffset(9, 0),
				Size = UDim2.new(1, Active and -130 or -100, 1, 0),
				Text = Entry.Name,
				TextSize = 10,
				FontFace = Active and Fonts.Bold or Fonts.Medium,
				TextColor3 = Active and Theme.Font or Theme.Subtext,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			if Active then
				local Actions = Create("Frame", {
					Name = "Actions",
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -9, 0, 0),
					Size = UDim2.fromScale(0, 1),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
				}, { List(Enum.FillDirection.Horizontal, 10, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
				self:_Link(Actions, "Load", 1, function()
					Feedback(self:LoadConfig(Entry.Name), "Loaded " .. Entry.Name .. ".", "Couldn't load " .. Entry.Name .. ".")
				end)
				self:_Link(Actions, "Save", 2, function()
					local Ok, Reason = self:SaveConfig(Entry.Name)
					Feedback(Ok, "Saved " .. Entry.Name .. ".", Reason)
					Refresh()
				end)
				self:_Link(Actions, "Delete", 3, function()
					Feedback(self:DeleteConfig(Entry.Name), "Deleted " .. Entry.Name .. ".", "Couldn't delete " .. Entry.Name .. ".")
					Selected = nil
					Refresh()
				end)
			else
				Text({
					Name = "Date",
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -9, 0, 0),
					Size = UDim2.fromOffset(90, 26),
					Text = Entry.Saved > 0 and os.date("%b %d, %H:%M", Entry.Saved) or "",
					TextSize = 10,
					TextColor3 = Faint(Theme, 0.5),
					TextXAlignment = Enum.TextXAlignment.Right,
				})
			end
			Row.MouseEnter:Connect(function()
				if not Active then
					Tween(Row, Fast, { BackgroundTransparency = 0.5 })
				end
			end)
			Row.MouseLeave:Connect(function()
				if not Active then
					Tween(Row, Fast, { BackgroundTransparency = 1 })
				end
			end)
			Row.Activated:Connect(function()
				if Selected ~= Entry.Name then
					self:_Click()
					Selected = Entry.Name
					Refresh()
				end
			end)
			Rows[#Rows + 1] = Row
		end
		Count.Text = #Configs == 1 and "1 config" or (#Configs .. " configs")
		if Autoload then
			Autoload:SetText(Selected and ("Autoload " .. Selected) or "Autoload selected")
			Autoload:Set(Selected ~= nil and self:GetAutoload() == Selected, true)
		end
	end
	self.RefreshConfigs = Refresh

	self:_Connect(CreateButton.Activated, function()
		self:_Click()
		local Name = CleanName(NameInput.Text)
		if Name == "" then
			self:Notify({ Title = "Config", Text = "Enter a config name first." })
			return
		end
		local Ok, Reason = self:SaveConfig(Name)
		Feedback(Ok, "Created " .. Name .. ".", Reason)
		if Ok then
			NameInput.Text = ""
			Selected = Name
			Refresh()
		end
	end)

	ConfigSection:AddDivider()
	Autoload = ConfigSection:AddToggle({ Name = "Autoload selected", Flag = false, Callback = function(Value)
		if not Selected then
			Autoload:Set(false, true)
			self:Notify({ Title = "Config", Text = "Select a config first." })
			return
		end
		self:SetAutoload(Value and Selected or nil)
	end })

	Footer = self:_Raw(ConfigSection, 18, "Footer")
	Count = Text({ Name = "Count", Parent = Footer, Size = UDim2.new(0.5, 0, 1, 0), TextSize = 10 })
	self:_Skin(Count, { TextColor3 = function(Theme)
		return Faint(Theme, 0.5)
	end })
	local Links = Create("Frame", {
		Name = "Links",
		Parent = Footer,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
	}, { List(Enum.FillDirection.Horizontal, 12, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	local _, PaintRefresh = self:_Link(Links, "Refresh", 1, function()
		Refresh()
	end)
	local _, PaintCopy = self:_Link(Links, "Copy path", 2, function()
		if SetClipboard then
			pcall(SetClipboard, self:_ConfigFolder())
			self:Notify({ Title = "Config", Text = "Folder path copied: workspace/" .. self:_ConfigFolder() })
		end
	end)
	self:_Painter(function()
		PaintRefresh()
		PaintCopy()
	end)

	Refresh()
end

function Library:OnUnload(Callback)
	self.UnloadCallbacks = self.UnloadCallbacks or {}
	table.insert(self.UnloadCallbacks, Callback)
end

function Library:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	self.Visible = false
	self.Popup = nil
	self.Binding = nil
	self.Dragging = nil
	for _, Callback in ipairs(self.UnloadCallbacks or {}) do
		task.spawn(Callback)
	end
	for _, Toast in ipairs(table.clone(self.Toasts)) do
		Toast:Dismiss()
	end
	self.Maid:Clean()
	table.clear(self.Painters)
	table.clear(self.Elements)
	table.clear(self.Flags)
	table.clear(self.Keybinds)
	local Env = GlobalEnv()
	if rawget(Env, "UmbrellaLibrary") == self then
		Env.UmbrellaLibrary = nil
	end
end

return Library
