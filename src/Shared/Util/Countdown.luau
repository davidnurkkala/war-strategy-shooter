local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local Signal = require(ReplicatedStorage.Packages.Signal)

type Countdown = {
	Time: number,
	Completed: any,
	Stop: (Countdown) -> (),
	Restart: (Countdown) -> (),
	Destroy: (Countdown) -> (),
}

--- Run callback every interval seconds for duration seconds.
--- The actual time passed since the last callback is passed to callback.
--- Callback is called a final time when the countdown ends by time, but not if stopped manually.
--- If callback returns true, the countdown will be stopped early.
return function(duration: number, interval: number, callback: (number) -> boolean, onStop: (() -> ())?): Countdown
	local heartbeat

	local countdown = {
		Time = duration,
		Completed = Signal.new(),
	}

	function countdown:Stop()
		heartbeat:Disconnect()
		if onStop then
			onStop()
		end
		self.Completed:Fire()
	end

	function countdown:Restart()
		self.Time = duration
	end

	function countdown:Destroy()
		self:Stop()
		self.Completed:Destroy()
	end

	local t = 0
	heartbeat = RunService.Heartbeat:Connect(function(dt)
		t += dt
		countdown.Time -= dt
		if countdown.Time <= 0 then
			callback(t)
			countdown:Stop()
		elseif t >= interval then
			if callback(t) then
				countdown:Stop()
			else
				t = 0
			end
		end
	end)

	return countdown
end
