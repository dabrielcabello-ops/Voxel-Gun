-- Voxel Gun VantaH panel. Bundled for Matcha. Insert opens or hides the panel.
if _G.VoxelVantaPanel then _G.VoxelVantaPanel.Stop() end
for _, name in ipairs({"VoxelESP", "ArenaHelper", "QuestHelper", "LowGravityTest"}) do
    local old = _G[name]
    if old and old.Stop then pcall(old.Stop) end
end
if game.PlaceId ~= 107950040366711 then print("Open Voxel Gun before running this panel") return end
local panel = {Running = true, Double = {}, Gravity = {}, Busy = false, Message = "Ready", Controls = {}}
_G.VoxelVantaPanel = panel
local player = game:GetService("Players").LocalPlayer
if not player then print("Player is loading. Run the panel again after joining.") return end
local function loadLibrary()
local ps = game:GetService("Players")
local runs = game:GetService("RunService")

if _G.VantaUI and _G.VantaUI.Unload then pcall(function() _G.VantaUI:Unload() end) end

local plr = ps.LocalPlayer
local Mouse = plr:GetMouse()

local Library = {
	Version = "0.2",
	Build = "Sep 19 2026",
	Options = {},
	Drawings = {},
	Connections = {},
	Windows = {},
	Keybinds = {},
	Unloaded = false,
	WasDown = false,
	Popup = nil,
	Typing = nil,
	Binding = nil,
	Dragging = nil,
	Font = 2,
	TextSize = 13,
	PulseSpeed = 2.2,
	PulseStart = 0,
	Blocked = nil,
	BlockMode = "Typing",
	Theme = {
		Background = Color3.fromRGB(12, 12, 15),
		Topbar = Color3.fromRGB(10, 10, 13),
		Sidebar = Color3.fromRGB(12, 12, 15),
		Section = Color3.fromRGB(18, 18, 22),
		Element = Color3.fromRGB(29, 29, 35),
		ElementHover = Color3.fromRGB(38, 38, 46),
		Border = Color3.fromRGB(29, 29, 35),
		Line = Color3.fromRGB(28, 28, 34),
		Accent = Color3.fromRGB(222, 96, 18),
		AccentHover = Color3.fromRGB(245, 125, 45),
		AccentDark = Color3.fromRGB(96, 42, 10),
		Text = Color3.fromRGB(214, 214, 220),
		SubText = Color3.fromRGB(128, 128, 140),
		Header = Color3.fromRGB(170, 170, 178),
		CheckOff = Color3.fromRGB(29, 29, 35),
		PulseBright = Color3.fromRGB(46, 46, 56),
		PulseDark = Color3.fromRGB(30, 30, 37),
		PulseText = Color3.fromRGB(150, 150, 162),
		CloseBright = Color3.fromRGB(190, 55, 40),
		CloseDark = Color3.fromRGB(110, 30, 22),
	},
}

local Theme = Library.Theme

local keyNames = {
	[0x08] = "Backspace", [0x09] = "Tab", [0x0D] = "Enter", [0x13] = "Pause", [0x14] = "Caps Lock", [0x1B] = "Escape", [0x20] = "Space",
	[0x21] = "Page Up", [0x22] = "Page Down", [0x23] = "End", [0x24] = "Home", [0x25] = "Left Arrow", [0x26] = "Up Arrow", [0x27] = "Right Arrow", [0x28] = "Down Arrow",
	[0x2D] = "Insert", [0x2E] = "Delete", [0xA0] = "Left Shift", [0xA1] = "Right Shift", [0xA2] = "Left Ctrl", [0xA3] = "Right Ctrl", [0xA4] = "Left Alt", [0xA5] = "Right Alt",
	[0xBA] = ";", [0xBB] = "=", [0xBC] = ",", [0xBD] = "-", [0xBE] = ".", [0xBF] = "/", [0xC0] = "`", [0xDB] = "[", [0xDC] = "\\", [0xDD] = "]", [0xDE] = "'",
	[0x6A] = "Numpad *", [0x6B] = "Numpad +", [0x6D] = "Numpad -", [0x6E] = "Numpad .", [0x6F] = "Numpad /",
}
for code = 0x30, 0x39 do keyNames[code] = string.char(code) end
for code = 0x41, 0x5A do keyNames[code] = string.char(code) end
for code = 0x60, 0x69 do keyNames[code] = "Numpad " .. (code - 0x60) end
for code = 0x70, 0x7B do keyNames[code] = "F" .. (code - 0x6F) end

local shiftDigits = {[0x30] = ")", [0x31] = "!", [0x32] = "@", [0x33] = "#", [0x34] = "$", [0x35] = "%", [0x36] = "^", [0x37] = "&", [0x38] = "*", [0x39] = "("}
local punctuation = {
	[0xBA] = {";", ":"}, [0xBB] = {"=", "+"}, [0xBC] = {",", "<"}, [0xBD] = {"-", "_"}, [0xBE] = {".", ">"}, [0xBF] = {"/", "?"},
	[0xC0] = {"`", "~"}, [0xDB] = {"[", "{"}, [0xDC] = {"\\", "|"}, [0xDD] = {"]", "}"}, [0xDE] = {"'", "\""},
}

