-- Founder Scripts | Aim Hub v7
-- Respawn Safe + Server Hop

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Camera = workspace.CurrentCamera

local player = Players.LocalPlayer
local character, humanoid

-- STATES
local AIM = false
local HOLD = false
local ESP = false
local NO_RECOIL = true
local FOV = 130
local AIM_SPEED = 0.35

-- CHARACTER RELOAD
local function loadChar(char)
	character = char
	humanoid = char:WaitForChild("Humanoid")
	Camera = workspace.CurrentCamera
end

player.CharacterAdded:Connect(loadChar)
if player.Character then
	loadChar(player.Character)
end

-- UI
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- OPEN / CLOSE
local openBtn = Instance.new("TextButton", gui)
openBtn.Size = UDim2.new(0,170,0,34)
openBtn.Position = UDim2.new(0.05,0,0.22,0)
openBtn.Text = "OPEN / CLOSE HUB"
openBtn.BackgroundColor3 = Color3.fromRGB(80,80,80)
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 13
Instance.new("UICorner", openBtn)

-- MAIN FRAME
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,260,0,340)
frame.Position = UDim2.new(0.05,0,0.30,0)
frame.BackgroundColor3 = Color3.fromRGB(18,18,18)
frame.Visible = true
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame)

openBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
end)

-- TITLE
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,36)
title.Text = "Founder Scripts | Aim Hub v7"
title.TextColor3 = Color3.fromRGB(255,170,60)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14

local function button(text,y,color)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.new(1,-20,0,32)
	b.Position = UDim2.new(0,10,0,y)
	b.Text = text
	b.BackgroundColor3 = color or Color3.fromRGB(40,40,40)
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 13
	Instance.new("UICorner", b)
	return b
end

local aimBtn = button("Aim Assist : OFF",45)
local espBtn = button("ESP Enemies : OFF",80)
local recoilBtn = button("No Recoil : ON",115)
local hopBtn = button("SERVER HOP",150, Color3.fromRGB(90,40,40))
local closeBtn = button("CLOSE MENU",190)

aimBtn.MouseButton1Click:Connect(function()
	AIM = not AIM
	aimBtn.Text = "Aim Assist : "..(AIM and "ON" or "OFF")
end)

espBtn.MouseButton1Click:Connect(function()
	ESP = not ESP
	espBtn.Text = "ESP Enemies : "..(ESP and "ON" or "OFF")
end)

recoilBtn.MouseButton1Click:Connect(function()
	NO_RECOIL = not NO_RECOIL
	recoilBtn.Text = "No Recoil : "..(NO_RECOIL and "ON" or "OFF")
end)

hopBtn.MouseButton1Click:Connect(function()
	TeleportService:Teleport(game.PlaceId, player)
end)

closeBtn.MouseButton1Click:Connect(function()
	frame.Visible = false
end)

-- HOLD AIM
UIS.InputBegan:Connect(function(i,g)
	if g then return end
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		HOLD = true
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton2 then
		HOLD = false
	end
end)

-- ESP
local function applyESP(char)
	if char:FindFirstChild("FS_ESP") then return end
	local h = Instance.new("Highlight")
	h.Name = "FS_ESP"
	h.FillColor = Color3.fromRGB(255,0,0)
	h.OutlineColor = Color3.fromRGB(255,0,0)
	h.Parent = char
end

-- TARGET
local function getTarget()
	local best, dist = nil, FOV
	for _,p in pairs(Players:GetPlayers()) do
		if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
			local hum = p.Character:FindFirstChild("Humanoid")
			if hum and hum.Health > 0 then
				local pos,on = Camera:WorldToViewportPoint(p.Character.Head.Position)
				if on then
					local d = (Vector2.new(pos.X,pos.Y)
					- Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2)).Magnitude
					if d < dist then
						dist = d
						best = p.Character.Head
					end
				end
			end
		end
	end
	return best
end

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
	if not humanoid or humanoid.Health <= 0 then return end

	for _,p in pairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			if ESP then
				applyESP(p.Character)
			else
				if p.Character:FindFirstChild("FS_ESP") then
					p.Character.FS_ESP:Destroy()
				end
			end
		end
	end

	if AIM and HOLD then
		local t = getTarget()
		if t then
			Camera.CFrame = Camera.CFrame:Lerp(
				CFrame.new(Camera.CFrame.Position, t.Position),
				AIM_SPEED
			)
		end
	end

	if NO_RECOIL then
		local cf = Camera.CFrame
		Camera.CFrame = CFrame.new(cf.Position, cf.Position + cf.LookVector)
	end
end)
