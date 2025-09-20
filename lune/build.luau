local process = require("@lune/process")
local serde = require("@lune/serde")
local fs = require("@lune/fs")

local BUILD_TYPES = {
	["published"] = true,
	["saved"] = true,
	["local"] = true,
}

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
	local buildType = process.args[1] or "saved"

	assert(BUILD_TYPES[buildType], `Unrecognized buildType {buildType}`)

	print("Building place file...")
	if not run("rojo", {
		"build",
		"-o",
		"game.rbxl",
		"default.project.json",
	}) then
		return
	end
	print("Place file built successfully.")

	if not fs.isFile("build.toml") then
		print(`No build.toml found. Switching buildType to "local." Create a build.toml to use other build types.`)
		buildType = "local"
	end

	if buildType == "local" then
		print("Opening Roblox Studio...")
		if not run("explorer", { "game.rbxl" }) then
			return
		end
	elseif buildType == "saved" or buildType == "published" then
		local config = serde.decode("toml", fs.readFile("build.toml"))
		assert(config.placeId, `No placeId in build.toml`)
		assert(config.gameId, `No gameId in build.toml`)
		assert(config.apiKey, `No apiKey in build.toml`)

		print("Uploading place file...")
		if
			not run("rbxcloud", {
				"experience",
				"publish",
				"--filename",
				"game.rbxl",
				"--place-id",
				tostring(config.placeId),
				"--universe-id",
				tostring(config.gameId),
				"--version-type",
				buildType,
				"--api-key",
				config.apiKey,
			})
		then
			return
		end
		print("Place file uploaded successfully.")

		print("Opening Roblox Studio...")
		if
			not run("explorer", {
				`roblox-studio:1+task:EditPlace+universeId:{config.gameId}+placeId:{config.placeId}`,
			})
		then
			return
		end
	end

	print("Build complete.")
end

main()
