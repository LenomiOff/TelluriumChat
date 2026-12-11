--====================================================
-- BOOST MENU - WINDOWS XP STYLE
-- LocalScript a placer dans StarterPlayerScripts
-- Fonctions conservees : boost, gravite, limite de vitesse,
-- teleports et affichage/copie de la position.
--====================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer

----------------------------------------------------
-- SETTINGS
----------------------------------------------------
local enabled = false
local boostForce = 500
local gravityValue = workspace.Gravity
local speedLimit = 300 -- studs/s
local speedLimiterEnabled = true -- conserve du script original

----------------------------------------------------
-- COULEURS WINDOWS XP
----------------------------------------------------
local XP = {
	Window = Color3.fromRGB(236, 233, 216),
	WindowBorder = Color3.fromRGB(49, 78, 123),
	TitleTop = Color3.fromRGB(80, 145, 235),
	TitleMiddle = Color3.fromRGB(16, 92, 205),
	TitleBottom = Color3.fromRGB(4, 55, 150),
	Text = Color3.fromRGB(25, 25, 25),
	MutedText = Color3.fromRGB(100, 100, 100),
	Button = Color3.fromRGB(236, 233, 216),
	ButtonBorder = Color3.fromRGB(125, 125, 125),
	ButtonHighlight = Color3.fromRGB(255, 255, 255),
	Track = Color3.fromRGB(255, 255, 255),
	Blue = Color3.fromRGB(49, 106, 197),
	BlueDark = Color3.fromRGB(30, 75, 145),
	Red = Color3.fromRGB(196, 60, 55),
}

----------------------------------------------------
-- OUTILS GUI
----------------------------------------------------
local function create(className, parent, properties)
	local object = Instance.new(className)

	for property, value in pairs(properties or {}) do
		object[property] = value
	end

	object.Parent = parent
	return object
end

local function addGradient(object, colors, rotation)
	create("UIGradient", object, {
		Color = ColorSequence.new(colors),
		Rotation = rotation or 90,
	})
end

local function makeClassicButton(parent, text, size, position)
	local button = create("TextButton", parent, {
		Size = size,
		Position = position,
		BackgroundColor3 = XP.Button,
		BorderColor3 = XP.ButtonBorder,
		BorderSizePixel = 1,
		Text = text,
		TextColor3 = XP.Text,
		TextSize = 13,
		Font = Enum.Font.Arial,
		AutoButtonColor = true,
		})

	addGradient(button, {
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, XP.Button),
	}, 90)

	return button
end

local function makeTitleButton(parent, text, position, isClose)
	local button = create("TextButton", parent, {
		Size = UDim2.fromOffset(21, 20),
		Position = position,
		BackgroundColor3 = isClose and XP.Red or Color3.fromRGB(45, 115, 215),
		BorderColor3 = isClose and Color3.fromRGB(255, 170, 150) or Color3.fromRGB(190, 220, 255),
		BorderSizePixel = 1,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = isClose and 13 or 14,
		Font = Enum.Font.ArialBold,
		AutoButtonColor = true,
	})

	if isClose then
		addGradient(button, {
			ColorSequenceKeypoint.new(0, Color3.fromRGB(245, 125, 105)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 35, 35)),
		}, 90)
	else
		addGradient(button, {
			ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 180, 245)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 75, 175)),
		}, 90)
	end

	return button
end

