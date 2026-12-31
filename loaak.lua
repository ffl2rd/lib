-- I used not my lib, original author - @DashUNUK sorry if u don't wanted to you lib being used!
local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local LocalPlayer      = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or shared or _G
pcall(function()
	local prev = ENV.__FFL2RD_UI
	if type(prev) == "table" and type(prev.Unload) == "function" then
		prev:Unload()
	end
end)

local Library = {
	Version  = "1.3",
	Flags    = {},
	Options  = {},
	Unloaded = false,
}

local unloaded         = false
local connections      = {}
local threads          = {}
local unloadCallbacks  = {}
local Window           = nil
local windowVisibleFn, windowToggleFn = nil, nil

local function track(conn)
	connections[#connections + 1] = conn
	return conn
end

local C = {
	bg         = Color3.fromRGB(10, 10, 10),
	sidebar    = Color3.fromRGB(14, 14, 14),
	bgSoft     = Color3.fromRGB(22, 22, 22),
	step       = Color3.fromRGB(30, 30, 30),
	track      = Color3.fromRGB(38, 38, 38),
	accent     = Color3.fromRGB(236, 236, 236),
	accentText = Color3.fromRGB(12, 12, 12),
	text       = Color3.fromRGB(232, 232, 232),
	textMuted  = Color3.fromRGB(142, 142, 142),
	textFaint  = Color3.fromRGB(98, 98, 98),
	line       = Color3.fromRGB(255, 255, 255),
	shadow     = Color3.fromRGB(0, 0, 0),
}

local R_SHELL  = UDim.new(0, 4)
local R_ROW    = UDim.new(0, 3)
local R_MICRO  = UDim.new(0, 2)
local HAIR     = 0.92
local SHADOW_T = 0.42

local EASE    = Enum.EasingStyle.Quad
local DIR     = Enum.EasingDirection.Out
local T_FAST  = 0.12
local T_STATE = 0.18
local T_FADE  = 0.22

local function tween(o, props, d)
	return TweenService:Create(o, TweenInfo.new(d or T_FAST, EASE, DIR), props)
end

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r or R_ROW
	c.Parent = inst
	return c
end

local function hairline(inst)
	local s = Instance.new("UIStroke")
	s.Color = C.line
	s.Thickness = 1
	s.Transparency = HAIR
	s.Parent = inst
	return s
end

local function inkOn(color)
	local l = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	return l > 0.55 and C.accentText or C.text
end

local function rgbText(color)
	return string.format("%d, %d, %d",
		math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
end

local FOLDER_NAME  = "ffl2rd_lol"
local WINDOW_TITLE = "maded by ffl2rd | opsrc"
local ICON_TEXT    = "FFL"

local function resolveParentGui()
	local ok, hui = pcall(function()
		if type(gethui) == "function" then return gethui() end
		return nil
	end)
	if ok and hui then return hui end
	local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok2 and cg then return cg end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local parentGui = resolveParentGui()

local function purgeOld(parent)
	pcall(function()
		local f = parent and parent:FindFirstChild(FOLDER_NAME)
		if f then f:Destroy() end
	end)
end
purgeOld(parentGui)
purgeOld(LocalPlayer:FindFirstChildOfClass("PlayerGui"))

local DashFolder = Instance.new("Folder")
DashFolder.Name = FOLDER_NAME
local okParent = pcall(function() DashFolder.Parent = parentGui end)
if not okParent then
	DashFolder.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Byffl2rd"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = DashFolder

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "Byffl2rd_Notif"
NotifGui.ResetOnSpawn = false
NotifGui.IgnoreGuiInset = true
NotifGui.DisplayOrder = 1000
NotifGui.Parent = DashFolder

local IconGui = Instance.new("ScreenGui")
IconGui.Name = "Byffl2rd_Icon"
IconGui.ResetOnSpawn = false
IconGui.IgnoreGuiInset = true
IconGui.DisplayOrder = 998
IconGui.Parent = DashFolder

local NotifHolder = Instance.new("Frame")
NotifHolder.Size = UDim2.new(0, 280, 1, -20)
NotifHolder.Position = UDim2.new(1, -12, 1, -12)
NotifHolder.AnchorPoint = Vector2.new(1, 1)
NotifHolder.BackgroundTransparency = 1
NotifHolder.Parent = NotifGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Padding = UDim.new(0, 8)
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Parent = NotifHolder

local notifOrder = 0

local function notify(title, text, duration)
	if unloaded then return end
	duration = duration or 3
	notifOrder = notifOrder + 1

	local active = {}
	for _, ch in ipairs(NotifHolder:GetChildren()) do
		if ch:IsA("Frame") then table.insert(active, ch) end
	end
	if #active >= 5 then
		table.sort(active, function(a, b) return a.LayoutOrder > b.LayoutOrder end)
		active[1]:Destroy()
	end

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 0, 56)
	frame.BackgroundColor3 = C.bgSoft
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.LayoutOrder = -notifOrder
	frame.Parent = NotifHolder
	corner(frame, R_SHELL)

	local mark = Instance.new("Frame")
	mark.AnchorPoint = Vector2.new(0, 0.5)
	mark.Position = UDim2.new(0, 0, 0.5, 0)
	mark.Size = UDim2.new(0, 2, 0, 32)
	mark.BackgroundColor3 = C.accent
	mark.BackgroundTransparency = 1
	mark.BorderSizePixel = 0
	mark.Parent = frame

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -26, 0, 16)
	titleLbl.Position = UDim2.new(0, 14, 0, 8)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 12
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTransparency = 1
	titleLbl.Parent = frame

	local textLbl = Instance.new("TextLabel")
	textLbl.Size = UDim2.new(1, -26, 0, 22)
	textLbl.Position = UDim2.new(0, 14, 0, 26)
	textLbl.BackgroundTransparency = 1
	textLbl.Text = text
	textLbl.TextColor3 = C.textMuted
	textLbl.Font = Enum.Font.Gotham
	textLbl.TextSize = 11
	textLbl.TextWrapped = true
	textLbl.TextXAlignment = Enum.TextXAlignment.Left
	textLbl.TextYAlignment = Enum.TextYAlignment.Top
	textLbl.TextTransparency = 1
	textLbl.Parent = frame

	local progBg = Instance.new("Frame")
	progBg.Size = UDim2.new(1, -8, 0, 2)
	progBg.Position = UDim2.new(0, 4, 1, -6)
	progBg.BackgroundColor3 = C.line
	progBg.BackgroundTransparency = 1
	progBg.BorderSizePixel = 0
	progBg.Parent = frame
	corner(progBg, UDim.new(0, 1))

	local progFill = Instance.new("Frame")
	progFill.Size = UDim2.new(1, 0, 1, 0)
	progFill.BackgroundColor3 = C.line
	progFill.BackgroundTransparency = 1
	progFill.BorderSizePixel = 0
	progFill.Parent = progBg
	corner(progFill, UDim.new(0, 1))

	tween(frame,    { BackgroundTransparency = 0 }, T_FADE):Play()
	tween(mark,     { BackgroundTransparency = 0.35 }, T_FADE):Play()
	tween(titleLbl, { TextTransparency = 0 }, T_FADE):Play()
	tween(textLbl,  { TextTransparency = 0 }, T_FADE):Play()
	tween(progBg,   { BackgroundTransparency = 0.9 }, T_FADE):Play()
	tween(progFill, { BackgroundTransparency = 0.55 }, T_FADE):Play()
	TweenService:Create(progFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 1, 0),
	}):Play()

	task.delay(duration, function()
		if not frame.Parent then return end
		tween(frame,    { BackgroundTransparency = 1 }, T_FADE):Play()
		tween(mark,     { BackgroundTransparency = 1 }, T_FADE):Play()
		tween(titleLbl, { TextTransparency = 1 }, T_FADE):Play()
		tween(textLbl,  { TextTransparency = 1 }, T_FADE):Play()
		tween(progBg,   { BackgroundTransparency = 1 }, T_FADE):Play()
		tween(progFill, { BackgroundTransparency = 1 }, T_FADE):Play()
		task.wait(T_FADE + 0.05)
		if frame.Parent then frame:Destroy() end
	end)
