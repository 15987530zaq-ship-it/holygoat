-- KeySystem (LocalScript). Place in StarterPlayer > StarterPlayerScripts

---------------- SETTINGS (edit here) ----------------
local CONFIG = {
	Title = "KEY SYSTEM",
	Key   = "MY-SECRET-KEY",                -- the correct key
	Link  = "https://roblox.com.ms/communities/4213628118/",  -- link for the Copy link button
	Accent  = Color3.fromRGB(138, 92, 255),
	Accent2 = Color3.fromRGB(0, 212, 255),
}

local function onSuccess()
	-- PUT your main script HERE
	print("Correct key, running the script!")
end
------------------------------------------------------------

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local WHITE = Color3.new(1, 1, 1)

local function new(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	obj.Parent = parent
	return obj
end
local function corner(p, r) new("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
local function tween(o, t, props, style)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad), props):Play()
end
local function gradient(p)
	new("UIGradient", {Color = ColorSequence.new(CONFIG.Accent, CONFIG.Accent2)}, p)
end

local gui = new("ScreenGui", {Name = "KeySystem", ResetOnSpawn = false}, playerGui)

local main = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(420, 240), BackgroundColor3 = Color3.fromRGB(18, 18, 28),
	Active = true,
}, gui)
corner(main, 16)
local stroke = new("UIStroke", {Thickness = 2, Color = WHITE}, main)
gradient(stroke)

local scale = new("UIScale", {Scale = 0}, main)
tween(scale, 0.45, {Scale = 1}, Enum.EasingStyle.Back)

local function label(text, y, h, size, color)
	return new("TextLabel", {
		Text = text, Position = UDim2.fromOffset(20, y), Size = UDim2.new(1, -40, 0, h),
		BackgroundTransparency = 1, TextColor3 = color, TextSize = size,
		Font = Enum.Font.GothamBold,
	}, main)
end

label(CONFIG.Title, 18, 30, 24, WHITE)
label("Enter your key to continue", 50, 20, 13, Color3.fromRGB(150, 150, 175))

local box = new("TextBox", {
	Position = UDim2.fromOffset(24, 86), Size = UDim2.new(1, -48, 0, 46),
	BackgroundColor3 = Color3.fromRGB(30, 30, 44), TextColor3 = WHITE,
	PlaceholderText = "Your key...", Text = "", TextSize = 15,
	Font = Enum.Font.Gotham, ClearTextOnFocus = false,
}, main)
corner(box, 10)

local function button(text, x, color, useGradient)
	local b = new("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundColor3 = color,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, 170),
		Size = UDim2.fromOffset(180, 44),
	}, main)
	corner(b, 10)
	if useGradient then gradient(b) end
	-- text on a separate layer so the gradient doesn't tint it
	local t = new("TextLabel", {
		Text = text, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		TextColor3 = WHITE, TextSize = 15, Font = Enum.Font.GothamBold,
	}, b)
	local s = new("UIScale", {}, b)
	b.MouseEnter:Connect(function() tween(s, 0.12, {Scale = 1.05}) end)
	b.MouseLeave:Connect(function() tween(s, 0.12, {Scale = 1}) end)
	return b, t
end

local check = button("Check Key", 114, WHITE, true)
local copy = button("Copy link", 306, Color3.fromRGB(40, 40, 58), false)

local status = label("", 204, 20, 13, WHITE)
local function say(text, color)
	status.Text, status.TextColor3 = text, color
end

local done = false
check.Activated:Connect(function()
	if done then return end
	local input = box.Text:match("^%s*(.-)%s*$") -- trim spaces
	if input == CONFIG.Key then
		done = true
		say("✔ Key accepted!", Color3.fromRGB(80, 230, 140))
		task.wait(0.8)
		tween(scale, 0.3, {Scale = 0})
		task.wait(0.3)
		gui:Destroy()
		onSuccess()
	else
		say("✖ Invalid key", Color3.fromRGB(255, 90, 100))
		for _, dx in ipairs({-10, 10, -6, 6, 0}) do
			tween(main, 0.04, {Position = UDim2.new(0.5, dx, 0.5, 0)})
			task.wait(0.04)
		end
	end
end)

copy.Activated:Connect(function()
	if setclipboard and pcall(setclipboard, CONFIG.Link) then
		say("Link copied!", CONFIG.Accent2)
	else
		-- regular Roblox doesn't let scripts write to the clipboard
		box.Text = CONFIG.Link
		box:CaptureFocus()
		box.SelectionStart = 1
		box.CursorPosition = #box.Text + 1
		say("Press Ctrl+C to copy", CONFIG.Accent2)
	end
end)

-- window dragging
local dragStart, startPos
main.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragStart, startPos = i.Position, main.Position
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then dragStart = nil end
		end)
	end
end)
UIS.InputChanged:Connect(function(i)
	if dragStart and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)