local Profiles = require '@game/ServerStorage/Modules/DataManager/Profiles'

local function split_path(path: string): { string }
	local parts = {}

	for segment in string.gmatch(path, '[^/]+') do
		for key in string.gmatch(segment, '[^.]+') do
			table.insert(parts, key)
		end
	end

	return parts
end

function get_profile(player: Player, yield: boolean?)
	if yield then
		repeat
			task.wait()
		until Profiles[player]
	end

	return Profiles[player].Profile
end

function set_data(player: Player, path: string, value)
	local keys = split_path(path)

	if not get_profile(player) then return end

	local current = get_profile(player).Data

	for i = 1, #keys - 1 do
		local key = keys[i]

		if type(current[key]) ~= 'table' then error(`set_data: key '{key}' is not a table`) end

		current = current[key]
	end

	current[keys[#keys]] = value
end

return {
	set_data = set_data,
	get_profile = get_profile,
}
