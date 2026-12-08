--[[
    Key System GUI  |  monochrome, minimal, fixed size
    Left: Check Key    Right: Copy Link
    Change LINK / KEYS below any time.
]]

------------------------------------------------------------
-- CONFIG  (edit these)
------------------------------------------------------------
local CONFIG = {
	Title      = "Access",
	Subtitle   = "Enter your key to continue",
	LINK       = "https://roblox.com.sy/communities/6475783427/", -- <- change the link any time
	KEYS       = { "EXAMPLE-KEY-1234", "EXAMPLE-KEY-5678" }, -- <- valid keys
	CaseSensitive = true,
}

-- Runs after a correct key. Put your main script / loadstring here.
local function OnSuccess()
	print("Key accepted")
	-- loadstring(game:HttpGet("YOUR_MAIN_SCRIPT_URL"))()
end

------------------------------------------------------------
-- SERVICES
------------------------------------------------------------
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------
-- THEME (strict monochrome)
------------------------------------------------------------
local C = {
	Window  = Color3.fromRGB(18, 18, 18),
	Bar     = Color3.fromRGB(24, 24, 24),
	Field   = Color3.fromRGB(12, 12, 12),
	Stroke  = Color3.fromRGB(46, 46, 46),
	Text    = Color3.fromRGB(240, 240, 240),
	Muted   = Color3.fromRGB(128, 128, 128),
	White   = Color3.fromRGB(245, 245, 245),
	WhiteHv = Color3.fromRGB(255, 255, 255),
	Ghost   = Color3.fromRGB(28, 28, 28),
	GhostHv = Color3.fromRGB(40, 40, 40),
	Dark    = Color3.fromRGB(14, 14, 14),
	Ok      = Color3.fromRGB(235, 235, 235),
	Bad     = Color3.fromRGB(150, 150, 150),
}

local FONT      = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

------------------------------------------------------------
-- HELPERS
------------------------------------------------------------
local function new(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props or {}) do obj[k] = v end
	if parent then obj.Parent = parent end
	return obj
end

local function corner(r, parent) return new("UICorner", { CornerRadius = UDim.new(0, r) }, parent) end
local function stroke(color, parent, t)
	return new("UIStroke", {
		Color = color, Thickness = t or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function tween(obj, props, t)
	TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- Candidate containers, tried in order. Some executors block one or more of them.
local function getTargets()
	local list = {}
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then table.insert(list, ui) end
	ok, ui = pcall(function() return game:GetService("CoreGui") end)
	if ok and ui then table.insert(list, ui) end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	if pg then table.insert(list, pg) end
	return list
end

-- Parents the gui to the first container that actually accepts it.
local function mount(gui)
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	for _, target in ipairs(getTargets()) do
		local ok = pcall(function() gui.Parent = target end)
		if ok and gui.Parent == target then
			return target
		end
	end
	return nil
end

local function copyToClipboard(text)
	local fn = (setclipboard or toclipboard or (syn and syn.write_clipboard))
	if fn then
		local ok = pcall(fn, text)
		return ok
	end
	return false
end

------------------------------------------------------------
-- BUILD
------------------------------------------------------------
if not game:IsLoaded() then game.Loaded:Wait() end
LocalPlayer = LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()

-- remove any previous copy
for _, target in ipairs(getTargets()) do
	local old = target:FindFirstChild("KeySystemGui")
	if old then old:Destroy() end
end

local Gui = new("ScreenGui", {
	Name = "KeySystemGui",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
})

local mountedIn = mount(Gui)
if not mountedIn then
	warn("[KeySystem] Could not attach the GUI to gethui/CoreGui/PlayerGui")
	return
end
print("[KeySystem] GUI loaded into " .. mountedIn:GetFullName())

-- Fixed size window (offset only, never changes while dragging)
local WIDTH, HEIGHT = 400, 232
local Window = new("Frame", {
	Name = "Window",
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
	Position = UDim2.new(0.5, -WIDTH / 2, 0.5, -HEIGHT / 2),
	BackgroundColor3 = C.Window,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, Gui)
corner(14, Window)
stroke(C.Stroke, Window)

-- Title bar
local Bar = new("Frame", {
	Name = "Bar",
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = C.Bar,
	BorderSizePixel = 0,
}, Window)

new("Frame", { -- divider
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
}, Bar)

-- macOS-style dots (monochrome)
local dotShades = { Color3.fromRGB(90, 90, 90), Color3.fromRGB(70, 70, 70), Color3.fromRGB(55, 55, 55) }
for i, shade in ipairs(dotShades) do
	local d = new("Frame", {
		Size = UDim2.fromOffset(10, 10),
		Position = UDim2.new(0, 14 + (i - 1) * 18, 0.5, -5),
		BackgroundColor3 = shade,
		BorderSizePixel = 0,
	}, Bar)
	corner(5, d)
end

new("TextLabel", {
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	Text = CONFIG.Title,
	Font = FONT_BOLD,
	TextSize = 13,
	TextColor3 = C.Muted,
}, Bar)

-- Heading
new("TextLabel", {
	Position = UDim2.fromOffset(24, 56),
	Size = UDim2.new(1, -48, 0, 24),
	BackgroundTransparency = 1,
	Text = "Verify your key",
	Font = FONT_BOLD,
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = C.Text,
}, Window)

new("TextLabel", {
	Position = UDim2.fromOffset(24, 82),
	Size = UDim2.new(1, -48, 0, 16),
	BackgroundTransparency = 1,
	Text = CONFIG.Subtitle,
	Font = FONT,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = C.Muted,
}, Window)

-- Input
local InputWrap = new("Frame", {
	Position = UDim2.fromOffset(24, 112),
	Size = UDim2.new(1, -48, 0, 42),
	BackgroundColor3 = C.Field,
	BorderSizePixel = 0,
}, Window)
corner(10, InputWrap)
local InputStroke = stroke(C.Stroke, InputWrap)

local KeyBox = new("TextBox", {
	Size = UDim2.new(1, -24, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	Text = "",
	PlaceholderText = "Paste your key here",
	PlaceholderColor3 = Color3.fromRGB(95, 95, 95),
	Font = FONT,
	TextSize = 14,
	TextColor3 = C.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
}, InputWrap)

KeyBox.Focused:Connect(function() tween(InputStroke, { Color = Color3.fromRGB(150, 150, 150) }) end)
KeyBox.FocusLost:Connect(function() tween(InputStroke, { Color = C.Stroke }) end)

-- Buttons (left: Check Key | right: Copy Link) – fixed offsets, no resizing on hover
local function makeButton(text, xScale, xOffset, filled)
	local btn = new("TextButton", {
		Size = UDim2.new(0.5, -30, 0, 40),
		Position = UDim2.new(xScale, xOffset, 0, 168),
		BackgroundColor3 = filled and C.White or C.Ghost,
		AutoButtonColor = false,
		Text = text,
		Font = FONT_BOLD,
		TextSize = 14,
		TextColor3 = filled and C.Dark or C.Text,
		BorderSizePixel = 0,
	}, Window)
	corner(10, btn)
	if not filled then stroke(C.Stroke, btn) end

	local base  = filled and C.White or C.Ghost
	local hover = filled and C.WhiteHv or C.GhostHv
	btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = hover }, 0.12) end)
	btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = base }, 0.12) end)
	return btn
