local Import = ...
local Core = Import("src/Core")
local Theme, Animator, New, UIS = Core.Theme, Core.Animator, Core.New, Core.UIS
local Elements = Core.Elements
local Fire = Core.Fire

local function Row(self, o, height)
	height = height or 40
	local state = { Hovered = false, Pressed = false, Active = false }
	local row = New("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		LayoutOrder = Core.NextOrder(),
		Theme = {
			BackgroundColor3 = function(p)
				if state.Pressed then
					return p.SurfaceActive
				elseif state.Hovered then
					return p.SurfaceHover
				end
				return p.Surface
			end,
		},
		Parent = self.Container,
	})
	Core.Corner(row, 8)
	local stroke = Core.Stroke(row, function(p)
		if state.Active then
			return p.Accent
		elseif state.Hovered then
			return p.StrokeHover
		end
		return p.Stroke
	end)
	local title = Core.Text({
		Text = o.Name or "",
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, height),
		Parent = row,
	})
	return row, title, stroke, state
end

local function RefreshRow(row, stroke)
	Theme:Refresh(row, true)
	if stroke then
		Theme:Refresh(stroke, true)
	end
end

local function Element(self, row, title, o, api)
	api = api or {}
	api.Instance, api.Flag = row, o.Flag
	local maid = Core.Maid.new()
	api.Maid = maid
	function api:SetTitle(text)
		if title then
			title.Text = tostring(text)
		end
	end
	function api:SetVisible(state)
		row.Visible = state
	end
	-- translucent cover that swallows input while the element is locked
	local shield = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.38,
		Visible = false,
		ZIndex = 30,
		Theme = { BackgroundColor3 = "Disabled" },
		Parent = row,
	})
	Core.Corner(shield, 8)
	api.Locked = false
	function api:SetLocked(state)
		self.Locked = state == true
		shield.Visible = self.Locked
		if title then
			Theme:Bind(title, { TextColor3 = if self.Locked then "DisabledText" else "Text" })
		end
		if self.Locked and self.SetOpen then
			self:SetOpen(false)
		end
	end
	if o.Locked then
		api:SetLocked(true)
	end

	local windowMaid = self.Window.Maid
	function api:Destroy()
		windowMaid:Remove(self)
		maid:Clean()
		row:Destroy()
		if self.Flag and Core.Library.Flags[self.Flag] == self then
			Core.Library.Flags[self.Flag] = nil
		end
	end
	Core.RegisterFlag(o.Flag, api)
	windowMaid:Give(api)
	return api, maid
end

local function Hit(row, height)
	return New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = if height then UDim2.new(1, 0, 0, height) else UDim2.fromScale(1, 1),
		ZIndex = 2,
		Parent = row,
	})
end

local function Interact(maid, target, row, stroke, state, hooks)
	maid:Give(target.MouseEnter:Connect(function()
		state.Hovered = true
		RefreshRow(row, stroke)
		if hooks and hooks.OnEnter then
			hooks.OnEnter()
		end
	end))
	maid:Give(target.MouseLeave:Connect(function()
		state.Hovered = false
		state.Pressed = false
		RefreshRow(row, stroke)
		if hooks and hooks.OnLeave then
			hooks.OnLeave()
		end
	end))
	maid:Give(target.InputBegan:Connect(function(input)
		if Core.IsPointer(input) then
			state.Pressed = true
			RefreshRow(row, stroke)
		end
	end))
	maid:Give(target.InputEnded:Connect(function(input)
		if Core.IsPointer(input) and state.Pressed then
			state.Pressed = false
			RefreshRow(row, stroke)
		end
	end))
end

local function SmallBox(class, props, withStroke)
	local base = {
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		Theme = { BackgroundColor3 = "Muted", TextColor3 = "Text" },
	}
	if class == "TextButton" then
		base.AutoButtonColor = false
		base.Theme.BackgroundColor3 = "Elevated"
	else
		base.ClearTextOnFocus = false
		base.Theme.PlaceholderColor3 = "SubText"
	end
	for k, v in props do
		base[k] = v
	end
	local inst = New(class, base)
	Core.Corner(inst, 6)
	local stroke = if withStroke ~= false then Core.Stroke(inst) else nil
	return inst, stroke
end