local function makeXPWindow(parent, titleText, size, position)
	local window = create("Frame", parent, {
		Size = size,
		Position = position,
		BackgroundColor3 = XP.Window,
		BorderColor3 = XP.WindowBorder,
		BorderSizePixel = 1,
	})

	create("UIStroke", window, {
		Color = Color3.fromRGB(20, 45, 90),
		Thickness = 1,
	})

	local titleBar = create("Frame", window, {
		Name = "TitleBar",
		Size = UDim2.new(1, -2, 0, 30),
		Position = UDim2.fromOffset(1, 1),
		BackgroundColor3 = XP.TitleMiddle,
		BorderSizePixel = 0,
		Active = true,
	})

	addGradient(titleBar, {
		ColorSequenceKeypoint.new(0, XP.TitleTop),
		ColorSequenceKeypoint.new(0.45, XP.TitleMiddle),
		ColorSequenceKeypoint.new(1, XP.TitleBottom),
	}, 90)

	create("TextLabel", titleBar, {
		Size = UDim2.fromOffset(19, 22),
		Position = UDim2.fromOffset(5, 4),
		BackgroundTransparency = 1,
		Text = "🖥",
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14,
		Font = Enum.Font.Arial,
	})

	create("TextLabel", titleBar, {
		Name = "Title",
		Size = UDim2.new(1, -105, 1, 0),
		Position = UDim2.fromOffset(27, 0),
		BackgroundTransparency = 1,
		Text = titleText,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14,
		Font = Enum.Font.ArialBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	return window, titleBar
end

----------------------------------------------------
-- SCREEN GUI
----------------------------------------------------
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("WindowsXPBoostGUI")
if oldGui then
	oldGui:Destroy()
end

local gui = create("ScreenGui", playerGui, {
	Name = "WindowsXPBoostGUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

----------------------------------------------------
-- FENÊTRE PRINCIPALE
----------------------------------------------------
local frame, topBar = makeXPWindow(
	gui,
	"Boost Menu",
	UDim2.fromOffset(300, 330),
	UDim2.new(0.5, -150, 0.5, -165)
)

local content = create("Frame", frame, {
	Name = "Content",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -2, 1, -32),
	Position = UDim2.fromOffset(1, 31),
})

-- Boutons de la barre de titre
local posBtn = makeTitleButton(topBar, "📍", UDim2.new(1, -73, 0, 5), false)
posBtn.TextSize = 12

local minimize = makeTitleButton(topBar, "_", UDim2.new(1, -48, 0, 5), false)
minimize.TextSize = 15

local closeMain = makeTitleButton(topBar, "X", UDim2.new(1, -24, 0, 5), true)

----------------------------------------------------
-- BOUTON BOOST
----------------------------------------------------
local toggle = makeClassicButton(
	content,
	"No Vehicle",
	UDim2.new(1, -20, 0, 34),
	UDim2.fromOffset(10, 9)
)
toggle.Font = Enum.Font.ArialBold
toggle.TextSize = 14
toggle.Active = false

local function setBoostButton(state)
	if state == "disabled" then
		toggle.Text = "No Vehicle"
		toggle.BackgroundColor3 = Color3.fromRGB(220, 218, 210)
		toggle.TextColor3 = XP.MutedText
		toggle.BorderColor3 = XP.ButtonBorder
	elseif state == "on" then
		toggle.Text = "Boost : ON"
		toggle.BackgroundColor3 = Color3.fromRGB(190, 215, 250)
		toggle.TextColor3 = XP.BlueDark
		toggle.BorderColor3 = XP.Blue
	else
		toggle.Text = "Boost : OFF"
		toggle.BackgroundColor3 = XP.Button
		toggle.TextColor3 = XP.Text
		toggle.BorderColor3 = XP.ButtonBorder
	end
end

----------------------------------------------------
-- SLIDERS WINDOWS XP
----------------------------------------------------
local activeSlider = nil

local function createSlider(labelText, yPosition, minValue, maxValue, initialValue, fillColor, suffix, onChanged)
	local label = create("TextLabel", content, {
		Size = UDim2.new(1, -20, 0, 19),
		Position = UDim2.fromOffset(10, yPosition),
		BackgroundTransparency = 1,
		Text = labelText .. tostring(math.floor(initialValue)) .. (suffix or ""),
		TextColor3 = XP.Text,
		TextSize = 13,
		Font = Enum.Font.Arial,
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local bar = create("Frame", content, {
		Size = UDim2.new(1, -30, 0, 10),
		Position = UDim2.fromOffset(15, yPosition + 22),
		BackgroundColor3 = XP.Track,
		BorderColor3 = Color3.fromRGB(125, 125, 125),
		BorderSizePixel = 1,
	})

	local fraction = math.clamp((initialValue - minValue) / (maxValue - minValue), 0, 1)

	local fill = create("Frame", bar, {
		Size = UDim2.new(fraction, 0, 1, 0),
		BackgroundColor3 = fillColor or XP.Blue,
		BorderSizePixel = 0,
		ZIndex = 2,
	})

	local inputButton = create("TextButton", bar, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 3,
	})

	local knob = create("Frame", bar, {
		Size = UDim2.fromOffset(15, 17),
		Position = UDim2.new(fraction, -7, 0.5, -8),
		BackgroundColor3 = XP.Button,
		BorderColor3 = Color3.fromRGB(80, 80, 80),
		BorderSizePixel = 1,
		Active = true,
		ZIndex = 4,
	})

	addGradient(knob, {
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(205, 205, 195)),
	}, 90)

	local slider = {}

	function slider:SetFromX(screenX)
		local width = bar.AbsoluteSize.X
		if width <= 0 then
			return
		end

		local alpha = math.clamp((screenX - bar.AbsolutePosition.X) / width, 0, 1)
		local value = math.floor(minValue + alpha * (maxValue - minValue) + 0.5)
		local exactAlpha = (value - minValue) / (maxValue - minValue)

		fill.Size = UDim2.new(exactAlpha, 0, 1, 0)
		knob.Position = UDim2.new(exactAlpha, -7, 0.5, -8)
		label.Text = labelText .. tostring(value) .. (suffix or "")

		if onChanged then
			onChanged(value)
		end
	end

	local function beginSliding(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			activeSlider = slider
			slider:SetFromX(input.Position.X)
		end
	end

	inputButton.InputBegan:Connect(beginSliding)
	knob.InputBegan:Connect(beginSliding)

	return slider
end

local boostSlider = createSlider(
	"Boost Force : ", 49, 0, 5000, boostForce,
	Color3.fromRGB(49, 106, 197), "",
	function(value)
		boostForce = value
	end
)

local gravitySlider = createSlider(
	"Workspace Gravity : ", 99, 0, 500, gravityValue,
	Color3.fromRGB(49, 106, 197), "",
	function(value)
		gravityValue = value
	end
)

local speedSlider = createSlider(
	"Speed Limit : ", 149, 100, 1000, speedLimit,
	Color3.fromRGB(49, 106, 197), " studs/s",
	function(value)
		speedLimit = value
	end
)

UIS.InputChanged:Connect(function(input)
	if not activeSlider then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		activeSlider:SetFromX(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		activeSlider = nil
	end
end)

----------------------------------------------------
-- TELEPORTS
----------------------------------------------------
create("TextLabel", content, {
	Size = UDim2.new(1, -20, 0, 18),
	Position = UDim2.fromOffset(10, 201),
	BackgroundTransparency = 1,
	Text = "Teleports",
	TextColor3 = XP.Text,
	TextSize = 13,
	Font = Enum.Font.ArialBold,
	TextXAlignment = Enum.TextXAlignment.Left,
})

local teleports = {
	{ Name = "Spawn City", Position = Vector3.new(-721, 135, 20641) },
	{ Name = "Spawn Town", Position = Vector3.new(60, 136, 533) },
	{ Name = "Secret Car Spawn (Town)", Position = Vector3.new(-208, 136, 2737) },
	{ Name = "Secret Car Spawn (City)", Position = Vector3.new(-1397, 135, 20477) },
}

local tpIndex = 0
local tpButton = makeClassicButton(
	content,
	"Click here to TP",
	UDim2.new(1, -20, 0, 30),
	UDim2.fromOffset(10, 222)
)

-- Chaque clic passe au point suivant et téléporte le personnage.
tpButton.Activated:Connect(function()	tpIndex += 1
	if tpIndex > #teleports then
		tpIndex = 1
	end

	local destination = teleports[tpIndex]
	tpButton.Text = destination.Name

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CFrame.new(destination.Position)
	end
end)

----------------------------------------------------
-- BOUTON CAR SHOP 2
----------------------------------------------------
local carShopButton = makeClassicButton(
	content,
	"Car Shop : Ouvrir / Fermer",
	UDim2.new(1, -20, 0, 30),
	UDim2.fromOffset(10, 258)
)
carShopButton.Font = Enum.Font.ArialBold

carShopButton.Activated:Connect(function()
	local carShop = playerGui:FindFirstChild("CarShop2")

	if not carShop then
		warn("[Windows XP Boost] CarShop2 introuvable dans PlayerGui.")
		carShopButton.Text = "CarShop2 introuvable !"
		return
	end

	if carShop:IsA("ScreenGui") then
		carShop.Enabled = not carShop.Enabled
	elseif carShop:IsA("GuiObject") then
		carShop.Visible = not carShop.Visible
	else
		warn("[Windows XP Boost] CarShop2 n'est pas un ScreenGui ou GuiObject.")
		return
	end

	local isOpen
	if carShop:IsA("ScreenGui") then
		isOpen = carShop.Enabled
	else
		isOpen = carShop.Visible
	end

	carShopButton.Text = isOpen and "Car Shop : Fermer" or "Car Shop : Ouvrir"
end)

----------------------------------------------------
-- FENÊTRE SECONDAIRE : POSITION
----------------------------------------------------
local posFrame, posTopBar = makeXPWindow(
	gui,
	"Position Copier",
	UDim2.fromOffset(320, 105),
	UDim2.new(0.5, -160, 0.5, 175)
)
posFrame.Visible = false

local posMinimize = makeTitleButton(posTopBar, "_", UDim2.new(1, -48, 0, 5), false)
posMinimize.TextSize = 15

local closeBtn = makeTitleButton(posTopBar, "X", UDim2.new(1, -24, 0, 5), true)

local posContent = create("Frame", posFrame, {
	Name = "PositionContent",
	BackgroundTransparency = 1,
	Size = UDim2.new(1, -2, 1, -32),
	Position = UDim2.fromOffset(1, 31),
})

local box = create("TextBox", posContent, {
	Size = UDim2.new(1, -20, 0, 35),
	Position = UDim2.fromOffset(10, 8),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderColor3 = Color3.fromRGB(125, 125, 125),
	BorderSizePixel = 1,
	TextColor3 = XP.Text,
	Font = Enum.Font.Code,
	TextSize = 13,
	ClearTextOnFocus = false,
	TextEditable = false,
	Text = "En attente...",
	TextXAlignment = Enum.TextXAlignment.Left,
})

box.Focused:Connect(function()
	box.SelectionStart = 1
	box.CursorPosition = #box.Text + 1
end)

local posMinimized = false
posMinimize.Activated:Connect(function()
	posMinimized = not posMinimized
	posContent.Visible = not posMinimized
	posFrame.Size = UDim2.fromOffset(320, posMinimized and 30 or 105)
end)

posBtn.Activated:Connect(function()
	posFrame.Visible = not posFrame.Visible
end)

closeBtn.Activated:Connect(function()
	posFrame.Visible = false
end)

----------------------------------------------------
-- FONCTIONS DE DÉPLACEMENT DES FENÊTRES
----------------------------------------------------
local function makeDraggable(window, handle, reservedRight)
	local dragging = false
	local dragStart = nil
	local startPosition = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		-- Evite de déplacer la fenêtre quand on clique sur les boutons du titre.
		local allowedRightEdge = handle.AbsolutePosition.X + handle.AbsoluteSize.X - reservedRight
		if input.Position.X > allowedRightEdge then
			return
		end

		dragging = true
		dragStart = input.Position
		startPosition = window.Position
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			window.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + delta.X,
				startPosition.Y.Scale,
				startPosition.Y.Offset + delta.Y
			)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

makeDraggable(frame, topBar, 82)
makeDraggable(posFrame, posTopBar, 55)

----------------------------------------------------
-- MINIMISER / FERMER LA FENÊTRE PRINCIPALE
----------------------------------------------------
local minimized = false

minimize.Activated:Connect(function()
	minimized = not minimized
	content.Visible = not minimized
	frame.Size = UDim2.fromOffset(300, minimized and 30 or 330)
end)

closeMain.Activated:Connect(function()
	gui.Enabled = false
end)

----------------------------------------------------
-- ACTIVATION DU BOOST
----------------------------------------------------
toggle.Activated:Connect(function()
	if not toggle.Active then
		return
	end

	enabled = not enabled
	setBoostButton(enabled and "on" or "off")
end)

----------------------------------------------------
-- BOUCLE PRINCIPALE
----------------------------------------------------
RunService.RenderStepped:Connect(function()
	-- Gravité réglée par le slider.
	if workspace.Gravity ~= gravityValue then
		workspace.Gravity = gravityValue
	end

	-- Actualisation des coordonnées.
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if root then
		local position = root.Position
		local positionText = string.format(
			"Vector3.new(%d, %d, %d)",
			math.floor(position.X),
			math.floor(position.Y),
			math.floor(position.Z)
		)

		if box.Text ~= positionText then
			box.Text = positionText
		end
	end

	-- Vérification du siège / véhicule.
	if not character then
		enabled = false
		toggle.Active = false
		setBoostButton("disabled")
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		enabled = false
		toggle.Active = false
		setBoostButton("disabled")
		return
	end

	local seat = humanoid.SeatPart
	if not seat then
		enabled = false
		toggle.Active = false
		setBoostButton("disabled")
		return
	end

	toggle.Active = true
	setBoostButton(enabled and "on" or "off")

	-- Boost uniquement lorsque le joueur conduit un VehicleSeat.
	if enabled and seat:IsA("VehicleSeat") and seat.Throttle > 0 then
		local vehicle = seat:FindFirstAncestorOfClass("Model")
		if not vehicle then
			return
		end

		local vehicleRoot = vehicle.PrimaryPart or seat
		local speed = vehicleRoot.AssemblyLinearVelocity.Magnitude

		if speed < speedLimit then
			vehicleRoot.AssemblyLinearVelocity +=
				vehicleRoot.CFrame.LookVector * boostForce * 0.01
		end
	end
end)

print("[Windows XP Boost] Interface chargée !")
