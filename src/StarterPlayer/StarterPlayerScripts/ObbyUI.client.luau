local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local stats = player:WaitForChild("leaderstats")
local level = stats:WaitForChild("Level")
local event = RS:WaitForChild("ObbyEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "ObbyUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function make(class, size, color)
	local o = Instance.new(class)
	o.Size = size
	o.BackgroundColor3 = color
	o.TextColor3 = Color3.new(1, 1, 1)
	o.Font = Enum.Font.FredokaOne
	o.TextSize = 22
	o.TextWrapped = true
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = o
	o.Parent = gui
	return o
end

local top = make("TextLabel", UDim2.fromOffset(240, 36), Color3.fromRGB(70, 50, 120))
top.AnchorPoint = Vector2.new(0.5, 0)
top.Position = UDim2.new(0.5, 0, 0, 8)
local toast = make("TextLabel", UDim2.fromOffset(320, 32), Color3.fromRGB(30, 30, 35))
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 52)
toast.Visible = false
local back = make("TextButton", UDim2.fromOffset(120, 48), Color3.fromRGB(230, 140, 40))
back.AnchorPoint = Vector2.new(1, 0.5)
back.Position = UDim2.new(1, -10, 0.45, 0)
back.Text = "RESPAWN"
local skip = make("TextButton", UDim2.fromOffset(120, 48), Color3.fromRGB(60, 130, 220))
skip.AnchorPoint = Vector2.new(1, 0.5)
skip.Position = UDim2.new(1, -10, 0.45, 60)
skip.Text = "SKIP LEVEL\nR$20"
skip.TextSize = 17
local restart = make("TextButton", UDim2.fromOffset(180, 48), Color3.fromRGB(50, 170, 90))
restart.AnchorPoint = Vector2.new(0.5, 0.5)
restart.Position = UDim2.fromScale(0.5, 0.65)
restart.Text = "PLAY AGAIN"

local function refresh()
	local n = level.Value
	top.Text = n > 100 and "YOU WIN!" or ("Level " .. n .. " / 100")
	restart.Visible = n > 100
	skip.Visible = n <= 100
	-- flags you have reached turn green, the rest stay red
	local flags = workspace:FindFirstChild("Obby") and workspace.Obby:FindFirstChild("Flags")
	if flags then
		for _, f in flags:GetChildren() do
			local cloth = f:FindFirstChild("Cloth")
			local stage = cloth and cloth:GetAttribute("Stage")
			if stage and stage ~= 101 then
				cloth.Color = stage <= n and Color3.fromRGB(60, 200, 80) or Color3.fromRGB(225, 50, 50)
			end
		end
	end
end
level.Changed:Connect(refresh)
refresh()

back.Activated:Connect(function() event:FireServer("Back") end)
skip.Activated:Connect(function() event:FireServer("Skip") end)
restart.Activated:Connect(function() event:FireServer("Restart") end)

local id = 0
event.OnClientEvent:Connect(function(text)
	id += 1
	local mine = id
	toast.Text = text
	toast.Visible = true
	task.delay(2.5, function()
		if id == mine then toast.Visible = false end
	end)
end)