-- A panel that floats above the window (so it is never clipped by the scrolling page) and sits
-- under its row. Closes on outside click, on tab switch and when the window hides.
local function Popup(self, row, api, maid)
	local win = self.Window
	local gui = win.Gui
	local frame = New("Frame", {
		Visible = false,
		ClipsDescendants = true,
		ZIndex = 50,
		Size = UDim2.fromOffset(0, 0),
		Theme = { BackgroundColor3 = "Surface" },
		Parent = gui,
	})
	Core.Corner(frame, 8)
	Core.Stroke(frame, "Accent", 1)
	maid:Give(frame)

	local pop = { Frame = frame, Height = 0 }

	local function Geometry()
		local abs, size, view = row.AbsolutePosition, row.AbsoluteSize, gui.AbsoluteSize
		local y = abs.Y + size.Y + 5
		if y + pop.Height > view.Y - 8 and abs.Y - pop.Height - 5 > 8 then
			y = abs.Y - pop.Height - 5 -- not enough room below, flip above
		end
		return UDim2.fromOffset(abs.X, y), size.X
	end

	function pop:Update(open)
		if open then
			local position, width = Geometry()
			local target = UDim2.fromOffset(width, self.Height)
			frame.Position = position
			if not frame.Visible then
				frame.Size = UDim2.fromOffset(width, 0)
				frame.Visible = true
			end
			Animator:Tween(frame, { Size = target })
		else
			local width = row.AbsoluteSize.X
			local tween = Animator:Tween(frame, { Size = UDim2.fromOffset(width, 0) }, "Fast", Enum.EasingStyle.Quad)
			tween.Completed:Once(function(state)
				if not api.Open and state == Enum.PlaybackState.Completed then
					frame.Visible = false
				end
			end)
		end
	end

	win.Popups[api] = function()
		api:SetOpen(false)
	end
	maid:Give(function()
		win.Popups[api] = nil
	end)

	local function Follow()
		if api.Open then
			local position, width = Geometry()
			frame.Position = position
			frame.Size = UDim2.fromOffset(width, pop.Height)
		end
	end
	maid:Give(row:GetPropertyChangedSignal("AbsolutePosition"):Connect(Follow))
	maid:Give(row:GetPropertyChangedSignal("AbsoluteSize"):Connect(Follow))

	local function Inside(inst, p)
		local a, s = inst.AbsolutePosition, inst.AbsoluteSize
		return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
	end
	maid:Give(UIS.InputBegan:Connect(function(input)
		if api.Open and Core.IsPointer(input) and not Inside(frame, input.Position) and not Inside(row, input.Position) then
			api:SetOpen(false)
		end
	end))

	return pop
end

-- Runs a user-initiated change through the element's `Warning` option (see src/Warnings.luau).
-- `apply` only runs when nothing blocked the action. Programmatic Set() calls and config imports
-- never go through here, so they never pop a dialog. A second click while a dialog is already open
-- for the same element is ignored.
local function Guarded(api, o, ctx, apply)
	if not o.Warning then
		apply()
		return
	end
	if api._guarding then
		return
	end
	api._guarding = true
	ctx.Name = ctx.Name or o.Name
	ctx.Element = api
	task.spawn(function()
		local ok, err = pcall(Core.Warnings.Guard, Core.Warnings, o.Warning, ctx, apply, o.Flag or o.Name)
		api._guarding = false
		if not ok then
			warn("[CrystallUI] Warning failed: " .. tostring(err))
		end
	end)
end

function Elements:CreateButton(o)
	o = o or {}
	local row, title, stroke, state = Row(self, o)
	title.Size = UDim2.new(1, -38, 1, 0)
	local api, maid = Element(self, row, title, o)
	local hit = Hit(row)
	local chevron = Core.Chevron(row, 8, function(p)
		return if state.Hovered or state.Active then p.Accent else p.SubText
	end, 0, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
	})
	Interact(maid, hit, row, stroke, state, {
		OnEnter = function()
			Animator:Tween(chevron, { Position = UDim2.new(1, -11, 0.5, 0) }, "Fast")
			for _, bar in chevron:GetChildren() do
				Theme:Refresh(bar, true)
			end
		end,
		OnLeave = function()
			Animator:Tween(chevron, { Position = UDim2.new(1, -14, 0.5, 0) }, "Fast")
			for _, bar in chevron:GetChildren() do
				Theme:Refresh(bar, true)
			end
		end,
	})
	local pulseToken = 0
	maid:Give(hit.MouseButton1Click:Connect(function()
		pulseToken += 1
		local token = pulseToken
		state.Active = true
		RefreshRow(row, stroke)
		for _, bar in chevron:GetChildren() do
			Theme:Refresh(bar, true)
		end
		task.delay(math.max(Theme.Motion.Duration, 0.14), function()
			if pulseToken == token and row.Parent then
				state.Active = false
				RefreshRow(row, stroke)
				for _, bar in chevron:GetChildren() do
					Theme:Refresh(bar, true)
				end
			end
		end)
		Guarded(api, o, { Action = "Click" }, function()
			Fire(o.Callback)
		end)
	end))
	return api
end

function Elements:CreateToggle(o)
	o = o or {}
	local row, title, stroke, state = Row(self, o)
	title.Size = UDim2.new(1, -72, 1, 0)
	local initial = o.CurrentValue
	if initial == nil then
		initial = o.Default
	end
	local api, maid = Element(self, row, title, o, { Value = initial == true })
	local hit = Hit(row)
	local track = New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(38, 20),
		Theme = {
			BackgroundColor3 = function(p)
				return if api.Value then p.Accent else p.Muted
			end,
		},
		Parent = row,
	})
	Core.Corner(track, 10)
	local trackStroke = Core.Stroke(track, function(p)
		return if api.Value then p.Accent else p.Stroke
	end)
	local knob = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Theme = {
			BackgroundColor3 = function(p)
				return if api.Value then p.AccentText else p.SubText
			end,
		},
		Parent = track,
	})
	Core.Corner(knob, 7)

	function api:Set(value, silent)
		self.Value = value == true
		Theme:Refresh(track, true)
		Theme:Refresh(trackStroke, true)
		Theme:Refresh(knob, true)
		Animator:Tween(knob, { Position = UDim2.new(0, self.Value and 21 or 3, 0.5, 0) })
		if not silent then
			Fire(o.Callback, self.Value)
		end
	end
	function api:Get()
		return self.Value
	end

	Interact(maid, hit, row, stroke, state)
	maid:Give(hit.MouseButton1Click:Connect(function()
		local nextValue = not api.Value
		Guarded(api, o, { Action = if nextValue then "Enable" else "Disable", Value = nextValue, Old = api.Value }, function()
			api:Set(nextValue)
		end)
	end))
	api:Set(api.Value, true)
	return api
