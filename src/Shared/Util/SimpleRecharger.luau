local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Timestamp = require(ReplicatedStorage.Shared.Util.Timestamp)

type SimpleRecharger = {
	RechargeTime: number,
	Recharge: (SimpleRecharger, number?) -> (),
	Use: (SimpleRecharger, ...any) -> (),
}

--- A small utility object that allows callback to be called once every rechargeTime.
--- Calling Use will call the callback if the object is "charged," and will start a recharge.
--- Calling Recharge with a number overrides the default recharge time with that new time.
--- If the callback returns false, the recharge does not begin.
return function(rechargeTime: number, callback: (...any) -> ())
	local last = 0

	local object = {
		RechargeTime = rechargeTime,
	}

	function object:Use(...)
		local now = Timestamp()
		local since = now - last
		if since >= rechargeTime then
			local result = callback(...)
			if result ~= false then
				self:Recharge()
			end
		end
	end

	function object:Recharge(duration: number?)
		if duration == nil then
			duration = rechargeTime
		end

		last = math.max(last, Timestamp() - rechargeTime + duration)
	end

	return object
end
