local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")

-- Variáveis
local flying = false
local speed = 50
local up = false
local down = false
local moveVector = Vector3.zero
local bodyVelocity = nil
local conn = nil

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "FlyGui"

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0.5, -100, 0.5, -75)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local function createButton(text, pos, size)
	local btn = Instance.new("TextButton")
	btn.Text = text
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 18
	btn.Parent = frame
	return btn
end

local flyBtn = createButton("Fly", UDim2.new(0, 10, 0, 10), UDim2.new(0, 60, 0, 30))
local plusBtn = createButton("+", UDim2.new(0, 10, 0, 50), UDim2.new(0, 40, 0, 30))
local minusBtn = createButton("-", UDim2.new(0, 60, 0, 50), UDim2.new(0, 40, 0, 30))
local upBtn = createButton("UP", UDim2.new(0, 110, 0, 50), UDim2.new(0, 70, 0, 30))
local downBtn = createButton("DOWN", UDim2.new(0, 10, 0, 90), UDim2.new(0, 170, 0, 30))
local closeBtn = createButton("X", UDim2.new(1, -30, 0, 0), UDim2.new(0, 30, 0, 30))

local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "Speed: " .. speed
speedLabel.Size = UDim2.new(0, 100, 0, 30)
speedLabel.Position = UDim2.new(0, 80, 0, 10)
speedLabel.BackgroundTransparency = 1
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.Font = Enum.Font.SourceSans
speedLabel.TextSize = 18
speedLabel.Parent = frame

-- Fly Start
local function startFlying()
	if bodyVelocity then return end

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bodyVelocity.P = 1250
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = hrp

	conn = RS.RenderStepped:Connect(function()
		local forward = hrp.CFrame.LookVector
		local right = hrp.CFrame.RightVector

		local horizontal = (right * moveVector.X) + (forward * moveVector.Z)
		local vertical = Vector3.new(0, (up and 1 or 0) - (down and 1 or 0), 0)

		local velocity = horizontal + vertical

		if velocity.Magnitude > 0 then
			bodyVelocity.Velocity = velocity.Unit * speed
		else
			bodyVelocity.Velocity = Vector3.zero
		end
	end)
end

-- Fly Stop
local function stopFlying()
	if conn then conn:Disconnect() end
	if bodyVelocity then bodyVelocity:Destroy() end
	conn = nil
	bodyVelocity = nil
end

-- Toggle Fly
flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	if flying then
		flyBtn.Text = "Stop"
		startFlying()
	else
		flyBtn.Text = "Fly"
		stopFlying()
	end
end)

-- Speed Control
plusBtn.MouseButton1Click:Connect(function()
	speed += 10
	speedLabel.Text = "Speed: " .. speed
end)

minusBtn.MouseButton1Click:Connect(function()
	speed = math.max(10, speed - 10)
	speedLabel.Text = "Speed: " .. speed
end)

-- Mobile UP / DOWN
upBtn.MouseButton1Click:Connect(function()
	up = true
	wait(0.2)
	up = false
end)

downBtn.MouseButton1Click:Connect(function()
	down = true
	wait(0.2)
	down = false
end)

-- Fechar GUI
closeBtn.MouseButton1Click:Connect(function()
	stopFlying()
	gui:Destroy()
end)

-- Inputs do PC
UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.W then moveVector = Vector3.new(moveVector.X, 0, 1) end
	if input.KeyCode == Enum.KeyCode.S then moveVector = Vector3.new(moveVector.X, 0, -1) end
	if input.KeyCode == Enum.KeyCode.A then moveVector = Vector3.new(-1, 0, moveVector.Z) end
	if input.KeyCode == Enum.KeyCode.D then moveVector = Vector3.new(1, 0, moveVector.Z) end
	if input.KeyCode == Enum.KeyCode.Q then up = true end
	if input.KeyCode == Enum.KeyCode.E then down = true end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.S then
		moveVector = Vector3.new(moveVector.X, 0, 0)
	end
	if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.D then
		moveVector = Vector3.new(0, 0, moveVector.Z)
	end
	if input.KeyCode == Enum.KeyCode.Q then up = false end
	if input.KeyCode == Enum.KeyCode.E then down = false end
end)

-- Detectar nova vida do jogador
player.CharacterAdded:Connect(function(newChar)
	char = newChar
	humanoid = char:WaitForChild("Humanoid")
	hrp = char:WaitForChild("HumanoidRootPart")

	if flying then
		stopFlying()
		wait(0.5)
		startFlying()
	end
end)