end

function Elements:CreateChecklist(o)
	o = o or {}
	local options = o.Options or {}
	local row, title = Row(self, o, 40)
	row.Size = UDim2.new(1, 0, 0, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	title.Size = UDim2.new(1, -172, 0, 40)
	local api, maid = Element(self, row, title, o, { Selected = {}, Value = {} })

	local function ChipButton(label, xOffset, width)
		local hovered, pressed = false, false
		local btn, btnStroke = SmallBox("TextButton", {
			Text = label,
			TextSize = 11,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, xOffset, 0, 9),
			Size = UDim2.fromOffset(width, 22),
			Theme = {
				BackgroundColor3 = function(p)
					if pressed then
						return p.SurfaceActive
					elseif hovered then
						return p.SurfaceHover
					end
					return p.Elevated
				end,
				TextColor3 = function(p)
					return if hovered then p.Text else p.SubText
				end,
			},
			Parent = row,
		})
		Theme:Bind(btnStroke, {
			Color = function(p)
				return if hovered then p.StrokeHover else p.Stroke
			end,
		})
		maid:Give(btn.MouseEnter:Connect(function()
			hovered = true
			Theme:Refresh(btn, true)
			Theme:Refresh(btnStroke, true)
		end))
		maid:Give(btn.MouseLeave:Connect(function()
			hovered, pressed = false, false
			Theme:Refresh(btn, true)
			Theme:Refresh(btnStroke, true)
		end))
		maid:Give(btn.InputBegan:Connect(function(input)
			if Core.IsPointer(input) then
				pressed = true
				Theme:Refresh(btn, true)
			end
		end))
		maid:Give(btn.InputEnded:Connect(function(input)
			if Core.IsPointer(input) and pressed then
				pressed = false
				Theme:Refresh(btn, true)
			end
		end))
		return btn
	end

	local allButton = ChipButton("Select All", -72, 66)
	local clearButton = ChipButton("Clear", -10, 56)

	if #options > 0 then
		New("Frame", {
			Position = UDim2.fromOffset(10, 40),
			Size = UDim2.new(1, -20, 0, 1),
			Theme = { BackgroundColor3 = "Stroke" },
			Parent = row,
		})
	end

	local body = New("Frame", {
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = #options > 0,
		Parent = row,
	})
	Core.List(body, 2)
	Core.Padding(body, 4, 8, 8, 8)

	local boxes = {}
	local function Paint(name)
		local item = boxes[name]
		Theme:Refresh(item.Box, true)
		Theme:Refresh(item.BoxStroke, true)
		Theme:Refresh(item.Label, true)
		item.Check.Visible = api.Selected[name] == true
	end

	function api:GetSelected()
		local out = {}
		for _, name in options do
			if self.Selected[name] then
				table.insert(out, name)
			end
		end
		return out
	end
	api.Get = api.GetSelected

	for i, name in options do
		local hovered = false
		local item = New("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 28),
			LayoutOrder = i,
			Theme = { BackgroundColor3 = "SurfaceHover" },
			Parent = body,
		})
		Core.Corner(item, 6)
		local box = New("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(16, 16),
			Theme = {
				BackgroundColor3 = function(p)
					return if api.Selected[name] then p.Accent else p.Muted
				end,
			},
			Parent = item,
		})
		Core.Corner(box, 4)
		local boxStroke = Core.Stroke(box, function(p)
			if api.Selected[name] then
				return p.Accent
			end
			return if hovered then p.StrokeHover else p.Stroke
		end)
		local check = Core.Check(box, 16, "AccentText", { Visible = false })
		local itemLabel = Core.Text({
			Text = tostring(name),
			TextSize = 13,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Theme = {
				TextColor3 = function(p)
					return if api.Selected[name] or hovered then p.Text else p.SubText
				end,
			},
			Parent = item,
		})
		boxes[name] = { Box = box, BoxStroke = boxStroke, Check = check, Label = itemLabel }
		maid:Give(item.MouseEnter:Connect(function()
			hovered = true
			Animator:Tween(item, { BackgroundTransparency = 0 }, "Fast", Theme.Motion.ColorStyle)
			Theme:Refresh(boxStroke, true)
			Theme:Refresh(itemLabel, true)
		end))
		maid:Give(item.MouseLeave:Connect(function()
			hovered = false
			Animator:Tween(item, { BackgroundTransparency = 1 }, "Fast", Theme.Motion.ColorStyle)
			Theme:Refresh(boxStroke, true)
			Theme:Refresh(itemLabel, true)
		end))
		maid:Give(item.MouseButton1Click:Connect(function()
			local picking = not api.Selected[name]
			Guarded(api, o, { Action = if picking then "Select" else "Deselect", Value = name, Old = api:GetSelected() }, function()
				api.Selected[name] = picking or nil
				Paint(name)
				api.Value = api:GetSelected()
				Fire(o.Callback, api.Value)
			end)
		end))
	end

	function api:Set(list, silent)
		table.clear(self.Selected)
		for _, name in (type(list) == "table" and list or {}) do
			if boxes[name] then
				self.Selected[name] = true
			end
		end
		for name in boxes do
			Paint(name)
		end
		self.Value = self:GetSelected()
		if not silent then
			Fire(o.Callback, self.Value)
		end
	end

	maid:Give(allButton.MouseButton1Click:Connect(function()
		api:Set(options)
	end))
	maid:Give(clearButton.MouseButton1Click:Connect(function()
		api:Set({})
	end))
	api:Set(o.CurrentValue or o.Default or {}, true)
	return api
