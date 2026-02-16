-- SPEED PANEL FIX (RESPAWN + FLY FIX + AUTO REAPPLY)

local player = game.Players.LocalPlayer
local defaultSpeed = 16
local maxSpeed = 100

local currentHumanoid = nil
local speedPercent = 0
local speedEnabled = false

-- Função para pegar humanoid sempre atualizado
local function setupCharacter(char)
	currentHumanoid = char:WaitForChild("Humanoid")
	
	-- reaplicar speed se estiver ligado
	if speedEnabled then
		currentHumanoid.WalkSpeed = defaultSpeed + (speedPercent/100)*(maxSpeed-defaultSpeed)
	end
end

-- Detectar respawn
if player.Character then
	setupCharacter(player.Character)
end
player.CharacterAdded:Connect(setupCharacter)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "SpeedPanel"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 200)
frame.Position = UDim2.new(0.3, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 15)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 30)
topBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
topBar.Parent = frame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 15)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.Text = "Speed Controller"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1,1,1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -30, 0, 0)
closeBtn.Text = "X"
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -65, 0, 0)
minimizeBtn.Text = "-"
minimizeBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
minimizeBtn.TextColor3 = Color3.new(1,1,1)
minimizeBtn.Parent = topBar
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(1, 0)

-- Slider bar
local sliderBar = Instance.new("Frame")
sliderBar.Size = UDim2.new(0, 240, 0, 8)
sliderBar.Position = UDim2.new(0, 30, 0, 90)
sliderBar.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
sliderBar.Parent = frame
Instance.new("UICorner", sliderBar).CornerRadius = UDim.new(1, 0)

-- Slider
local slider = Instance.new("Frame")
slider.Size = UDim2.new(0, 20, 0, 20)
slider.Position = UDim2.new(0, 0, -0.6, 0)
slider.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
slider.Active = true
slider.Parent = sliderBar
Instance.new("UICorner", slider).CornerRadius = UDim.new(0, 6)

-- Percent text
local percentLabel = Instance.new("TextLabel")
percentLabel.Size = UDim2.new(1, 0, 0, 30)
percentLabel.Position = UDim2.new(0, 0, 0, 110)
percentLabel.Text = "Speed: 0%"
percentLabel.BackgroundTransparency = 1
percentLabel.TextColor3 = Color3.new(1,1,1)
percentLabel.Parent = frame

-- Toggle button
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 200, 0, 40)
toggle.Position = UDim2.new(0.5, -100, 0, 140)
toggle.Text = "Speed OFF"
toggle.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Parent = frame
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 12)

-- Slider system (mobile + pc)
local UIS = game:GetService("UserInputService")
local dragging = false

slider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if dragging then
		local pos = UIS:GetMouseLocation()
		local barPos = sliderBar.AbsolutePosition
		local barSize = sliderBar.AbsoluteSize
		
		local x = math.clamp(pos.X - barPos.X, 0, barSize.X)
		slider.Position = UDim2.new(0, x - 10, -0.6, 0)
		
		speedPercent = math.floor((x / barSize.X) * 100)
		percentLabel.Text = "Speed: "..speedPercent.."%"
	end
	
	-- FORÇA manter velocidade (anti reset/fly/death fix)
	if speedEnabled and currentHumanoid then
		local targetSpeed = defaultSpeed + (speedPercent/100)*(maxSpeed-defaultSpeed)
		if currentHumanoid.WalkSpeed ~= targetSpeed then
			currentHumanoid.WalkSpeed = targetSpeed
		end
	end
end)

-- Toggle
toggle.MouseButton1Click:Connect(function()
	speedEnabled = not speedEnabled
	
	if speedEnabled then
		toggle.Text = "Speed ON"
		toggle.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
	else
		toggle.Text = "Speed OFF"
		toggle.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
		if currentHumanoid then
			currentHumanoid.WalkSpeed = defaultSpeed
		end
	end
end)

-- Close
closeBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

-- Minimize
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	
	for _, v in pairs(frame:GetChildren()) do
		if v ~= topBar then
			v.Visible = not minimized
		end
	end
	
	frame.Size = minimized and UDim2.new(0, 300, 0, 30) or UDim2.new(0, 300, 0, 200)
end)