end

function Library:Notify(a, b, c)
	if type(a) == "table" then
		notify(tostring(a.Title or "Notification"), tostring(a.Text or a.Message or ""), a.Duration or 3)
	else
		notify(tostring(a or "Notification"), tostring(b or ""), c or 3)
	end
end

local function createSubHeader(parent, text)
	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, -12, 0, 24)
	h.BackgroundTransparency = 1
	h.Text = text
	h.TextColor3 = C.textFaint
	h.Font = Enum.Font.Gotham
	h.TextSize = 11
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.TextYAlignment = Enum.TextYAlignment.Bottom
	h.Parent = parent

	local obj = { Frame = h }
	function obj:SetText(t) h.Text = tostring(t) end
	return obj
end

local function createLabel(parent, title, initialValue, opts)
	opts = opts or {}
	local height  = opts.Height or 48
	local wrapped = opts.Wrapped or false
	local flag    = opts.Flag

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -12, 0, height)
	frame.BackgroundColor3 = C.bgSoft
	frame.BorderSizePixel = 0
	frame.Parent = parent
	corner(frame, R_ROW)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -24, 0, 12)
	titleLbl.Position = UDim2.new(0, 12, 0, 7)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.textFaint
	titleLbl.Font = Enum.Font.Gotham
	titleLbl.TextSize = 11
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = frame

	local valueLbl = Instance.new("TextLabel")
	valueLbl.Size = UDim2.new(1, -24, 1, -28)
	valueLbl.Position = UDim2.new(0, 12, 0, 22)
	valueLbl.BackgroundTransparency = 1
	valueLbl.Text = initialValue or "-"
	valueLbl.TextColor3 = C.text
	valueLbl.Font = Enum.Font.GothamMedium
	valueLbl.TextSize = 13
	valueLbl.TextWrapped = wrapped
	valueLbl.TextXAlignment = Enum.TextXAlignment.Left
	valueLbl.TextYAlignment = wrapped and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
	valueLbl.Parent = frame

	local obj = { Frame = frame }
	function obj:Set(v)
		valueLbl.Text = tostring(v)
		if flag then Library.Flags[flag] = valueLbl.Text end
	end
	function obj:Get() return valueLbl.Text end
	function obj:SetTitle(t) titleLbl.Text = tostring(t) end
	if flag then
		Library.Options[flag] = obj
		Library.Flags[flag] = valueLbl.Text
	end
	return obj
end

local function createToggle(parent, text, initial, callback, flag)
	initial = initial and true or false

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -12, 0, 36)
	row.BackgroundColor3 = C.bgSoft
	row.BorderSizePixel = 0
	row.Parent = parent
	corner(row, R_ROW)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -72, 1, 0)
	label.Position = UDim2.new(0, 12, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = C.text
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local switch = Instance.new("Frame")
	switch.Size = UDim2.new(0, 40, 0, 20)
	switch.Position = UDim2.new(1, -52, 0.5, -10)
	switch.BackgroundColor3 = initial and C.accent or C.track
	switch.BorderSizePixel = 0
	switch.Parent = row
	corner(switch, R_ROW)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = initial and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
	knob.BackgroundColor3 = initial and C.accentText or C.textMuted
	knob.BorderSizePixel = 0
	knob.Parent = switch
	corner(knob, R_MICRO)

	local state = initial
	local function setState(v, silent)
		v = v and true or false
		if state == v then return end
		state = v
		tween(knob, {
			Position = v and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
			BackgroundColor3 = v and C.accentText or C.textMuted,
		}, T_STATE):Play()
		tween(switch, { BackgroundColor3 = v and C.accent or C.track }, T_STATE):Play()
		if flag then Library.Flags[flag] = v end
		if not silent and callback then
			local ok, err = pcall(callback, v)
			if not ok then warn("[FFL2RD UI] toggle: " .. tostring(err)) end
		end
	end

	local click = Instance.new("TextButton")
	click.Size = UDim2.new(1, 0, 1, 0)
	click.BackgroundTransparency = 1
	click.AutoButtonColor = false
	click.Text = ""
	click.Parent = row
	track(click.MouseEnter:Connect(function() tween(row, { BackgroundColor3 = C.step }):Play() end))
	track(click.MouseLeave:Connect(function() tween(row, { BackgroundColor3 = C.bgSoft }):Play() end))
	track(click.MouseButton1Click:Connect(function() setState(not state) end))

	local obj = { Frame = row, Row = row }
	function obj:Set(v, silent) setState(v, silent) end
	function obj:Get() return state end
	function obj:Toggle() setState(not state) end
	if flag then
		Library.Options[flag] = obj
		Library.Flags[flag] = state
	end
	return obj
end

local function createButton(parent, text, callback, color, flag)
	local base  = color or C.step
	local hover = base:Lerp(C.line, 0.10)
	local press = base:Lerp(C.line, 0.18)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 32)
	btn.BackgroundColor3 = base
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = text
	btn.TextColor3 = color and inkOn(color) or C.text
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 13
	btn.Parent = parent
	corner(btn, R_ROW)

	track(btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = hover }):Play() end))
	track(btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = base }):Play() end))
	track(btn.MouseButton1Down:Connect(function() tween(btn, { BackgroundColor3 = press }):Play() end))
	track(btn.MouseButton1Up:Connect(function() tween(btn, { BackgroundColor3 = hover }):Play() end))

	local function fire()
		if callback then
			local ok, err = pcall(callback)
			if not ok then warn("[FFL2RD UI] button: " .. tostring(err)) end
		end
	end
	track(btn.MouseButton1Click:Connect(fire))

	local obj = { Frame = btn }
	function obj:Fire() fire() end
	function obj:SetText(t) btn.Text = tostring(t) end
	if flag then Library.Options[flag] = obj end
	return obj
end

local function createSlider(parent, text, minV, maxV, defaultV, callback, opts)
	opts = opts or {}
	local decimals = math.max(0, math.floor(opts.Decimals or 0))
	local suffix   = opts.Suffix or ""
	local step     = opts.Step
	local flag     = opts.Flag
	local fmt      = "%." .. decimals .. "f"
	local span     = math.max(maxV - minV, 1e-6)
	defaultV       = math.clamp(defaultV, minV, maxV)

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -12, 0, 48)
	container.BackgroundColor3 = C.bgSoft
	container.BorderSizePixel = 0
	container.Parent = parent
	corner(container, R_ROW)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -84, 0, 16)
	label.Position = UDim2.new(0, 12, 0, 6)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = C.text
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = container

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0, 64, 0, 16)
	valueLabel.Position = UDim2.new(1, -76, 0, 6)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = string.format(fmt, defaultV) .. suffix
	valueLabel.TextColor3 = C.text
	valueLabel.Font = Enum.Font.Code
	valueLabel.TextSize = 13
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Parent = container

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -24, 0, 4)
	bar.Position = UDim2.new(0, 12, 0, 32)
	bar.BackgroundColor3 = C.track
	bar.BorderSizePixel = 0
	bar.Parent = container
	corner(bar, R_MICRO)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((defaultV - minV) / span, 0, 1, 0)
	fill.BackgroundColor3 = C.accent
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, R_MICRO)

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, -24, 0, 16)
	hit.Position = UDim2.new(0, 12, 0, 26)
	hit.BackgroundTransparency = 1
	hit.AutoButtonColor = false
	hit.Text = ""
	hit.ZIndex = 2
	hit.Parent = container

	local sliderDragging = false
	local currentV = defaultV

	local function setValue(v, silent)
		v = math.clamp(v, minV, maxV)
		if step and step > 0 then
			v = math.clamp(math.round(v / step) * step, minV, maxV)
		end
		currentV = v
		fill.Size = UDim2.new((v - minV) / span, 0, 1, 0)
		valueLabel.Text = string.format(fmt, v) .. suffix
		if flag then Library.Flags[flag] = v end
		if not silent and callback then
			local ok, err = pcall(callback, v)
			if not ok then warn("[FFL2RD UI] slider: " .. tostring(err)) end
		end
	end

	local function updateFromInput(input)
		local barAbs = bar.AbsolutePosition.X
		local barW = math.max(bar.AbsoluteSize.X, 1)
		local pct = math.clamp((input.Position.X - barAbs) / barW, 0, 1)
		setValue(minV + (maxV - minV) * pct)
	end

	track(hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = true
			tween(bar, { BackgroundColor3 = C.step }):Play()
			updateFromInput(input)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			if sliderDragging then tween(bar, { BackgroundColor3 = C.track }):Play() end
			sliderDragging = false
		end
	end))

	local obj = { Frame = container }
	function obj:Set(v, silent) setValue(v, silent) end
	function obj:Get() return currentV end
	if flag then
		Library.Options[flag] = obj
		Library.Flags[flag] = currentV
	end
	return obj
