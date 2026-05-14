local Players = game:GetService 'Players'

local Globals_T = require '@game/ReplicatedStorage/Shared/Types/Globals_T'

local NetServer = require '@game/ReplicatedStorage/Shared/Network/NetServer'

local ProfileStore = require '@game/ServerScriptService/Server/server_package/profilestore'

local DataManager = require '@game/ServerStorage/Modules/DataManager'
local PROFILE_TEMPLATE = require '@game/ReplicatedStorage/Shared/Templates/PlayerData'
local Profiles = require '@game/ServerStorage/Modules/DataManager/Profiles'

local PlayerStore = ProfileStore.New('STUDIO_SCOPE_001', PROFILE_TEMPLATE)

local function player_added(player: Player)
	local player_profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if player_profile ~= nil then
		player_profile:AddUserId(player.UserId)
		player_profile:Reconcile()

		player_profile.OnSessionEnd:Connect(function()
			Profiles[player] = nil
			player:Kick(`Profile session end - Please rejoin`)
		end)

		if player.Parent == Players then
			Profiles[player] = {
				Profile = player_profile,
			}

			player:SetAttribute('DataLoaded', true)
		else
			player_profile:EndSession()
		end
	else
		player:Kick(`Profile load fail - Please rejoin`)
	end
end

local function player_removing(player: Player)
	local entry = Profiles[player]
	if not entry then return end

	local profile = entry.Profile
	if profile then profile:EndSession() end
end

local function on_data_request(player: Player)
	return DataManager.get_profile(player)
end

local function boot(): ()
	task.spawn(function()
		for _, player in Players:GetPlayers() do
			player_added(player)
		end
	end)

	NetServer.GetData.on(on_data_request)
	Players.PlayerAdded:Connect(player_added)
	Players.PlayerRemoving:Connect(player_removing)
end

return {
	priority = 10,
	depends_on = {},
	boot = boot,
} :: Globals_T.System
