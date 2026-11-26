local TweenService = game:GetService("TweenService")

local Theme = {
	Palettes = {},
	Motions = {},
	PaletteName = "Amethyst",
	MotionName = "Minimal",
}

local Bindings = setmetatable({}, { __mode = "k" })
local Listeners = {}

local function MixColor(a, b, alpha)
	return Color3.new(
		a.R + (b.R - a.R) * alpha,
		a.G + (b.G - a.G) * alpha,
		a.B + (b.B - a.B) * alpha
	)
end

local function Luminance(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

-- Derives cohesive hover/active/disabled/depth tokens when a custom palette omits them.
local function DeriveStateTokens(palette, overrides)
	overrides = overrides or {}
	local isLight = Luminance(palette.Background) > 0.5
	local liftTarget = if isLight then Color3.fromRGB(22, 18, 36) else Color3.fromRGB(255, 255, 255)
	local pressTarget = if isLight then Color3.fromRGB(16, 14, 28) else Color3.fromRGB(0, 0, 0)

	if not overrides.TopBar then
		palette.TopBar = MixColor(palette.Background, palette.Surface, 0.55)
	end
	if not overrides.Muted then
		palette.Muted = MixColor(palette.Background, palette.Surface, if isLight then 0.35 else 0.45)
	end
	if not overrides.SurfaceHover then
		palette.SurfaceHover = MixColor(palette.Surface, palette.Elevated, 0.58)
	end
	if not overrides.SurfaceActive then
		palette.SurfaceActive = MixColor(palette.Surface, palette.Background, 0.35)
	end
	if not overrides.StrokeHover then
		palette.StrokeHover = MixColor(palette.Stroke, palette.Accent, 0.35)
	end
	if not overrides.AccentHover then
		palette.AccentHover = MixColor(palette.Accent, liftTarget, if isLight then 0.1 else 0.16)
	end
	if not overrides.AccentActive then
		palette.AccentActive = MixColor(palette.Accent, pressTarget, 0.18)
	end
	if not overrides.DangerHover then
		palette.DangerHover = MixColor(palette.Error, liftTarget, if isLight then 0.1 else 0.14)
	end
	if not overrides.DangerActive then
		palette.DangerActive = MixColor(palette.Error, pressTarget, 0.2)
	end
	if not overrides.Disabled then
		palette.Disabled = MixColor(palette.Background, palette.Surface, 0.3)
	end
	if not overrides.DisabledText then
		palette.DisabledText = MixColor(palette.SubText, palette.Surface, 0.4)
	end
end

----------------------------------------------------------------------------------------------------
-- Default palettes (4): Amethyst, RoyalTopaz, Emerald, Quartz
----------------------------------------------------------------------------------------------------

-- Deep obsidian-violet base with refined royal amethyst highlights
Theme.Palettes.Amethyst = {
	Background = Color3.fromRGB(14, 13, 22),
	TopBar = Color3.fromRGB(18, 16, 28),
	Surface = Color3.fromRGB(22, 20, 34),
	SurfaceHover = Color3.fromRGB(29, 26, 44),
	SurfaceActive = Color3.fromRGB(18, 16, 29),
	Elevated = Color3.fromRGB(35, 31, 53),
	Muted = Color3.fromRGB(17, 15, 27),
	Stroke = Color3.fromRGB(50, 44, 76),
	StrokeHover = Color3.fromRGB(84, 72, 128),
	Accent = Color3.fromRGB(128, 86, 242),
	AccentHover = Color3.fromRGB(148, 110, 252),
	AccentActive = Color3.fromRGB(104, 66, 214),
	AccentText = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(240, 238, 249),
	SubText = Color3.fromRGB(158, 151, 186),
	Disabled = Color3.fromRGB(16, 15, 25),
	DisabledText = Color3.fromRGB(102, 96, 126),
	Success = Color3.fromRGB(78, 208, 146),
	Warning = Color3.fromRGB(246, 188, 78),
	Error = Color3.fromRGB(212, 54, 78),
	DangerHover = Color3.fromRGB(232, 74, 98),
	DangerActive = Color3.fromRGB(182, 42, 64),
	Info = Color3.fromRGB(106, 164, 255),
	DefaultMotion = "Minimal",
}

-- Deep imperial midnight navy with warm brushed topaz-gold accent
Theme.Palettes.RoyalTopaz = {
	Background = Color3.fromRGB(10, 15, 27),
	TopBar = Color3.fromRGB(14, 20, 36),
	Surface = Color3.fromRGB(17, 24, 42),
	SurfaceHover = Color3.fromRGB(23, 33, 56),
	SurfaceActive = Color3.fromRGB(13, 19, 34),
	Elevated = Color3.fromRGB(29, 41, 68),
	Muted = Color3.fromRGB(13, 19, 34),
	Stroke = Color3.fromRGB(43, 58, 94),
	StrokeHover = Color3.fromRGB(74, 96, 146),
	Accent = Color3.fromRGB(242, 169, 59),
	AccentHover = Color3.fromRGB(252, 189, 88),
	AccentActive = Color3.fromRGB(212, 140, 36),
	AccentText = Color3.fromRGB(20, 14, 5),
	Text = Color3.fromRGB(244, 240, 232),
	SubText = Color3.fromRGB(154, 166, 194),
	Disabled = Color3.fromRGB(12, 17, 30),
	DisabledText = Color3.fromRGB(98, 108, 134),
	Success = Color3.fromRGB(76, 206, 138),
	Warning = Color3.fromRGB(248, 196, 76),
	Error = Color3.fromRGB(242, 90, 96),
	DangerHover = Color3.fromRGB(252, 114, 118),
	DangerActive = Color3.fromRGB(206, 66, 72),
	Info = Color3.fromRGB(96, 165, 250),
	DefaultMotion = "Brutal",
}

-- Deep pine-obsidian base with balanced jade-emerald accent
Theme.Palettes.Emerald = {
	Background = Color3.fromRGB(9, 17, 16),
	TopBar = Color3.fromRGB(12, 22, 20),
	Surface = Color3.fromRGB(15, 27, 24),
	SurfaceHover = Color3.fromRGB(21, 37, 33),
	SurfaceActive = Color3.fromRGB(11, 21, 19),
	Elevated = Color3.fromRGB(27, 47, 42),
	Muted = Color3.fromRGB(11, 21, 19),
	Stroke = Color3.fromRGB(37, 66, 59),
	StrokeHover = Color3.fromRGB(60, 106, 94),
	Accent = Color3.fromRGB(50, 204, 148),
	AccentHover = Color3.fromRGB(76, 222, 168),
	AccentActive = Color3.fromRGB(36, 174, 122),
	AccentText = Color3.fromRGB(6, 24, 18),
	Text = Color3.fromRGB(232, 246, 241),
	SubText = Color3.fromRGB(138, 174, 162),
	Disabled = Color3.fromRGB(11, 20, 18),
	DisabledText = Color3.fromRGB(86, 116, 106),
	Success = Color3.fromRGB(82, 214, 152),
	Warning = Color3.fromRGB(246, 190, 82),
	Error = Color3.fromRGB(244, 96, 116),
	DangerHover = Color3.fromRGB(252, 118, 136),
	DangerActive = Color3.fromRGB(208, 70, 90),
	Info = Color3.fromRGB(108, 172, 250),
	DefaultMotion = "Minimal",
}

-- Alabaster mineral light theme with crisp elevated cards and royal violet accent
Theme.Palettes.Quartz = {
	Background = Color3.fromRGB(238, 237, 244),
	TopBar = Color3.fromRGB(247, 246, 251),
	Surface = Color3.fromRGB(255, 255, 255),
	SurfaceHover = Color3.fromRGB(245, 243, 252),
	SurfaceActive = Color3.fromRGB(235, 231, 247),
	Elevated = Color3.fromRGB(232, 228, 244),
	Muted = Color3.fromRGB(227, 223, 239),
	Stroke = Color3.fromRGB(208, 203, 224),
	StrokeHover = Color3.fromRGB(170, 160, 204),
	Accent = Color3.fromRGB(114, 72, 240),
	AccentHover = Color3.fromRGB(132, 92, 250),
	AccentActive = Color3.fromRGB(92, 52, 212),
	AccentText = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(26, 23, 40),
	SubText = Color3.fromRGB(96, 90, 122),
	Disabled = Color3.fromRGB(232, 230, 240),
	DisabledText = Color3.fromRGB(150, 145, 170),
	Success = Color3.fromRGB(20, 156, 94),
	Warning = Color3.fromRGB(208, 132, 8),
	Error = Color3.fromRGB(214, 52, 78),
	DangerHover = Color3.fromRGB(228, 72, 98),
	DangerActive = Color3.fromRGB(184, 38, 62),
	Info = Color3.fromRGB(37, 99, 235),
	DefaultMotion = "Minimal",
}

----------------------------------------------------------------------------------------------------
-- Accent palettes (2): Ruby, Sapphire
----------------------------------------------------------------------------------------------------

-- Deep charcoal-garnet base with refined velvet ruby-crimson accent
Theme.Palettes.Ruby = {
	Background = Color3.fromRGB(18, 12, 16),
	TopBar = Color3.fromRGB(23, 15, 20),
	Surface = Color3.fromRGB(28, 19, 25),
	SurfaceHover = Color3.fromRGB(38, 26, 34),
	SurfaceActive = Color3.fromRGB(22, 15, 20),
	Elevated = Color3.fromRGB(46, 31, 41),
	Muted = Color3.fromRGB(22, 15, 20),
	Stroke = Color3.fromRGB(68, 46, 60),
	StrokeHover = Color3.fromRGB(112, 72, 96),
	Accent = Color3.fromRGB(212, 52, 92),
	AccentHover = Color3.fromRGB(232, 74, 112),
	AccentActive = Color3.fromRGB(178, 38, 74),
	AccentText = Color3.fromRGB(255, 250, 252),
	Text = Color3.fromRGB(247, 238, 242),
	SubText = Color3.fromRGB(178, 148, 162),
	Disabled = Color3.fromRGB(20, 14, 18),
	DisabledText = Color3.fromRGB(118, 96, 108),
	Success = Color3.fromRGB(82, 208, 146),
	Warning = Color3.fromRGB(246, 188, 84),
	Error = Color3.fromRGB(210, 50, 74),
	DangerHover = Color3.fromRGB(232, 72, 94),
	DangerActive = Color3.fromRGB(178, 38, 60),
	Info = Color3.fromRGB(112, 168, 255),
	DefaultMotion = "Minimal",
}

-- Deep oceanic midnight slate with balanced glacier-sapphire accent
Theme.Palettes.Sapphire = {
	Background = Color3.fromRGB(11, 15, 24),
	TopBar = Color3.fromRGB(15, 20, 32),
	Surface = Color3.fromRGB(18, 25, 39),
	SurfaceHover = Color3.fromRGB(25, 34, 53),
	SurfaceActive = Color3.fromRGB(14, 19, 31),
	Elevated = Color3.fromRGB(32, 43, 66),
	Muted = Color3.fromRGB(14, 19, 31),
	Stroke = Color3.fromRGB(43, 59, 88),
	StrokeHover = Color3.fromRGB(72, 98, 144),
	Accent = Color3.fromRGB(40, 108, 224),
	AccentHover = Color3.fromRGB(64, 130, 242),
	AccentActive = Color3.fromRGB(30, 88, 194),
	AccentText = Color3.fromRGB(250, 252, 255),
	Text = Color3.fromRGB(234, 241, 252),
	SubText = Color3.fromRGB(146, 164, 194),
	Disabled = Color3.fromRGB(13, 18, 28),
	DisabledText = Color3.fromRGB(92, 108, 134),
	Success = Color3.fromRGB(74, 208, 148),
	Warning = Color3.fromRGB(246, 192, 82),
	Error = Color3.fromRGB(210, 52, 76),
	DangerHover = Color3.fromRGB(232, 72, 96),
	DangerActive = Color3.fromRGB(178, 40, 62),
	Info = Color3.fromRGB(94, 184, 255),
	DefaultMotion = "Minimal",
}

----------------------------------------------------------------------------------------------------
-- Motion profiles (3): Minimal, Brutal, Instant
----------------------------------------------------------------------------------------------------

Theme.Motions.Minimal = {
	Duration = 0.24,
	Fast = 0.13,
	Style = Enum.EasingStyle.Quint,
	Direction = Enum.EasingDirection.Out,
	ColorStyle = Enum.EasingStyle.Quad,
	Scale = 0.95,
	Offset = 12,
}

Theme.Motions.Brutal = {
	Duration = 0.18,
	Fast = 0.08,
	Style = Enum.EasingStyle.Back,
	Direction = Enum.EasingDirection.Out,
	ColorStyle = Enum.EasingStyle.Quad,
	Scale = 0.78,
	Offset = 36,
}

Theme.Motions.Instant = {
	Duration = 0,
	Fast = 0,
	Style = Enum.EasingStyle.Linear,
	Direction = Enum.EasingDirection.Out,
	ColorStyle = Enum.EasingStyle.Linear,
	Scale = 1,
	Offset = 0,
}

Theme.Current = Theme.Palettes.Amethyst
Theme.Motion = Theme.Motions.Minimal

local Animator = { Active = setmetatable({}, { __mode = "k" }) }
Theme.Animator = Animator

function Animator:Info(speed, style)
	local m = Theme.Motion
	local duration = if type(speed) == "number" then speed elseif speed == "Fast" then m.Fast else m.Duration
	return TweenInfo.new(duration, style or m.Style, m.Direction)
end

-- Tracks active tweens per property on each instance so overlapping calls touching any shared
-- property cancel cleanly instead of fighting each other during rapid hovers or clicks.
function Animator:Tween(inst, props, speed, style)
	local map = self.Active[inst]
	if not map then
		map = {}
		self.Active[inst] = map
		inst.Destroying:Once(function()
			local current = self.Active[inst]
			if current then
				local seen = {}
				for _, t in current do
					if not seen[t] then
						seen[t] = true
						t:Cancel()
					end
				end
				self.Active[inst] = nil
			end
		end)
	end

	local cancelled = {}
	for k in props do
		local prev = map[k]
		if prev and not cancelled[prev] then
			cancelled[prev] = true
			prev:Cancel()
		end
	end

	local tween = TweenService:Create(inst, self:Info(speed, style), props)
	for k in props do
		map[k] = tween
	end
	tween.Completed:Once(function()
		local current = self.Active[inst]
		if not current then
			return
		end
		for k in props do
			if current[k] == tween then
				current[k] = nil
			end
		end
	end)
	tween:Play()
	return tween
end

function Animator:Cancel(inst, propName)
	local map = self.Active[inst]
	if not map then
		return
	end
	if propName then
		local prev = map[propName]
		if prev then
			prev:Cancel()
			map[propName] = nil
		end
		return
	end
	local seen = {}
	for k, tween in map do
		if not seen[tween] then
			seen[tween] = true
			tween:Cancel()
		end
		map[k] = nil
	end
end

function Animator:CancelAll()
	local seen = {}
	for _, map in self.Active do
		for _, tween in map do
			if not seen[tween] then
				seen[tween] = true
				tween:Cancel()
			end
		end
	end
	table.clear(self.Active)
end

local function Resolve(v)
	if type(v) == "function" then
		return v(Theme.Current)
	elseif type(v) == "string" then
		return Theme.Current[v]
	end
	return v
end

local function Emit(kind, name)
	for fn in table.clone(Listeners) do
		task.spawn(fn, kind, name)
	end
end

function Theme:Bind(inst, props)
	local binding = Bindings[inst]
	if not binding then
		binding = {}
		-- Binding closures usually reference the element that owns the instance, which keeps the
		-- weak key alive. Dropping the entry on Destroying is what actually frees it.
		inst.Destroying:Once(function()
			Bindings[inst] = nil
		end)
	end
	for k, v in props do
		binding[k] = v
		local value = Resolve(v)
		if value ~= nil then
			inst[k] = value
		end
	end
	Bindings[inst] = binding
	return inst
end

function Theme:Unbind(inst)
	Bindings[inst] = nil
end

local TWEENABLE = { Color3 = true, number = true, UDim2 = true, UDim = true, Vector2 = true }

function Theme:Refresh(inst, animate)
	local binding = Bindings[inst]
	if not binding then
		return
	end
	local goal, direct = {}, {}
	for k, v in binding do
		local value = Resolve(v)
		if value ~= nil then
			-- ColorSequence, strings, enums and the like can't be tweened, they are assigned directly
			if animate and TWEENABLE[typeof(value)] then
				goal[k] = value
			else
				direct[k] = value
			end
		end
	end
	for k, v in direct do
		inst[k] = v
	end
	if next(goal) ~= nil then
		Animator:Tween(inst, goal, "Fast", self.Motion.ColorStyle)
	end
end

function Theme:_BindingCount()
	local count = 0
	for _ in Bindings do
		count += 1
	end
	return count
end

function Theme:Get(key)
	return self.Current[key]
end

function Theme:SetMotion(name)
	local motion = self.Motions[name]
	assert(motion, "[CrystallUI] Unknown motion profile: " .. tostring(name))
	self.Motion, self.MotionName = motion, name
	Emit("Motion", name)
end

function Theme:SetPalette(name, keepMotion)
	local palette = self.Palettes[name]
	assert(palette, "[CrystallUI] Unknown palette: " .. tostring(name))
	self.Current, self.PaletteName = palette, name
	if not keepMotion and palette.DefaultMotion and self.Motions[palette.DefaultMotion] then
		self:SetMotion(palette.DefaultMotion)
	end
	for inst in Bindings do
		self:Refresh(inst, inst.Parent ~= nil)
	end
	Emit("Palette", name)
end

function Theme:SetTheme(cfg)
	cfg = cfg or {}
	if cfg.Palette then
		self:SetPalette(cfg.Palette, cfg.Motion ~= nil)
	end
	if cfg.Motion then
		self:SetMotion(cfg.Motion)
	end
end

function Theme:RegisterPalette(name, palette)
	assert(type(name) == "string" and name ~= "", "[CrystallUI] Palette name must be a non-empty string")
	assert(type(palette) == "table", "[CrystallUI] Palette must be a table")
	local new = table.clone(self.Palettes.Amethyst)
	new.DefaultMotion = nil
	local overrides = {}
	for k, v in palette do
		if k == "DefaultMotion" then
			assert(type(v) == "string", "[CrystallUI] DefaultMotion must be a string")
		else
			assert(typeof(v) == "Color3", "[CrystallUI] Palette key '" .. tostring(k) .. "' must be a Color3")
		end
		new[k] = v
		overrides[k] = true
	end
	DeriveStateTokens(new, overrides)
	self.Palettes[name] = new
	return new
end

function Theme:RegisterMotion(name, motion)
	assert(type(name) == "string" and name ~= "", "[CrystallUI] Motion name must be a non-empty string")
	assert(type(motion) == "table", "[CrystallUI] Motion must be a table")
	local new = table.clone(self.Motions.Minimal)
	for k, v in motion do
		new[k] = v
	end
	self.Motions[name] = new
	return new
end

function Theme:ListPalettes()
	local names = {}
	for name in self.Palettes do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function Theme:ListMotions()
	local names = {}
	for name in self.Motions do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function Theme:OnChanged(fn)
	assert(type(fn) == "function", "[CrystallUI] OnChanged expects a function")
	Listeners[fn] = true
	return {
		Disconnect = function()
			Listeners[fn] = nil
		end,
	}
end

function Theme:Clear()
	Animator:CancelAll()
	table.clear(Bindings)
	table.clear(Listeners)
end

return Theme
