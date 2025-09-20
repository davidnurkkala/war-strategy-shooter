local process = require("@lune/process")
local serde = require("@lune/serde")
local fs = require("@lune/fs")

local function run(...)
	local result = process.exec(...)
	if not result.ok then
		print(result.stderr)
		return false
	else
		return true
	end
end

local function main()
	local serviceName = process.args[1]
	if serviceName == nil then
		print("Missing service name")
		return
	end

	local success, result = pcall(function()
		return serde.decode("json", fs.readFile(".vscode/luau.code-snippets")).ServiceOrClient
	end)
	if not success then
		print("Failed to decode snippet:", result)
		return
	end
	local snippet = result

	for _, entry in
		{
			{ Name = `{serviceName}Service`, Path = `src/Server/Services/{serviceName}Service.luau` },
			{ Name = `{serviceName}Client`, Path = `src/Shared/Clients/{serviceName}Client.luau` },
		}
	do
		local content = table.concat(snippet.body, "\n")
		content = string.gsub(content, "$TM_FILENAME_BASE", entry.Name)
		content = string.gsub(content, "$0", "")

		fs.writeFile(entry.Path, content)

		print(`Created {entry.Name}, opening...`)
		if not run("code", { "-r", entry.Path }, { shell = true }) then
			return
		end
	end

	print(`Service pair successfully created!`)
end

main()
