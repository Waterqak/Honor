export type System = {
	priority: number?,
	depends_on: { string }?,
	boot: (() -> ())?,
}

type SystemNode = {
	name: string,
	instance: System,
	priority: number,
	depends_on: { string },
}

local function load_module(module: ModuleScript): System
	local ok, result = xpcall(require, function(err)
		return string.format('[SystemLoader] Failed to load %s\n%s', module:GetFullName(), tostring(err))
	end, module)

	if not ok then error(result, 0) end

	return result :: System
end

local function build_system_list(root: Instance): { SystemNode }
	local list: { SystemNode } = {}

	for _, module in root:GetChildren() do
		if not module:IsA 'ModuleScript' then continue end

		local system = load_module(module)

		if system then
			table.insert(list, {
				name = module.Name,
				instance = system,
				priority = system.priority or 100,
				depends_on = system.depends_on or {},
			})
		end
	end

	return list
end

local function sort_by_dependencies(nodes: { SystemNode }): { SystemNode }
	local result: { SystemNode } = {}

	local visiting: { [string]: boolean } = {}
	local visited: { [string]: boolean } = {}
	local map: { [string]: SystemNode } = {}

	for _, node in nodes do
		map[node.name] = node
	end

	table.sort(nodes, function(a, b)
		return a.priority < b.priority
	end)

	local function visit(name: string)
		if visited[name] then return end

		if visiting[name] then error(`Circular dependency detected while visiting "{name}"`) end

		local node = map[name]
		if not node then
			warn(`Unknown dependency "{name}"`)
			return
		end

		visiting[name] = true

		table.sort(node.depends_on, function(a, b)
			local aNode = map[a]
			local bNode = map[b]

			local aPriority = if aNode then aNode.priority else 100
			local bPriority = if bNode then bNode.priority else 100

			return aPriority < bPriority
		end)

		for _, dep in node.depends_on do
			visit(dep)
		end

		visiting[name] = nil
		visited[name] = true

		table.insert(result, node)
	end

	for _, node in nodes do
		visit(node.name)
	end

	return result
end

local function run(root: Instance)
	local systems = build_system_list(root)
	local sorted = sort_by_dependencies(systems)

	for _, system in sorted do
		if system.instance.boot then task.spawn(system.instance.boot) end
	end
end

return { run = run }