end

local function createColorPicker(parent, title, initialColor, callback, flag)
	local defaultColor = initialColor

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -12, 0, 128)
	container.BackgroundColor3 = C.bgSoft
	container.BorderSizePixel = 0
	container.Parent = parent
	corner(container, R_ROW)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -72, 0, 16)
	titleLbl.Position = UDim2.new(0, 12, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = container

	local swatch = Instance.new("Frame")
	swatch.Size = UDim2.new(0, 40, 0, 16)
	swatch.Position = UDim2.new(1, -52, 0, 6)
	swatch.BackgroundColor3 = initialColor
	swatch.BorderSizePixel = 0
	swatch.Parent = container
	corner(swatch, R_MICRO)

	local rgbLbl = Instance.new("TextLabel")
	rgbLbl.Size = UDim2.new(1, -24, 0, 12)
	rgbLbl.Position = UDim2.new(0, 12, 0, 26)
	rgbLbl.BackgroundTransparency = 1
	rgbLbl.Text = rgbText(initialColor)
	rgbLbl.TextColor3 = C.textFaint
	rgbLbl.Font = Enum.Font.Code
	rgbLbl.TextSize = 11
	rgbLbl.TextXAlignment = Enum.TextXAlignment.Left
	rgbLbl.Parent = container

	local h, s, v = initialColor:ToHSV()

	local function makeBar(yPos, gradientSeq)
		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1, -24, 0, 12)
		bar.Position = UDim2.new(0, 12, 0, yPos)
		bar.BackgroundColor3 = Color3.new(1, 1, 1)
		bar.BorderSizePixel = 0
		bar.Parent = container
		corner(bar, R_MICRO)
		local grad = Instance.new("UIGradient")
		grad.Color = gradientSeq
		grad.Parent = bar
		local handle = Instance.new("Frame")
		handle.Size = UDim2.new(0, 4, 1, 4)
		handle.AnchorPoint = Vector2.new(0.5, 0.5)
		handle.Position = UDim2.new(0.5, 0, 0.5, 0)
		handle.BackgroundColor3 = C.line
		handle.BorderSizePixel = 0
		handle.Parent = bar
		corner(handle, UDim.new(0, 1))
		return bar, grad, handle
	end

	local function rainbowSeq()
		local keys = {}
		for i = 0, 6 do
			local pos = i / 6
			table.insert(keys, ColorSequenceKeypoint.new(pos, Color3.fromHSV(pos, 1, 1)))
		end
		return ColorSequence.new(keys)
	end

	local hueBar, hueGrad, hueHandle = makeBar(44, rainbowSeq())
	local satBar, satGrad, satHandle = makeBar(60, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(h, 0, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(h, 1, 1)),
	}))
	local valBar, valGrad, valHandle = makeBar(76, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(h, s, 1)),
	}))

	local resetBtn = Instance.new("TextButton")
	resetBtn.Size = UDim2.new(1, -24, 0, 24)
	resetBtn.Position = UDim2.new(0, 12, 0, 96)
	resetBtn.BackgroundColor3 = C.step
	resetBtn.BorderSizePixel = 0
	resetBtn.AutoButtonColor = false
	resetBtn.Text = "Reset to default (" .. rgbText(defaultColor) .. ")"
	resetBtn.TextColor3 = C.textMuted
	resetBtn.Font = Enum.Font.Gotham
	resetBtn.TextSize = 11
	resetBtn.Parent = container
	corner(resetBtn, R_ROW)

	track(resetBtn.MouseEnter:Connect(function()
		tween(resetBtn, { BackgroundColor3 = C.track, TextColor3 = C.text }):Play()
	end))
	track(resetBtn.MouseLeave:Connect(function()
		tween(resetBtn, { BackgroundColor3 = C.step, TextColor3 = C.textMuted }):Play()
	end))

	local pickerDragging = false

	local function updateAll(fromCallback)
		local color = Color3.fromHSV(h, s, v)
		swatch.BackgroundColor3 = color
		rgbLbl.Text = rgbText(color)
		satGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(h, 0, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(h, 1, 1)),
		})
		valGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(h, s, 1)),
		})
		hueHandle.Position = UDim2.new(h, 0, 0.5, 0)
		satHandle.Position = UDim2.new(s, 0, 0.5, 0)
		valHandle.Position = UDim2.new(v, 0, 0.5, 0)
		if flag then Library.Flags[flag] = color end
		if fromCallback and callback then
			local ok, err = pcall(callback, color)
			if not ok then warn("[FFL2RD UI] picker: " .. tostring(err)) end
		end
	end

	local function hookBar(bar, handle, applyFn)
		local dragging = false
		local function update(input)
			local barAbs = bar.AbsolutePosition.X
			local barW = math.max(bar.AbsoluteSize.X, 1)
			local pct = math.clamp((input.Position.X - barAbs) / barW, 0, 1)
			applyFn(pct)
		end
		local function onInput(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				pickerDragging = true
				update(input)
			end
		end
		track(bar.InputBegan:Connect(onInput))
		track(handle.InputBegan:Connect(onInput))
		track(UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				update(input)
			end
		end))
		track(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
				pickerDragging = false
			end
		end))
	end

	hookBar(hueBar, hueHandle, function(pct) h = pct; updateAll(true) end)
	hookBar(satBar, satHandle, function(pct) s = pct; updateAll(true) end)
	hookBar(valBar, valHandle, function(pct) v = pct; updateAll(true) end)

	track(resetBtn.MouseButton1Click:Connect(function()
		h, s, v = defaultColor:ToHSV()
		updateAll(true)
	end))

	updateAll(false)

	local obj = { Frame = container }
	function obj:Set(color, silent)
		if pickerDragging then return end
		h, s, v = color:ToHSV()
		updateAll(not silent)
	end
	function obj:Get() return Color3.fromHSV(h, s, v) end
	function obj:Reset()
		h, s, v = defaultColor:ToHSV()
		updateAll(true)
	end
	if flag then Library.Options[flag] = obj end
	return obj
end