end

function Elements:CreateSlider(o)
	o = o or {}
	local range = o.Range or { 0, 100 }
	local min, max = range[1], range[2]
	local increment = o.Increment or 1
	if type(increment) ~= "number" or increment <= 0 then
		increment = 1
	end
	if min > max then
		min, max = max, min
	end
	local row, title, stroke, state = Row(self, o, 58)
	title.Size = UDim2.new(1, -112, 0, 32)
	local api, maid = Element(self, row, title, o, { Value = min })

	local boxFocused = false
	local box, boxStroke = SmallBox("TextBox", {
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 7),
		Size = UDim2.fromOffset(82, 22),
		Parent = row,
	})
	Core.Padding(box, 0, 6, 0, 6)
	Theme:Bind(boxStroke, {
		Color = function(p)
			return if boxFocused then p.Accent else p.Stroke
		end,
	})

	local bar = New("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(12, 40),
		Size = UDim2.new(1, -24, 0, 6),
		Theme = { BackgroundColor3 = "Muted" },
		Parent = row,
	})
	Core.Corner(bar, 3)
	Core.Stroke(bar, "Stroke", 1)
	local fill = New("Frame", { Size = UDim2.fromScale(0, 1), Theme = { BackgroundColor3 = "Accent" }, Parent = bar })
	Core.Corner(fill, 3)
	local knob = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		ZIndex = 3,
		Theme = { BackgroundColor3 = "Text" },
		Parent = bar,
	})
	Core.Corner(knob, 7)
	Core.Stroke(knob, "Accent", 2)

	local function Display(v)
		return tostring(v) .. (o.Suffix and (" " .. o.Suffix) or "")
	end
	local function Snap(v)
		v = math.clamp(v, min, max)
		v = min + math.floor((v - min) / increment + 0.5) * increment
		return tonumber(string.format("%.4f", math.clamp(v, min, max)))
	end

	function api:Set(value, silent, instant)
		value = tonumber(value)
		if not value then
			box.Text = Display(self.Value)
			return
		end
		value = Snap(value)
		local changed = value ~= self.Value
		self.Value = value
		local alpha = if max > min then (value - min) / (max - min) else 0
		local fillSize, knobPos = UDim2.fromScale(alpha, 1), UDim2.fromScale(alpha, 0.5)
		if instant then
			Animator:Cancel(fill, "Size")
			Animator:Cancel(knob, "Position")
			fill.Size, knob.Position = fillSize, knobPos
		else
			Animator:Tween(fill, { Size = fillSize }, "Fast")
			Animator:Tween(knob, { Position = knobPos }, "Fast")
		end
		box.Text = Display(value)
		if changed and not silent then
			Fire(o.Callback, value)
		end
	end
	function api:Get()
		return self.Value
	end

	local dragging = false
	local scroller
	local function SetDragging(active)
		dragging = active
		state.Active = active or boxFocused
		RefreshRow(row, stroke)
		Animator:Tween(knob, { Size = if active then UDim2.fromOffset(16, 16) else UDim2.fromOffset(14, 14) }, "Fast")
		-- on touch the page would scroll under the finger while the slider is dragged
		if active then
			scroller = bar:FindFirstAncestorWhichIsA("ScrollingFrame")
			if scroller then
				scroller.ScrollingEnabled = false
			end
		elseif scroller then
			scroller.ScrollingEnabled = true
			scroller = nil
		end
	end
	maid:Give(function()
		SetDragging(false)
	end)
	local function FromX(x)
		local width = math.max(bar.AbsoluteSize.X, 1)
		api:Set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1), false, true)
	end
	maid:Give(row.MouseEnter:Connect(function()
		state.Hovered = true
		RefreshRow(row, stroke)
	end))
	maid:Give(row.MouseLeave:Connect(function()
		state.Hovered = false
		RefreshRow(row, stroke)
	end))
	maid:Give(bar.InputBegan:Connect(function(input)
		if Core.IsPointer(input) then
			SetDragging(true)
			FromX(input.Position.X)
		end
	end))
	maid:Give(UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			FromX(input.Position.X)
		end
	end))
	maid:Give(UIS.InputEnded:Connect(function(input)
		if Core.IsPointer(input) and dragging then
			SetDragging(false)
		end
	end))
	maid:Give(box.Focused:Connect(function()
		boxFocused = true
		state.Active = true
		Theme:Refresh(boxStroke, true)
		RefreshRow(row, stroke)
	end))
	maid:Give(box.FocusLost:Connect(function()
		boxFocused = false
		state.Active = dragging
		Theme:Refresh(boxStroke, true)
		RefreshRow(row, stroke)
		api:Set(box.Text:match("%-?[%d%.]+"))
	end))

	api:Set(o.CurrentValue or o.Default or min, true, true)
	box.Text = Display(api.Value)
	return api