local scanCodes = {}
for code, _ in pairs(keyNames) do scanCodes[#scanCodes + 1] = code end
table.sort(scanCodes)

function Library.KeyName(code)
	if not code then return "None" end
	return keyNames[code] or ("0x%02X"):format(code)
end

local function focused()
	local active = true
	pcall(function() active = isrbxactive() end)
	return active ~= false
end

local function keyDown(code)
	local down = false
	pcall(function() down = iskeypressed(code) end)
	return down == true
end

local function draw(kind, props)
	if props.ZIndex and Library.Layer then props.ZIndex += Library.Layer end
	local Object = Drawing.new(kind)
	for key, value in pairs(props) do
		pcall(function() Object[key] = value end)
	end
	Library.Drawings[#Library.Drawings + 1] = Object
	return Object
end

local function box(z, color, corner)
	return draw("Square", {Filled = true, Color = color, Corner = corner or 0, ZIndex = z, Visible = false, Transparency = 1, Thickness = 1})
end

local function outline(z, color, corner)
	return draw("Square", {Filled = false, Color = color, Corner = corner or 0, ZIndex = z, Visible = false, Transparency = 1, Thickness = 1})
end

local function label(z, text, color, size)
	return draw("Text", {Text = text or "", Color = color or Theme.Text, Size = size or Library.TextSize, Font = Library.Font, Outline = false, Center = false, ZIndex = z, Visible = false, Transparency = 1})
end

local glyphUnits = {
	[32] = 3, [33] = 4, [34] = 6, [35] = 8, [36] = 8, [37] = 10, [38] = 9, [39] = 3, [40] = 4, [41] = 4, [42] = 6, [43] = 8, [44] = 4, [45] = 6, [46] = 4, [47] = 4,
	[48] = 8, [49] = 8, [50] = 8, [51] = 8, [52] = 8, [53] = 8, [54] = 8, [55] = 8, [56] = 8, [57] = 8, [58] = 4, [59] = 4, [60] = 8, [61] = 8, [62] = 8, [63] = 7,
	[64] = 11, [65] = 9, [66] = 8, [67] = 9, [68] = 9, [69] = 7, [70] = 7, [71] = 9, [72] = 9, [73] = 3, [74] = 7, [75] = 8, [76] = 7, [77] = 11, [78] = 9, [79] = 10,
	[80] = 8, [81] = 10, [82] = 8, [83] = 8, [84] = 8, [85] = 9, [86] = 9, [87] = 12, [88] = 9, [89] = 8, [90] = 8, [91] = 5, [92] = 4, [93] = 5, [94] = 6, [95] = 5,
	[96] = 6, [97] = 7, [98] = 8, [99] = 7, [100] = 8, [101] = 7, [102] = 5, [103] = 8, [104] = 8, [105] = 3, [106] = 3, [107] = 7, [108] = 3, [109] = 11, [110] = 8, [111] = 7,
	[112] = 8, [113] = 8, [114] = 5, [115] = 7, [116] = 5, [117] = 8, [118] = 7, [119] = 10, [120] = 7, [121] = 7, [122] = 7, [123] = 5, [124] = 4, [125] = 5, [126] = 7,
}

function Library.TextWidth(text, size)
	size = size or Library.TextSize
	text = tostring(text)
	local total = 0
	for index = 1, #text do
		total += glyphUnits[text:byte(index)] or 7
	end
	return math.floor(total * size / 15 + 0.5)
end

local function fit(text, size, maxWidth)
	text = tostring(text)
	if Library.TextWidth(text, size) <= maxWidth then return text end
	while #text > 0 and Library.TextWidth(text .. "..", size) > maxWidth do text = text:sub(1, -2) end
	return text .. ".."
end

local function wrap(text, size, maxWidth)
	local Lines = {}
	for paragraph in (tostring(text) .. "\n"):gmatch("(.-)\n") do
		local current = ""
		for word in paragraph:gmatch("%S+") do
			local candidate = current == "" and word or (current .. " " .. word)
			if Library.TextWidth(candidate, size) > maxWidth and current ~= "" then
				Lines[#Lines + 1] = current
				current = word
			else
				current = candidate
			end
		end
		Lines[#Lines + 1] = current
	end
	while #Lines > 0 and Lines[#Lines] == "" do table.remove(Lines) end
	return Lines
end

local function toHSV(color)
	local r, g, b = color.R, color.G, color.B
	local maximum, minimum = math.max(r, g, b), math.min(r, g, b)
	local delta = maximum - minimum
	local hue = 0
	if delta > 0 then
		if maximum == r then
			hue = ((g - b) / delta) % 6
		elseif maximum == g then
			hue = (b - r) / delta + 2
		else
			hue = (r - g) / delta + 4
		end
		hue /= 6
	end
	local saturation = maximum == 0 and 0 or delta / maximum
	return hue, saturation, maximum
end

local function mix(a, b, t)
	return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

local function wave()
	return (1 - math.cos((tick() - Library.PulseStart) * Library.PulseSpeed)) / 2
end

local function pulse(bright, dark)
	return mix(bright, dark, wave())
end

local glowTime = 1.4

local function glowColor(start, normal)
	if not start then return nil end
	local t = (tick() - start) / glowTime
	if t >= 1 or t < 0 then return nil end
	if t < 0.12 then return Theme.Element end
	local u = (t - 0.12) / 0.88
	local strength = math.sin(math.pi * u)
	if u < 0.5 then return mix(Theme.Element, Theme.Accent, strength) end
	return mix(normal, Theme.Accent, strength)
end

local function isElement(value)
	return type(value) == "table" and value.Kind ~= nil
end

local function inside(x, y, px, py, width, height)
	return x >= px and x <= px + width and y >= py and y <= py + height
end

local function setVisible(List, visible)
	for _, Object in ipairs(List) do Object.Visible = visible end
end

local function fire(Element, value)
	for _, callback in ipairs(Element.Changed) do
		local ok, err = pcall(callback, value)
		if not ok then warn("[VantaUI] " .. tostring(Element.Id or Element.Title) .. ": " .. tostring(err)) end
	end
end

local function newElement(Section, config, kind, height)
	local Element = {
		Kind = kind,
		Section = Section,
		Id = config.Id,
		Title = config.Title or kind,
		Height = height,
		Draws = {},
		Changed = {},
		X = 0, Y = 0, Width = 0,
		Shown = false,
		Hovered = false,
		Layer = Library.Layer or 0,
		TextColor = config.TextColor,
	}
	if config.Callback then Element.Changed[#Element.Changed + 1] = config.Callback end
	function Element:OnChanged(callback)
		self.Changed[#self.Changed + 1] = callback
		pcall(callback, self.Value)
	end
	function Element:Get()
		return self.Value
	end
	function Element:SetHidden(value)
		if self.Hidden == (value == true) then return end
		self.Hidden = value == true
		Library.Dirty = true
	end
	if config.Id then Library.Options[config.Id] = Element end
	Section.Elements[#Section.Elements + 1] = Element
	Library.Dirty = true
	return Element
end

local function track(Element, Object)
	Element.Draws[#Element.Draws + 1] = Object
	return Object
end

local Section = {}
Section.__index = Section

function Section:AddToggle(config)
	local Element = newElement(self, config, "Toggle", 28)
	Element.Value = config.Default == true
	local Box = track(Element, box(4, Theme.CheckOff, 4))
	local Border = track(Element, outline(5, Theme.Border, 4))
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))

	function Element:Paint()
		Box.Color = self.Value and (self.Hovered and Theme.AccentHover or Theme.Accent) or Theme.CheckOff
		Border.Color = (self.Value or self.Hovered) and Theme.Accent or Theme.Border
		Title.Color = self.TextColor or (self.Value and Theme.Text or Theme.SubText)
	end
	function Element:Pulse()
		Title.Color = self.TextColor and pulse(mix(self.TextColor, Color3.new(1, 1, 1), 0.4), self.TextColor) or pulse(Theme.Text, Theme.PulseText)
	end
	function Element:Place(x, y, width)
		Box.Position = Vector2.new(x + 12, y + 5)
		Box.Size = Vector2.new(18, 18)
		Border.Position = Box.Position
		Border.Size = Box.Size
		Title.Position = Vector2.new(x + 40, y + 7)
		Title.Text = fit(self.Title, Library.TextSize, width - 50)
		self:Paint()
	end
	function Element:Click()
		self:Set(not self.Value)
	end
	function Element:Set(value)
		value = value == true
		if value == self.Value then return end
		self.Value = value
		self:Paint()
		fire(self, value)
	end
	return Element
end

function Section:AddSlider(config)
	local Element = newElement(self, config, "Slider", 40)
	Element.Min = config.Min or 0
	Element.Max = config.Max or 100
	Element.Decimals = config.Decimals or 0
	Element.Suffix = config.Suffix or ""
	Element.Value = math.clamp(config.Default or Element.Min, Element.Min, Element.Max)
	Element.Numeric = true
	Element.EditWidth = config.EditWidth or 84
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))
	local ValueBack = track(Element, box(4, Theme.CheckOff, 4))
	local ValueBorder = track(Element, outline(5, Theme.Accent, 4))
	local Value = track(Element, label(6, "", Theme.SubText))
	local Track = track(Element, box(4, Theme.Element, 2))
	local Fill = track(Element, box(5, Theme.Accent, 2))

	local function format(value)
		local text = Element.Decimals > 0 and (("%." .. Element.Decimals .. "f"):format(value)) or tostring(math.floor(value + 0.5))
		return text .. Element.Suffix
	end
	function Element:Paint()
		local ratio = (self.Value - self.Min) / math.max(self.Max - self.Min, 1e-9)
		local trackWidth = self.Width - 24
		Fill.Size = Vector2.new(math.max(trackWidth * ratio, 3), 4)
		Fill.Color = self.Hovered and Theme.AccentHover or Theme.Accent
		local typing = Library.Typing == self
		local boxX = self.X + self.Width - 12 - self.EditWidth
		ValueBack.Position = Vector2.new(boxX, self.Y + 3)
		ValueBack.Size = Vector2.new(self.EditWidth, 20)
		ValueBorder.Position = ValueBack.Position
		ValueBorder.Size = ValueBack.Size
		ValueBack.Visible = self.Shown and typing
		ValueBorder.Visible = self.Shown and typing
		if typing then
			Value.Color = Theme.Text
			Library:RenderEdit(Value, boxX + 7, self.Y + 6, self.EditWidth - 14, 5 + self.Layer)
		else
			local text = format(self.Value)
			Value.Text = text
			Value.Color = self.ValueHovered and Theme.Accent or Theme.SubText
			Value.Position = Vector2.new(self.X + self.Width - 12 - Library.TextWidth(text), self.Y + 6)
		end
		Track.Color = Theme.Element
	end
	function Element:EditText(value)
		value = value or self.Value
		return self.Decimals > 0 and (("%." .. self.Decimals .. "f"):format(value)) or tostring(math.floor(value + 0.5))
	end
	Element.MaxLength = math.max(#Element:EditText(Element.Max), #Element:EditText(Element.Min)) + 1
	function Element:Commit(text)
		if text then
			local number = tonumber(text)
			if number then
				local step = 10 ^ self.Decimals
				self:Set(math.floor(math.clamp(number, self.Min, self.Max) * step + 0.5) / step)
			end
		end
		self:Paint()
	end
	function Element:OverValue(mx, my)
		local width = math.max(Library.TextWidth(format(self.Value)) + 14, 44)
		return inside(mx, my, self.X + self.Width - 12 - width, self.Y + 2, width, 22)
	end
	function Element:Tick()
		if Library.Typing == self then self:Paint() end
		local mouseOver = self.Hovered and self:OverValue(Mouse.X, Mouse.Y)
		if mouseOver ~= self.ValueHovered then
			self.ValueHovered = mouseOver
			self:Paint()
		end
	end
	function Element:Pulse()
		Track.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	end
	function Element:Place(x, y, width)
		Title.Position = Vector2.new(x + 12, y + 6)
		Title.Text = fit(self.Title, Library.TextSize, width - 80)
		Track.Position = Vector2.new(x + 12, y + 27)
		Track.Size = Vector2.new(width - 24, 4)
		Fill.Position = Vector2.new(x + 12, y + 27)
		self:Paint()
	end
	function Element:Drag(mx)
		local ratio = math.clamp((mx - self.X - 12) / math.max(self.Width - 24, 1), 0, 1)
		local raw = self.Min + (self.Max - self.Min) * ratio
		local step = 10 ^ self.Decimals
		self:Set(math.floor(raw * step + 0.5) / step)
	end
	function Element:Click(mx, my)
		if Library.Typing == self then
			if my and inside(mx, my, self.X + self.Width - 12 - self.EditWidth, self.Y + 2, self.EditWidth, 22) then
				Library:EditClick(mx)
				return
			end
			Library:StopTyping(false)
		end
		if my and self:OverValue(mx, my) then
			Library:StartTyping(self)
			Library:EditClick(mx)
			return
		end
		Library.Dragging = self
		self:Drag(mx)
	end
	function Element:Set(value)
		value = math.clamp(value, self.Min, self.Max)
		if value == self.Value then return end
		self.Value = value
		self:Paint()
		fire(self, value)
	end
	return Element
end

function Section:AddButton(config)
	local Element = newElement(self, config, "Button", 34)
	local Back = track(Element, box(4, Theme.Element, 5))
	local Border = track(Element, outline(5, Theme.Border, 5))
	local Title = track(Element, label(6, Element.Title, Element.TextColor or Theme.Text))
	Title.Center = true
	Element.FlashUntil = 0
	Element.Primary = config.Primary == true
	Element.Disabled = config.Disabled == true

	function Element:Paint()
		local flashing = tick() < self.FlashUntil
		if self.Disabled then
			Back.Color = Theme.Element
			Border.Color = Theme.Border
			Title.Color = Theme.PulseText
		elseif self.Primary then
			Back.Color = (self.Hovered or flashing) and Theme.AccentHover or Theme.Accent
			Border.Color = Theme.Accent
			Title.Color = self.TextColor or Theme.Text
		else
			Back.Color = flashing and Theme.Accent or (self.Hovered and Theme.ElementHover or Theme.Element)
			Border.Color = (self.Hovered or flashing) and Theme.Accent or Theme.Border
			Title.Color = self.TextColor or Theme.Text
		end
	end
	function Element:Pulse()
		if self.Disabled or tick() < self.FlashUntil then return end
		Back.Color = self.Primary and pulse(Theme.AccentHover, Theme.Accent) or pulse(Theme.PulseBright, Theme.PulseDark)
	end
	function Element:SetDisabled(value)
		self.Disabled = value == true
		self:Paint()
	end
	function Element:Place(x, y, width)
		Back.Position = Vector2.new(x + 12, y + 4)
		Back.Size = Vector2.new(width - 24, 26)
		Border.Position = Back.Position
		Border.Size = Back.Size
		Title.Text = fit(self.Title, Library.TextSize, width - 40)
		Title.Position = Vector2.new(x + width / 2, y + 17)
		self:Paint()
	end
	function Element:Click()
		if self.Disabled then return end
		self.FlashUntil = tick() + 0.15
		self:Paint()
		fire(self, true)
	end
	function Element:Tick()
		if self.FlashUntil > 0 and tick() >= self.FlashUntil then
			self.FlashUntil = 0
			self:Paint()
		end
	end
	return Element
end

function Section:AddLabel(text, color)
	local Element = newElement(self, {Title = text, TextColor = color}, "Label", 22)
	local Title = track(Element, label(4, text, color or Theme.SubText))
	function Element:Place(x, y, width)
		Title.Text = fit(self.Title, Library.TextSize, width - 24)
		Title.Position = Vector2.new(x + 12, y + 4)
	end
	function Element:SetText(value)
		self.Title = value
		if self.Width > 0 then self:Place(self.X, self.Y, self.Width) end
	end
	return Element
end

function Section:AddParagraph(config)
	local Element = newElement(self, config, "Paragraph", 24)
	Element.Title = config.Title or ""
	Element.Content = config.Content or ""
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))
	Element.Lines = {}
	for i = 1, 14 do Element.Lines[i] = track(Element, label(4, "", Theme.SubText, Library.TextSize - 1)) end
	function Element:Measure(width)
		self.Wrapped = wrap(self.Content, Library.TextSize - 1, width - 24)
		local titled = self.Title ~= ""
		self.Height = (titled and 26 or 8) + math.min(#self.Wrapped, 14) * 16
	end
	function Element:Place(x, y, width)
		local titled = self.Title ~= ""
		Title.Text = fit(self.Title, Library.TextSize, width - 24)
		Title.Position = Vector2.new(x + 12, y + 4)
		Title.Visible = self.Shown and titled
		local firstY = titled and y + 24 or y + 4
		for i, Line in ipairs(self.Lines) do
			Line.Text = self.Wrapped[i] or ""
			Line.Position = Vector2.new(x + 12, firstY + (i - 1) * 16)
		end
	end
	function Element:ShowLines(visible)
		for i, Line in ipairs(self.Lines) do Line.Visible = visible and self.Wrapped[i] ~= nil end
	end
	function Element:SetContent(value)
		self.Content = value or ""
		Library.Dirty = true
	end
	function Element:SetColor(color, count)
		for i, Line in ipairs(self.Lines) do Line.Color = color and (not count or i <= count) and color or Theme.SubText end
	end
	return Element
end

function Section:AddDropdown(config)
	local Element = newElement(self, config, "Dropdown", 52)
	Element.Multi = config.Multi == true
	Element.Reorder = config.Reorder == true and not Element.Multi
	function Element:BuildItems(values, groups)
		self.Items = {}
		self.Values = {}
		self.Grouped = groups ~= nil
		if groups then
			for _, Group in ipairs(groups) do
				self.Items[#self.Items + 1] = {Header = Group.Name or Group.Title or ""}
				for _, value in ipairs(Group.Values or {}) do
					self.Items[#self.Items + 1] = {Value = value}
					self.Values[#self.Values + 1] = value
				end
			end
		else
			for _, value in ipairs(values or {}) do
				self.Items[#self.Items + 1] = {Value = value}
				self.Values[#self.Values + 1] = value
			end
		end
	end
	Element:BuildItems(config.Values, config.Groups)
	function Element:Order(list)
		local Known, Seen, Ordered = {}, {}, {}
		for _, Item in ipairs(self.Items) do
			if not Item.Header then Known[Item.Value] = true end
		end
		for _, value in ipairs(type(list) == "table" and list or {}) do
			if Known[value] and not Seen[value] then
				Seen[value] = true
				Ordered[#Ordered + 1] = value
			end
		end
		for _, Item in ipairs(self.Items) do
			if not Item.Header and not Seen[Item.Value] then
				Seen[Item.Value] = true
				Ordered[#Ordered + 1] = Item.Value
			end
		end
		self.Value = Ordered
		local index = 0
		for _, Item in ipairs(self.Items) do
			if not Item.Header then
				index += 1
				Item.Value = Ordered[index]
				Item.Index = index
				self.Values[index] = Ordered[index]
			end
		end
	end
	function Element:Copy()
		local List = {}
		for i, value in ipairs(self.Value) do List[i] = value end
		return List
	end
	if Element.Multi then
		Element.Value = {}
		for _, value in ipairs(type(config.Default) == "table" and config.Default or {}) do Element.Value[value] = true end
	elseif Element.Reorder then
		Element:Order(config.Default)
	else
		Element.Value = config.Default or Element.Values[1]
	end
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))
	local Back = track(Element, box(4, Theme.Element, 4))
	local Border = track(Element, outline(5, Theme.Border, 4))
	local Value = track(Element, label(5, "", Theme.SubText))
	local Arrow = track(Element, draw("Triangle", {Filled = true, Color = Theme.SubText, ZIndex = 5, Visible = false, Transparency = 1}))

	function Element:Display()
		if self.Reorder then return table.concat(self.Value, " > ") end
		if not self.Multi then return tostring(self.Value or "None") end
		local Chosen = {}
		for _, value in ipairs(self.Values) do
			if self.Value[value] then Chosen[#Chosen + 1] = tostring(value) end
		end
		return #Chosen > 0 and table.concat(Chosen, ", ") or "None"
	end
	function Element:Paint()
		local open = Library.Popup and Library.Popup.Owner == self
		Back.Color = self.Hovered and Theme.ElementHover or Theme.Element
		Border.Color = (open or self.Hovered) and Theme.Accent or Theme.Border
		Arrow.Color = open and Theme.Accent or Theme.SubText
		Value.Text = fit(self:Display(), Library.TextSize, self.Width - 56)
	end
	function Element:Pulse()
		Back.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	end
	function Element:Place(x, y, width)
		Title.Text = fit(self.Title, Library.TextSize, width - 24)
		Title.Position = Vector2.new(x + 12, y + 5)
		Back.Position = Vector2.new(x + 12, y + 24)
		Back.Size = Vector2.new(width - 24, 24)
		Border.Position = Back.Position
		Border.Size = Back.Size
		Value.Position = Vector2.new(x + 20, y + 29)
		local ax, ay = x + width - 28, y + 33
		Arrow.PointA = Vector2.new(ax, ay)
		Arrow.PointB = Vector2.new(ax + 8, ay)
		Arrow.PointC = Vector2.new(ax + 4, ay + 5)
		self:Paint()
	end
	function Element:Click()
		if Library.Popup and Library.Popup.Owner == self then
			Library:ClosePopup()
		else
			Library:OpenList(self)
		end
	end
	function Element:Choose(value)
		if self.Reorder then
			if self.Picked == nil then
				self.Picked = value
				return
			end
			local picked = self.Picked
			self.Picked = nil
			if picked == value then return end
			local List = self:Copy()
			local from, to = table.find(List, picked), table.find(List, value)
			if not (from and to) then return end
			List[from], List[to] = List[to], List[from]
			self:Order(List)
			self:Paint()
			fire(self, self:Copy())
			return
		end
		if self.Multi then
			self.Value[value] = not self.Value[value] or nil
		else
			self.Value = value
			Library:ClosePopup()
		end
		self:Paint()
		fire(self, self.Value)
	end
	function Element:Set(value)
		if self.Reorder then
			self.Picked = nil
			self:Order(value)
			if Library.Popup and Library.Popup.Owner == self then Library.Popup:Place() end
			self:Paint()
			fire(self, self:Copy())
			return
		end
		if self.Multi then
			self.Value = {}
			for _, item in ipairs(type(value) == "table" and value or {}) do self.Value[item] = true end
		else
			self.Value = value
		end
		self:Paint()
		fire(self, self.Value)
	end
	function Element:SetValues(values, groups)
		if Library.Popup and Library.Popup.Owner == self then Library:ClosePopup() end
		self:BuildItems(values, groups)
		if self.Reorder then self:Order(self.Value) end
		self:Paint()
	end
	return Element
end

function Section:AddKeybind(config)
	local Element = newElement(self, config, "Keybind", 28)
	Element.Key = config.Default
	Element.Mode = config.Mode or "Toggle"
	Element.Value = false
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))
	local Chip = track(Element, box(4, Theme.Element, 4))
	local Border = track(Element, outline(5, Theme.Border, 4))
	local Key = track(Element, label(6, "", Theme.SubText))
	Key.Center = true

	function Element:Paint()
		local binding = Library.Binding == self
		local text = binding and "..." or Library.KeyName(self.Key)
		local chipWidth = math.max(Library.TextWidth(text) + 16, 36)
		Chip.Size = Vector2.new(chipWidth, 20)
		Chip.Position = Vector2.new(self.X + self.Width - 12 - chipWidth, self.Y + 4)
		Border.Position = Chip.Position
		Border.Size = Chip.Size
		Border.Color = (binding or self.Hovered) and Theme.Accent or Theme.Border
		Chip.Color = self.Hovered and Theme.ElementHover or Theme.Element
		Key.Text = text
		Key.Color = binding and Theme.Accent or ((self.Mode == "Toggle" and self.Value) and Theme.Accent or Theme.SubText)
		Key.Position = Vector2.new(Chip.Position.X + chipWidth / 2, self.Y + 14)
	end
	function Element:Pulse()
		Chip.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	end
	function Element:Place(x, y, width)
		Title.Text = fit(self.Title, Library.TextSize, width - 90)
		Title.Position = Vector2.new(x + 12, y + 7)
		self:Paint()
	end
	function Element:Click()
		Library:StartBinding(self)
	end
	function Element:Bind(code)
		self.Key = code
		self:Paint()
	end
	function Element:Pressed(down)
		if self.Mode == "Hold" then
			if self.Value ~= down then
				self.Value = down
				fire(self, down)
			end
		elseif down then
			if self.Mode == "Toggle" then self.Value = not self.Value end
			self:Paint()
			fire(self, self.Mode == "Toggle" and self.Value or true)
		end
	end
	Library.Keybinds[#Library.Keybinds + 1] = Element
	return Element
end

function Section:AddColorpicker(config)
	local Element = newElement(self, config, "Colorpicker", 28)
	Element.Value = config.Default or Theme.Accent
	local h, s, v = toHSV(Element.Value)
	Element.Hue, Element.Saturation, Element.Brightness = h, s, v
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))
	local Swatch = track(Element, box(5, Element.Value, 4))
	local Border = track(Element, outline(6, Theme.Border, 4))

	function Element:Paint()
		local open = Library.Popup and Library.Popup.Owner == self
		Swatch.Color = self.Value
		Border.Color = (open or self.Hovered) and Theme.Accent or Theme.Border
	end
	function Element:Pulse()
		Border.Color = pulse(Theme.AccentHover, Theme.AccentDark)
	end
	function Element:Place(x, y, width)
		Title.Text = fit(self.Title, Library.TextSize, width - 70)
		Title.Position = Vector2.new(x + 12, y + 7)
		Swatch.Position = Vector2.new(x + width - 30, y + 5)
		Swatch.Size = Vector2.new(18, 18)
		Border.Position = Swatch.Position
		Border.Size = Swatch.Size
		self:Paint()
	end
	function Element:Click()
		if Library.Popup and Library.Popup.Owner == self then
			Library:ClosePopup()
		else
			Library:OpenPicker(self)
		end
	end
	function Element:SetHSV(hue, saturation, brightness)
		self.Hue, self.Saturation, self.Brightness = hue, saturation, brightness
		self.Value = Color3.fromHSV(hue, saturation, brightness)
		self:Paint()
		fire(self, self.Value)
	end
	function Element:Set(color)
		local hue, saturation, brightness = toHSV(color)
		self:SetHSV(hue, saturation, brightness)
	end
	return Element
end

function Section:AddTextbox(config)
	local Element = newElement(self, config, "Textbox", 52)
	Element.Value = config.Default or ""
	Element.Placeholder = config.Placeholder or "Type here..."
	Element.MaxLength = config.MaxLength or 64
	Element.Numeric = config.Numeric == true
	Element.Filter = config.Filter
	local Title = track(Element, label(4, Element.Title, Element.TextColor or Theme.Text))
	local Back = track(Element, box(4, Theme.Element, 4))
	local Border = track(Element, outline(5, Theme.Border, 4))
	local Text = track(Element, label(5, "", Theme.Text))

	function Element:Paint()
		local typing = Library.Typing == self
		local shown = typing and Library.TypingText or self.Value
		Back.Color = self.Hovered and Theme.ElementHover or Theme.Element
		Border.Color = (typing or self.Hovered) and Theme.Accent or Theme.Border
		if typing then
			Text.Color = Theme.Text
			Library:RenderEdit(Text, self.X + 20, self.Y + 29, self.Width - 40, 5 + self.Layer)
		elseif shown == "" then
			Text.Text = fit(self.Placeholder, Library.TextSize, self.Width - 40)
			Text.Color = Theme.SubText
		else
			Text.Text = fit(shown, Library.TextSize, self.Width - 40)
			Text.Color = Theme.Text
		end
	end
	function Element:Pulse()
		Back.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	end
	function Element:Place(x, y, width)
		Title.Text = fit(self.Title, Library.TextSize, width - 24)
		Title.Position = Vector2.new(x + 12, y + 5)
		Back.Position = Vector2.new(x + 12, y + 24)
		Back.Size = Vector2.new(width - 24, 24)
		Border.Position = Back.Position
		Border.Size = Back.Size
		Text.Position = Vector2.new(x + 20, y + 29)
		self:Paint()
	end
	function Element:Click(mx)
		if Library.Typing ~= self then Library:StartTyping(self) end
		Library:EditClick(mx)
	end
	function Element:Tick()
		if Library.Typing == self then self:Paint() end
	end
	function Element:Set(value)
		value = tostring(value or "")
		self.Value = value
		self:Paint()
		fire(self, value)
	end
	return Element
end

function Section:AddItem(config)
	local Element = newElement(self, config, "Item", 28)
	Element.Value = config.Title or ""
	local Back = track(Element, box(4, Theme.Element, 4))
	local Title = track(Element, label(5, Element.Value, Element.TextColor or Theme.Text))
	local Cross = track(Element, box(5, Theme.Element, 4))
	local LineA = track(Element, draw("Line", {Color = Theme.SubText, Thickness = 2, ZIndex = 6, Visible = false, Transparency = 1}))
	local LineB = track(Element, draw("Line", {Color = Theme.SubText, Thickness = 2, ZIndex = 6, Visible = false, Transparency = 1}))

	function Element:OverCross(mx, my)
		return inside(mx, my, self.X + self.Width - 38, self.Y + 3, 22, 22)
	end
	function Element:Paint()
		local Mouse = Library.Mouse
		local over = self.Hovered and Mouse and self:OverCross(Mouse.X, Mouse.Y)
		local back = self.Hovered and Theme.ElementHover or Theme.Element
		local line = over and Theme.Text or Theme.SubText
		Back.Color = back
		Cross.Color = over and Theme.CloseDark or back
		LineA.Color = line
		LineB.Color = line
	end
	function Element:Pulse()
		local Mouse = Library.Mouse
		if Mouse and self:OverCross(Mouse.X, Mouse.Y) then
			Back.Color = Theme.ElementHover
			Cross.Color = pulse(Theme.CloseBright, Theme.CloseDark)
			LineA.Color = Theme.Text
			LineB.Color = Theme.Text
		else
			local back = pulse(Theme.PulseBright, Theme.PulseDark)
			Back.Color = back
			Cross.Color = back
			LineA.Color = Theme.SubText
			LineB.Color = Theme.SubText
		end
	end
	function Element:Place(x, y, width)
		Back.Position = Vector2.new(x + 12, y + 2)
		Back.Size = Vector2.new(width - 24, 24)
		Title.Text = fit(self.Value, Library.TextSize, width - 64)
		Title.Position = Vector2.new(x + 20, y + 7)
		local cx = x + width - 38
		Cross.Position = Vector2.new(cx, y + 3)
		Cross.Size = Vector2.new(22, 22)
		LineA.From = Vector2.new(cx + 7, y + 9)
		LineA.To = Vector2.new(cx + 15, y + 18)
		LineB.From = Vector2.new(cx + 15, y + 9)
		LineB.To = Vector2.new(cx + 7, y + 18)
		self:Paint()
	end
	function Element:Click(mx, my)
		if self:OverCross(mx, my) then fire(self, self.Value) end
	end
	return Element
end

function Section:RemoveElement(Element)
	local index = table.find(self.Elements, Element)
	if not index then return end
	table.remove(self.Elements, index)
	if Element.Id and Library.Options[Element.Id] == Element then Library.Options[Element.Id] = nil end
	if Library.Typing == Element then Library:StopTyping(true) end
	if Library.Popup and Library.Popup.Owner == Element then Library:ClosePopup() end
	local Owner = self.Tab.Window
	if Owner.Hovered == Element then Owner.Hovered = nil end
	for _, Object in ipairs(Element.Draws) do
		local position = table.find(Library.Drawings, Object)
		if position then table.remove(Library.Drawings, position) end
		pcall(function() Object:Remove() end)
	end
	Element.Draws = {}
	Element.Shown = false
	Library.Dirty = true
end

local Tab = {}
Tab.__index = Tab

function Tab:AddSection(title, side)
	local NewSection = setmetatable({
		Title = title,
		Side = (side == "Right" or side == "Full") and side or "Left",
		Tab = self,
		Elements = {},
		Back = box(2, Theme.Section, 8),
		Border = outline(3, Theme.Section, 8),
		Header = label(3, title, Theme.Header),
		Line = box(3, Theme.Line, 0),
	}, Section)
	NewSection.Header.Font = Library.Font
	self.Sections[#self.Sections + 1] = NewSection
	Library.Dirty = true
	return NewSection
end

for name, method in pairs(Section) do
	if name:sub(1, 3) == "Add" then
		Section[name] = function(self, ...)
			local previous = Library.Layer
			Library.Layer = self.Tab.Window.Layer
			local Result = table.pack(pcall(method, self, ...))
			Library.Layer = previous
			if not Result[1] then error(Result[2], 2) end
			return table.unpack(Result, 2, Result.n)
		end
	end
end

local addSection = Tab.AddSection
function Tab:AddSection(...)
	local previous = Library.Layer
	Library.Layer = self.Window.Layer
	local ok, Result = pcall(addSection, self, ...)
	Library.Layer = previous
	if not ok then error(Result, 2) end
	return Result
end

local Window = {}
Window.__index = Window

local topbarHeight = 36
local sidebarWidth = 150
local gap = 10

function Library:CreateWindow(config)
	config = config or {}
	local NewWindow = setmetatable({
		Title = config.Title or "VantaUI",
		SubTitle = config.SubTitle or "",
		Position = config.Position or Vector2.new(260, 160),
		Size = config.Size or Vector2.new(680, 480),
		MenuKey = (config.MenuKey == nil and 0xA1) or config.MenuKey or nil,
		SidebarWidth = config.Sidebar == false and 0 or 150,
		Layer = config.Layer or 0,
		StayOpen = config.StayOpen == true,
		OnClose = config.OnClose,
		MinSize = config.MinSize or Vector2.new(520, 360),
		Resizable = config.Resizable ~= false,
		BlockInput = config.BlockInput ~= false,
		Tabs = {},
		ActiveTab = nil,
		Visible = config.Visible ~= false,
		Minimized = false,
		Hovered = nil,
	}, Window)
	local previousLayer = Library.Layer
	Library.Layer = NewWindow.Layer
	NewWindow.Chrome = {
		Shadow = box(0, Color3.fromRGB(0, 0, 0), 10),
		Back = box(1, Theme.Background, 8),
		Border = outline(2, Theme.Line, 8),
		Topbar = box(2, Theme.Topbar, 8),
		TopbarFill = box(2, Theme.Topbar, 0),
		AccentLine = box(3, Theme.Accent, 0),
		Title = label(4, NewWindow.Title, Theme.Text, 16),
		SubTitle = label(4, NewWindow.SubTitle, Theme.SubText, 13),
		Sidebar = box(2, Theme.Sidebar, 0),
		SidebarFoot = box(2, Theme.Sidebar, 8),
		SidebarFootFill = box(2, Theme.Sidebar, 0),
		SidebarLine = box(3, Theme.Line, 0),
		MenuChip = box(4, Theme.Element, 4),
		MenuBorder = outline(5, Theme.Border, 4),
		MenuText = label(6, "", Theme.SubText, 13),
		Minimize = box(4, Theme.Topbar, 4),
		MinimizeLine = box(5, Theme.SubText, 0),
		Close = box(4, Theme.Topbar, 4),
		CloseA = draw("Line", {Color = Theme.SubText, Thickness = 2, ZIndex = 5, Visible = false, Transparency = 1}),
		CloseB = draw("Line", {Color = Theme.SubText, Thickness = 2, ZIndex = 5, Visible = false, Transparency = 1}),
		Grip = draw("Triangle", {Filled = true, Color = Theme.Line, ZIndex = 6, Visible = false, Transparency = 1}),
	}
	NewWindow.Chrome.Shadow.Transparency = 0.35
	NewWindow.Chrome.Title.Font = Library.Font
	Library.Layer = previousLayer
	Library.Windows[#Library.Windows + 1] = NewWindow
	NewWindow:ClampToScreen()
	NewWindow:Refresh()
	return NewWindow
end

function Window:AddTab(name)
	local NewTab = setmetatable({
		Name = name,
		Window = self,
		Sections = {},
		Back = box(3, Theme.Sidebar, 5),
		Indicator = box(4, Theme.Accent, 2),
		Text = label(4, name, Theme.SubText),
		Scroll = {Left = 0, Right = 0},
		ScrollMax = {Left = 0, Right = 0},
		Bars = {},
	}, Tab)
	for _, side in ipairs({"Left", "Right"}) do
		local Bar = {IsBar = true, Tab = NewTab, Side = side, Window = self, Track = box(3, Theme.Element, 2), Thumb = box(4, Theme.ElementHover, 2)}
		function Bar:Drag(mx, my)
			local range = math.max(self.Height - self.ThumbHeight, 1)
			local ratio = math.clamp((my - self.GrabOffset - self.Y) / range, 0, 1)
			self.Tab.Scroll[self.Side] = ratio * self.Tab.ScrollMax[self.Side]
			self.Window:Refresh()
		end
		function Bar:Paint()
			self.Window:Refresh()
		end
		function Bar:Scroll(pixels)
			local maximum = self.Tab.ScrollMax[self.Side]
			if maximum <= 0 then return false end
			self.Tab.Scroll[self.Side] = math.clamp(self.Tab.Scroll[self.Side] + pixels, 0, maximum)
			self.Window:Refresh()
			return true
		end
		local Pan = {IsPan = true, Bar = Bar}
		function Pan:Drag(mx, my)
			local maximum = Bar.Tab.ScrollMax[Bar.Side]
			Bar.Tab.Scroll[Bar.Side] = math.clamp(self.StartScroll - (my - self.StartY), 0, maximum)
			Bar.Window:Refresh()
		end
		function Pan:Paint()
			Bar.Window:Refresh()
		end
		Bar.Pan = Pan
		NewTab.Bars[side] = Bar
	end
	self.Tabs[#self.Tabs + 1] = NewTab
	if not self.ActiveTab then self.ActiveTab = NewTab end
	Library.Dirty = true
	return NewTab
end

local addTab = Window.AddTab
function Window:AddTab(...)
	local previous = Library.Layer
	Library.Layer = self.Layer
	local ok, Result = pcall(addTab, self, ...)
	Library.Layer = previous
	if not ok then error(Result, 2) end
	return Result
end

function Window:SelectTab(NewTab)
	if self.ActiveTab == NewTab then return end
	Library:ClosePopup()
	Library:StopTyping(true)
	self.ActiveTab = NewTab
	self:Refresh()
end

function Window:MenuKeyText()
	if Library.Binding == self then return "Press a key..." end
	return "Close/Open: " .. Library.KeyName(self.MenuKey)
end

function Window:Refresh()
	local C = self.Chrome
	local x, y = self.Position.X, self.Position.Y
	local width = self.Size.X
	local height = self.Minimized and topbarHeight or self.Size.Y
	local shown = self.Visible and not Library.Unloaded

	C.Shadow.Position = Vector2.new(x - 4, y - 4)
	C.Shadow.Size = Vector2.new(width + 8, height + 8)
	C.Back.Position = Vector2.new(x, y)
	C.Back.Size = Vector2.new(width, height)
	C.Border.Position = C.Back.Position
	C.Border.Size = C.Back.Size
	C.Topbar.Position = Vector2.new(x, y)
	C.Topbar.Size = Vector2.new(width, topbarHeight)
	C.TopbarFill.Position = Vector2.new(x, y + topbarHeight - 10)
	C.TopbarFill.Size = Vector2.new(width, 10)
	C.TopbarFill.Visible = shown and not self.Minimized
	C.AccentLine.Position = Vector2.new(x, y + topbarHeight - 2)
	C.AccentLine.Size = Vector2.new(width, 2)
	C.Title.Text = self.Title
	C.Title.Position = Vector2.new(x + 14, y + 10)
	C.SubTitle.Text = self.SubTitle
	C.SubTitle.Position = Vector2.new(x + 22 + Library.TextWidth(self.Title, 16), y + 12)

	local closeX = x + width - 32
	C.Close.Position = Vector2.new(closeX, y + 7)
	C.Close.Size = Vector2.new(24, 22)
	C.CloseA.From = Vector2.new(closeX + 7, y + 12)
	C.CloseA.To = Vector2.new(closeX + 17, y + 23)
	C.CloseB.From = Vector2.new(closeX + 17, y + 12)
	C.CloseB.To = Vector2.new(closeX + 7, y + 23)
	local minimizeX = closeX - 28
	C.Minimize.Position = Vector2.new(minimizeX, y + 7)
	C.Minimize.Size = Vector2.new(24, 22)
	C.MinimizeLine.Position = Vector2.new(minimizeX + 7, y + 18)
	C.MinimizeLine.Size = Vector2.new(10, 2)
	local menuText = self:MenuKeyText()
	local chipWidth = Library.TextWidth(menuText, 13) + 18
	C.MenuChip.Position = Vector2.new(minimizeX - 8 - chipWidth, y + 8)
	C.MenuChip.Size = Vector2.new(chipWidth, 20)
	C.MenuBorder.Position = C.MenuChip.Position
	C.MenuBorder.Size = C.MenuChip.Size
	C.MenuText.Text = menuText
	C.MenuText.Center = true
	C.MenuText.Position = Vector2.new(C.MenuChip.Position.X + chipWidth / 2, y + 18)
	C.MenuText.Color = Library.Binding == self and Theme.Accent or Theme.SubText
	C.MenuBorder.Color = (Library.Binding == self or self.Hovered == "Menu") and Theme.Accent or Theme.Border
	C.Close.Color = self.Hovered == "Close" and Color3.fromRGB(170, 45, 45) or Theme.Topbar
	C.Minimize.Color = self.Hovered == "Minimize" and Theme.ElementHover or Theme.Topbar
	C.MenuChip.Color = Theme.Element

	C.Sidebar.Position = Vector2.new(x + 1, y + topbarHeight)
	local sidebarWidth = self.SidebarWidth
	C.Sidebar.Size = Vector2.new(math.max(sidebarWidth - 1, 0), math.max(height - topbarHeight - 9, 0))
	C.SidebarFoot.Position = Vector2.new(x + 1, y + height - 17)
	C.SidebarFoot.Size = Vector2.new(math.max(sidebarWidth - 1, 0), 16)
	C.SidebarFootFill.Position = Vector2.new(x + 12, y + height - 17)
	C.SidebarFootFill.Size = Vector2.new(math.max(sidebarWidth - 12, 0), 16)
	C.SidebarLine.Position = Vector2.new(x + sidebarWidth, y + topbarHeight)
	C.SidebarLine.Size = Vector2.new(1, height - topbarHeight)
	C.Grip.PointA = Vector2.new(x + width - 8, y + height - 18)
	C.Grip.PointB = Vector2.new(x + width - 8, y + height - 8)
	C.Grip.PointC = Vector2.new(x + width - 18, y + height - 8)
	C.Grip.Color = (self.Hovered == "Resize" or (Library.Dragging == self and self.DragMode == "Resize")) and Theme.Accent or Theme.Line

	for name, Object in pairs(C) do
		if name ~= "TopbarFill" then Object.Visible = shown end
	end
	local body = shown and not self.Minimized
	for _, name in ipairs({"Sidebar", "SidebarFoot", "SidebarFootFill", "SidebarLine"}) do C[name].Visible = body and sidebarWidth > 0 end
	for _, name in ipairs({"MenuChip", "MenuBorder", "MenuText"}) do C[name].Visible = shown and self.MenuKey ~= nil end
	C.Grip.Visible = body and self.Resizable

	for i, TabItem in ipairs(self.Tabs) do
		local ty = y + topbarHeight + 10 + (i - 1) * 34
		local active = self.ActiveTab == TabItem
		local hovered = self.Hovered == TabItem
		TabItem.Back.Position = Vector2.new(x + 8, ty)
		TabItem.Back.Size = Vector2.new(sidebarWidth - 16, 28)
		TabItem.Back.Color = active and Theme.Element or (hovered and Theme.Section or Theme.Sidebar)
		TabItem.Indicator.Position = Vector2.new(x + 8, ty + 6)
		TabItem.Indicator.Size = Vector2.new(3, 16)
		TabItem.Text.Position = Vector2.new(x + 22, ty + 7)
		TabItem.Text.Color = active and Theme.Accent or (hovered and Theme.Text or Theme.SubText)
		local listed = body and sidebarWidth > 0
		TabItem.Back.Visible = listed
		TabItem.Indicator.Visible = listed and active
		TabItem.Text.Visible = listed
		TabItem.Top = ty
	end

	local contentX = x + sidebarWidth + gap
	local contentY = y + topbarHeight + gap
	local contentBottom = y + height - gap
	local viewHeight = math.max(contentBottom - contentY, 1)
	local columnWidth = math.floor((width - sidebarWidth - gap * 3) / 2)
	local fullWidth = columnWidth * 2 + gap
	self.ContentX, self.ContentY, self.ContentBottom, self.ColumnWidth = contentX, contentY, contentBottom, columnWidth
	for _, TabItem in ipairs(self.Tabs) do
		local active = body and self.ActiveTab == TabItem
		local unified = false
		for _, S in ipairs(TabItem.Sections) do
			if S.Side == "Full" then unified = true end
		end
		TabItem.Unified = unified
		local cursor = {Left = 0, Right = 0}
		for _, S in ipairs(TabItem.Sections) do
			local sectionWidth = S.Side == "Full" and fullWidth or columnWidth
			local sectionHeight = 32
			for _, Element in ipairs(S.Elements) do
				if not Element.Hidden then
					if Element.Measure then Element:Measure(sectionWidth) end
					sectionHeight += Element.Height
				end
			end
			S.Height = sectionHeight + 6
			S.Width = sectionWidth
			if S.Side == "Full" then
				S.Offset = math.max(cursor.Left, cursor.Right)
				cursor.Left = S.Offset + S.Height + gap
				cursor.Right = cursor.Left
			else
				S.Offset = cursor[S.Side]
				cursor[S.Side] += S.Height + gap
			end
		end
		local totals = unified and {Left = math.max(cursor.Left, cursor.Right), Right = 0} or cursor
		for _, side in ipairs({"Left", "Right"}) do
			local total = math.max(totals[side] - gap, 0)
			local maximum = math.max(total - viewHeight, 0)
			TabItem.ScrollMax[side] = maximum
			TabItem.Scroll[side] = math.clamp(TabItem.Scroll[side], 0, maximum)
			local Bar = TabItem.Bars[side]
			local trackX = (side == "Left" and not unified) and contentX + columnWidth + 3 or contentX + fullWidth + 3
			local thumbHeight = math.max(viewHeight * viewHeight / math.max(total, 1), 24)
			local ratio = maximum > 0 and TabItem.Scroll[side] / maximum or 0
			Bar.X, Bar.Y, Bar.Height, Bar.ThumbHeight = trackX, contentY, viewHeight, thumbHeight
			Bar.ThumbY = contentY + (viewHeight - thumbHeight) * ratio
			Bar.Track.Position = Vector2.new(trackX, contentY)
			Bar.Track.Size = Vector2.new(4, viewHeight)
			Bar.Thumb.Position = Vector2.new(trackX, Bar.ThumbY)
			Bar.Thumb.Size = Vector2.new(4, thumbHeight)
			Bar.Thumb.Color = (Library.Dragging == Bar or self.Hovered == Bar) and Theme.Accent or Theme.ElementHover
			local scrollable = active and maximum > 0
			if scrollable and not Bar.WasShown then Bar.GlowStart = tick() end
			Bar.WasShown = scrollable
			Bar.Shown = scrollable
			Bar.Track.Visible = scrollable
			Bar.Thumb.Visible = scrollable
		end
		for _, S in ipairs(TabItem.Sections) do
			local scroll = unified and TabItem.Scroll.Left or TabItem.Scroll[S.Side == "Full" and "Left" or S.Side]
			local sx = S.Side == "Right" and contentX + columnWidth + gap or contentX
			local sectionWidth = S.Width
			local sy = contentY + S.Offset - scroll
			local top = math.max(sy, contentY)
			local bottom = math.min(sy + S.Height, contentBottom)
			S.Back.Position = Vector2.new(sx, top)
			S.Back.Size = Vector2.new(sectionWidth, math.max(bottom - top, 0))
			S.Border.Position = S.Back.Position
			S.Border.Size = S.Back.Size
			S.Header.Position = Vector2.new(sx + 14, sy + 9)
			S.Line.Position = Vector2.new(sx + 12, sy + 28)
			S.Line.Size = Vector2.new(sectionWidth - 24, 1)
			local cardShown = active and bottom - top > 4
			local headerShown = active and sy >= contentY and sy + 30 <= contentBottom
			S.Back.Visible = cardShown
			S.Border.Visible = cardShown
			S.Header.Visible = headerShown
			S.Line.Visible = headerShown
			local ey = sy + 32
			for _, Element in ipairs(S.Elements) do
				Element.X, Element.Y, Element.Width = sx, ey, sectionWidth
				Element.Shown = active and not Element.Hidden and ey >= contentY and ey + Element.Height <= contentBottom
				setVisible(Element.Draws, Element.Shown)
				if Element.Shown then Element:Place(sx, ey, sectionWidth) end
				if Element.ShowLines then Element:ShowLines(Element.Shown) end
				if not Element.Hidden then ey += Element.Height end
			end
		end
	end
	if Library.Typing and Library.Typing.Kind and not Library.Typing.Shown then Library:StopTyping(false) end
	if Library.Popup then
		if Library.Popup.Owner.Shown == false then
			Library:ClosePopup()
		else
			Library.Popup:Place()
		end
	end
end

function Window:ClampToScreen()
	local camera = workspace.CurrentCamera
	local ok, viewport = pcall(function() return camera.ViewportSize end)
	if not (ok and viewport and viewport.X > 0 and viewport.Y > 0) then return end
	local height = self.Minimized and topbarHeight or self.Size.Y
	local x = math.clamp(self.Position.X, 0, math.max(viewport.X - self.Size.X, 0))
	local y = math.clamp(self.Position.Y, 0, math.max(viewport.Y - height, 0))
	self.Position = Vector2.new(math.floor(x), math.floor(y))
end

function Window:Destroy()
	local Doomed = {}
	for _, Object in pairs(self.Chrome) do Doomed[Object] = true end
	for _, TabItem in ipairs(self.Tabs) do
		for _, Object in ipairs({TabItem.Back, TabItem.Indicator, TabItem.Text}) do Doomed[Object] = true end
		for _, Bar in pairs(TabItem.Bars) do
			Doomed[Bar.Track] = true
			Doomed[Bar.Thumb] = true
		end
		for _, S in ipairs(TabItem.Sections) do
			for _, Object in ipairs({S.Back, S.Border, S.Header, S.Line}) do Doomed[Object] = true end
			for _, Element in ipairs(S.Elements) do
				for _, Object in ipairs(Element.Draws) do Doomed[Object] = true end
				if Element.Id and Library.Options[Element.Id] == Element then Library.Options[Element.Id] = nil end
				if Library.Typing == Element then Library:StopTyping(true) end
				if Library.Popup and Library.Popup.Owner == Element then Library:ClosePopup() end
				local position = table.find(Library.Keybinds, Element)
				if position then table.remove(Library.Keybinds, position) end
			end
		end
	end
	if Library.Dragging == self or (type(Library.Dragging) == "table" and (Library.Dragging.Window == self or (Library.Dragging.Bar and Library.Dragging.Bar.Window == self))) then Library.Dragging = nil end
	if Library.Binding == self then Library.Binding = nil end
	local Kept = {}
	for _, Object in ipairs(Library.Drawings) do
		if Doomed[Object] then
			pcall(function() Object:Remove() end)
		else
			Kept[#Kept + 1] = Object
		end
	end
	Library.Drawings = Kept
	local index = table.find(Library.Windows, self)
	if index then table.remove(Library.Windows, index) end
	self.Visible = false
	self.Destroyed = true
end

function Window:HideChildren()
	for _, Other in ipairs(Library.Windows) do
		if Other ~= self and Other.MenuKey == nil and not Other.StayOpen and Other.Visible then Other:SetVisible(false) end
	end
end

function Window:SetVisible(visible)
	self.Visible = visible
	if visible then self:ClampToScreen() end
	if not visible then
		Library:ClosePopup()
		Library:StopTyping(true)
		if Library.Binding and Library.Binding ~= self then Library.Binding = nil end
	end
	self:Refresh()
end

function Window:SetMinimized(minimized)
	if self.Minimized == minimized then return end
	self.Minimized = minimized
	Library:ClosePopup()
	if minimized then Library:StopTyping(true) end
	self:Refresh()
end

local function popupRows(count)
	Library.Rows = Library.Rows or {}
	for i = #Library.Rows + 1, count do
		Library.Rows[i] = {
			Back = box(21, Theme.Element, 0),
			Check = box(22, Theme.CheckOff, 3),
			CheckBorder = outline(23, Theme.Border, 3),
			Text = label(23, "", Theme.Text),
			Number = label(24, "", Theme.SubText, Library.TextSize - 1),
			Line = box(22, Theme.Line, 0),
		}
	end
	return Library.Rows
end

function Library:ClosePopup()
	local Popup = self.Popup
	if not Popup then return end
	if self.Typing and self.Typing.InPopup then self:StopTyping(false) end
	self.Popup = nil
	Popup.Owner.Picked = nil
	setVisible(Popup.Draws, false)
	if Popup.Rows then
		for _, Row in ipairs(Popup.Rows) do setVisible({Row.Back, Row.Check, Row.CheckBorder, Row.Text, Row.Number, Row.Line}, false) end
	end
	if Popup.Owner.Paint then Popup.Owner:Paint() end
	if self.Dragging == Popup then self.Dragging = nil end
end

function Library:OpenList(Owner)
	self:ClosePopup()
	local maxRows = 8
	local Rows = popupRows(maxRows)
	local Frame = self.ListFrame or box(20, Theme.Section, 5)
	local Border = self.ListBorder or outline(24, Theme.Accent, 5)
	self.ListFrame, self.ListBorder = Frame, Border
	local Track = self.ListTrack or box(22, Theme.Element, 2)
	local Thumb = self.ListThumb or box(23, Theme.ElementHover, 2)
	self.ListTrack, self.ListThumb = Track, Thumb
	local Items = Owner.Items
	local Popup = {Owner = Owner, Draws = {Frame, Border, Track, Thumb}, Rows = {}, Offset = 0}
	local count = math.min(#Items, maxRows)
	local scrollable = #Items > count
	local maximum = #Items - count
	for i = 1, count do Popup.Rows[i] = Rows[i] end
	if not Owner.Multi then
		for i, Item in ipairs(Items) do
			if Item.Value ~= nil and Item.Value == Owner.Value then Popup.Offset = math.clamp(i - count, 0, maximum) end
		end
	end

	function Popup:Place()
		local x, y = Owner.X + 12, Owner.Y + 50
		local width = Owner.Width - 24
		self.X, self.Y, self.Width, self.Height = x, y, width, count * 24 + 4
		Frame.Position = Vector2.new(x, y)
		Frame.Size = Vector2.new(width, self.Height)
		Border.Position = Frame.Position
		Border.Size = Frame.Size
		local rowWidth = scrollable and width - 12 or width
		self.TrackX = x + width - 9
		self.TrackY = y + 4
		self.TrackHeight = self.Height - 8
		self.ThumbHeight = math.max(self.TrackHeight * count / #Items, 16)
		self.ThumbY = self.TrackY + (maximum > 0 and (self.TrackHeight - self.ThumbHeight) * self.Offset / maximum or 0)
		Track.Position = Vector2.new(self.TrackX, self.TrackY)
		Track.Size = Vector2.new(4, self.TrackHeight)
		Thumb.Position = Vector2.new(self.TrackX, self.ThumbY)
		Thumb.Size = Vector2.new(4, self.ThumbHeight)
		Thumb.Color = (Library.Dragging == self or self.OverBar) and Theme.Accent or Theme.ElementHover
		Track.Visible = scrollable
		Thumb.Visible = scrollable
		for i, Row in ipairs(self.Rows) do
			local Item = Items[i + self.Offset]
			local ry = y + 2 + (i - 1) * 24
			Row.Back.Position = Vector2.new(x + 2, ry)
			Row.Back.Size = Vector2.new(rowWidth - 4, 24)
			Row.Back.Visible = true
			Row.Text.Visible = true
			if Item.Header then
				Row.Back.Color = Theme.Section
				Row.Check.Visible = false
				Row.CheckBorder.Visible = false
				Row.Number.Visible = false
				local text = fit(Item.Header, Library.TextSize - 1, rowWidth - 60)
				Row.Text.Text = text
				Row.Text.Size = Library.TextSize - 1
				Row.Text.Color = Theme.Accent
				Row.Text.Position = Vector2.new(x + 10, ry + 6)
				local lineX = x + 18 + Library.TextWidth(text, Library.TextSize - 1)
				Row.Line.Position = Vector2.new(lineX, ry + 12)
				Row.Line.Size = Vector2.new(math.max(x + rowWidth - 10 - lineX, 0), 1)
				Row.Line.Visible = true
			else
				local value = Item.Value
				local selected = Owner.Multi and Owner.Value[value] or (not Owner.Multi and Owner.Value == value)
				local picked = Owner.Reorder and Owner.Picked == value
				Row.Line.Visible = false
				Row.Text.Size = Library.TextSize
				Row.Back.Color = self.HoverRow == i and Theme.ElementHover or Theme.Section
				Row.Number.Visible = Owner.Reorder
				local indent = Owner.Grouped and 8 or 0
				local textX = x + 12 + indent
				if Owner.Reorder then
					local number = tostring(Item.Index or i + self.Offset)
					local size = Library.TextSize - 1
					Row.Check.Position = Vector2.new(x + 10 + indent, ry + 3)
					Row.Check.Size = Vector2.new(18, 18)
					Row.Check.Color = Theme.CheckOff
					Row.CheckBorder.Position = Row.Check.Position
					Row.CheckBorder.Size = Row.Check.Size
					Row.CheckBorder.Color = Theme.Border
					Row.Check.Visible = true
					Row.CheckBorder.Visible = true
					Row.Number.Center = false
					Row.Number.Size = size
					Row.Number.Text = number
					Row.Number.Color = picked and Theme.Accent or Theme.SubText
					Row.Number.Position = Vector2.new(math.floor(x + 10 + indent + (18 - Library.TextWidth(number, size)) / 2 + 0.5), ry + 6)
					selected = picked
					textX = x + 36 + indent
				elseif Owner.Multi then
					Row.Check.Position = Vector2.new(x + 10 + indent, ry + 5)
					Row.Check.Size = Vector2.new(14, 14)
					Row.Check.Color = selected and Theme.Accent or Theme.CheckOff
					Row.CheckBorder.Position = Row.Check.Position
					Row.CheckBorder.Size = Row.Check.Size
					Row.CheckBorder.Color = selected and Theme.Accent or Theme.Border
					Row.Check.Visible = true
					Row.CheckBorder.Visible = true
					textX = x + 32 + indent
				else
					Row.Check.Visible = false
					Row.CheckBorder.Visible = false
				end
				Row.Text.Text = fit(value, Library.TextSize, rowWidth - (textX - x) - 10)
				Row.Text.Position = Vector2.new(textX, ry + 5)
				Row.Text.Color = selected and Theme.Accent or Theme.Text
			end
		end
	end
	function Popup:Hit(mx, my)
		return inside(mx, my, self.X, self.Y, self.Width, self.Height)
	end
	function Popup:Pulse()
		local Row = self.HoverRow and self.Rows[self.HoverRow]
		if Row then Row.Back.Color = pulse(Theme.PulseBright, Theme.PulseDark) end
		if scrollable and self.GlowStart then
			local normal = (Library.Dragging == self or self.OverBar) and Theme.Accent or Theme.ElementHover
			local color = glowColor(self.GlowStart, normal)
			Thumb.Color = color or normal
			if not color then self.GlowStart = nil end
		end
	end
	function Popup:Hover(mx, my)
		local row = math.floor((my - self.Y - 2) / 24) + 1
		local overBar = scrollable and self:Hit(mx, my) and mx >= self.TrackX - 4
		local Item = Items[row + self.Offset]
		local hovered = self:Hit(mx, my) and not overBar and row >= 1 and row <= #self.Rows and Item and not Item.Header and row or nil
		if overBar ~= self.OverBar then
			self.OverBar = overBar
			self:Place()
		end
		if hovered ~= self.HoverRow then
			Library.PulseStart = tick()
			self.HoverRow = hovered
			self:Place()
		end
	end
	function Popup:Scroll(steps)
		if not scrollable then return false end
		local offset = math.clamp(self.Offset + steps, 0, maximum)
		if offset == self.Offset then return true end
		self.Offset = offset
		self.HoverRow = nil
		self:Place()
		return true
	end
	function Popup:Drag(mx, my)
		if self.Grab == "Rows" then
			local moved = my - self.PressY
			if math.abs(moved) > 6 then self.Moved = true end
			if self.Moved and scrollable then
				local offset = math.clamp(self.PressOffset - math.floor(moved / 24 + 0.5), 0, maximum)
				if offset ~= self.Offset then
					self.Offset = offset
					self.HoverRow = nil
					self:Place()
				end
			end
			return
		end
		local range = math.max(self.TrackHeight - self.ThumbHeight, 1)
		local ratio = math.clamp((my - self.GrabOffset - self.TrackY) / range, 0, 1)
		self.Offset = math.floor(ratio * maximum + 0.5)
		self:Place()
	end
	function Popup:Release()
		local grab = self.Grab
		self.Grab = nil
		if grab ~= "Rows" or self.Moved then
			if self == Library.Popup then self:Place() end
			return
		end
		local Item = Items[self.PressRow + self.PressOffset]
		if self.PressRow >= 1 and self.PressRow <= #self.Rows and Item and not Item.Header then
			Owner:Choose(Item.Value)
			if self == Library.Popup then self:Place() end
		end
	end
	function Popup:Click(mx, my)
		if scrollable and mx >= self.TrackX - 4 then
			if my >= self.ThumbY and my <= self.ThumbY + self.ThumbHeight then
				self.GrabOffset = my - self.ThumbY
			else
				self.GrabOffset = self.ThumbHeight / 2
			end
			self.Grab = "Bar"
			Library.Dragging = self
			self:Drag(mx, my)
			return
		end
		self.Grab = "Rows"
		self.PressY = my
		self.PressOffset = self.Offset
		self.PressRow = math.floor((my - self.Y - 2) / 24) + 1
		self.Moved = false
		Library.Dragging = self
	end
	self.Popup = Popup
	if scrollable then Popup.GlowStart = tick() end
	setVisible(Popup.Draws, true)
	Popup:Place()
	Owner:Paint()
end

local gridSize = 12
local gridCell = 12
local hueSegments = 24

local function colorBytes(color)
	return math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)
end

local function pickerField(kind)
	local Field = {
		InPopup = true,
		Field = kind,
		Back = box(24, Theme.CheckOff, 4),
		Border = outline(25, Theme.Border, 4),
		Text = label(26, "", Theme.Text, 12),
		Prefix = label(27, kind == "Hex" and "#" or kind, Theme.SubText, 12),
		MaxLength = kind == "Hex" and 7 or 3,
		Numeric = kind ~= "Hex",
		Filter = kind == "Hex" and "[%x#]" or nil,
	}
	function Field:Current()
		local r, g, b = colorBytes(self.Owner.Value)
		if self.Field == "Hex" then return ("%02X%02X%02X"):format(r, g, b) end
		return tostring(({R = r, G = g, B = b})[self.Field])
	end
	function Field:EditText()
		return self:Current()
	end
	function Field:Paint()
		local Popup = Library.Popup
		if Popup and Popup.Owner == self.Owner and Popup.Place then Popup:Place() end
	end
	function Field:Commit(text)
		if text then
			local r, g, b = colorBytes(self.Owner.Value)
			if self.Field == "Hex" then
				local hex = text:gsub("#", "")
				if #hex == 3 then hex = hex:sub(1, 1):rep(2) .. hex:sub(2, 2):rep(2) .. hex:sub(3, 3):rep(2) end
				if #hex == 6 and hex:match("^%x+$") then
					r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
					self.Owner:Set(Color3.fromRGB(r, g, b))
				end
			else
				local number = tonumber(text)
				if number then
					number = math.clamp(math.floor(number + 0.5), 0, 255)
					if self.Field == "R" then r = number elseif self.Field == "G" then g = number else b = number end
					self.Owner:Set(Color3.fromRGB(r, g, b))
				end
			end
		end
		self:Paint()
	end
	return Field
end

function Library:OpenPicker(Owner)
	self:ClosePopup()
	if not self.Picker then
		local Picker = {Cells = {}, Hues = {}}
		Picker.Frame = box(20, Theme.Section, 6)
		Picker.Border = outline(27, Theme.Accent, 6)
		for i = 1, gridSize * gridSize do Picker.Cells[i] = box(21, Color3.new(1, 1, 1), 0) end
		for i = 1, hueSegments do Picker.Hues[i] = box(21, Color3.new(1, 1, 1), 0) end
		Picker.Cursor = outline(24, Color3.new(1, 1, 1), 3)
		Picker.HueCursor = outline(24, Color3.new(1, 1, 1), 2)
		Picker.Preview = box(22, Color3.new(1, 1, 1), 4)
		Picker.PreviewBorder = outline(23, Theme.Border, 4)
		Picker.Fields = {pickerField("Hex"), pickerField("R"), pickerField("G"), pickerField("B")}
		self.Picker = Picker
	end
	local P = self.Picker
	local Draws = {P.Frame, P.Border, P.Cursor, P.HueCursor, P.Preview, P.PreviewBorder}
	for _, Cell in ipairs(P.Cells) do Draws[#Draws + 1] = Cell end
	for _, Hue in ipairs(P.Hues) do Draws[#Draws + 1] = Hue end
	for _, Field in ipairs(P.Fields) do
		Field.Owner = Owner
		Draws[#Draws + 1] = Field.Back
		Draws[#Draws + 1] = Field.Border
		Draws[#Draws + 1] = Field.Text
		Draws[#Draws + 1] = Field.Prefix
	end
	local Popup = {Owner = Owner, Draws = Draws, Fields = P.Fields}
	local squareSize = gridSize * gridCell
	local fieldHeight = 22

	function Popup:Place()
		local width = squareSize + 44
		local height = 8 + squareSize + 8 + fieldHeight + 6 + fieldHeight + 8
		local x = Owner.X + Owner.Width - 12 - width
		local y = Owner.Y + 28
		self.X, self.Y, self.Width, self.Height = x, y, width, height
		P.Frame.Position = Vector2.new(x, y)
		P.Frame.Size = Vector2.new(width, height)
		P.Border.Position = P.Frame.Position
		P.Border.Size = P.Frame.Size
		self.SquareX, self.SquareY = x + 8, y + 8
		for row = 0, gridSize - 1 do
			for column = 0, gridSize - 1 do
				local Cell = P.Cells[row * gridSize + column + 1]
				Cell.Position = Vector2.new(self.SquareX + column * gridCell, self.SquareY + row * gridCell)
				Cell.Size = Vector2.new(gridCell, gridCell)
				Cell.Color = Color3.fromHSV(Owner.Hue, column / (gridSize - 1), 1 - row / (gridSize - 1))
			end
		end
		self.HueX = self.SquareX + squareSize + 8
		local segment = squareSize / hueSegments
		for i, Hue in ipairs(P.Hues) do
			Hue.Position = Vector2.new(self.HueX, self.SquareY + (i - 1) * segment)
			Hue.Size = Vector2.new(16, segment + 1)
			Hue.Color = Color3.fromHSV((i - 1) / hueSegments, 1, 1)
		end
		P.Cursor.Position = Vector2.new(self.SquareX + Owner.Saturation * squareSize - 4, self.SquareY + (1 - Owner.Brightness) * squareSize - 4)
		P.Cursor.Size = Vector2.new(8, 8)
		P.HueCursor.Position = Vector2.new(self.HueX - 2, self.SquareY + Owner.Hue * squareSize - 2)
		P.HueCursor.Size = Vector2.new(20, 4)

		local rowY = self.SquareY + squareSize + 8
		P.Preview.Position = Vector2.new(self.SquareX, rowY)
		P.Preview.Size = Vector2.new(fieldHeight, fieldHeight)
		P.Preview.Color = Owner.Value
		P.PreviewBorder.Position = P.Preview.Position
		P.PreviewBorder.Size = P.Preview.Size
		local inner = width - 16
		local channelWidth = (inner - 12) / 3
		local Boxes = {
			Hex = {self.SquareX + fieldHeight + 6, rowY, inner - fieldHeight - 6},
			R = {self.SquareX, rowY + fieldHeight + 6, channelWidth},
			G = {self.SquareX + channelWidth + 6, rowY + fieldHeight + 6, channelWidth},
			B = {self.SquareX + (channelWidth + 6) * 2, rowY + fieldHeight + 6, channelWidth},
		}
		for _, Field in ipairs(P.Fields) do
			local Spot = Boxes[Field.Field]
			local typing = Library.Typing == Field
			Field.X, Field.Y, Field.Width = Spot[1], Spot[2], Spot[3]
			Field.Back.Position = Vector2.new(Spot[1], Spot[2])
			Field.Back.Size = Vector2.new(Spot[3], fieldHeight)
			Field.Border.Position = Field.Back.Position
			Field.Border.Size = Field.Back.Size
			Field.Border.Color = typing and Theme.Accent or (self.HoverField == Field and Theme.AccentDark or Theme.Border)
			local prefix = Field.Field == "Hex" and "#" or Field.Field
			Field.Prefix.Text = prefix
			Field.Prefix.Position = Vector2.new(Spot[1] + 7, Spot[2] + 5)
			local textX = Spot[1] + 7 + Library.TextWidth(prefix, 12) + (Field.Field == "Hex" and 1 or 6)
			if typing then
				Field.Text.Color = Theme.Text
				Library:RenderEdit(Field.Text, textX, Spot[2] + 5, Spot[1] + Spot[3] - 6 - textX, 26)
			else
				Field.Text.Text = Field:Current()
				Field.Text.Color = Theme.SubText
				Field.Text.Position = Vector2.new(textX, Spot[2] + 5)
			end
		end
	end
	function Popup:Hit(mx, my)
		return inside(mx, my, self.X, self.Y, self.Width, self.Height)
	end
	function Popup:FieldAt(mx, my)
		for _, Field in ipairs(P.Fields) do
			if Field.X and inside(mx, my, Field.X, Field.Y, Field.Width, fieldHeight) then return Field end
		end
		return nil
	end
	function Popup:Hover(mx, my)
		local Field = self:FieldAt(mx, my)
		if Field ~= self.HoverField then
			self.HoverField = Field
			self:Place()
		end
	end
	function Popup:Drag(mx, my)
		if self.Grab == "Square" then
			local saturation = math.clamp((mx - self.SquareX) / squareSize, 0, 1)
			local brightness = 1 - math.clamp((my - self.SquareY) / squareSize, 0, 1)
			Owner:SetHSV(Owner.Hue, saturation, brightness)
		elseif self.Grab == "Hue" then
			local hue = math.clamp((my - self.SquareY) / squareSize, 0, 0.999)
			Owner:SetHSV(hue, Owner.Saturation, Owner.Brightness)
		end
		self:Place()
	end
	function Popup:Click(mx, my)
		local Field = self:FieldAt(mx, my)
		if Library.Typing and Library.Typing ~= Field then Library:StopTyping(false) end
		if Field then
			if Library.Typing ~= Field then Library:StartTyping(Field) end
			Library:EditClick(mx)
			return
		end
		if inside(mx, my, self.SquareX, self.SquareY, squareSize, squareSize) then
			self.Grab = "Square"
		elseif inside(mx, my, self.HueX, self.SquareY, 16, squareSize) then
			self.Grab = "Hue"
		else
			return
		end
		Library.Dragging = self
		self:Drag(mx, my)
	end
	self.Popup = Popup
	setVisible(Draws, true)
	Popup:Place()
	Owner:Paint()
end

function Library:StartBinding(Target)
	self:ClosePopup()
	self:StopTyping(false)
	self.Binding = Target
	self.BindHeld = {}
	for _, code in ipairs(scanCodes) do self.BindHeld[code] = keyDown(code) end
	for _, W in ipairs(self.Windows) do W:Refresh() end
end

function Library:FinishBinding(code)
	local Target = self.Binding
	self.Binding = nil
	if not Target then return end
	if Target.Chrome then
		if code and code ~= 0x1B then Target.MenuKey = code end
		Target.MenuHeld = true
		Target:Refresh()
		return
	end
	if code == 0x1B then
		Target:Paint()
		return
	end
	if code == 0x08 or code == 0x2E then code = nil end
	Target:Bind(code)
	Target.Held = code and true or false
end

function Library:EnsureEditDraws()
	if self.CaretLine then return end
	self.CaretLine = box(30, Theme.Text, 0)
	self.SelectBox = box(28, Theme.AccentDark, 2)
	self.EditDragger = {}
	function self.EditDragger:Drag(mx)
		local L = Library
		if not L.Typing then return end
		L.Caret = L:EditIndexAt(mx)
		L.CaretMoved = tick()
		L.Typing:Paint()
	end
end

function Library:Selection()
	local anchor, caret = self.Anchor, self.Caret
	if not anchor or anchor == caret then return caret, caret, false end
	return math.min(anchor, caret), math.max(anchor, caret), true
end

function Library:RenderEdit(TextObject, x, y, width, z)
	self:EnsureEditDraws()
	local size = TextObject.Size or self.TextSize
	local text = self.TypingText
	local caret = math.clamp(self.Caret or #text, 0, #text)
	self.Caret = caret
	local scroll = math.clamp(self.EditScroll or 0, 0, #text)
	if caret < scroll then scroll = caret end
	while scroll < caret and Library.TextWidth(text:sub(scroll + 1, caret), size) > width - 2 do scroll += 1 end
	while scroll > 0 and Library.TextWidth(text:sub(scroll, #text), size) <= width - 2 do scroll -= 1 end
	self.EditScroll = scroll
	local visible = text:sub(scroll + 1)
	while #visible > 0 and Library.TextWidth(visible, size) > width do visible = visible:sub(1, -2) end
	self.EditX, self.EditSize = x, size
	TextObject.Text = visible
	TextObject.Position = Vector2.new(x, y)
	TextObject.ZIndex = z + 1
	local Caret, Select = self.CaretLine, self.SelectBox
	local caretX = x + Library.TextWidth(text:sub(scroll + 1, caret), size)
	Caret.Position = Vector2.new(math.floor(caretX), y - 1)
	Caret.Size = Vector2.new(1, size + 3)
	Caret.ZIndex = z + 2
	Caret.Visible = (tick() - (self.CaretMoved or 0)) % 1 < 0.55
	local first, last, has = self:Selection()
	local visibleFirst, visibleLast = math.max(first, scroll), math.min(last, scroll + #visible)
	if has and visibleLast > visibleFirst then
		local startX = x + Library.TextWidth(text:sub(scroll + 1, visibleFirst), size)
		Select.Position = Vector2.new(startX, y - 1)
		Select.Size = Vector2.new(Library.TextWidth(text:sub(visibleFirst + 1, visibleLast), size), size + 3)
		Select.ZIndex = z
		Select.Visible = true
	else
		Select.Visible = false
	end
end

function Library:HideEdit()
	if not self.CaretLine then return end
	self.CaretLine.Visible = false
	self.SelectBox.Visible = false
end

function Library:EditIndexAt(mx)
	local text = self.TypingText or ""
	local scroll = self.EditScroll or 0
	local best, bestDistance = scroll, math.huge
	for i = scroll, #text do
		local distance = math.abs(self.EditX + Library.TextWidth(text:sub(scroll + 1, i), self.EditSize) - mx)
		if distance < bestDistance then best, bestDistance = i, distance end
	end
	return best
end

function Library:EditClick(mx)
	if not self.Typing or not self.EditX then return end
	self:EnsureEditDraws()
	local index = self:EditIndexAt(mx)
	local now = tick()
	if self.LastEditClick and now - self.LastEditClick < 0.35 and math.abs(mx - self.LastEditX) < 6 then
		local text = self.TypingText
		local first, last = index, index
		while first > 0 and text:sub(first, first):match("[%w_]") do first -= 1 end
		while last < #text and text:sub(last + 1, last + 1):match("[%w_]") do last += 1 end
		self.Anchor, self.Caret = first, last
		self.LastEditClick = nil
	else
		self.Anchor, self.Caret = index, index
		self.LastEditClick, self.LastEditX = now, mx
		self.Dragging = self.EditDragger
	end
	self.CaretMoved = now
	self.Typing:Paint()
end

function Library:StartTyping(Target)
	if not Target.InPopup then self:ClosePopup() end
	self:StopTyping(false)
	self:EnsureEditDraws()
	self.Typing = Target
	self.TypingText = tostring(Target.EditText and Target:EditText() or Target.Value or "")
	self.Caret = #self.TypingText
	self.Anchor = nil
	self.EditScroll = 0
	self.EditX = nil
	self.CaretMoved = tick()
	self.TypeHeld = {}
	self.RepeatAt = {}
	for _, code in ipairs(scanCodes) do self.TypeHeld[code] = keyDown(code) end
	Target:Paint()
end

function Library:StopTyping(cancel)
	local Target = self.Typing
	if not Target then return end
	self.Typing = nil
	self:HideEdit()
	if self.Dragging == self.EditDragger then self.Dragging = nil end
	if Target.Commit then
		Target:Commit(not cancel and (self.TypingText or "") or nil)
		return
	end
	if cancel then
		Target:Paint()
		return
	end
	local text = self.TypingText or ""
	if Target.Numeric and not tonumber(text) then text = Target.Value end
	Target.Value = text
	Target:Paint()
	fire(Target, text)
end

local function typedCharacter(code, shift)
	if code >= 0x41 and code <= 0x5A then
		local character = string.char(code)
		return shift and character or character:lower()
	end
	if code >= 0x30 and code <= 0x39 then return shift and shiftDigits[code] or string.char(code) end
	if code >= 0x60 and code <= 0x69 then return tostring(code - 0x60) end
	if code == 0x20 then return " " end
	if code == 0x6E then return "." end
	local Pair = punctuation[code]
	if Pair then return shift and Pair[2] or Pair[1] end
	return nil
end

local function allowed(Target, character)
	if Target.Filter and not character:match(Target.Filter) then return false end
	if Target.Numeric and not character:match("[%d%.%-]") then return false end
	return true
end

local function insertText(Target, text)
	local L = Library
	local first, last = L:Selection()
	local clean = ""
	for character in text:gmatch(".") do
		if allowed(Target, character) then clean ..= character end
	end
	local current = L.TypingText:sub(1, first) .. L.TypingText:sub(last + 1)
	local room = (Target.MaxLength or 64) - #current
	clean = clean:sub(1, math.max(room, 0))
	L.TypingText = current:sub(1, first) .. clean .. current:sub(first + 1)
	L.Caret = first + #clean
	L.Anchor = nil
end

local requestFile = "VantaUI/paste_request.txt"
local responseFile = "VantaUI/paste_response.txt"

local function cleanPaste(text)
	text = tostring(text or ""):gsub("[\r\n\t]", " ")
	return (text:gsub("[^\32-\126]", ""))
end

local function pasteInto(Target, text)
	insertText(Target, text)
	Library.CaretMoved = tick()
	Target:Paint()
end

function Library:RequestPaste(Target)
	local token = tostring(math.floor(tick() * 1000)) .. tostring(math.random(1000, 9999))
	local ok = pcall(function()
		if not isfolder("VantaUI") then makefolder("VantaUI") end
		if isfile(responseFile) then delfile(responseFile) end
		writefile(requestFile, token)
	end)
	if not ok then
		if self.Clipboard then pasteInto(Target, self.Clipboard) end
		return
	end
	self.PasteWait = {Target = Target, Token = token, Deadline = tick() + 0.6}
end

local function pastePoll()
	local Wait = Library.PasteWait
	if not Wait then return end
	if Library.Typing ~= Wait.Target then
		Library.PasteWait = nil
		pcall(delfile, requestFile)
		return
	end
	local ok, content = pcall(function()
		return isfile(responseFile) and readfile(responseFile) or nil
	end)
	if ok and content then
		local token, text = content:match("^([^\n]*)\n(.*)$")
		if token and token:gsub("%s", "") == Wait.Token then
			pcall(delfile, responseFile)
			Library.PasteWait = nil
			pasteInto(Wait.Target, cleanPaste(text))
			return
		end
	end
	if tick() < Wait.Deadline then return end
	Library.PasteWait = nil
	pcall(delfile, requestFile)
	if Library.Clipboard then pasteInto(Wait.Target, Library.Clipboard) end
end

local function wordJump(text, index, direction)
	if direction < 0 then
		while index > 0 and not text:sub(index, index):match("[%w_]") do index -= 1 end
		while index > 0 and text:sub(index, index):match("[%w_]") do index -= 1 end
	else
		while index < #text and not text:sub(index + 1, index + 1):match("[%w_]") do index += 1 end
		while index < #text and text:sub(index + 1, index + 1):match("[%w_]") do index += 1 end
	end
	return index
end

local function moveCaret(index, shift)
	local L = Library
	index = math.clamp(index, 0, #L.TypingText)
	if shift then
		L.Anchor = L.Anchor or L.Caret
	else
		L.Anchor = nil
	end
	L.Caret = index
end

local repeatable = {[0x08] = true, [0x2E] = true, [0x25] = true, [0x27] = true}
for code = 0x30, 0x39 do repeatable[code] = true end
for code = 0x41, 0x5A do repeatable[code] = true end
repeatable[0x20] = true

local function editKey(Target, code, shift, ctrl)
	local L = Library
	local text = L.TypingText
	local first, last, has = L:Selection()
	if code == 0x0D then L:StopTyping(false) return false end
	if code == 0x1B then L:StopTyping(true) return false end
	if ctrl then
		if code == 0x41 then
			L.Anchor, L.Caret = 0, #text
		elseif (code == 0x43 or code == 0x58) and has then
			L.Clipboard = text:sub(first + 1, last)
			pcall(setclipboard, L.Clipboard)
			if code == 0x58 then insertText(Target, "") end
		elseif code == 0x56 then
			L:RequestPaste(Target)
		elseif code == 0x25 then
			moveCaret(wordJump(text, L.Caret, -1), shift)
		elseif code == 0x27 then
			moveCaret(wordJump(text, L.Caret, 1), shift)
		elseif code == 0x08 then
			if has then insertText(Target, "") else L.Anchor = wordJump(text, L.Caret, -1) insertText(Target, "") end
		end
	elseif code == 0x25 then
		if has and not shift then moveCaret(first, false) else moveCaret(L.Caret - 1, shift) end
	elseif code == 0x27 then
		if has and not shift then moveCaret(last, false) else moveCaret(L.Caret + 1, shift) end
	elseif code == 0x24 then
		moveCaret(0, shift)
	elseif code == 0x23 then
		moveCaret(#text, shift)
	elseif code == 0x08 then
		if not has then L.Anchor = math.max(L.Caret - 1, 0) end
		insertText(Target, "")
	elseif code == 0x2E then
		if not has then L.Anchor = math.min(L.Caret + 1, #text) end
		insertText(Target, "")
	else
		local character = typedCharacter(code, shift)
		if not character then return true end
		insertText(Target, character)
	end
	L.CaretMoved = tick()
	Target:Paint()
	return true
end

local function typingStep()
	local Target = Library.Typing
	local shift = keyDown(0xA0) or keyDown(0xA1)
	local ctrl = keyDown(0xA2) or keyDown(0xA3)
	local now = tick()
	for _, code in ipairs(scanCodes) do
		local down = keyDown(code)
		local was = Library.TypeHeld[code]
		Library.TypeHeld[code] = down
		local press = false
		if down and not was then
			press = true
			Library.RepeatAt[code] = now + 0.42
		elseif down and repeatable[code] and now >= (Library.RepeatAt[code] or math.huge) then
			press = true
			Library.RepeatAt[code] = now + 0.035
		end
		if press and not editKey(Target, code, shift, ctrl) then return end
		if Library.Typing ~= Target then return end
	end
end

local function bindingStep()
	for _, code in ipairs(scanCodes) do
		local down = keyDown(code)
		local was = Library.BindHeld[code]
		Library.BindHeld[code] = down
		if down and not was then
			Library:FinishBinding(code)
			return
		end
	end
end

Library.ChatCursor = 0x0CE8

function Library.MemoryAccess(recheck)
	if Library.MemoryAllowed ~= nil and not recheck then return Library.MemoryAllowed end
	local allowed = false
	if type(getbase) == "function" and type(memory_read) == "function" then
		local okBase, base = pcall(getbase)
		if okBase and type(base) == "number" and base > 0 then
			local okRead, header = pcall(memory_read, "byte", base)
			allowed = okRead and header == 0x4D
		end
	end
	Library.MemoryAllowed = allowed
	return allowed
end

Library.FocusMap = 0x0298
Library.FocusRecord = 0x48

local function focusedAddress()
	if not Library.MemoryAccess() then return false end
	local input = Library.InputAddress
	if not input then
		local now = tick()
		if now < (Library.InputRetry or 0) then return false end
		Library.InputRetry = now + 5
		for _, Service in ipairs(game:GetChildren()) do
			if Service.ClassName == "UserInputService" then input = tonumber(Service.Address) break end
		end
		Library.InputAddress = input
		if not input then return false end
	end
	local ok, valid, address = pcall(function()
		local head = memory_read("uintptr_t", input + Library.FocusMap)
		if not head or head == 0 or memory_read("byte", head + 0x19) ~= 1 then return false end
		local node = memory_read("uintptr_t", head)
		if not node or node == 0 or node == head then return true, 0 end
		if memory_read("byte", node + 0x19) ~= 0 or memory_read("uintptr_t", node + 0x30) ~= 0 then return false end
		local record = memory_read("uintptr_t", node + 0x40)
		if not record or record == 0 then return true, 0 end
		return true, memory_read("uintptr_t", record + Library.FocusRecord) or 0
	end)
	if not (ok and valid) then Library.InputAddress = nil return false end
	return true, address
end

function Library.FocusedTextBox()
	local valid, address = focusedAddress()
	if not valid or address == 0 then return nil end
	return address
end

function Library.GameTyping()
	local now = tick()
	if now < (Library.ChatAt or 0) then return Library.ChatTyping == true end
	Library.ChatAt = now + 0.05
	Library.ChatTyping = false
	if not Library.MemoryAccess() then return false end
	local valid, address = focusedAddress()
	if valid then
		Library.ChatTyping = address ~= 0
		return Library.ChatTyping
	end
	local Box = Library.ChatBox
	local ok, alive = pcall(function() return Box and Box.Parent ~= nil end)
	if not (ok and alive) then
		Box = nil
		local Chat = game:GetService("CoreGui"):FindFirstChild("ExperienceChat")
		for _, Item in ipairs(Chat and Chat:GetDescendants() or {}) do
			if Item.ClassName == "TextBox" then Box = Item end
		end
		Library.ChatBox = Box
	end
	if not Box then return false end
	local okAddress, address = pcall(function() return tonumber(Box.Address) end)
	if not (okAddress and address) then return false end
	local okCursor, cursor = pcall(memory_read, "int", address + Library.ChatCursor)
	if not okCursor then return false end
	Library.ChatTyping = type(cursor) == "number" and cursor >= 0
	return Library.ChatTyping
end

local function keybindStep()
	local blocked
	for _, Element in ipairs(Library.Keybinds) do
		if Element.Key then
			local down = keyDown(Element.Key)
			if down ~= (Element.Held == true) then
				Element.Held = down
				if down and blocked == nil then blocked = Library.Typing ~= nil or Library.GameTyping() end
				if not (blocked and down) then Element:Pressed(down) end
			end
		end
	end
end

function Window:HoverTarget(mx, my)
	local x, y = self.Position.X, self.Position.Y
	local C = self.Chrome
	if inside(mx, my, C.Close.Position.X, C.Close.Position.Y, 24, 22) then return "Close" end
	if inside(mx, my, C.Minimize.Position.X, C.Minimize.Position.Y, 24, 22) then return "Minimize" end
	if self.MenuKey and inside(mx, my, C.MenuChip.Position.X, C.MenuChip.Position.Y, C.MenuChip.Size.X, 20) then return "Menu" end
	if self.Resizable and not self.Minimized and inside(mx, my, x + self.Size.X - 22, y + self.Size.Y - 22, 22, 22) then return "Resize" end
	if inside(mx, my, x, y, self.Size.X, topbarHeight) then return "Topbar" end
	if self.Minimized then return nil end
	for _, TabItem in ipairs(self.Tabs) do
		if self.SidebarWidth > 0 and TabItem.Top and inside(mx, my, x + 8, TabItem.Top, self.SidebarWidth - 16, 28) then return TabItem end
	end
	if self.ActiveTab then
		for _, Bar in pairs(self.ActiveTab.Bars) do
			if Bar.Shown and inside(mx, my, Bar.X - 3, Bar.Y, 10, Bar.Height) then return Bar end
		end
		for _, S in ipairs(self.ActiveTab.Sections) do
			for _, Element in ipairs(S.Elements) do
				if Element.Shown and Element.Click and inside(mx, my, Element.X, Element.Y, Element.Width, Element.Height) then return Element end
			end
		end
		local Bar = self:ColumnAt(mx, my)
		if Bar and Bar.Shown then return Bar.Pan end
	end
	return nil
end

function Window:ColumnAt(mx, my)
	local TabItem = self.ActiveTab
	if not (self.Visible and TabItem and self.ContentX) or self.Minimized then return nil end
	if my < self.ContentY or my > self.ContentBottom then return nil end
	if TabItem.Unified then
		if mx >= self.ContentX and mx <= self.ContentX + self.ColumnWidth * 2 + gap + 8 then return TabItem.Bars.Left end
		return nil
	end
	if mx >= self.ContentX and mx <= self.ContentX + self.ColumnWidth + 8 then return TabItem.Bars.Left end
	local rightX = self.ContentX + self.ColumnWidth + gap
	if mx >= rightX and mx <= rightX + self.ColumnWidth + 8 then return TabItem.Bars.Right end
	return nil
end

function Window:Step(mx, my, down, clicked)
	if not self.Visible then return end
	local P = Library.Popup
	if Library.Dragging == self then
		if down then
			if self.DragMode == "Resize" then
				local width = math.max(mx + self.DragOffset.X - self.Position.X, self.MinSize.X)
				local height = math.max(my + self.DragOffset.Y - self.Position.Y, self.MinSize.Y)
				self.Size = Vector2.new(math.floor(width), math.floor(height))
			else
				self.Position = Vector2.new(mx - self.DragOffset.X, my - self.DragOffset.Y)
			end
			self:Refresh()
		else
			Library.Dragging = nil
			self:Refresh()
		end
		return
	end
	if Library.Dragging then
		if getmetatable(Library.Dragging) == Window then return end
		if down then
			Library.Dragging:Drag(mx, my)
		else
			local Released = Library.Dragging
			Library.Dragging = nil
			if Released.Release then Released:Release(mx, my) end
			if Released.Paint then Released:Paint() end
		end
		return
	end

	local target = self:HoverTarget(mx, my)
	if P and P:Hit(mx, my) then target = nil end
	if target ~= self.Hovered then
		local previous = self.Hovered
		self.Hovered = target
		Library.PulseStart = tick()
		if isElement(previous) then
			previous.Hovered = false
			if previous.Paint then previous:Paint() end
		end
		if isElement(target) then
			target.Hovered = true
			if target.Paint then target:Paint() end
		end
		if (previous ~= nil and not isElement(previous)) or (target ~= nil and not isElement(target)) then self:Refresh() end
	end
	if P and P.Hover then P:Hover(mx, my) end

	if not clicked then return end
	if P then
		if P:Hit(mx, my) then
			P:Click(mx, my)
			return
		end
		Library:ClosePopup()
		if target == P.Owner then return end
	end
	if Library.Typing and target ~= Library.Typing then Library:StopTyping(false) end
	if target == "Close" then
		self:SetVisible(false)
		if self.OnClose then pcall(self.OnClose) end
		if self.MenuKey then self:HideChildren() end
		if self.MenuKey then pcall(notify, self.Title, "Menu hidden. Press " .. Library.KeyName(self.MenuKey) .. " to open it.", 4) end
	elseif target == "Minimize" then
		self:SetMinimized(not self.Minimized)
	elseif target == "Menu" then
		if Library.Binding == self then
			Library.Binding = nil
			self:Refresh()
		else
			Library:StartBinding(self)
		end
	elseif target == "Resize" then
		Library:ClosePopup()
		Library.Dragging = self
		self.DragMode = "Resize"
		self.DragOffset = Vector2.new(self.Position.X + self.Size.X - mx, self.Position.Y + self.Size.Y - my)
	elseif target == "Topbar" then
		Library.Dragging = self
		self.DragMode = "Move"
		self.DragOffset = Vector2.new(mx - self.Position.X, my - self.Position.Y)
	elseif type(target) == "table" and target.IsPan then
		Library:ClosePopup()
		target.StartY = my
		target.StartScroll = target.Bar.Tab.Scroll[target.Bar.Side]
		Library.Dragging = target
	elseif type(target) == "table" and target.IsBar then
		Library:ClosePopup()
		if my >= target.ThumbY and my <= target.ThumbY + target.ThumbHeight then
			target.GrabOffset = my - target.ThumbY
		else
			target.GrabOffset = target.ThumbHeight / 2
		end
		Library.Dragging = target
		target:Drag(mx, my)
	elseif type(target) == "table" and target.Sections then
		self:SelectTab(target)
	elseif isElement(target) then
		target:Click(mx, my)
	end
end

function Window:Animate()
	local target = self.Hovered
	if not self.Visible then return end
	local TabItem = self.ActiveTab
	if TabItem then
		for _, Bar in pairs(TabItem.Bars) do
			if Bar.GlowStart then
				local normal = (Library.Dragging == Bar or self.Hovered == Bar) and Theme.Accent or Theme.ElementHover
				local color = Bar.Shown and glowColor(Bar.GlowStart, normal)
				Bar.Thumb.Color = color or normal
				if not color then Bar.GlowStart = nil end
			end
		end
	end
	local Popup = Library.Popup
	if Popup and Popup.Pulse and Popup.Owner and Popup.Owner.Section and Popup.Owner.Section.Tab.Window == self then Popup:Pulse() end
	if target == nil then return end
	if isElement(target) then
		if target.Pulse and target.Shown then target:Pulse() end
		return
	end
	local C = self.Chrome
	if target == "Close" then
		C.Close.Color = pulse(Theme.CloseBright, Theme.CloseDark)
	elseif target == "Minimize" then
		C.Minimize.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	elseif target == "Menu" then
		C.MenuChip.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	elseif type(target) == "table" and target.Sections and target ~= self.ActiveTab then
		target.Back.Color = pulse(Theme.PulseBright, Theme.PulseDark)
	end
end

local function updateBlocking()
	local block = Library.Typing ~= nil or Library.Binding ~= nil
	if not block and not Library.Unloaded and Library.BlockMode == "Screen" then
		for _, W in ipairs(Library.Windows) do
			if W.Visible and not W.Minimized and W.BlockInput then block = true end
		end
	end
	if Library.Unloaded then block = false end
	if block == Library.Blocked then return end
	Library.Blocked = block
	pcall(setrobloxinput, not block)
end

function Library:SetBlockMode(mode)
	self.BlockMode = mode == "Screen" and "Screen" or "Typing"
	return self.BlockMode
end

local scrollKeys = {[0x26] = -1, [0x28] = 1, [0x21] = -6, [0x22] = 6}

function Library:ScrollAt(mx, my, steps)
	local Popup = self.Popup
	if Popup and Popup.Scroll and Popup:Hit(mx, my) then
		Popup:Scroll(steps)
		return true
	end
	for _, W in ipairs(self.Windows) do
		local Bar = W:ColumnAt(mx, my)
		if Bar and Bar.Shown then
			Bar:Scroll(steps * 28)
			return true
		end
	end
	return false
end

local function scrollKeysStep(mx, my)
	Library.ScrollHeld = Library.ScrollHeld or {}
	local now = tick()
	for code, steps in pairs(scrollKeys) do
		local down = keyDown(code)
		local nextAt = Library.ScrollHeld[code]
		if not down then
			Library.ScrollHeld[code] = nil
		elseif not nextAt then
			Library.ScrollHeld[code] = now + 0.35
			Library:ScrollAt(mx, my, steps)
		elseif now >= nextAt then
			Library.ScrollHeld[code] = now + 0.05
			Library:ScrollAt(mx, my, steps)
		end
	end
end

local function step()
	if Library.Unloaded then return end
	local active = focused()
	local mx, my = Mouse.X, Mouse.Y
	local down = false
	if active then pcall(function() down = ismouse1pressed() end) end
	local clicked = down and not Library.WasDown
	Library.WasDown = down
	if Library.Dirty then
		Library.Dirty = false
		for _, W in ipairs(Library.Windows) do W:Refresh() end
	end

	if active then
		if Library.Binding then
			bindingStep()
		elseif Library.Typing then
			typingStep()
		else
			for _, W in ipairs(Library.Windows) do
				local menuDown = W.MenuKey ~= nil and keyDown(W.MenuKey)
				if menuDown and not W.MenuHeld and not Library.GameTyping() then
					W:SetVisible(not W.Visible)
					if not W.Visible then W:HideChildren() end
				end
				W.MenuHeld = menuDown
			end
			keybindStep()
			scrollKeysStep(mx, my)
		end
	end

	Library.Mouse = Vector2.new(mx, my)
	local Top
	if not Library.Dragging then
		for _, W in ipairs(Library.Windows) do
			local height = W.Minimized and topbarHeight or W.Size.Y
			if W.Visible and inside(mx, my, W.Position.X, W.Position.Y, W.Size.X, height) and (not Top or W.Layer >= Top.Layer) then Top = W end
		end
	end
	for _, W in ipairs(Library.Windows) do
		if not Top or W == Top then
			W:Step(mx, my, down, clicked)
		else
			W:Step(-100000, -100000, down, false)
		end
	end
	for _, W in ipairs(Library.Windows) do W:Animate() end
	if Library.Typing and Library.Typing.InPopup then Library.Typing:Paint() end
	if Library.PasteWait then pastePoll() end
	updateBlocking()
	for _, W in ipairs(Library.Windows) do
		if W.Visible and W.ActiveTab then
			for _, S in ipairs(W.ActiveTab.Sections) do
				for _, Element in ipairs(S.Elements) do
					if Element.Tick and Element.Shown then Element:Tick() end
				end
			end
		end
	end
end

function Library:Notify(title, text, duration)
	pcall(notify, title, text, duration or 4)
end

function Library:Unload()
	if self.Unloaded then return end
	self.Unloaded = true
	pcall(setrobloxinput, true)
	self.Blocked = false
	for _, Connection in ipairs(self.Connections) do pcall(function() Connection:Disconnect() end) end
	for _, Object in ipairs(self.Drawings) do pcall(function() Object:Remove() end) end
	self.Drawings = {}
	if _G.VantaUI == self then _G.VantaUI = nil end
end

Library.Connections[#Library.Connections + 1] = runs.RenderStepped:Connect(function()
	local ok, err = pcall(step)
	if not ok and not Library.StepError then
		Library.StepError = true
		warn("[VantaUI] " .. tostring(err))
	end
end)

_G.VantaUI = Library
VantaUI = Library

end
loadLibrary()
local UI = _G.VantaUI
UI:SetBlockMode("Typing")
setrobloxinput(true)
local settingsPath = "VoxelVantaSettings.json"
local Http = game:GetService("HttpService")
local saved = {}
if isfile(settingsPath) then
    local ok, value = pcall(function() return Http:JSONDecode(readfile(settingsPath)) end)
    if ok and type(value) == "table" and value.Version == 1 then saved = value end
end
if type(saved.AimRate) == "number" and saved.AimRate > 0.00001 and saved.AimRate < 0.1 then panel.AimRate = saved.AimRate end
local settingRules = {
    VGPlayer = {Kind = "boolean"}, VGNames = {Kind = "boolean"}, VGUnknown = {Kind = "boolean"},
    VGDistance = {Kind = "boolean"}, VGMonsters = {Kind = "boolean"}, VGDrops = {Kind = "boolean"},
    VGArenaHud = {Kind = "boolean"}, VGQuests = {Kind = "boolean"},
    VGWarning = {Kind = "number", Min = 5, Max = 50},
    VGMaxDistance = {Kind = "number", Min = 100, Max = 2000},
    VGTextSize = {Kind = "number", Min = 11, Max = 20},
    VGLineWidth = {Kind = "number", Min = 1, Max = 3},
    VGColor = {Kind = "string", Values = {Pink = true, Red = true, Cyan = true, Green = true, White = true}},
    VGAim = {Kind = "boolean"}, VGAimCircle = {Kind = "boolean"}, VGAimWalls = {Kind = "boolean"}, VGAimUnknown = {Kind = "boolean"},
    VGAimFov = {Kind = "number", Min = 20, Max = 500},
    VGAimSmooth = {Kind = "number", Min = 1, Max = 20},
    VGAimKey = {Kind = "string", Values = {["Right mouse"] = true, ["Left mouse"] = true, ["Mouse 4"] = true, ["Mouse 5"] = true, Shift = true, Alt = true, Always = true}},
    VGAimPart = {Kind = "string", Values = {Head = true, Body = true}},
    VGZoom = {Kind = "boolean"},
    VGZoomFov = {Kind = "number", Min = 15, Max = 60}
}
local function cleanSetting(id, value)
    local rule = settingRules[id]
    if not rule or type(value) ~= rule.Kind then return nil end
    if rule.Kind == "number" then
        if value ~= value or math.abs(value) == math.huge then return nil end
        return math.clamp(value, rule.Min, rule.Max)
    end
    if rule.Values and not rule.Values[value] then return nil end
    return value
end
local lastSaved = nil
local backedUpSettings = false
function panel.SaveSettings()
    if panel.SuppressSave then return end
    local values = {Version = 1, Options = {}, AimRate = panel.AimRate}
    for id in pairs(settingRules) do
        local option = UI.Options[id]
        if option then values.Options[id] = cleanSetting(id, option.Value) end
    end
    local encoded = Http:JSONEncode(values)
    if encoded == lastSaved then return end
    local ok, err = pcall(function()
        if not backedUpSettings and isfile(settingsPath) then
            writefile("VoxelVantaSettings.backup.json", readfile(settingsPath))
            backedUpSettings = true
        end
        writefile(settingsPath, encoded)
    end)
    if ok then lastSaved = encoded else panel.Message = "Settings save failed: " .. tostring(err) end
end
local function findPath(root, names)
    for _, name in ipairs(names) do root = root and root:FindFirstChild(name) end
    return root
end
local colors = {Pink = Color3.fromRGB(255,115,120), Red = Color3.fromRGB(255,65,65), Cyan = Color3.fromRGB(85,225,255), Green = Color3.fromRGB(100,255,150), White = Color3.fromRGB(240,240,245)}
local function startPlayer()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local RunService = game:GetService("RunService")
    local state = {Running = true, Enabled = false, Targets = {}, Pool = {}, Aliases = {}, Unknown = 0}
    _G.VoxelESP = state
    local LIMIT = 32
    local function hide(slot)
        for _, line in ipairs(slot.Lines) do line.Visible = false end
        slot.Tag.Visible = false
    end
    for i = 1, LIMIT do
        local slot = {Lines = {}}
        for j = 1, 8 do
            local line = Drawing.new("Line")
            line.Thickness = 1
            line.Visible = false
            slot.Lines[j] = line
        end
        slot.Tag = Drawing.new("Text")
        slot.Tag.Size = 13
        slot.Tag.Center = true
        slot.Tag.Outline = true
        slot.Tag.Visible = false
        state.Pool[i] = slot
    end
    function state.Stop()
        if not state.Running then return end
        state.Running = false
        if state.Render then state.Render:Disconnect() end
        for _, slot in ipairs(state.Pool) do
            for _, line in ipairs(slot.Lines) do line:Remove() end
            slot.Tag:Remove()
        end
    end
    task.spawn(function()
        while state.Running do
            local teams, ids = {}, {}
            for _, other in ipairs(Players:GetPlayers()) do
                local id = tostring(other.UserId)
                teams[id] = other:GetAttribute("Team")
                ids[other.Name] = id
            end
            local gui = player:FindFirstChild("PlayerGui")
            local tags = gui and gui:FindFirstChild("PG3DNameTags")
            if tags then
                for _, tag in ipairs(tags:GetChildren()) do
                    if tag.ClassName == "TextLabel" and teams[tag.Name] ~= nil then
                        state.Aliases[tag.Text] = tag.Name
                    end
                end
            end
            local boardTeams = {}
            local ranks = findPath(gui, {"NetworkStartTableNGUI", "UiRoot", "NetworkStartTableNGUI", "Camera", "TableRanks", "Ranks", "Center", "RanksPanel"})
            local teamBoard = ranks and findPath(ranks, {"FonTableTeam"})
            if teamBoard then
                for i=0,11 do
                    local nick = findPath(ranks, {"PlayerButton" .. i, "nickLabel", "Label"})
                    local nickText = nick and nick.Text
                    if nickText and nickText ~= "" then boardTeams[nickText] = i < 6 and 1 or 2 end
                end
            end
            local targets = {}
            local unknown = 0
            local localId = tostring(player.UserId)
            local myTeam = player:GetAttribute("Team")
            local folder = workspace:FindFirstChild("RemotePlayers")
            if folder then
                for _, model in ipairs(folder:GetChildren()) do
                    if model.ClassName == "Model" then
                        local rawId = model:GetAttribute("UserId")
                        local id = rawId and tostring(rawId) or ids[model.Name] or state.Aliases[model.Name]
                        local team = id and teams[id]
                        if team == nil then team = boardTeams[model.Name] end
                        local teammate = myTeam ~= nil and myTeam ~= 0 and team == myTeam
                        if id ~= localId and model.Name ~= player.Name and not teammate then
                            local body = model:FindFirstChild("player")
                            local head = body and body:FindFirstChild("Bip001 Head")
                            local root = body and body:FindFirstChild("Bip001 Spine1")
                            local left = body and body:FindFirstChild("Bip001 L Calf")
                            local right = body and body:FindFirstChild("Bip001 R Calf")
                            if head and root then
                                local uncertain = myTeam ~= nil and myTeam ~= 0 and team == nil
                                if uncertain then unknown = unknown + 1 end
                                targets[#targets + 1] = {
                                    Name = model.Name, Head = head, Root = root,
                                    Left = left, Right = right, Unknown = uncertain
                                }
                                if #targets >= LIMIT then break end
                            end
                        end
                    end
                end
            end
            state.Targets = targets
            state.Unknown = unknown
            task.wait(0.2)
        end
    end)
    local function segment(line, x1, y1, x2, y2, color)
        line.Thickness = state.LineThickness or 1
        line.From = Vector2.new(x1, y1)
        line.To = Vector2.new(x2, y2)
        line.Color = color
        line.Visible = true
    end
    local shown = 0
    state.Render = RunService.RenderStepped:Connect(function()
        local camera = workspace:FindFirstChild("Camera")
        local used = 0
        for _, target in ipairs(state.Enabled and camera and state.Targets or {}) do
            if state.ShowUnknown ~= false or not target.Unknown then
                local head = target.Head.Position
                local root = target.Root.Position
                if head and root and root.Magnitude < 100000 and (head - root).Magnitude < 15 then
                    local left = target.Left and target.Left.Position or (root - Vector3.new(0, 2.5, 0))
                    local right = target.Right and target.Right.Position or left
                    local feet = (left + right) * 0.5 - Vector3.new(0, 0.5, 0)
                    local topWorld = head + Vector3.new(0, 0.75, 0)
                    local top = WorldToScreen(topWorld)
                    local bottom = WorldToScreen(feet)
                    local forward = (root - camera.Position):Dot(camera.CFrame.LookVector)
                    local height = bottom.Y - top.Y
                    local viewport = camera.ViewportSize
                    if (root - camera.Position).Magnitude <= (state.MaxDistance or 1500) and forward > 0.5 and height > 4 and height < viewport.Y * 5 then
                        local width = height * 0.46
                        local center = (top.X + bottom.X) * 0.5
                        local x1, x2 = center - width / 2, center + width / 2
                        local y1, y2 = top.Y, bottom.Y
                        if x2 >= 0 and x1 <= viewport.X and y2 >= 0 and y1 <= viewport.Y then
                            used = used + 1
                            local slot = state.Pool[used]
                            x1, x2 = math.max(0, x1), math.min(viewport.X, x2)
                            y1, y2 = math.max(0, y1), math.min(viewport.Y, y2)
                            local corner = math.min((x2 - x1) * 0.25, (y2 - y1) * 0.15, 12)
                            local color = target.Unknown and Color3.fromRGB(255, 200, 100) or (state.EnemyColor or Color3.fromRGB(255, 115, 120))
                            segment(slot.Lines[1], x1, y1, x1 + corner, y1, color)
                            segment(slot.Lines[2], x1, y1, x1, y1 + corner, color)
                            segment(slot.Lines[3], x2, y1, x2 - corner, y1, color)
                            segment(slot.Lines[4], x2, y1, x2, y1 + corner, color)
                            segment(slot.Lines[5], x1, y2, x1 + corner, y2, color)
                            segment(slot.Lines[6], x1, y2, x1, y2 - corner, color)
                            segment(slot.Lines[7], x2, y2, x2 - corner, y2, color)
                            segment(slot.Lines[8], x2, y2, x2, y2 - corner, color)
                            slot.Tag.Color = color
                            slot.Tag.Size = state.TextSize or 13
                            slot.Tag.Text = (state.ShowNames ~= false and target.Name or "") .. (target.Unknown and "  [team ?]" or "") .. (state.ShowDistance and ("  " .. math.floor((root - camera.Position).Magnitude) .. " studs") or "")
                            slot.Tag.Position = Vector2.new((x1 + x2) / 2, math.max(0, y1 - 16))
                            slot.Tag.Visible = state.ShowNames ~= false or state.ShowDistance == true or target.Unknown
                        end
                    end
                end
            end
        end
        for i = used + 1, shown do hide(state.Pool[i]) end
        shown = used
    end)

    return state
end
local function startArena()
    local RunService = game:GetService("RunService")
    local player = game:GetService("Players").LocalPlayer
    local state = {Running = true, Enabled = false, HudEnabled = false, Monsters = {}, Drops = {}, Pool = {}}
    _G.ArenaHelper = state
    local MONSTER_LIMIT = 128
    local DROP_LIMIT = 32
    for i = 1, MONSTER_LIMIT + DROP_LIMIT do
        local box = Drawing.new("Square")
        box.Color = Color3.fromRGB(255, 110, 85)
        box.Thickness = 1.5
        box.Filled = false
        box.Visible = false
        local tag = Drawing.new("Text")
        tag.Color = i <= MONSTER_LIMIT and Color3.fromRGB(255, 170, 120) or Color3.fromRGB(90, 255, 170)
        tag.Size = 14
        tag.Center = true
        tag.Outline = true
        tag.Visible = false
        state.Pool[i] = {Box = box, Tag = tag}
    end
    local hud = Drawing.new("Text")
    hud.Position = Vector2.new(24, 170)
    hud.Size = 17
    hud.Outline = true
    hud.Color = Color3.fromRGB(235, 245, 255)
    hud.Visible = false
    function state.Stop()
        if not state.Running then return end
        state.Running = false
        if state.Render then state.Render:Disconnect() end
        hud:Remove()
        for _, slot in ipairs(state.Pool) do
            slot.Box:Remove()
            slot.Tag:Remove()
        end
    end
    task.spawn(function()
        while state.Running do
            local monsters = {}
            local boxes = workspace:FindFirstChild("ArenaMonsterBoxes")
            local monsterCount = 0
            local nearest = math.huge
            local camera = workspace:FindFirstChild("Camera")
            local origin = camera and camera.Position
            if boxes then
                for _, part in ipairs(boxes:GetChildren()) do
                    if part.ClassName == "Part" then
                        monsterCount = monsterCount + 1
                        if #monsters < MONSTER_LIMIT then monsters[#monsters + 1] = part end
                        local position = part.Position
                        if origin and position and position.Y > -5000 then
                            nearest = math.min(nearest, (position - origin).Magnitude)
                        end
                    end
                end
            end
            local drops = {}
            local folder = workspace:FindFirstChild("ArenaDrops")
            if folder then
                for _, model in ipairs(folder:GetChildren()) do
                    local part = model.PrimaryPart
                    if not part then
                        for _, child in ipairs(model:GetChildren()) do
                            if child.ClassName == "MeshPart" or child.ClassName == "Part" then part = child break end
                        end
                    end
                    if part then
                        drops[#drops + 1] = {Part = part, Name = string.gsub(model.Name, "_Bonus$", "")}
                        if #drops >= DROP_LIMIT then break end
                    end
                end
            end
            state.Monsters = monsters
            state.Drops = drops
            state.MonsterCount = monsterCount
            local gui = player:FindFirstChild("PlayerGui")
            local arena = gui and gui:FindFirstChild("ArenaHud")
            local container = findPath(arena, {"UiRoot", "UI Root (2D)", "Camera", "Interface", "TopAnchor", "Survival_Container"})
            local wave = findPath(container, {"WaveSurvivalLabel", "Label"})
            local score = findPath(container, {"ScoreSurvivalLabel", "Label"})
            local warning = nearest < (state.WarningDistance or 20)
            hud.Color = warning and Color3.fromRGB(255, 100, 80) or Color3.fromRGB(235, 245, 255)
            hud.Text = (wave and wave.Text or "ARENA") .. "   Score " .. (score and score.Text or "?") ..
                "\nMonster hitboxes " .. tostring(monsterCount) .. "   Drops " .. tostring(#drops) ..
                "\n" .. (nearest == math.huge and "No nearby monster data" or
                    (warning and "DANGER  " or "Nearest monster  ") .. tostring(math.floor(nearest)) .. " studs from camera") ..
                "\nArena helper"
            hud.Visible = state.HudEnabled
            task.wait(0.4)
        end
    end)
    state.Render = RunService.RenderStepped:Connect(function()
        local camera = workspace:FindFirstChild("Camera")
        local used = 0
        if state.Enabled and state.MonstersEnabled ~= false and camera then
            local origin = camera.Position
            for _, part in ipairs(state.Monsters) do
                local position = part.Position
                local size = part.Size
                if position and size and position.Y > -5000 and position.Magnitude < 1000000 then
                    local top, visibleTop = WorldToScreen(position + Vector3.new(0, size.Y / 2, 0))
                    local bottom, visibleBottom = WorldToScreen(position - Vector3.new(0, size.Y / 2, 0))
                    local height = bottom.Y - top.Y
                    if visibleTop and visibleBottom and height > 2 and height < 2000 then
                        used = used + 1
                        local slot = state.Pool[used]
                        local width = height * math.max(size.X, size.Z) / math.max(size.Y, 0.1)
                        slot.Box.Position = Vector2.new(top.X - width / 2, top.Y)
                        slot.Box.Size = Vector2.new(width, height)
                        slot.Box.Visible = true
                        slot.Tag.Text = "Monster [" .. tostring(math.floor((position - origin).Magnitude)) .. "]"
                        slot.Tag.Position = Vector2.new(top.X, top.Y - 17)
                        slot.Tag.Visible = true
                    end
                end
            end
        end
        for i = used + 1, MONSTER_LIMIT do
            state.Pool[i].Box.Visible = false
            state.Pool[i].Tag.Visible = false
        end
        local usedDrops = 0
        if state.Enabled and state.DropsEnabled ~= false and camera then
            for _, drop in ipairs(state.Drops) do
                local position = drop.Part.Position
                if position then
                    local screen, visible = WorldToScreen(position)
                    if visible then
                        usedDrops = usedDrops + 1
                        local slot = state.Pool[MONSTER_LIMIT + usedDrops]
                        slot.Tag.Position = screen
                        slot.Tag.Text = drop.Name .. " [" .. tostring(math.floor((position - camera.Position).Magnitude)) .. " studs]"
                        slot.Tag.Visible = true
                    end
                end
            end
        end
        for i = usedDrops + 1, DROP_LIMIT do
            state.Pool[MONSTER_LIMIT + i].Tag.Visible = false
        end
    end)

    return state
end
local function startQuest()
    local player = game:GetService("Players").LocalPlayer
    local state = {Running = true, Visible = true, Busy = false, Rows = {}, Results = {}, Tried = {}, Labels = {}}
    _G.QuestHelper = state
    local text = Drawing.new("Text")
    text.Position = Vector2.new(24, 300)
    text.Size = 15
    text.Color = Color3.fromRGB(170, 255, 200)
    text.Outline = true
    text.Visible = true
    local function readRows()
        local gui = player:FindFirstChild("PlayerGui")
        local panel = gui and gui:FindFirstChild("DailyQuests")
        local tableNode = findPath(panel, {"UiRoot", "DailyQuests", "Panel", "Clip", "Content", "QuestsTable"})
        local nodes = {}
        if tableNode then
            for _, child in ipairs(tableNode:GetChildren()) do
                if child.Name == "DailyTab" then nodes[#nodes + 1] = child end
            end
        end
        table.sort(nodes, function(a, b) return (a:GetAttribute("n") or 0) < (b:GetAttribute("n") or 0) end)
        local rows = {}
        for slot, node in ipairs(nodes) do
            local mission = findPath(node, {"LabelMission", "Label"})
            local progress = findPath(node, {"ContainerProgress", "Label", "Label"})
            local progressText = progress and progress.Text or ""
            local count, goal = string.match(progressText, "(%d+)%s*/%s*(%d+)")
            local cached = state.Labels[slot]
            if not count and cached and cached.Parent then
                count, goal = string.match(cached.Text or "", "^(%d+)%s*/%s*(%d+)$")
                if count then progressText = cached.Text end
            end
            if not count then
                for _, child in ipairs(node:GetDescendants()) do
                    if child.ClassName == "TextLabel" then
                        local a, b = string.match(child.Text or "", "^(%d+)%s*/%s*(%d+)$")
                        if a then count, goal, progressText, state.Labels[slot] = a, b, child.Text, child break end
                    end
                end
            end
            if mission and count then
                rows[#rows + 1] = {
                    Slot = slot, Name = mission.Text, Count = tonumber(count), Goal = tonumber(goal),
                    Progress = progressText, Key = tostring(slot) .. ":" .. mission.Text
                }
            end
        end
        return rows
    end
    function state.Claim()
        if state.Busy or not state.Running then return "Claim pass already running" end
        local claimRemote = findPath(game:GetService("ReplicatedStorage"), {"Net", "Data.ClaimQuest"})
        if not claimRemote then return "Claim remote Net.Data.ClaimQuest not found yet" end
        state.Busy = true
        task.spawn(function()
            local rows = readRows()
            local attempts = 0
            for _, row in ipairs(rows) do
                if not state.Running then break end
                local recent = state.Tried[row.Key] and tick() - state.Tried[row.Key] < 30
                if row.Goal > 0 and row.Count >= row.Goal and not recent then
                    attempts = attempts + 1
                    state.Tried[row.Key] = tick()
                    local ok, result = pcall(function() return claimRemote:InvokeServer(row.Slot) end)
                    local status = ok and (result == true and "request sent, award unverified" or tostring(result)) or "request failed"
                    state.Results[row.Key] = status
                    print("Quest slot " .. tostring(row.Slot) .. " " .. status)
                    task.wait(0.5)
                end
            end
            if attempts == 0 then print("No displayed completed quests to claim") end
            state.Busy = false
        end)
        return "Claim pass requested. Matcha's boolean response leaves awards unverified."
    end
    function state.Stop()
        if not state.Running then return end
        state.Running = false
        text:Remove()
    end
    task.spawn(function()
        while state.Running do
            local rows = readRows()
            state.Rows = rows
            local lines = {"QUEST REWARDS"}
            for _, row in ipairs(rows) do
                local status = state.Results[row.Key]
                local remaining = math.max(0, row.Goal - row.Count)
                lines[#lines + 1] = string.gsub(row.Name, "\n", " ") .. "  " .. row.Progress
                lines[#lines + 1] = status and ("Server response  " .. status) or
                    (remaining == 0 and "Complete progress, claim status unchecked" or tostring(remaining) .. " remaining")
            end
            if #rows == 0 then lines[#lines + 1] = "Waiting for quest data" end
            if state.Busy then lines[#lines + 1] = "Claiming..." end
            text.Text = table.concat(lines, "\n")
            text.Visible = state.Visible
            task.wait(1)
        end
    end)

    return state
end
local function getPlayer()
    if not panel.Player or not panel.Player.Running then
        panel.Player = startPlayer()
        local options = UI.Options
        local s = panel.Player
        s.ShowNames = not (options.VGNames and options.VGNames.Value)
        s.ShowUnknown = not (options.VGUnknown and options.VGUnknown.Value)
        s.ShowDistance = options.VGDistance and options.VGDistance.Value or false
        s.MaxDistance = options.VGMaxDistance and options.VGMaxDistance.Value or 1500
        s.TextSize = options.VGTextSize and options.VGTextSize.Value or 13
        s.LineThickness = options.VGLineWidth and options.VGLineWidth.Value or 1
        s.EnemyColor = colors[options.VGColor and options.VGColor.Value or "Pink"]
        s.Enabled = options.VGPlayer and options.VGPlayer.Value or false
    end
    return panel.Player
end
local function running(s)
    return s and s.Running and s or nil
end
local function optionValue(id)
    local option = UI.Options[id]
    return option and option.Value
end
local function syncArena()
    local s = running(panel.Arena)
    if not s then return end
    s.MonstersEnabled = optionValue("VGMonsters") == true
    s.DropsEnabled = optionValue("VGDrops") == true
    s.HudEnabled = optionValue("VGArenaHud") == true
    s.WarningDistance = optionValue("VGWarning") or 20
    s.Enabled = s.MonstersEnabled or s.DropsEnabled
    if not (s.Enabled or s.HudEnabled) then s.Stop() end
end
local function getArena()
    if not running(panel.Arena) then panel.Arena = startArena() end
    syncArena()
    return panel.Arena
end
local function getQuest()
    if not panel.Quest or not panel.Quest.Running then panel.Quest = startQuest() end
    return panel.Quest
end
local function report(message)
    panel.Message = message
    print("Voxel panel " .. tostring(message))
end
local aimKeys = {["Mouse 4"] = 0x05, ["Mouse 5"] = 0x06, Shift = 0x10, Alt = 0x12}
local function lookAngles(camera)
    local look = camera.CFrame.LookVector
    return math.atan2(-look.X, -look.Z), math.asin(math.clamp(look.Y, -1, 1))
end
local function wrapAngle(angle)
    return (angle + math.pi) % (2 * math.pi) - math.pi
end
local function startAim()
    local RunService = game:GetService("RunService")
    local state = {Running = true}
    local circle = Drawing.new("Circle")
    circle.Thickness = 1
    circle.NumSides = 48
    circle.Filled = false
    circle.Transparency = 0.4
    circle.Color = Color3.fromRGB(255,255,255)
    circle.Visible = false
    local remainderX, remainderY = 0, 0
    local lockedName = nil
    local zooming = false
    local baseFov = 70
    local function held()
        local key = optionValue("VGAimKey") or "Right mouse"
        if key == "Always" then return true end
        local ok, down = pcall(function()
            if key == "Right mouse" then return ismouse2pressed() end
            if key == "Left mouse" then return ismouse1pressed() end
            return iskeypressed(aimKeys[key])
        end)
        return ok and down == true
    end
    local function clear(origin, point)
        local direction = point - origin
        local distance = direction.Magnitude
        if distance < 4 then return true end
        local unit = direction.Unit
        local ok, hit = pcall(function() return workspace:Raycast(origin + unit * 3, unit * (distance - 3)) end)
        if not ok or not hit then return true end
        return hit.Distance >= distance - 5.5
    end
    local function zoomStep(camera, active)
        local fov = camera.FieldOfView
        if not fov then return end
        local wanted = active and optionValue("VGZoom") == true and ismouse2pressed()
        local zoomFov = optionValue("VGZoomFov") or 40
        if wanted then
            if zooming then
                if math.abs(fov - zoomFov) > 0.5 then zooming = false end
            elseif math.abs(fov - baseFov) < 0.5 then
                camera.FieldOfView = zoomFov
                zooming = true
            end
            return
        end
        if zooming and math.abs(fov - zoomFov) < 0.5 then camera.FieldOfView = baseFov end
        zooming = false
        if fov >= 50 and fov <= 120 then baseFov = fov end
    end
    local function aimStep(camera, active)
        local on = optionValue("VGAim") == true
        local viewport = camera.ViewportSize
        local cx, cy = viewport.X / 2, viewport.Y / 2
        local radius = optionValue("VGAimFov") or 120
        circle.Visible = on and active and optionValue("VGAimCircle") == true
        if circle.Visible then
            circle.Position = Vector2.new(cx, cy)
            circle.Radius = radius
        end
        if not (on and active and held()) then lockedName, remainderX, remainderY = nil, 0, 0 return end
        local esp = running(panel.Player)
        if not esp then return end
        local origin = camera.Position
        local useBody = optionValue("VGAimPart") == "Body"
        local walls = optionValue("VGAimWalls") == true
        local unknown = optionValue("VGAimUnknown") ~= false
        local best, bestScore, bestX, bestY = nil, math.huge, 0, 0
        for _, target in ipairs(esp.Targets) do
            if unknown or not target.Unknown then
                local point = (useBody and target.Root or target.Head).Position
                if point and point.Magnitude < 100000 then
                    local screen, visible = WorldToScreen(point)
                    if visible then
                        local dx, dy = screen.X - cx, screen.Y - cy
                        local distance = math.sqrt(dx * dx + dy * dy)
                        local locked = target.Name == lockedName
                        local score = locked and distance * 0.5 or distance
                        if distance <= (locked and radius * 1.5 or radius) and score < bestScore and (walls or clear(origin, point)) then
                            best, bestScore, bestX, bestY = target, score, dx, dy
                        end
                    end
                end
            end
        end
        if not best then lockedName = nil return end
        lockedName = best.Name
        local focal = cy / math.tan(math.rad(camera.FieldOfView or 70) / 2)
        local rate = panel.AimRate or 0.003
        local smooth = optionValue("VGAimSmooth") or 4
        local moveX = math.atan(bestX / focal) / rate / smooth + remainderX
        local moveY = math.atan(bestY / focal) / rate / smooth + remainderY
        moveX = math.clamp(moveX, -300, 300)
        moveY = math.clamp(moveY, -300, 300)
        local stepX = moveX >= 0 and math.floor(moveX) or math.ceil(moveX)
        local stepY = moveY >= 0 and math.floor(moveY) or math.ceil(moveY)
        remainderX, remainderY = moveX - stepX, moveY - stepY
        if stepX ~= 0 or stepY ~= 0 then mousemoverel(stepX, stepY) end
    end
    function state.Stop()
        if not state.Running then return end
        state.Running = false
        if state.Render then state.Render:Disconnect() end
        local camera = workspace.CurrentCamera
        if zooming and camera then pcall(function() camera.FieldOfView = baseFov end) end
        circle:Remove()
    end
    state.Render = RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local focusedGame = true
        pcall(function() focusedGame = isrbxactive() ~= false end)
        local active = focusedGame and not (panel.Window and panel.Window.Visible) and player:GetAttribute("Alive") == true and player:GetAttribute("InPlay") == true
        local ok, err = pcall(function()
            zoomStep(camera, active)
            aimStep(camera, active)
        end)
        if not ok and not state.Failed then
            state.Failed = true
            report("Aim error: " .. tostring(err))
        end
    end)
    return state
end
local function syncAim()
    local wanted = optionValue("VGAim") == true or optionValue("VGZoom") == true
    if wanted and not running(panel.Aim) then panel.Aim = startAim() end
    if not wanted and running(panel.Aim) then panel.Aim.Stop() end
    if optionValue("VGAim") == true then
        getPlayer()
    elseif running(panel.Player) and optionValue("VGPlayer") ~= true then
        panel.Player.Stop()
    end
end
local function calibrateAim()
    if panel.Calibrating then report("Calibration already running") return end
    panel.Calibrating = true
    report("Calibrating: hide this panel with Insert and don't touch the mouse")
    task.spawn(function()
        local ok, err = pcall(function()
            local deadline = tick() + 10
            while panel.Window.Visible and tick() < deadline do task.wait(0.1) end
            if panel.Window.Visible then error("panel still open, close it with Insert within 10 seconds") end
            task.wait(0.4)
            if player:GetAttribute("Alive") ~= true then error("be alive in a match first") end
            local camera = workspace.CurrentCamera
            local yaw = lookAngles(camera)
            mousemoverel(200, 0)
            task.wait(0.35)
            local after = lookAngles(camera)
            mousemoverel(-200, 0)
            local turned = math.abs(wrapAngle(after - yaw))
            if turned < 0.01 then error("camera did not turn, make sure Roblox is focused") end
            panel.AimRate = turned / 200
            panel.SaveSettings()
        end)
        panel.Calibrating = false
        if ok then report("Aim calibrated: " .. string.format("%.5f", panel.AimRate) .. " rad per pixel") else report("Calibration failed: " .. tostring(err)) end
    end)
end
local function readField(entry)
    local keys, value = {}, nil
    for _, row in ipairs(readtbl(entry.tbl, 24)) do
        keys[row.key] = true
        if row.key == entry.key then value = row.value end
    end
    return value, keys
end
local function validEntry(entry, keys)
    if entry.key == "doubleJump" then return keys.jumpModifier and keys.speedModifier and keys.stick end
    return keys.forwardSpeed and keys.jumpSpeed and keys.doubleJumpFactor
end
local function restore(entries)
    if #entries == 0 then return nil end
    if panel.MovementJob ~= tostring(game.JobId) then return "server changed, nothing restored" end
    local restored = 0
    for _, item in ipairs(entries) do
        local current, keys = readField(item.Entry)
        if validEntry(item.Entry, keys) and tostring(current) == tostring(item.Applied) then
            applygc({item.Entry}, item.Entry.key, item.Original)
            restored = restored + 1
        end
    end
    return "restored " .. restored .. " of " .. #entries .. " tables"
end
local function scanMovement()
    if panel.Busy then report("Movement scan already running") return end
    if #panel.Double > 0 or #panel.Gravity > 0 then report("Restore movement before rescanning") return end
    panel.Busy = true
    task.spawn(function()
        local ok, err = pcall(function()
            local cache = getgc({"doubleJump", "gravity"})
            local candidates = {Double = {}, Gravity = {}}
            for _, entry in ipairs(cache) do
                if entry.tbl and ((entry.key == "doubleJump" and entry.type == "boolean") or
                    (entry.key == "gravity" and entry.type == "number")) then
                    local value, keys = readField(entry)
                    if validEntry(entry, keys) then
                        if entry.key == "doubleJump" then
                            local original = tostring(value) == "true"
                            candidates.Double[#candidates.Double + 1] = {Entry = entry, Original = original}
                        else
                            local original = tonumber(value)
                            if original and original > 0 and original < 200 then
                                candidates.Gravity[#candidates.Gravity + 1] = {Entry = entry, Original = original}
                            end
                        end
                    end
                end
            end
            panel.Candidates = candidates
            panel.MovementJob = tostring(game.JobId)
            report("Found " .. #candidates.Double .. " jump and " .. #candidates.Gravity .. " gravity tables")
        end)
        panel.Busy = false
        if not ok then report("Movement scan failed: " .. tostring(err)) end
    end)
end
function panel.ApplyDouble()
    if panel.Busy then report("Wait for the movement scan") return end
    if #panel.Double > 0 then report("Double jump already applied") return end
    if not panel.Candidates or panel.MovementJob ~= tostring(game.JobId) then
        report("Scan movement first, then press enable double jump") return
    end
    if #panel.Candidates.Double == 0 then report("No jump request table found. Join battle and rescan.") return end
    for _, item in ipairs(panel.Candidates.Double) do
        local _, keys = readField(item.Entry)
        if validEntry(item.Entry, keys) then
            applygc({item.Entry}, "doubleJump", true)
            item.Applied = true
            panel.Double[#panel.Double + 1] = item
        end
    end
    report("Jump flag applied to " .. #panel.Double .. " tables. Extra jump needs an in-game check.")
end
function panel.RestoreDouble()
    local result = restore(panel.Double)
    panel.Double = {}
    report(result and ("Jump flags " .. result) or "Jump flags were not changed")
end
function panel.LowGravity()
    if panel.Busy then report("Wait for the movement scan") return end
    if #panel.Gravity > 0 then report("Low gravity test already active") return end
    if not panel.Candidates or panel.MovementJob ~= tostring(game.JobId) then
        report("Scan movement first, then start low gravity") return
    end
    if #panel.Candidates.Gravity == 0 then report("No gravity controller found. Join battle and rescan.") return end
    for _, item in ipairs(panel.Candidates.Gravity) do
        local _, keys = readField(item.Entry)
        if validEntry(item.Entry, keys) then
            local value = item.Original * 0.35
            applygc({item.Entry}, "gravity", value)
            item.Applied = value
            panel.Gravity[#panel.Gravity + 1] = item
        end
    end
    panel.LowUntil = tick() + 30
    report("Low gravity test started for 30 seconds on " .. #panel.Gravity .. " tables")
end
function panel.RestoreGravity()
    local result = restore(panel.Gravity)
    panel.Gravity = {}
    panel.LowUntil = nil
    report(result and ("Gravity " .. result) or "Gravity was not changed")
end
function panel.StopFeatures()
    local suppressed = panel.SuppressSave
    panel.SuppressSave = true
    for _, control in ipairs(panel.Controls) do control:Set(false) end
    panel.SuppressSave = suppressed
    for _, state in ipairs({panel.Player or {}, panel.Arena or {}, panel.Quest or {}, panel.Aim or {}}) do
        if state.Stop then state.Stop() end
    end
    local jump = restore(panel.Double)
    local gravity = restore(panel.Gravity)
    panel.Double, panel.Gravity, panel.LowUntil = {}, {}, nil
    setrobloxinput(true)
    report("Features stopped. Jump: " .. (jump or "untouched") .. ". Gravity: " .. (gravity or "untouched") .. ". Saved settings kept.")
end
function panel.Stop()
    if not panel.Running then return end
    panel.SaveSettings()
    panel.SuppressSave = true
    panel.Running = false
    panel.StopFeatures()
    UI:Unload()
    setrobloxinput(true)
end
local window = UI:CreateWindow({Title = "VOXEL GUN", SubTitle = "VantaH", Size = Vector2.new(790, 550),
    Position = Vector2.new(120, 90), MenuKey = 0x2D, BlockInput = false, OnClose = function() panel.Stop() end})
panel.Window = window
local function toggle(section, id, title, callback)
    local control = section:AddToggle({Id = id, Title = title, Default = false})
    control:OnChanged(callback)
    panel.Controls[#panel.Controls + 1] = control
    return control
end
local home = window:AddTab("Status")
local overview = home:AddSection("Battle readouts", "Full")
local sessionLabel = overview:AddLabel("Waiting for game data")
local battleLabel = overview:AddLabel("")
local espLabel = overview:AddLabel("Player and arena markers off")
local activity = overview:AddParagraph({Title = "Status", Content = "Ready"})
local actions = home:AddSection("Controls", "Full")
actions:AddLabel("Insert opens or hides this panel")
actions:AddButton({Title = "Stop features and restore movement", Callback = panel.StopFeatures})
actions:AddButton({Title = "Unload panel", Callback = panel.Stop})
local playersTab = window:AddTab("Player ESP")
local markers = playersTab:AddSection("Player markers", "Full")
local function playerSetting(key, map)
    return function(value)
        local s = running(panel.Player)
        if s then s[key] = map and map(value) or value end
    end
end
toggle(markers, "VGPlayer", "Enemy corner markers", function(value)
    if value then getPlayer().Enabled = true return end
    if not running(panel.Player) then return end
    if optionValue("VGAim") == true then panel.Player.Enabled = false else panel.Player.Stop() end
end)
toggle(markers, "VGNames", "Hide player names", playerSetting("ShowNames", function(value) return not value end))
toggle(markers, "VGUnknown", "Hide players with unknown teams", playerSetting("ShowUnknown", function(value) return not value end))
toggle(markers, "VGDistance", "Show distance", playerSetting("ShowDistance"))
markers:AddSlider({Id = "VGMaxDistance", Title = "Maximum distance", Min = 100, Max = 2000, Default = 1500, Decimals = 0, Suffix = " studs"}):OnChanged(playerSetting("MaxDistance"))
markers:AddSlider({Id = "VGTextSize", Title = "Name text size", Min = 11, Max = 20, Default = 13, Decimals = 0}):OnChanged(playerSetting("TextSize"))
markers:AddSlider({Id = "VGLineWidth", Title = "Corner line thickness", Min = 1, Max = 3, Default = 1, Decimals = 0}):OnChanged(playerSetting("LineThickness"))
markers:AddDropdown({Id = "VGColor", Title = "Enemy color", Values = {"Pink", "Red", "Cyan", "Green", "White"}, Default = "Pink"}):OnChanged(playerSetting("EnemyColor", function(value) return colors[value] end))
markers:AddParagraph({Title = "Team identification", Content = "Amber marks unknown teams. Known teammates are hidden. Nickname links come from the game's name tags. Visual settings save automatically to this computer."})
local aimTab = window:AddTab("Aim")
local aimSection = aimTab:AddSection("Aim lock", "Full")
toggle(aimSection, "VGAim", "Aim lock while holding the aim key", syncAim)
aimSection:AddDropdown({Id = "VGAimKey", Title = "Aim key", Values = {"Right mouse", "Left mouse", "Mouse 4", "Mouse 5", "Shift", "Alt", "Always"}, Default = "Right mouse"})
aimSection:AddDropdown({Id = "VGAimPart", Title = "Aim at", Values = {"Head", "Body"}, Default = "Head"})
aimSection:AddSlider({Id = "VGAimFov", Title = "Aim circle size", Min = 20, Max = 500, Default = 120, Decimals = 0, Suffix = " px"})
aimSection:AddSlider({Id = "VGAimSmooth", Title = "Smoothness (1 = snap)", Min = 1, Max = 20, Default = 4, Decimals = 0})
toggle(aimSection, "VGAimCircle", "Show aim circle", function() end)
toggle(aimSection, "VGAimWalls", "Aim through walls", function() end)
toggle(aimSection, "VGAimUnknown", "Aim at players with unknown teams", function() end)
aimSection:AddButton({Title = "Calibrate mouse speed (in a match)", Callback = calibrateAim})
aimSection:AddParagraph({Title = "Calibrate once", Content = "Press calibrate, close the panel with Insert and keep the mouse still. It turns the camera a little and measures your sensitivity. Calibrate again if you change mouse sensitivity in the game settings."})
local zoomSection = aimTab:AddSection("Zoom", "Full")
toggle(zoomSection, "VGZoom", "Right-click zoom for guns without a scope", syncAim)
zoomSection:AddSlider({Id = "VGZoomFov", Title = "Zoom field of view", Min = 15, Max = 60, Default = 40, Decimals = 0})
zoomSection:AddParagraph({Title = "How zoom works", Content = "Only your view zooms. Scoped guns keep the game's own zoom, and bullet spread does not change."})
local arenaTab = window:AddTab("Arena")
local arenaSection = arenaTab:AddSection("Arena overlay", "Full")
local function arenaToggle(value)
    if value then getArena() else syncArena() end
end
toggle(arenaSection, "VGMonsters", "Monster boxes", arenaToggle)
toggle(arenaSection, "VGDrops", "Weapon pickup labels", arenaToggle)
toggle(arenaSection, "VGArenaHud", "Wave and nearby danger HUD", arenaToggle)
arenaSection:AddSlider({Id = "VGWarning", Title = "Danger distance", Min = 5, Max = 50, Default = 20, Decimals = 0, Suffix = " studs"}):OnChanged(syncArena)
local movementTab = window:AddTab("Movement")
local movement = movementTab:AddSection("Movement tests", "Full")
movement:AddParagraph({Title = "After joining or respawning", Content = "Scan movement once before applying a setting. Jump flag writes are verified separately from the extra jump's behavior."})
movement:AddButton({Title = "Scan current movement tables", Callback = scanMovement})
movement:AddButton({Title = "Enable double jump flag", Callback = panel.ApplyDouble})
movement:AddButton({Title = "Restore original jump flags", Callback = panel.RestoreDouble})
movement:AddButton({Title = "Low gravity test for 30 seconds", Callback = panel.LowGravity})
movement:AddButton({Title = "Restore original gravity now", Callback = panel.RestoreGravity})
local movementLabel = movement:AddLabel("Movement settings untouched")
local questsTab = window:AddTab("Quests")
local quests = questsTab:AddSection("Daily quests", "Full")
toggle(quests, "VGQuests", "Quest tracker overlay", function(value)
    if value then getQuest().Visible = true elseif panel.Quest then panel.Quest.Visible = false end
end)
quests:AddButton({Title = "Claim completed daily quests", Callback = function()
    local s = getQuest()
    s.Visible = UI.Options.VGQuests.Value
    report(s.Claim())
end})
local questLabels = {}
for i = 1, 3 do questLabels[i] = quests:AddParagraph({Title = "Quest " .. i, Content = "Enable tracker to read progress"}) end
quests:AddParagraph({Title = "Claim status", Content = "Claims use the game's daily quest endpoint. The server decides eligibility. Matcha returns a transport boolean here, so check your wallet or quest screen to confirm rewards."})
if type(saved.Options) == "table" then
    panel.SuppressSave = true
    for id, value in pairs(saved.Options) do
        local clean = cleanSetting(id, value)
        local option = UI.Options[id]
        if clean ~= nil and option then option:Set(clean) end
    end
    panel.SuppressSave = false
    panel.Message = "Saved visual settings restored"
end
actions:AddLabel("Visual settings save automatically")
for id in pairs(settingRules) do
    local option = UI.Options[id]
    if option then option:OnChanged(function() panel.SaveSettings() end) end
end
task.spawn(function()
    while panel.Running do
        if panel.LowUntil and tick() >= panel.LowUntil then panel.RestoreGravity() end
        local team = player:GetAttribute("Team")
        sessionLabel:SetText("Team " .. tostring(team or "?") .. "    In battle " .. tostring(player:GetAttribute("InPlay")))
        local ammo = "?"
        local gui = player:FindFirstChild("PlayerGui")
        local node = gui and gui:FindFirstChild("InGameGUI")
        for _, name in ipairs({"UiRoot", "UI Root (2D)", "Camera", "Interface", "SwipeWeaponAnchor", "SwipeObject", "AmmoLabel", "Label"}) do
            node = node and node:FindFirstChild(name)
        end
        if node then ammo = node.Text end
        battleLabel:SetText("Ammo " .. ammo .. "    Kills " .. tostring(player:GetAttribute("Kills") or 0) .. "    Score " .. tostring(player:GetAttribute("Score") or 0))
        local enemies = panel.Player and #panel.Player.Targets or 0
        local monsters = panel.Arena and panel.Arena.MonsterCount or 0
        espLabel:SetText("Player targets " .. enemies .. "    Monster hitboxes " .. monsters)
        activity:SetContent(panel.Message)
        movementLabel:SetText(panel.Busy and "Scanning..." or ("Jump tables " .. #panel.Double .. "    Gravity tables " .. #panel.Gravity))
        if panel.Quest and panel.Quest.Running then
            for i, label in ipairs(questLabels) do
                local row = panel.Quest.Rows[i]
                label:SetContent(row and (row.Name .. "\n" .. row.Progress .. "\n" .. (panel.Quest.Results[row.Key] or "Claim status unchecked")) or "Waiting for quest data")
            end
        end
        task.wait(1)
    end
end)
print("Voxel VantaH panel loaded. Insert toggles the panel. Visual settings save automatically.")
