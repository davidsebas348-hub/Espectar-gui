-- ===== SERVICES =====
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

-- ===== PLAYER =====
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== GUI TOGGLE =====
local GUI_NAME = "SpectateGUI"

local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then
	oldGui:Destroy()
	return
end


local camera = Workspace.CurrentCamera
local Live = Workspace:WaitForChild("Live")

-- ================= CONFIG =================
local HEIGHT = 18           -- altura de la cámara (arriba)
local MIN_ZOOM = 8
local MAX_ZOOM = 40
local zoom = 18             -- zoom inicial

-- ================= UTILS =================
local function getRoot(model)
	return model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("Root")
		or model:FindFirstChild("Torso")
		or model.PrimaryPart
end

local function getDisplayName(model)
	local plr = Players:FindFirstChild(model.Name)
	return plr and plr.DisplayName or model.Name
end

local function getMyHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 260, 0, 200)
main.Position = UDim2.new(0.5, -130, 0.5, -160)
main.BackgroundColor3 = Color3.fromRGB(0,0,0)
main.BackgroundTransparency = 0.35
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

-- ================= TEXTBOX =================
local timeBox = Instance.new("TextBox", main)
timeBox.Size = UDim2.new(1, -20, 0, 40)
timeBox.Position = UDim2.new(0, 10, 0, 10)
timeBox.PlaceholderText = "Segundos de spectar"
timeBox.Text = "1"
timeBox.TextColor3 = Color3.new(1,1,1)
timeBox.BackgroundColor3 = Color3.fromRGB(30,30,30)
timeBox.BackgroundTransparency = 0.2
timeBox.ClearTextOnFocus = false
Instance.new("UICorner", timeBox)

-- ================= SCROLL =================
local scroll = Instance.new("ScrollingFrame", main)
scroll.Position = UDim2.new(0, 10, 0, 60)
scroll.Size = UDim2.new(1, -20, 1, -70)
scroll.CanvasSize = UDim2.new(0,0,0,0)
scroll.ScrollBarImageTransparency = 0.2
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 6)

-- ================= ZOOM INPUT =================
UIS.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		zoom -= input.Position.Z * 2
		zoom = math.clamp(zoom, MIN_ZOOM, MAX_ZOOM)
	end
end)

-- ================= SPECTATE CORE =================
local spectateConn

local function spectate(model, seconds)
	local root = getRoot(model)
	if not root then return end

	local myHum = getMyHumanoid()
	if not myHum then return end

	if spectateConn then
		spectateConn:Disconnect()
		spectateConn = nil
	end

	camera.CameraType = Enum.CameraType.Scriptable

	spectateConn = RunService.RenderStepped:Connect(function()
		if root.Parent then
			-- Cámara desde arriba mirando al objetivo
			local pos = root.Position + Vector3.new(0, HEIGHT, zoom)
			camera.CFrame = CFrame.new(pos, root.Position)
		end
	end)

	task.wait(seconds)

	if spectateConn then
		spectateConn:Disconnect()
		spectateConn = nil
	end

	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = myHum
end

-- ================= BOTONES =================
local function refreshButtons()
	for _, v in ipairs(scroll:GetChildren()) do
		if v:IsA("TextButton") then
			v:Destroy()
		end
	end

	for _, model in ipairs(Live:GetChildren()) do
		if model:IsA("Model") then
			if getRoot(model) then
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(1, -4, 0, 36)
				btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
				btn.BackgroundTransparency = 0.15
				btn.TextColor3 = Color3.new(1,1,1)
				btn.Text = getDisplayName(model)
				btn.Parent = scroll
				Instance.new("UICorner", btn)

				btn.Activated:Connect(function()
					local seconds = tonumber(timeBox.Text)
					if not seconds or seconds <= 0 then return end
					spectate(model, seconds)
				end)
			end
		end
	end

	task.wait()
	scroll.CanvasSize = UDim2.new(0,0,0, layout.AbsoluteContentSize.Y + 6)
end

refreshButtons()
Live.ChildAdded:Connect(refreshButtons)
Live.ChildRemoved:Connect(refreshButtons)