end

function Elements:CreateDropdown(o)
	o = o or {}
	local multi = o.MultipleOptions or o.Multi or false
	local options = table.clone(o.Options or {})
	local row, title, stroke, state = Row(self, o, 40)
	title.Size = UDim2.new(0.5, -14, 0, 40)
	local api, maid = Element(self, row, title, o, { Open = false })
	local win = self.Window
	local selected, items = {}, {}

	local header = Hit(row, 40)
	local valueLabel = Core.Text({
		Text = "",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -34, 0, 0),
		Size = UDim2.new(0.5, -34, 0, 40),
		Theme = {
			TextColor3 = function(p)
				return if api.Open then p.Text else p.SubText
			end,
		},
		Parent = row,
	})
	local chevron = Core.Chevron(row, 10, function(p)
		return if api.Open then p.Accent else p.SubText
	end, 90, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0, 20),
	})

	local pop = Popup(self, row, api, maid)
	api.Popup = pop.Frame
	Core.Padding(pop.Frame, 8, 8, 8, 8)
	Core.List(pop.Frame, 6)

	local searchHeight = o.Search and 32 or 0
	local search
	if o.Search then
		local searchFocused = false
		local searchStroke
		search, searchStroke = SmallBox("TextBox", {
			Text = "",
			PlaceholderText = "Search...",
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 26),
			LayoutOrder = 1,
			ZIndex = 51,
			Parent = pop.Frame,
		})
		Core.Padding(search, 0, 10, 0, 10)
		Theme:Bind(searchStroke, {
			Color = function(p)
				return if searchFocused then p.Accent else p.Stroke
			end,
		})
		maid:Give(search.Focused:Connect(function()
			searchFocused = true
			Theme:Refresh(searchStroke, true)
		end))
		maid:Give(search.FocusLost:Connect(function()
			searchFocused = false
			Theme:Refresh(searchStroke, true)
		end))
	end

	local list = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 2,
		ScrollBarImageTransparency = 0.25,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		ZIndex = 51,
		Theme = { ScrollBarImageColor3 = "Accent" },
		Parent = pop.Frame,
	})
	Core.List(list, 3)

	function api:Get()
		if multi then
			local out = {}
			for _, name in options do
				if selected[name] then
					table.insert(out, name)
				end
			end
			return out
		end
		for _, name in options do
			if selected[name] then
				return name
			end
		end
		return nil
	end

	local function Layout()
		local count = 0
		for _, item in items do
			if item.Visible then
				count += 1
			end
		end
		local listHeight = if count > 0 then math.min(count * 31 - 3, 183) else 0
		list.Size = UDim2.new(1, 0, 0, listHeight)
		pop.Height = 16 + searchHeight + listHeight
		state.Active = api.Open
		RefreshRow(row, stroke)
		Theme:Refresh(valueLabel, true)
		for _, bar in chevron:GetChildren() do
			Theme:Refresh(bar, true)
		end
		pop:Update(api.Open)
		Animator:Tween(chevron, { Rotation = if api.Open then 270 else 90 }, "Fast")
	end

	local function Paint()
		for _, item in items do
			Theme:Refresh(item, true)
		end
		local value = api:Get()
		api.Value = value
		if multi then
			valueLabel.Text = if #value == 0 then "None" else table.concat(value, ", ")
		else
			valueLabel.Text = if value == nil then "None" else tostring(value)
		end
	end

	local function Build()
		for _, item in items do
			item:Destroy()
		end
		table.clear(items)
		for i, name in options do
			local itemHovered = false
			local item = New("TextButton", {
				Text = tostring(name),
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				AutoButtonColor = false,
				Size = UDim2.new(1, -4, 0, 28),
				LayoutOrder = i,
				ZIndex = 52,
				Theme = {
					BackgroundColor3 = function(p)
						if selected[name] then
							return p.Elevated
						elseif itemHovered then
							return p.SurfaceHover
						end
						return p.Surface
					end,
					TextColor3 = function(p)
						return if selected[name] then p.Accent else p.Text
					end,
				},
				Parent = list,
			})
			Core.Corner(item, 6)
			Core.Padding(item, 0, 10, 0, 10)
			item.MouseEnter:Connect(function()
				itemHovered = true
				Theme:Refresh(item, true)
			end)
			item.MouseLeave:Connect(function()
				itemHovered = false
				Theme:Refresh(item, true)
			end)
			item.MouseButton1Click:Connect(function()
				local picking = if multi then not selected[name] else true
				if not multi then
					api.Open = false -- a single pick closes the list right away, even if a warning is still pending
					Layout()
				end
				Guarded(api, o, { Action = if picking then "Select" else "Deselect", Value = name, Old = api:Get() }, function()
					if multi then
						selected[name] = picking or nil
					else
						table.clear(selected)
						selected[name] = true
					end
					Paint()
					Fire(o.Callback, api:Get())
				end)
			end)
			items[name] = item
		end
	end

	local function Filter()
		local query = search and search.Text:lower() or ""
		for name, item in items do
			item.Visible = query == "" or tostring(name):lower():find(query, 1, true) ~= nil
		end
		Layout()
	end

	function api:Set(value, silent)
		table.clear(selected)
		if type(value) == "table" then
			for _, name in value do
				if table.find(options, name) then
					selected[name] = true
					if not multi then
						break
					end
				end
			end
		elseif value ~= nil and table.find(options, value) then
			selected[value] = true
		end
		Paint()
		if not silent then
			Fire(o.Callback, self:Get())
		end
	end

	function api:Refresh(newOptions, keepSelection)
		local previous = self:Get()
		options = table.clone(newOptions or {})
		Build()
		self:Set(if keepSelection then previous else nil, true)
		Filter()
	end

	function api:SetOpen(stateOpen)
		stateOpen = stateOpen == true
		if stateOpen and self.Locked then
			return
		end
		if stateOpen then
			win:_ClosePopups(self)
		end
		self.Open = stateOpen
		Layout()
	end

	if search then
		maid:Give(search:GetPropertyChangedSignal("Text"):Connect(Filter))
	end
	maid:Give(header.MouseButton1Click:Connect(function()
		api:SetOpen(not api.Open)
	end))
	Interact(maid, header, row, stroke, state)

	Build()
	api:Set(o.CurrentOption or o.Default, true)
	Filter()
	return api
