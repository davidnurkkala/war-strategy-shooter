local roblox = require("@lune/roblox")
local net = require("@lune/net")
local serde = require("@lune/serde")
local fs = require("@lune/fs")

local function getToken(cookie)
	-- sends a logout request that will _always_ fail due to a
	-- lack of xsrf token in order to get one for further requests
	return net.request({
		url = "https:///auth.roblox.com/v2/logout",
		method = "POST",
		headers = {
			Cookie = cookie,
		},
	}).headers["x-csrf-token"]
end

local function getRobloxProducts(cookie, token, gameId)
	local robloxProducts = {}
	local cursor = nil

	repeat
		local response = net.request({
			url = `https://apis.roblox.com/developer-products/v2/developer-products/universes/{gameId}/creator`,
			method = "GET",
			headers = {
				["Cookie"] = cookie,
				["x-csrf-token"] = token,
			},
			query = {
				cursor = if cursor == nil then "" else cursor,
				limit = 50,
			},
		})
		if not response.ok then
			return false, response.statusMessage
		end

		local data = serde.decode("json", response.body)
		cursor = data.nextPageCursor

		for _, entry in data.developerProductsOverview do
			robloxProducts[entry.productId] = {
				Name = entry.name,
				Description = entry.description,
				PriceInRobux = entry.priceInformation.defaultPriceInRobux,
				StorePageEnabled = entry.storePageEnabled,
			}
		end
	until cursor == nil

	return true, robloxProducts
end

local function updateProduct(cookie, token, gameId, robloxProducts, productId, data)
	local details = robloxProducts[productId]
	if details == nil then
		return false, "NotCreated"
	end

	local didChangeField = false
	for key, val in data do
		if details[key] ~= val then
			didChangeField = true
		end

		details[key] = val
	end

	if not didChangeField then
		print("Already synchronized. Update skipped.")
		return true, nil
	end

	local updateResponse = net.request({
		url = `https://apis.roblox.com/developer-products/v1/universes/{gameId}/developerproducts/{productId}/update`,
		method = "POST",
		headers = {
			["Cookie"] = cookie,
			["x-csrf-token"] = token,
			["Content-Type"] = "application/json",
		},
		body = serde.encode("json", details),
	})
	if not updateResponse.ok then
		if updateResponse.statusCode == 400 then
			return false, "Likely a duplicate name! Did you copy back the .csv?"
		else
			return false, updateResponse.statusMessage
		end
	end

	return true, nil
end

local function createProduct(cookie, token, gameId, data)
	local createResponse = net.request({
		url = `https://apis.roblox.com/developer-products/v1/universes/{gameId}/developerproducts`,
		method = "POST",
		headers = {
			["Cookie"] = cookie,
			["x-csrf-token"] = token,
		},
		query = {
			name = data.Name,
			description = data.Description,
			priceInRobux = data.PriceInRobux,
		},
	})
	if not createResponse.ok then
		return false, createResponse.statusMessage .. tostring(createResponse.body)
	end

	local newData = serde.decode("json", createResponse.body)
	return true, newData.productId
end

local function main()
	local config = serde.decode("toml", fs.readFile("build.toml"))
	local gameId = config.gameId

	local raw = fs.readFile("products.csv")
	raw = string.gsub(raw, "\r", "")

	local lines = string.split(raw, "\n")

	local keys = {}
	for _, key in string.split(table.remove(lines, 1) :: string, ",") do
		table.insert(keys, key)
	end

	local products = {}
	for _, line in lines do
		local entry = {}
		for index, value in string.split(line, ",") do
			if value == "" then
				continue
			end
			if tonumber(value) ~= nil then
				value = tonumber(value)
			end
			local key = keys[index]
			entry[key] = value
		end
		table.insert(products, entry)
	end

	local cookie = roblox.getAuthCookie()
	assert(cookie ~= nil, `Failed to get auth cookie.`)

	local token = getToken()
	local didCreateProduct = false

	print("Pulling all product information from Roblox...")
	local productsSuccess, robloxProducts = getRobloxProducts(cookie, token, gameId)
	if not productsSuccess then
		print(`Could not get products from roblox: {robloxProducts}`)
		return
	end

	for _, product in products do
		print(`Updating product {product.Name}({product.ProductId})...`)

		local data = {
			Name = product.Name,
			PriceInRobux = product.PriceRobux,
			Description = product.Description,
		}

		local success, reason = updateProduct(cookie, token, gameId, robloxProducts, product.ProductId, data)
		if not success then
			if reason == "NotCreated" then
				print(`{product.Name} does not yet exist, creating...`)

				local createSuccess, result = createProduct(cookie, token, gameId, data)
				if createSuccess then
					product.ProductId = result
					print(`{product.Name} created with an id of {result}.`)
					didCreateProduct = true
				else
					print(`Failed to create the product! {result}`)
					return
				end
			else
				print(`Failed to update the product! {reason}`)
				return
			end
		end
	end

	print("All updates complete!")

	print("Writing ExternalProductDefs...")
	fs.writeFile("src/Shared/Defs/ExternalProductDefs.json", serde.encode("json", products))
	print("ExternalProductDefs written!")

	if didCreateProduct then
		lines = {}
		table.insert(lines, table.concat(keys, ","))
		for _, product in products do
			local fields = {}
			for _, key in keys do
				table.insert(fields, product[key])
			end
			table.insert(lines, table.concat(fields, ","))
		end
		fs.writeFile("products.csv", table.concat(lines, "\n"))

		print("===== ACTION REQUIRED =====")
		print("Added newly created products to the .csv file!")
		print("Import the updated .csv back to your spreadsheet!")
	end
end

main()