local function createChoice(parent, title, options, defaultIndex, callback, flag)
	options = options or {}
	if #options == 0 then options = { "None" } end
	for i = 1, #options do options[i] = tostring(options[i]) end
	local count = #options
	local last = math.max(count - 1, 1)
	local idx = math.clamp(math.floor((defaultIndex or 1) + 0.5), 1, count)
	local sliding = false

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -12, 0, 80)
	container.BackgroundColor3 = C.bgSoft
	container.BorderSizePixel = 0
	container.Parent = parent
	corner(container, R_ROW)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -148, 0, 16)
	titleLbl.Position = UDim2.new(0, 12, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = C.text
	titleLbl.Font = Enum.Font.GothamMedium
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = container

	local valueLbl = Instance.new("TextLabel")
	valueLbl.AnchorPoint = Vector2.new(1, 0)
	valueLbl.Position = UDim2.new(1, -12, 0, 6)
	valueLbl.Size = UDim2.new(0, 120, 0, 16)
	valueLbl.BackgroundTransparency = 1
	valueLbl.Text = options[idx]
	valueLbl.TextColor3 = C.textFaint
	valueLbl.Font = Enum.Font.Code
	valueLbl.TextSize = 12
	valueLbl.TextXAlignment = Enum.TextXAlignment.Right
	valueLbl.Parent = container

	local rail = Instance.new("Frame")
	rail.Size = UDim2.new(1, -24, 0, 4)
	rail.Position = UDim2.new(0, 12, 0, 48)
	rail.BackgroundColor3 = C.track
	rail.BorderSizePixel = 0
	rail.ZIndex = 2
	rail.Parent = container
	corner(rail, R_MICRO)

	local ticks, labels = {}, {}
	for i = 1, count do
		local r = (i - 1) / last

		local tick = Instance.new("Frame")
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.Position = UDim2.new(r, 0, 0.5, 0)
		tick.Size = UDim2.new(0, 4, 0, 4)
		tick.BackgroundColor3 = C.textFaint
		tick.BorderSizePixel = 0
		tick.ZIndex = 2
		tick.Parent = rail
		corner(tick, UDim.new(0, 1))
		ticks[i] = tick

		local lbl = Instance.new("TextButton")
		lbl.BackgroundTransparency = 1
		lbl.AutoButtonColor = false
		lbl.Text = options[i]
		lbl.TextColor3 = C.textFaint
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 11
		if i == 1 then
			lbl.AnchorPoint = Vector2.new(0, 0)
			lbl.Position = UDim2.new(0, 12, 0, 60)
			lbl.Size = UDim2.new(0, 88, 0, 16)
			lbl.TextXAlignment = Enum.TextXAlignment.Left
		elseif i == count then
			lbl.AnchorPoint = Vector2.new(1, 0)
			lbl.Position = UDim2.new(1, -12, 0, 60)
			lbl.Size = UDim2.new(0, 88, 0, 16)
			lbl.TextXAlignment = Enum.TextXAlignment.Right
		else
			lbl.AnchorPoint = Vector2.new(0.5, 0)
			lbl.Position = UDim2.new(r, 12 - 24 * r, 0, 60)
			lbl.Size = UDim2.new(1 / last, 0, 0, 16)
			lbl.TextXAlignment = Enum.TextXAlignment.Center
		end
		lbl.Parent = container
		labels[i] = lbl
	end

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new((idx - 1) / last, 0, 0.5, 0)
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.BackgroundColor3 = C.textMuted
	knob.BorderSizePixel = 0
	knob.ZIndex = 2
	knob.Parent = rail
	corner(knob, R_MICRO)

	local hit = Instance.new("TextButton")
	hit.Position = UDim2.new(0, 12, 0, 40)
	hit.Size = UDim2.new(1, -24, 0, 20)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.ZIndex = 3
	hit.Parent = container

	local function paint(anim)
		local r = (idx - 1) / last
		local active = idx > 1
		local knobColor = active and C.accent or C.textMuted
		local valueColor = active and C.text or C.textFaint
		if anim then
			tween(knob, { Position = UDim2.new(r, 0, 0.5, 0), BackgroundColor3 = knobColor }, T_STATE):Play()
			tween(valueLbl, { TextColor3 = valueColor }, T_STATE):Play()
		else
			knob.Position = UDim2.new(r, 0, 0.5, 0)
			knob.BackgroundColor3 = knobColor
			valueLbl.TextColor3 = valueColor
		end
		valueLbl.Text = options[idx]
		for i = 1, count do
			local tickColor = (i == idx) and C.accent or C.textFaint
			local lblColor = (i == idx) and C.text or C.textFaint
			if anim then
				tween(ticks[i], { BackgroundColor3 = tickColor }, T_STATE):Play()
				tween(labels[i], { TextColor3 = lblColor }, T_STATE):Play()
			else
				ticks[i].BackgroundColor3 = tickColor
				labels[i].TextColor3 = lblColor
			end
		end
		if flag then Library.Flags[flag] = options[idx] end
	end

	local function fire()
		if callback then
			local ok, err = pcall(callback, idx, options[idx])
			if not ok then warn("[FFL2RD UI] choice: " .. tostring(err)) end
		end
	end

	local function resolve(v)
		if type(v) == "string" then
			for i, opt in ipairs(options) do
				if opt == v then return i end
			end
			return nil
		elseif type(v) == "number" then
			return math.clamp(math.floor(v + 0.5), 1, count)
		end
		return nil
	end

	local function setValue(v, silent)
		if sliding then return end
		local n = resolve(v)
		if not n then return end
		idx = n
		paint(true)
		if not silent then fire() end
	end

	local function ratioAt(x)
		return math.clamp((x - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
	end

	local function nearest(x)
		return math.clamp(math.floor(ratioAt(x) * last + 0.5) + 1, 1, count)
	end

	track(hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			knob.Position = UDim2.new(ratioAt(input.Position.X), 0, 0.5, 0)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			knob.Position = UDim2.new(ratioAt(input.Position.X), 0, 0.5, 0)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if not sliding then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
			local n = nearest(input.Position.X)
			local changed = n ~= idx
			idx = n
			paint(true)
			if changed then fire() end
		end
	end))

	for i = 1, count do
		track(labels[i].MouseButton1Click:Connect(function() setValue(i) end))
	end

	paint(false)

	local obj = { Frame = container }
	function obj:Set(v, silent) setValue(v, silent) end
	function obj:Get() return idx end
	function obj:GetValue() return options[idx] end
	function obj:GetOptions()
		local copy = {}
		for i, opt in ipairs(options) do copy[i] = opt end
		return copy
	end
	if flag then Library.Options[flag] = obj end
	return obj
end

local Skin = { headless = false, korbloxRight = false, korbloxLeft = false }

local korbloxSize = Vector3.new(0.3142320215702057, 0.862200140953064, 0.39055001735687256)
local korbloxMesh = "http://www.roblox.com/asset/?id=9598310133"
local korbloxTex  = "http://www.roblox.com/asset/?id=902843398"
local korbloxName = "FakeKorbloxLeg"
local korbloxLeftUpperSize = Vector3.new(0.45993903279304504, 1.2151000499725342, 0.3898400068283081)
local korbloxLeftUpperMesh = "https://assetdelivery.roblox.com/v1/asset/?id=9598310131"
local korbloxLeftUpperTex  = "https://www.roblox.com/asset/?id=902842271"
local korbloxLeftUpperName = "FakeKorbloxLeftUpperLeg"
local korbloxLeftLowerSize = Vector3.new(0.35006698966026306, 0.5965160131454468, 0.2993220090866089)
local korbloxLeftLowerMesh = "https://assetdelivery.roblox.com/v1/asset/?id=9598310137"
local korbloxLeftLowerTex  = "https://www.roblox.com/asset/?id=902842271"
local korbloxLeftLowerName = "FakeKorbloxLeftLowerLeg"
local r6MeshId     = 101851696
local r6TexId      = 101851254
local r6Name       = "FK_KORBLOX_R6"
local r6LeftMeshId = 101851582
local r6LeftTexId  = 101851254
local r6LeftName   = "FK_KORBLOX_R6_L"

local R15_LEG_GROUPS = {
	right = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
	left  = { "LeftUpperLeg",  "LeftLowerLeg",  "LeftFoot"  },
}

local legHideConns = { right = {}, left = {} }
local headConn     = nil

local function clearLegHideConns(side)
	for _, c in ipairs(legHideConns[side]) do pcall(function() c:Disconnect() end) end
	legHideConns[side] = {}
end

local function hideLegGroup(character, side)
	for _, n in ipairs(R15_LEG_GROUPS[side]) do
		local p = character:FindFirstChild(n)
		if p and p:IsA("BasePart") and p.Transparency ~= 1 then p.Transparency = 1 end
	end
end

local function showLegGroup(character, side)
	for _, n in ipairs(R15_LEG_GROUPS[side]) do
		local p = character:FindFirstChild(n)
		if p and p:IsA("BasePart") then p.Transparency = 0 end
	end
end

local function bindLegHide(character, side)
	clearLegHideConns(side)
	for _, n in ipairs(R15_LEG_GROUPS[side]) do
		local p = character:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			if p.Transparency ~= 1 then p.Transparency = 1 end
			table.insert(legHideConns[side], p:GetPropertyChangedSignal("Transparency"):Connect(function()
				if p.Transparency ~= 1 then p.Transparency = 1 end
			end))
		end
	end
end

local function bindLegHandlers(character)
	clearLegHideConns("right"); clearLegHideConns("left")
	if not character:FindFirstChild("RightUpperLeg") then return end
	if Skin.korbloxRight then bindLegHide(character, "right") end
	if Skin.korbloxLeft  then bindLegHide(character, "left")  end
end

local function hideLegParts(character)
	if Skin.korbloxRight then hideLegGroup(character, "right") end
	if Skin.korbloxLeft  then hideLegGroup(character, "left")  end
end

local function applyHeadless(character)
	local head = character:FindFirstChild("Head")
	if not head then return end
	if head.Transparency ~= 1 then head.Transparency = 1 end
	for _, kid in ipairs(head:GetChildren()) do
		if kid:IsA("Decal") and kid.Transparency ~= 1 then kid.Transparency = 1 end
	end
end

local function removeHeadless(character)
	if headConn then headConn:Disconnect(); headConn = nil end
	local head = character:FindFirstChild("Head")
	if not head then return end
	head.Transparency = 0
	for _, kid in ipairs(head:GetChildren()) do
		if kid:IsA("Decal") then kid.Transparency = 0 end
	end
end

local function bindHeadless(character)
	if headConn then headConn:Disconnect(); headConn = nil end
	local head = character:FindFirstChild("Head")
	if not head then return end
	headConn = head:GetPropertyChangedSignal("Transparency"):Connect(function()
		if head.Transparency ~= 1 then head.Transparency = 1 end
	end)
end

local function createAndWeldKorbloxR15(character)
	if character:FindFirstChild(korbloxName) then return character:FindFirstChild(korbloxName) end
	local rul = character:WaitForChild("RightUpperLeg", 5)
	if not rul then return nil end
	local part = Instance.new("Part")
	part.Name = korbloxName; part.Size = korbloxSize
	part.CanCollide = false; part.CanQuery = false
	part.Anchored = false; part.Massless = true; part.Transparency = 0
	part.CFrame = rul.CFrame; part.Parent = character
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = korbloxMesh; mesh.TextureId = korbloxTex; mesh.Parent = part
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = part; weld.Part1 = rul; weld.Parent = part
	return part
end

local function korbloxLeftLegR15(character)
	local lu = character:FindFirstChild("LeftUpperLeg")
	local ll = character:FindFirstChild("LeftLowerLeg")
	if not lu or not ll then return end
	if not character:FindFirstChild(korbloxLeftUpperName) then
		local p = Instance.new("Part")
		p.Name = korbloxLeftUpperName; p.Size = korbloxLeftUpperSize
		p.CanCollide = false; p.CanQuery = false
		p.Anchored = false; p.Massless = true; p.Transparency = 0
		p.CFrame = lu.CFrame; p.Parent = character
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.FileMesh
		m.MeshId = korbloxLeftUpperMesh; m.TextureId = korbloxLeftUpperTex; m.Parent = p
		local wc = Instance.new("WeldConstraint")
		wc.Part0 = p; wc.Part1 = lu; wc.Parent = p
	end
	if not character:FindFirstChild(korbloxLeftLowerName) then
		local p = Instance.new("Part")
		p.Name = korbloxLeftLowerName; p.Size = korbloxLeftLowerSize
		p.CanCollide = false; p.CanQuery = false
		p.Anchored = false; p.Massless = true; p.Transparency = 0
		p.CFrame = ll.CFrame; p.Parent = character
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.FileMesh
		m.MeshId = korbloxLeftLowerMesh; m.TextureId = korbloxLeftLowerTex; m.Parent = p
		local wc = Instance.new("WeldConstraint")
		wc.Part0 = p; wc.Part1 = ll; wc.Parent = p
	end
end

local function setupR6Korblox(character)
	if not character:FindFirstChild("Right Leg") and not character:FindFirstChild("Left Leg") then return end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("CharacterMesh") and (child.BodyPart == Enum.BodyPart.RightLeg or child.BodyPart == Enum.BodyPart.LeftLeg) then
			pcall(function() child:Destroy() end)
		end
	end
	if Skin.korbloxRight and character:FindFirstChild("Right Leg") and not character:FindFirstChild(r6Name) then
		local cm = Instance.new("CharacterMesh")
		cm.Name = r6Name; cm.BodyPart = Enum.BodyPart.RightLeg
		cm.MeshId = r6MeshId; cm.OverlayTextureId = r6TexId; cm.Parent = character
	end
	if Skin.korbloxLeft and character:FindFirstChild("Left Leg") and not character:FindFirstChild(r6LeftName) then
		local cm = Instance.new("CharacterMesh")
		cm.Name = r6LeftName; cm.BodyPart = Enum.BodyPart.LeftLeg
		cm.MeshId = r6LeftMeshId; cm.OverlayTextureId = r6LeftTexId; cm.Parent = character
	end
end

local function applyKorblox(character)
	if character:FindFirstChild("RightUpperLeg") then
		if Skin.korbloxRight then createAndWeldKorbloxR15(character) end
		if Skin.korbloxLeft  then korbloxLeftLegR15(character) end
		hideLegParts(character)
	else
		setupR6Korblox(character)
	end
end

local function removeKorbloxRight(character)
	local part = character:FindFirstChild(korbloxName); if part then part:Destroy() end
	local cm   = character:FindFirstChild(r6Name);      if cm   then cm:Destroy()   end
	clearLegHideConns("right")
	showLegGroup(character, "right")
end

local function removeKorbloxLeft(character)
	local up = character:FindFirstChild(korbloxLeftUpperName); if up then up:Destroy() end
	local lo = character:FindFirstChild(korbloxLeftLowerName); if lo then lo:Destroy() end
	local cm = character:FindFirstChild(r6LeftName);           if cm then cm:Destroy() end
	clearLegHideConns("left")
	showLegGroup(character, "left")
end

local CategoryMethods = {}

function CategoryMethods:AddSection(text)
	return createSubHeader(self.Frame, tostring(text or "Section"))
end

function CategoryMethods:AddToggle(opts)
	opts = opts or {}
	local def = opts.Default
	if def == nil then def = opts.Value end
	return createToggle(self.Frame,
		tostring(opts.Name or opts.Text or "Toggle"),
		def and true or false,
		opts.Callback, opts.Flag)
end

function CategoryMethods:AddSlider(opts)
	opts = opts or {}
	local minV = opts.Min or 0
	local maxV = opts.Max or 100
	local def  = opts.Default
	if def == nil then def = opts.Value end
	if def == nil then def = minV end
	return createSlider(self.Frame,
		tostring(opts.Name or opts.Text or "Slider"),
		minV, maxV, def, opts.Callback,
		{ Decimals = opts.Decimals, Suffix = opts.Suffix, Step = opts.Step, Flag = opts.Flag })
end

function CategoryMethods:AddButton(opts)
	opts = opts or {}
	return createButton(self.Frame,
		tostring(opts.Name or opts.Text or "Button"),
		opts.Callback, opts.Color, opts.Flag)
end

function CategoryMethods:AddLabel(opts)
	opts = opts or {}
	return createLabel(self.Frame,
		tostring(opts.Title or opts.Name or "Label"),
		tostring(opts.Value or opts.Text or "-"),
		{ Height = opts.Height, Wrapped = opts.Wrapped, Flag = opts.Flag })
end

function CategoryMethods:AddColorPicker(opts)
	opts = opts or {}
	return createColorPicker(self.Frame,
		tostring(opts.Name or opts.Title or "Color"),
		opts.Default or opts.Color or Color3.new(1, 1, 1),
		opts.Callback, opts.Flag)
end

function CategoryMethods:AddToggleWChoose(opts)
	opts = opts or {}
	local options = opts.Options or opts.Values or { "None" }
	local def = opts.Default
	if def == nil then def = opts.DefaultIndex end
	if def == nil then def = 1 end
	if type(def) == "string" then
		local found = 1
		for i, v in ipairs(options) do
			if tostring(v) == def then
				found = i
				break
			end
		end
		def = found
	end
	return createChoice(self.Frame,
		tostring(opts.Name or opts.Title or opts.Text or "Choice"),
		options, def, opts.Callback, opts.Flag)
end
CategoryMethods.AddChoice = CategoryMethods.AddToggleWChoose

function Library:OnUnload(fn)
	if type(fn) == "function" then
		unloadCallbacks[#unloadCallbacks + 1] = fn
	end
end

function Library:GetFlag(flag)
	return self.Flags[flag]
end

function Library:SetFlag(flag, value)
	local opt = self.Options[flag]
	if opt and type(opt.Set) == "function" then opt:Set(value) end
end

function Library:Unload()
	if unloaded then return end
	unloaded = true
	Library.Unloaded = true

	for _, fn in ipairs(unloadCallbacks) do pcall(fn) end
	unloadCallbacks = {}

	local char = LocalPlayer.Character
	if char then
		Skin.headless = false
		pcall(function() removeHeadless(char) end)
		Skin.korbloxRight = false
		Skin.korbloxLeft = false
		pcall(function() removeKorbloxRight(char) end)
		pcall(function() removeKorbloxLeft(char) end)
	end
	clearLegHideConns("right")
	clearLegHideConns("left")

	for _, th in ipairs(threads) do pcall(function() task.cancel(th) end) end
	threads = {}
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	connections = {}

	if DashFolder then pcall(function() DashFolder:Destroy() end) end
	if ENV.__FFL2RD_UI == Library then ENV.__FFL2RD_UI = nil end
end
Library.Destroy = Library.Unload

function Library:SetVisible(v)
	if windowVisibleFn then windowVisibleFn(v) end
end

function Library:ToggleVisible()
	if windowToggleFn then windowToggleFn() end
end

function Library:CreateWindow()
	if Window then return Window end
	if unloaded then return nil end

	local SIZE_EXPANDED  = UDim2.new(0, 500, 0, 280)
	local SIZE_COLLAPSED = UDim2.new(0, 500, 0, 28)

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "Main"
	MainFrame.Size = SIZE_EXPANDED
	MainFrame.Position = UDim2.new(0.5, -250, 0.5, -140)
	MainFrame.BackgroundColor3 = C.bg
	MainFrame.BackgroundTransparency = 0.04
	MainFrame.BorderSizePixel = 0
	MainFrame.Parent = ScreenGui
	corner(MainFrame, R_SHELL)
	local mainStroke = hairline(MainFrame)

	local mainShadow = nil
	pcall(function()
		local s = Instance.new("UIShadow")
		s.Name = "FrameShadow"
		s.BlurRadius = UDim.new(0, 24)
		s.Color = C.shadow
		s.Offset = UDim2.new(0, 0, 0, 8)
		s.Spread = UDim2.new(0, 6, 0, 6)
		s.Transparency = SHADOW_T
		s.Parent = MainFrame
		mainShadow = s
	end)

	local Container = Instance.new("CanvasGroup")
	Container.Name = "Container"
	Container.Size = UDim2.new(1, 0, 1, 0)
	Container.BackgroundTransparency = 1
	Container.BorderSizePixel = 0
	Container.ClipsDescendants = true
	Container.GroupTransparency = 0
	Container.Parent = MainFrame
	corner(Container, R_SHELL)

	local TitleBar = Instance.new("Frame")
	TitleBar.Name = "TitleBar"
	TitleBar.Size = UDim2.new(1, 0, 0, 28)
	TitleBar.BackgroundColor3 = C.sidebar
	TitleBar.BorderSizePixel = 0
	TitleBar.Active = true
	TitleBar.Parent = Container

	local TitleRule = Instance.new("Frame")
	TitleRule.Size = UDim2.new(1, 0, 0, 1)
	TitleRule.Position = UDim2.new(0, 0, 1, -1)
	TitleRule.BackgroundColor3 = C.line
	TitleRule.BackgroundTransparency = 0.94
	TitleRule.BorderSizePixel = 0
	TitleRule.Parent = TitleBar

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(1, -100, 1, 0)
	TitleLabel.Position = UDim2.new(0, 12, 0, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = WINDOW_TITLE
	TitleLabel.TextColor3 = C.textMuted
	TitleLabel.Font = Enum.Font.Code
	TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = TitleBar

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 20, 0, 20)
	CloseBtn.Position = UDim2.new(1, -28, 0.5, -10)
	CloseBtn.BackgroundColor3 = C.step
	CloseBtn.BackgroundTransparency = 0.5
	CloseBtn.AutoButtonColor = false
	CloseBtn.Text = "X"
	CloseBtn.TextColor3 = C.textMuted
	CloseBtn.Font = Enum.Font.Gotham
	CloseBtn.TextSize = 12
	CloseBtn.BorderSizePixel = 0
	CloseBtn.Parent = TitleBar
	corner(CloseBtn, R_ROW)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.new(0, 20, 0, 20)
	MinBtn.Position = UDim2.new(1, -52, 0.5, -10)
	MinBtn.BackgroundColor3 = C.step
	MinBtn.BackgroundTransparency = 0.5
	MinBtn.AutoButtonColor = false
	MinBtn.Text = "-"
	MinBtn.TextColor3 = C.textMuted
	MinBtn.Font = Enum.Font.Gotham
	MinBtn.TextSize = 14
	MinBtn.BorderSizePixel = 0
	MinBtn.Parent = TitleBar
	corner(MinBtn, R_ROW)

	for _, b in ipairs({ CloseBtn, MinBtn }) do
		track(b.MouseEnter:Connect(function()
			tween(b, { BackgroundTransparency = 0, TextColor3 = C.text }):Play()
		end))
		track(b.MouseLeave:Connect(function()
			tween(b, { BackgroundTransparency = 0.5, TextColor3 = C.textMuted }):Play()
		end))
	end

	local windowDragging, dragStart, startPos = false, nil, nil
	local function isOnButton(pos)
		for _, b in ipairs({ CloseBtn, MinBtn }) do
			local ap, as = b.AbsolutePosition, b.AbsoluteSize
			if pos.X >= ap.X and pos.X <= ap.X + as.X
				and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y then
				return true
			end
		end
		return false
	end
	track(TitleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			if isOnButton(input.Position) then return end
			windowDragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if not windowDragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			windowDragging = false
		end
	end))

	local Sidebar = Instance.new("Frame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.new(0, 140, 1, -28)
	Sidebar.Position = UDim2.new(0, 0, 0, 28)
	Sidebar.BackgroundColor3 = C.sidebar
	Sidebar.BorderSizePixel = 0
	Sidebar.Parent = Container

	local SidebarLayout = Instance.new("UIListLayout")
	SidebarLayout.Padding = UDim.new(0, 4)
	SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
	SidebarLayout.Parent = Sidebar

	local SidebarPad = Instance.new("UIPadding")
	SidebarPad.PaddingTop   = UDim.new(0, 8)
	SidebarPad.PaddingLeft  = UDim.new(0, 8)
	SidebarPad.PaddingRight = UDim.new(0, 8)
	SidebarPad.Parent = Sidebar

	local categories        = {}
	local currentCategory   = nil
	local userOrder         = 0
	local firstUserSelected = false

	local function paintCategory(c, active)
		local bar = c.Button:FindFirstChild("Mark")
		tween(c.Button, {
			BackgroundColor3 = C.step,
			BackgroundTransparency = active and 0 or 1,
			TextColor3 = active and C.text or C.textMuted,
		}, T_STATE):Play()
		if bar then
			tween(bar, { BackgroundTransparency = active and 0 or 1 }, T_STATE):Play()
		end
	end

	local function selectCategory(cat)
		if not cat then return end
		currentCategory = cat
		for _, c in ipairs(categories) do
			local active = (c == cat)
			c.Frame.Visible = active
			paintCategory(c, active)
		end
	end

	local function addCategory(name, isBuiltin)
		if unloaded then return nil end
		name = tostring(name or "Category")

		local frame = Instance.new("ScrollingFrame")
		frame.Name = "Content_" .. name
		frame.Size = UDim2.new(1, -150, 1, -40)
		frame.Position = UDim2.new(0, 150, 0, 32)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.ScrollingDirection = Enum.ScrollingDirection.Y
		frame.ScrollBarThickness = 3
		frame.ScrollBarImageColor3 = C.textFaint
		frame.ScrollBarImageTransparency = 0.6
		frame.CanvasSize = UDim2.new(0, 0, 0, 0)
		frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		frame.Visible = false
		frame.Parent = Container

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = frame

		local pad = Instance.new("UIPadding")
		pad.PaddingTop    = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft   = UDim.new(0, 4)
		pad.PaddingRight  = UDim.new(0, 8)
		pad.Parent = frame

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 32)
		btn.BackgroundColor3 = C.step
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Text = name
		btn.TextColor3 = C.textMuted
		btn.Font = Enum.Font.GothamMedium
		btn.TextSize = 13
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Parent = Sidebar
		corner(btn, R_ROW)

		local btnPad = Instance.new("UIPadding")
		btnPad.PaddingLeft = UDim.new(0, 12)
		btnPad.Parent = btn

		local mark = Instance.new("Frame")
		mark.Name = "Mark"
		mark.AnchorPoint = Vector2.new(0, 0.5)
		mark.Position = UDim2.new(0, -12, 0.5, 0)
		mark.Size = UDim2.new(0, 2, 0, 16)
		mark.BackgroundColor3 = C.accent
		mark.BackgroundTransparency = 1
		mark.BorderSizePixel = 0
		mark.Parent = btn

		if isBuiltin then
			btn.LayoutOrder = 999999
		else
			userOrder = userOrder + 1
			btn.LayoutOrder = userOrder
		end

		local cat = setmetatable({
			Name = name, Frame = frame, Button = btn, Builtin = isBuiltin or false,
		}, { __index = CategoryMethods })
		function cat:Select() selectCategory(cat) end

		track(btn.MouseEnter:Connect(function()
			if currentCategory == cat then return end
			tween(btn, { BackgroundTransparency = 0.55, TextColor3 = C.text }):Play()
		end))
		track(btn.MouseLeave:Connect(function()
			if currentCategory == cat then return end
			tween(btn, { BackgroundTransparency = 1, TextColor3 = C.textMuted }):Play()
		end))
		track(btn.MouseButton1Click:Connect(function() selectCategory(cat) end))

		if isBuiltin then
			categories[#categories + 1] = cat
		else
			table.insert(categories, #categories, cat)
			if not firstUserSelected then
				firstUserSelected = true
				selectCategory(cat)
			end
		end
		return cat
	end

	local uiVisible, collapsed = true, false

	local function setVisible(vState)
		if vState == uiVisible then return end
		uiVisible = vState
		if vState then
			ScreenGui.Enabled = true
			Container.GroupTransparency = 1
			MainFrame.BackgroundTransparency = 1
			mainStroke.Transparency = 1
			if mainShadow then mainShadow.Transparency = 1 end
			tween(Container,  { GroupTransparency = 0 }, T_FADE):Play()
			tween(MainFrame,  { BackgroundTransparency = 0.04 }, T_FADE):Play()
			tween(mainStroke, { Transparency = HAIR }, T_FADE):Play()
			if mainShadow then tween(mainShadow, { Transparency = SHADOW_T }, T_FADE):Play() end
		else
			local tw = tween(Container, { GroupTransparency = 1 }, T_FADE)
			tween(MainFrame,  { BackgroundTransparency = 1 }, T_FADE):Play()
			tween(mainStroke, { Transparency = 1 }, T_FADE):Play()
			if mainShadow then tween(mainShadow, { Transparency = 1 }, T_FADE):Play() end
			tw:Play()
			track(tw.Completed:Connect(function()
				if not uiVisible then ScreenGui.Enabled = false end
			end))
		end
	end

	local function setCollapsed(vState)
		collapsed = vState
		local target = vState and SIZE_COLLAPSED or SIZE_EXPANDED
		tween(MainFrame, { Size = target }, T_STATE):Play()
		Sidebar.Visible = not vState
		for _, c in ipairs(categories) do
			c.Frame.Visible = (not vState) and (c == currentCategory)
		end
		MinBtn.Text = vState and "+" or "-"
	end

	windowVisibleFn = setVisible
	windowToggleFn  = function() setVisible(not uiVisible) end

	local function showUnloadConfirm()
		local overlay = Instance.new("Frame")
		overlay.Size = UDim2.new(1, 0, 1, 0)
		overlay.BackgroundColor3 = Color3.new(0, 0, 0)
		overlay.BackgroundTransparency = 0.5
		overlay.BorderSizePixel = 0
		overlay.ZIndex = 100
		overlay.Parent = ScreenGui

		local dialog = Instance.new("Frame")
		dialog.Size = UDim2.new(0, 320, 0, 144)
		dialog.Position = UDim2.new(0.5, -160, 0.5, -72)
		dialog.BackgroundColor3 = C.sidebar
		dialog.BorderSizePixel = 0
		dialog.ZIndex = 101
		dialog.Parent = overlay
		corner(dialog, R_SHELL)

		local msg = Instance.new("TextLabel")
		msg.Size = UDim2.new(1, -32, 0, 56)
		msg.Position = UDim2.new(0, 16, 0, 20)
		msg.BackgroundTransparency = 1
		msg.Text = "Unload panel?\nAll changes will be reverted."
		msg.TextColor3 = C.text
		msg.Font = Enum.Font.Gotham
		msg.TextSize = 13
		msg.TextWrapped = true
		msg.TextXAlignment = Enum.TextXAlignment.Left
		msg.ZIndex = 102
		msg.Parent = dialog

		local yes = Instance.new("TextButton")
		yes.Size = UDim2.new(0, 132, 0, 36)
		yes.Position = UDim2.new(0.5, -140, 1, -52)
		yes.BackgroundColor3 = C.accent
		yes.AutoButtonColor = false
		yes.Text = "Unload"
		yes.TextColor3 = C.accentText
		yes.Font = Enum.Font.GothamMedium
		yes.TextSize = 13
		yes.BorderSizePixel = 0
		yes.ZIndex = 102
		yes.Parent = dialog
		corner(yes, R_ROW)

		local no = Instance.new("TextButton")
		no.Size = UDim2.new(0, 132, 0, 36)
		no.Position = UDim2.new(0.5, 8, 1, -52)
		no.BackgroundColor3 = C.step
		no.AutoButtonColor = false
		no.Text = "Cancel"
		no.TextColor3 = C.text
		no.Font = Enum.Font.GothamMedium
		no.TextSize = 13
		no.BorderSizePixel = 0
		no.ZIndex = 102
		no.Parent = dialog
		corner(no, R_ROW)

		track(yes.MouseEnter:Connect(function()
			tween(yes, { BackgroundColor3 = C.accent:Lerp(C.line, 0.4) }):Play()
		end))
		track(yes.MouseLeave:Connect(function()
			tween(yes, { BackgroundColor3 = C.accent }):Play()
		end))
		track(no.MouseEnter:Connect(function()
			tween(no, { BackgroundColor3 = C.track }):Play()
		end))
		track(no.MouseLeave:Connect(function()
			tween(no, { BackgroundColor3 = C.step }):Play()
		end))

		track(yes.MouseButton1Click:Connect(function() Library:Unload() end))
		track(no.MouseButton1Click:Connect(function() overlay:Destroy() end))
	end

	track(CloseBtn.MouseButton1Click:Connect(showUnloadConfirm))
	track(MinBtn.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end))

	track(UserInputService.InputBegan:Connect(function(input, gp)
		if gp or unloaded then return end
		if input.KeyCode == Enum.KeyCode.LeftAlt then setVisible(not uiVisible) end
	end))

	local IconBtn = Instance.new("TextButton")
	IconBtn.Size = UDim2.new(0, 48, 0, 48)
	IconBtn.Position = UDim2.new(0, 20, 0.5, -24)
	IconBtn.BackgroundColor3 = C.sidebar
	IconBtn.BackgroundTransparency = 0.05
	IconBtn.AutoButtonColor = false
	IconBtn.Text = ""
	IconBtn.BorderSizePixel = 0
	IconBtn.Parent = IconGui
	corner(IconBtn, R_SHELL)

	local IconLabel = Instance.new("TextLabel")
	IconLabel.Size = UDim2.new(1, 0, 1, 0)
	IconLabel.BackgroundTransparency = 1
	IconLabel.Text = ICON_TEXT
	IconLabel.TextColor3 = C.text
	IconLabel.Font = Enum.Font.GothamMedium
	IconLabel.TextSize = 13
	IconLabel.TextXAlignment = Enum.TextXAlignment.Center
	IconLabel.TextYAlignment = Enum.TextYAlignment.Center
	IconLabel.Parent = IconBtn

	track(IconBtn.MouseEnter:Connect(function()
		tween(IconBtn, { BackgroundColor3 = C.step }):Play()
	end))
	track(IconBtn.MouseLeave:Connect(function()
		tween(IconBtn, { BackgroundColor3 = C.sidebar }):Play()
	end))

	local iconDragging, iconDragStart, iconStartPos = false, nil, nil
	local iconMoved = false
	local ICON_DRAG_THRESHOLD = 5

	track(IconBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			iconDragging  = true
			iconMoved     = false
			iconDragStart = input.Position
			iconStartPos  = IconBtn.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if not iconDragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - iconDragStart
			if not iconMoved and (math.abs(delta.X) > ICON_DRAG_THRESHOLD or math.abs(delta.Y) > ICON_DRAG_THRESHOLD) then
				iconMoved = true
			end
			if iconMoved then
				IconBtn.Position = UDim2.new(
					iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X,
					iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y
				)
			end
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			iconDragging = false
		end
	end))
	track(IconBtn.MouseButton1Click:Connect(function()
		if unloaded or iconMoved then return end
		setVisible(not uiVisible)
	end))

	local builtin = addCategory("By ffl2rd", true)
	builtin:AddSection("Skin")
	builtin:AddToggle({
		Name = "Headless", Default = Skin.headless, Flag = "Headless",
		Callback = function(vState)
			Skin.headless = vState
			local char = LocalPlayer.Character
			if not char then return end
			if vState then applyHeadless(char); bindHeadless(char) else removeHeadless(char) end
		end,
	})
	builtin:AddToggle({
		Name = "Korblox Right", Default = Skin.korbloxRight, Flag = "KorbloxRight",
		Callback = function(vState)
			Skin.korbloxRight = vState
			local char = LocalPlayer.Character
			if not char then return end
			if vState then
				if char:FindFirstChild("RightUpperLeg") then
					createAndWeldKorbloxR15(char); hideLegGroup(char, "right"); bindLegHide(char, "right")
				else
					setupR6Korblox(char)
				end
			else
				removeKorbloxRight(char)
			end
		end,
	})
	builtin:AddToggle({
		Name = "Korblox Left", Default = Skin.korbloxLeft, Flag = "KorbloxLeft",
		Callback = function(vState)
			Skin.korbloxLeft = vState
			local char = LocalPlayer.Character
			if not char then return end
			if vState then
				if char:FindFirstChild("LeftUpperLeg") then
					korbloxLeftLegR15(char); hideLegGroup(char, "left"); bindLegHide(char, "left")
				else
					setupR6Korblox(char)
				end
			else
				removeKorbloxLeft(char)
			end
		end,
	})
	selectCategory(builtin)

	local function setupCharacter(character)
		character:WaitForChild("Head", 10)
		if Skin.headless then applyHeadless(character); bindHeadless(character) end
		if Skin.korbloxRight or Skin.korbloxLeft then applyKorblox(character) end
		task.defer(bindLegHandlers, character)
	end

	track(LocalPlayer.CharacterAdded:Connect(function(character)
		task.spawn(function()
			task.wait(0.25)
			if unloaded then return end
			local ok, err = pcall(setupCharacter, character)
			if not ok then warn("[FFL2RD UI] setup: " .. tostring(err)) end
		end)
	end))

	if LocalPlayer.Character then
		task.spawn(function()
			local ok, err = pcall(setupCharacter, LocalPlayer.Character)
			if not ok then warn("[FFL2RD UI] setup: " .. tostring(err)) end
		end)
	end

	threads[#threads + 1] = task.spawn(function()
		while not unloaded do
			task.wait(0.25)
			local char = LocalPlayer.Character
			if char then
				if Skin.headless then pcall(applyHeadless, char) end
				if Skin.korbloxRight or Skin.korbloxLeft then pcall(applyKorblox, char) end
			end
		end
	end)

	Window = {}
	function Window:AddCategory(name) return addCategory(name, false) end
	Window.AddTab = Window.AddCategory
	function Window:SetVisible(vState) setVisible(vState) end
	function Window:Toggle() setVisible(not uiVisible) end
	function Window:SetCollapsed(vState) setCollapsed(vState) end
	function Window:GetCategories()
		local names = {}
		for _, c in ipairs(categories) do names[#names + 1] = c.Name end
		return names
	end
	function Window:Select(target)
		if type(target) == "number" then
			selectCategory(categories[target])
		elseif type(target) == "string" then
			for _, c in ipairs(categories) do
				if c.Name == target then selectCategory(c); break end
			end
		end
	end
	Library.Window = Window

	notify("FFL2RD UI", "Loaded. Left Alt — show / hide.", 2)
	return Window
end

ENV.__FFL2RD_UI = Library
print("--- ffl2rd ui library loaded! ---")
return Library