end

local function ToHSV(c)
	local r, g, b = c.R, c.G, c.B
	local max, min = math.max(r, g, b), math.min(r, g, b)
	local delta = max - min
	local h = 0
	if delta > 0 then
		if max == r then
			h = ((g - b) / delta) % 6
		elseif max == g then
			h = (b - r) / delta + 2
		else
			h = (r - g) / delta + 4
		end
		h /= 6
	end
	return h, if max == 0 then 0 else delta / max, max
end

local function FromHSV(h, s, v)
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
	local m = i % 6
	local r, g, b
	if m == 0 then
		r, g, b = v, t, p
	elseif m == 1 then
		r, g, b = q, v, p
	elseif m == 2 then
		r, g, b = p, v, t
	elseif m == 3 then
		r, g, b = p, q, v
	elseif m == 4 then
		r, g, b = t, p, v
	else
		r, g, b = v, p, q
	end
	return Color3.fromRGB(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local function ToHex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function ParseColor(value)
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "string" then
		local hex = value:match("^%s*#?(%x+)%s*$")
		if hex and #hex == 3 then
			hex = hex:gsub(".", "%0%0")
		end
		if hex and #hex == 6 then
			return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
		end
	end
	return nil
end

function Elements:CreateColorPicker(o)
	o = o or {}
	local row, title, stroke, state = Row(self, o, 40)
	title.Size = UDim2.new(1, -138, 1, 0)
	local api, maid = Element(self, row, title, o, { Open = false })
	local win = self.Window

	local start = ParseColor(o.CurrentValue or o.Default) or Color3.fromRGB(255, 255, 255)
	local h, s, v = ToHSV(start)
	api.Value = start

	local header = Hit(row, 40)
	local hexPreview = Core.Text({
		Text = ToHex(start),
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -60, 0.5, 0),
		Size = UDim2.fromOffset(66, 20),
		Theme = { TextColor3 = "SubText" },
		Parent = row,
	})
	local swatch = New("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		BackgroundColor3 = start,
		Parent = row,
	})
	Core.Corner(swatch, 6)
	Core.Stroke(swatch)

	local pop = Popup(self, row, api, maid)
	api.Popup = pop.Frame
	pop.Height = 180

	-- saturation / value square: hue colour, white fading right, black fading down
	local sv = New("TextButton", {
		Name = "SV",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -48, 0, 122),
		BackgroundColor3 = FromHSV(h, 1, 1),
		ZIndex = 51,
		Parent = pop.Frame,
	})
	Core.Corner(sv, 6)
	local white = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), ZIndex = 52, Parent = sv })
	Core.Corner(white, 6)
	New("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0), ZIndex = 53, Parent = sv })
	Core.Corner(black, 6)
	New("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = black })
	local svCursor = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 55,
		Parent = sv,
	})
	Core.Corner(svCursor, 6)
	New("UIStroke", { Thickness = 2, Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = svCursor })
	local svInner = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		BackgroundTransparency = 1,
		ZIndex = 56,
		Parent = svCursor,
	})
	Core.Corner(svInner, 4)
	New("UIStroke", { Thickness = 1, Color = Color3.fromRGB(16, 16, 20), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = svInner })

	local hue = New("TextButton", {
		Name = "Hue",
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.new(1, -30, 0, 10),
		Size = UDim2.fromOffset(20, 122),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ZIndex = 51,
		Parent = pop.Frame,
	})
	Core.Corner(hue, 6)
	local function Key(t, r, g, b)
		return ColorSequenceKeypoint.new(t, Color3.fromRGB(r, g, b))
	end
	New("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			Key(0, 255, 0, 0), Key(1 / 6, 255, 255, 0), Key(2 / 6, 0, 255, 0), Key(3 / 6, 0, 255, 255),
			Key(4 / 6, 0, 0, 255), Key(5 / 6, 255, 0, 255), Key(1, 255, 0, 0),
		}),
		Parent = hue,
	})
	local hueCursor = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 6, 0, 5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.75,
		ZIndex = 55,
		Parent = hue,
	})
	Core.Corner(hueCursor, 3)
	New("UIStroke", { Thickness = 2, Color = Color3.fromRGB(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = hueCursor })

	local hexFocused = false
	local hexBox, hexStroke = SmallBox("TextBox", {
		Text = "",
		PlaceholderText = "#RRGGBB",
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(10, 142),
		Size = UDim2.new(1, -20, 0, 28),
		ZIndex = 51,
		Parent = pop.Frame,
	})
	Core.Padding(hexBox, 0, 10, 0, 10)
	Theme:Bind(hexStroke, {
		Color = function(p)
			return if hexFocused then p.Accent else p.Stroke
		end,
	})
	maid:Give(hexBox.Focused:Connect(function()
		hexFocused = true
		Theme:Refresh(hexStroke, true)
	end))

	local function Paint()
		local color = FromHSV(h, s, v)
		local hex = ToHex(color)
		api.Value = color
		swatch.BackgroundColor3 = color
		hexPreview.Text = hex
		sv.BackgroundColor3 = FromHSV(h, 1, 1)
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(0.5, h)
		hexBox.Text = hex
	end

	function api:Get()
		return self.Value
	end
	function api:GetHex()
		return ToHex(self.Value)
	end
	-- config files are JSON, so a colour is stored as hex
	api.Export = api.GetHex

	function api:Set(value, silent)
		local color = ParseColor(value)
		if not color then
			hexBox.Text = ToHex(self.Value)
			return
		end
		local nh, ns, nv = ToHSV(color)
		-- a grey or black pick has no meaningful hue/saturation: keep what the user had
		if ns > 0 and nv > 0 then
			h = nh
		end
		if nv > 0 then
			s = ns
		end
		v = nv
		Paint()
		if not silent then
			Fire(o.Callback, self.Value)
		end
	end

	local function Drag(frame, apply)
		local dragging = false
		local function Move(pos)
			local size, abs = frame.AbsoluteSize, frame.AbsolutePosition
			apply(math.clamp((pos.X - abs.X) / math.max(size.X, 1), 0, 1), math.clamp((pos.Y - abs.Y) / math.max(size.Y, 1), 0, 1))
			Paint()
			Fire(o.Callback, api.Value)
		end
		maid:Give(frame.InputBegan:Connect(function(input)
			if Core.IsPointer(input) then
				dragging = true
				Move(input.Position)
			end
		end))
		maid:Give(UIS.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				Move(input.Position)
			end
		end))
		maid:Give(UIS.InputEnded:Connect(function(input)
			if Core.IsPointer(input) then
				dragging = false
			end
		end))
	end
	Drag(sv, function(x, y)
		s, v = x, 1 - y
	end)
	Drag(hue, function(_, y)
		h = math.min(y, 0.9999)
	end)

	maid:Give(hexBox.FocusLost:Connect(function()
		hexFocused = false
		Theme:Refresh(hexStroke, true)
		api:Set(hexBox.Text)
	end))

	function api:SetOpen(stateOpen)
		stateOpen = stateOpen == true
		if stateOpen and self.Locked then
			return
		end
		if stateOpen then
			win:_ClosePopups(self)
		end
		self.Open = stateOpen
		state.Active = stateOpen
		RefreshRow(row, stroke)
		pop:Update(stateOpen)
	end
	maid:Give(header.MouseButton1Click:Connect(function()
		api:SetOpen(not api.Open)
	end))
	Interact(maid, header, row, stroke, state)

	Paint()
	return api
