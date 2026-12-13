local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RS = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

-- Developer product "Skip Level" (20 Robux). 0 = not set up yet.
local SKIP_PRODUCT_ID = 3745110036
-- the owner and Studio skip for free, so testing never spends Robux. Set to false to test a real purchase.
local OWNER_TESTS_FREE = true

local obby = workspace:WaitForChild("Obby")
local pads = obby:WaitForChild("Checkpoints")
local FINISH = 101
Players.RespawnTime = 1

local ok, store = pcall(DataStoreService.GetDataStore, DataStoreService, "ObbyStage_v1")
if not ok then store = nil end
local loaded = {} -- only save for players whose old save was read, so a failed load never wipes it

local function goToPad(player)
	local char = player.Character
	local pad = pads:FindFirstChild(tostring(player.leaderstats.Level.Value))
	if not char or not pad then return end
	pcall(player.RequestStreamAroundAsync, player, pad.Position)
	local look = pads:FindFirstChild(tostring(pad:GetAttribute("Stage") + 1))
	local from = pad.Position + Vector3.new(0, 4, 0)
	local to = look and Vector3.new(look.Position.X, from.Y, look.Position.Z) or from + Vector3.zAxis
	char:PivotTo(CFrame.lookAt(from, to))
end

local function save(player)
	local stats = player:FindFirstChild("leaderstats")
	if not store or not loaded[player] or not stats then return end
	local data = { level = stats.Level.Value, wins = stats.Wins.Value }
	local saved, err = pcall(store.SetAsync, store, "p_" .. player.UserId, data, { player.UserId })
	if not saved then warn("Obby save failed:", err) end
end

local function onPlayer(player)
	local stats = Instance.new("Folder") stats.Name = "leaderstats"
	local level = Instance.new("IntValue") level.Name = "Level" level.Value = 1 level.Parent = stats
	local wins = Instance.new("IntValue") wins.Name = "Wins" wins.Parent = stats
	if store then
		local got, data = pcall(store.GetAsync, store, "p_" .. player.UserId)
		if got then
			loaded[player] = true
			if data then
				level.Value = math.clamp(data.level or 1, 1, FINISH)
				wins.Value = data.wins or 0
			end
		end
	end
	stats.Parent = player
	player.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart")
		task.wait(0.1)
		goToPad(player)
	end)
	if player.Character then task.spawn(goToPad, player) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do task.spawn(onPlayer, p) end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	loaded[player] = nil
end)
game:BindToClose(function()
	for _, p in Players:GetPlayers() do save(p) end
end)
task.spawn(function()
	while task.wait(90) do
		for _, p in Players:GetPlayers() do save(p) end
	end
end)

local function skipLevel(player)
	local stats = player:FindFirstChild("leaderstats")
	if not stats or stats.Level.Value >= FINISH then return false end
	stats.Level.Value += 1
	if stats.Level.Value == FINISH then
		stats.Wins.Value += 1
		RS.ObbyEvent:FireAllClients(player.DisplayName .. " beat all 100 levels!")
		task.spawn(save, player)
	else
		RS.ObbyEvent:FireClient(player, "Level skipped!")
	end
	goToPad(player)
	return true
end

local receipts = store and DataStoreService:GetDataStore("ObbyReceipts_v1")
MarketplaceService.ProcessReceipt = function(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if info.ProductId ~= SKIP_PRODUCT_ID then return Enum.ProductPurchaseDecision.NotProcessedYet end
	local key = info.PlayerId .. "_" .. info.PurchaseId
	if receipts then
		local okGet, done = pcall(receipts.GetAsync, receipts, key)
		if not okGet then return Enum.ProductPurchaseDecision.NotProcessedYet end
		if done then return Enum.ProductPurchaseDecision.PurchaseGranted end
	end
	if not skipLevel(player) then
		RS.ObbyEvent:FireClient(player, "You already finished - not charged for a skip")
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if receipts then pcall(receipts.SetAsync, receipts, key, true) end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function playerFrom(hit)
	local char = hit.Parent
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return Players:GetPlayerFromCharacter(char), hum
end

for _, pad in pads:GetChildren() do
	pad.Touched:Connect(function(hit)
		local player = playerFrom(hit)
		local stats = player and player:FindFirstChild("leaderstats")
		local stage = pad:GetAttribute("Stage")
		-- only the next checkpoint counts, so levels cannot be skipped
		if not stats or stage ~= stats.Level.Value + 1 then return end
		stats.Level.Value = stage
		if stage == FINISH then
			stats.Wins.Value += 1
			RS.ObbyEvent:FireAllClients(player.DisplayName .. " beat all 100 levels!")
			task.spawn(save, player)
		else
			RS.ObbyEvent:FireClient(player, "Level " .. (stage - 1) .. " complete!")
		end
	end)
end

for _, k in obby.KillParts:GetChildren() do
	k.Touched:Connect(function(hit)
		local _, hum = playerFrom(hit)
		if hum then hum.Health = 0 end
	end)
end

local last = {}
RS.ObbyEvent.OnServerEvent:Connect(function(player, action)
	if os.clock() - (last[player] or 0) < 1 or not player:FindFirstChild("leaderstats") then return end
	last[player] = os.clock()
	if action == "Back" then
		goToPad(player)
	elseif action == "Skip" then
		if player.leaderstats.Level.Value >= FINISH then return end
		if OWNER_TESTS_FREE and (RunService:IsStudio() or player.UserId == game.CreatorId) then
			skipLevel(player)
		elseif SKIP_PRODUCT_ID == 0 then
			RS.ObbyEvent:FireClient(player, "Skipping is not available yet")
		else
			MarketplaceService:PromptProductPurchase(player, SKIP_PRODUCT_ID)
		end
	elseif action == "Restart" and player.leaderstats.Level.Value == FINISH then
		player.leaderstats.Level.Value = 1
		goToPad(player)
	end
end)