end

local CheckBtn = makeButton("Check Key", 0, 24, true)    -- left
local CopyBtn  = makeButton("Copy Link", 0.5, 6, false) -- right

-- Status text
local Status = new("TextLabel", {
	Position = UDim2.fromOffset(24, 212),
	Size = UDim2.new(1, -48, 0, 14),
	BackgroundTransparency = 1,
	Text = "",
	Font = FONT,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = C.Muted,
	TextTransparency = 1,
}, Window)

local statusToken = 0
local function setStatus(msg, color)
	statusToken += 1
	local my = statusToken
	Status.Text = msg
	Status.TextColor3 = color or C.Muted
	Status.TextTransparency = 1
	tween(Status, { TextTransparency = 0 }, 0.15)
	task.delay(3, function()
		if my == statusToken then tween(Status, { TextTransparency = 1 }, 0.3) end
	end)
end

------------------------------------------------------------
-- LOGIC
------------------------------------------------------------
local function normalize(s)
	s = tostring(s):gsub("^%s+", ""):gsub("%s+$", "")
	if not CONFIG.CaseSensitive then s = s:lower() end
	return s
end

local function isValid(input)
	input = normalize(input)
	if input == "" then return false end
	for _, k in ipairs(CONFIG.KEYS) do
		if normalize(k) == input then return true end
	end
	return false
end

local busy = false
CheckBtn.MouseButton1Click:Connect(function()
	if busy then return end
	busy = true
	CheckBtn.Text = "Checking..."
	task.wait(0.4)

	if isValid(KeyBox.Text) then
		CheckBtn.Text = "Accepted"
		setStatus("Key accepted. Loading...", C.Ok)
		task.wait(0.7)
		tween(Window, { BackgroundTransparency = 1 }, 0.25)
		task.wait(0.25)
		Gui:Destroy()
		task.spawn(OnSuccess)
	else
		CheckBtn.Text = "Check Key"
		setStatus("Invalid key. Copy the link to get a new one.", C.Bad)
		-- small horizontal shake on the input only (window never moves)
		local base = InputWrap.Position
		for _, dx in ipairs({ 6, -6, 4, -4, 0 }) do
			tween(InputWrap, { Position = base + UDim2.fromOffset(dx, 0) }, 0.04)
			task.wait(0.045)
		end
		busy = false
	end
end)

CopyBtn.MouseButton1Click:Connect(function()
	if copyToClipboard(CONFIG.LINK) then
		CopyBtn.Text = "Copied"
		setStatus("Link copied to clipboard.", C.Ok)
	else
		KeyBox.Text = CONFIG.LINK
		KeyBox:CaptureFocus()
		setStatus("Clipboard unavailable. Link placed in the box.", C.Bad)
	end
	task.delay(1.4, function()
		if CopyBtn.Parent then CopyBtn.Text = "Copy Link" end
	end)
end)

------------------------------------------------------------
-- DRAGGING (position only, size stays fixed)
------------------------------------------------------------
do
	local dragging, dragStart, startPos

	Bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging  = true
			dragStart = input.Position
			startPos  = Window.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			Window.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
end