end

function Elements:CreateKeybind(o)
	o = o or {}
	local row, title, stroke, state = Row(self, o, 40)
	title.Size = UDim2.new(1, -124, 1, 0)
	local api, maid = Element(self, row, title, o, { Listening = false, Value = "None" })

	local chipHovered = false
	local button, buttonStroke = SmallBox("TextButton", {
		Text = "None",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Theme = {
			BackgroundColor3 = function(p)
				if api.Listening then
					return p.Elevated
				end
				return if chipHovered then p.SurfaceHover else p.Muted
			end,
			TextColor3 = function(p)
				return if api.Listening then p.Accent else p.Text
			end,
		},
		Parent = row,
	})
	Core.Padding(button, 0, 10, 0, 10)
	Theme:Bind(buttonStroke, {
		Color = function(p)
			if api.Listening then
				return p.Accent
			end
			return if chipHovered then p.StrokeHover else p.Stroke
		end,
	})

	local function RefreshChip()
		state.Active = api.Listening
		RefreshRow(row, stroke)
		Theme:Refresh(button, true)
		Theme:Refresh(buttonStroke, true)
	end

	function api:Set(key, silent)
		self.Key = Core.ToKey(key)
		self.Value = if self.Key then self.Key.Name else "None"
		button.Text = self.Value
		if not silent then
			Fire(o.ChangedCallback, self.Key)
		end
	end
	function api:Get()
		return self.Value
	end

	maid:Give(row.MouseEnter:Connect(function()
		state.Hovered = true
		RefreshRow(row, stroke)
	end))
	maid:Give(row.MouseLeave:Connect(function()
		state.Hovered = false
		RefreshRow(row, stroke)
	end))
	maid:Give(button.MouseEnter:Connect(function()
		chipHovered = true
		RefreshChip()
	end))
	maid:Give(button.MouseLeave:Connect(function()
		chipHovered = false
		RefreshChip()
	end))
	maid:Give(button.MouseButton1Click:Connect(function()
		api.Listening = true
		button.Text = "..."
		RefreshChip()
	end))
	maid:Give(UIS.InputBegan:Connect(function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if api.Listening then
			api.Listening = false
			RefreshChip()
			if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
				api:Set(nil)
			else
				api:Set(input.KeyCode)
			end
		elseif not processed and not api.Locked and api.Key and input.KeyCode == api.Key then
			Fire(o.Callback, api.Key)
		end
	end))

	api:Set(o.CurrentKeybind or o.Default, true)
	return api
