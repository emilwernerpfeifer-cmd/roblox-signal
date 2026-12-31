# roblox-signal

**v1.0.0** — Starkes und einfaches Signal-System für Roblox (Luau).

Ein Signal ist wie ein Event, das du selbst erstellen und steuern kannst.  
Du kannst Funktionen verbinden, die aufgerufen werden, wenn du das Signal feuerst.

Perfekt für:
- Eigene Events
- Kommunikation zwischen Systemen
- UI Updates
- Gameplay-Events

## Features

- `Connect` und `Once`
- `Wait` (wartet bis das Signal gefeuert wird)
- **Priority** (manche Verbindungen werden vor anderen aufgerufen)
- **Deferred** (Signal wird erst am Ende des Frames gefeuert)
- Connection-Objekte, die man disconnecten kann
- `Destroy` zum kompletten Aufräumen
- Sehr einfach zu benutzen und zu erweitern
- Strict typed

## Quick Start

```luau
local Signal = require(path.to.Signal)

local mySignal = Signal.new()

-- Normale Verbindung
local connection = mySignal:Connect(function(value)
	print("Signal gefeuert mit:", value)
end)

-- Nur einmal
mySignal:Once(function()
	print("Nur einmal")
end)

-- Mit Priority (höhere Zahl = wird früher aufgerufen)
mySignal:Connect(function()
	print("Hohe Priorität")
end, 10)

-- Feuern
mySignal:Fire("Hallo")

-- Warten
task.spawn(function()
	local result = mySignal:Wait()
	print("Gewartet und bekommen:", result)
end)

-- Verbindung lösen
connection:Disconnect()

-- Komplett aufräumen
mySignal:Destroy()
```

## Deferred (später feuern)

```luau
local deferredSignal = Signal.new({
	deferred = true,
})

deferredSignal:Connect(function()
	print("Wird erst am Ende des Frames aufgerufen")
end)

deferredSignal:Fire()
```

## Credits

Wenn du dieses System in deinem Spiel oder Projekt verwendest, erwähne bitte **emilwernerpfeifer** in den Credits / About / Beschreibung.

## License

MIT
