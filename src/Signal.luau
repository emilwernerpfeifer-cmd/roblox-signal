--!strict
-- Powerful and easy-to-use Signal system for Roblox (Luau).
-- Supports Connect, Once, Wait, priority, deferred firing and clean cleanup.

export type Connection = {
	Disconnect: (self: Connection) -> (),
	Connected: boolean,
}

export type Options = {
	deferred: boolean?,
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, fn: (T...) -> (), priority: number?) -> Connection,
	Once: (self: Signal<T...>, fn: (T...) -> (), priority: number?) -> Connection,
	Wait: (self: Signal<T...>) -> T...,
	Fire: (self: Signal<T...>, T...) -> (),
	Destroy: (self: Signal<T...>) -> (),
	GetConnectionCount: (self: Signal<T...>) -> number,
	IsDestroyed: (self: Signal<T...>) -> boolean,
}

local Signal = {}

type InternalConnection = {
	fn: (...any) -> (),
	priority: number,
	once: boolean,
	connected: boolean,
	disconnect: () -> (),
}

function Signal.new<T...>(options: Options?): Signal<T...>
	local deferred = options and options.deferred == true

	local connections: { InternalConnection } = {}
	local destroyed = false

	local function disconnect(conn: InternalConnection)
		if not conn.connected then
			return
		end
		conn.connected = false
		for i, c in connections do
			if c == conn then
				table.remove(connections, i)
				break
			end
		end
	end

	local signal = {} :: any

	function signal:Connect(fn: (...any) -> (), priority: number?): Connection
		assert(not destroyed, "Signal is destroyed")
		assert(type(fn) == "function", "fn must be a function")

		local conn: InternalConnection = {
			fn = fn,
			priority = priority or 0,
			once = false,
			connected = true,
			disconnect = function() end,
		}

		conn.disconnect = function()
			disconnect(conn)
		end

		table.insert(connections, conn)
		table.sort(connections, function(a, b)
			return a.priority > b.priority
		end)

		return {
			Disconnect = conn.disconnect,
			Connected = true,
		}
	end

	function signal:Once(fn: (...any) -> (), priority: number?): Connection
		assert(not destroyed, "Signal is destroyed")

		local conn: InternalConnection = {
			fn = fn,
			priority = priority or 0,
			once = true,
			connected = true,
			disconnect = function() end,
		}

		conn.disconnect = function()
			disconnect(conn)
		end

		table.insert(connections, conn)
		table.sort(connections, function(a, b)
			return a.priority > b.priority
		end)

		return {
			Disconnect = conn.disconnect,
			Connected = true,
		}
	end

	function signal:Wait(): ...any
		assert(not destroyed, "Signal is destroyed")

		local thread = coroutine.running()
		local conn: Connection

		conn = self:Once(function(...)
			task.spawn(thread, ...)
		end)

		return coroutine.yield()
	end

	function signal:Fire(...: any)
		if destroyed then
			return
		end

		local args = { ... }

		local function doFire()
			local toRemove: { InternalConnection } = {}

			for _, conn in connections do
				if conn.connected then
					local ok, err = pcall(conn.fn, table.unpack(args))
					if not ok then
						warn(`[Signal] error in connection: {tostring(err)}`)
					end
					if conn.once then
						table.insert(toRemove, conn)
					end
				end
			end

			for _, conn in toRemove do
				disconnect(conn)
			end
		end

		if deferred then
			task.defer(doFire)
		else
			doFire()
		end
	end

	function signal:Destroy()
		if destroyed then
			return
		end
		destroyed = true
		table.clear(connections)
	end

	function signal:GetConnectionCount(): number
		local count = 0
		for _, conn in connections do
			if conn.connected then
				count += 1
			end
		end
		return count
	end

	function signal:IsDestroyed(): boolean
		return destroyed
	end

	return signal
end

return Signal