end

function Elements:CreateInput(o)
	o = o or {}
	local row, title, stroke, state = Row(self, o, 40)
	title.Size = UDim2.new(0.44, -14, 1, 0)
	local api, maid = Element(self, row, title, o, { Value = tostring(o.CurrentValue or o.Default or "") })

	local boxFocused, boxHovered = false, false
	local box, boxStroke = SmallBox("TextBox", {
		Text = api.Value,
		PlaceholderText = o.PlaceholderText or "Type here...",
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0.56, -12, 0, 26),
		Parent = row,
	})
	Core.Padding(box, 0, 10, 0, 10)
	Theme:Bind(boxStroke, {
		Color = function(p)
			if boxFocused then
				return p.Accent
			end
			return if boxHovered then p.StrokeHover else p.Stroke
		end,
	})

	maid:Give(row.MouseEnter:Connect(function()
		state.Hovered = true
		RefreshRow(row, stroke)
	end))
	maid:Give(row.MouseLeave:Connect(function()
		state.Hovered = false
		RefreshRow(row, stroke)
	end))
	maid:Give(box.MouseEnter:Connect(function()
		boxHovered = true
		Theme:Refresh(boxStroke, true)
	end))
	maid:Give(box.MouseLeave:Connect(function()
		boxHovered = false
		Theme:Refresh(boxStroke, true)
	end))
	maid:Give(box.Focused:Connect(function()
		boxFocused = true
		state.Active = true
		Theme:Refresh(boxStroke, true)
		RefreshRow(row, stroke)
	end))
	maid:Give(box.FocusLost:Connect(function(enterPressed)
		boxFocused = false
		state.Active = false
		Theme:Refresh(boxStroke, true)
		RefreshRow(row, stroke)
		api.Value = box.Text
		Fire(o.Callback, api.Value, enterPressed)
		if o.RemoveTextAfterFocusLost then
			box.Text = ""
		end
	end))

	function api:Set(text, silent)
		self.Value = tostring(text or "")
		box.Text = self.Value
		if not silent then
			Fire(o.Callback, self.Value, false)
		end
	end
	function api:Get()
		return self.Value
	end
	return api
end

function Elements:CreateLabel(o)
	if type(o) ~= "table" then
		o = { Text = tostring(o or "") }
	end
	local row, title = Row(self, { Name = o.Text or o.Name or "" }, 34)
	title.Font = Enum.Font.Gotham
	title.TextSize = 13
	title.TextTruncate = Enum.TextTruncate.None
	title.TextWrapped = true
	title.Position = UDim2.fromOffset(12, 0)
	title.Size = UDim2.new(1, -24, 0, 0)
	title.AutomaticSize = Enum.AutomaticSize.Y
	row.Size = UDim2.new(1, 0, 0, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	Core.Padding(title, 9, 0, 9, 0)
	local api = Element(self, row, title, o)
	function api:Set(text)
		title.Text = tostring(text)
	end
	return api
end

function Elements:CreateParagraph(o)
	o = o or {}
	local row = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = Core.NextOrder(),
		Theme = { BackgroundColor3 = "Surface" },
		Parent = self.Container,
	})
	Core.Corner(row, 8)
	Core.Stroke(row)
	local inner = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	})
	Core.Padding(inner, 11, 13, 11, 13)
	Core.List(inner, 5)
	local title = Core.Text({
		Text = o.Title or "",
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = inner,
	})
	local body = Core.Text({
		Text = o.Content or "",
		TextSize = 12,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
		Theme = { TextColor3 = "SubText" },
		Parent = inner,
	})
	local api = Element(self, row, title, o)
	function api:Set(data)
		if type(data) == "string" then
			body.Text = data
			return
		end
		if data.Title then
			title.Text = data.Title
		end
		if data.Content then
			body.Text = data.Content
		end
	end
	return api
end

function Elements:CreateDivider()
	local row = New("Frame", {
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		LayoutOrder = Core.NextOrder(),
		Parent = self.Container,
	})
	New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		Theme = { BackgroundColor3 = "Stroke" },
		Parent = row,
	})
	return (Element(self, row, nil, {}))
end

return Elements
