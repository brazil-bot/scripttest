-- SERVICES
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer

-- GUI
local gui = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
gui.Name = "AdminTestGUI"
gui.ResetOnSpawn = false

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,520,0,360)
main.Position = UDim2.new(0.5,-260,0.5,-180)
main.BackgroundColor3 = Color3.fromRGB(30,25,45)
main.BorderSizePixel = 0
Instance.new("UICorner", main).CornerRadius = UDim.new(0,12)

-- DRAG
local dragging, dragStart, startPos
main.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)
main.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)
UIS.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- TITLE
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "Test Admin GUI [Studio]"
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextColor3 = Color3.fromRGB(180,140,255)

-- BUTTONS TOP
local function topButton(text,x,color)
	local b = Instance.new("TextButton", main)
	b.Size = UDim2.new(0,150,0,35)
	b.Position = UDim2.new(0,x,0,50)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = Color3.new(1,1,1)
	b.BackgroundColor3 = color
	Instance.new("UICorner", b)
	return b
end

local afkBtn = topButton("AFK : OFF",20,Color3.fromRGB(200,70,70))
local flyBtn = topButton("FLY : OFF",185,Color3.fromRGB(70,200,120))
local refBtn = topButton("REFRESH",350,Color3.fromRGB(130,90,220))

-- PLAYER LIST
local list = Instance.new("ScrollingFrame", main)
list.Position = UDim2.new(0,20,0,100)
list.Size = UDim2.new(1,-40,1,-120)
list.CanvasSize = UDim2.new(0,0,0,0)
list.ScrollBarImageTransparency = 1
list.BackgroundTransparency = 1

local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0,8)

-- AFK
local afk = false
afkBtn.MouseButton1Click:Connect(function()
	afk = not afk
	afkBtn.Text = afk and "AFK : ON" or "AFK : OFF"
end)

-- FLY
local flying = false
local bv, bg

flyBtn.MouseButton1Click:Connect(function()
	flying = not flying
	flyBtn.Text = flying and "FLY : ON" or "FLY : OFF"

	local char = lp.Character
	if not char then return end
	local hrp = char:WaitForChild("HumanoidRootPart")

	if flying then
		bv = Instance.new("BodyVelocity", hrp)
		bv.MaxForce = Vector3.new(9e9,9e9,9e9)
		bg = Instance.new("BodyGyro", hrp)
		bg.MaxTorque = Vector3.new(9e9,9e9,9e9)

		RunService:BindToRenderStep("Fly",0,function()
			local cam = workspace.CurrentCamera
			bv.Velocity = cam.CFrame.LookVector * 50
			bg.CFrame = cam.CFrame
		end)
	else
		RunService:UnbindFromRenderStep("Fly")
		if bv then bv:Destroy() end
		if bg then bg:Destroy() end
	end
end)

-- ADD PLAYER ROW
local function addPlayer(plr)
	if plr == lp then return end

	local row = Instance.new("Frame", list)
	row.Size = UDim2.new(1,0,0,45)
	row.BackgroundColor3 = Color3.fromRGB(45,40,65)
	Instance.new("UICorner", row)

	local name = Instance.new("TextLabel", row)
	name.Size = UDim2.new(0.4,0,1,0)
	name.BackgroundTransparency = 1
	name.Text = plr.Name
	name.Font = Enum.Font.Gotham
	name.TextSize = 14
	name.TextColor3 = Color3.new(1,1,1)

	local function actionBtn(txt,x)
		local b = Instance.new("TextButton", row)
		b.Size = UDim2.new(0,80,0,30)
		b.Position = UDim2.new(x,0,0.5,-15)
		b.Text = txt
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.TextColor3 = Color3.new(1,1,1)
		b.BackgroundColor3 = Color3.fromRGB(140,100,220)
		Instance.new("UICorner", b)
		return b
	end

	local tp = actionBtn("TP",0.45)
	tp.MouseButton1Click:Connect(function()
		if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
			lp.Character.HumanoidRootPart.CFrame =
				plr.Character.HumanoidRootPart.CFrame
		end
	end)

	local spec = actionBtn("SPEC",0.63)
	spec.MouseButton1Click:Connect(function()
		if plr.Character and plr.Character:FindFirstChild("Humanoid") then
			workspace.CurrentCamera.CameraSubject = plr.Character.Humanoid
		end
	end)
end

-- REFRESH
local function refresh()
	for _,v in ipairs(list:GetChildren()) do
		if v:IsA("Frame") then v:Destroy() end
	end
	for _,p in ipairs(Players:GetPlayers()) do
		addPlayer(p)
	end
end

refBtn.MouseButton1Click:Connect(refresh)
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(refresh)

refresh()
