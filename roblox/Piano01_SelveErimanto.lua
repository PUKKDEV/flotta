--[[
	TOWER OF ARIA · Piano 1 · "Le Selve d'Erimanto"
	Costruisce: bosco innevato, arena di pietra, spawn, portale (sigillato) verso il Piano 2.

	Come usarlo in Roblox Studio:
	  Visualizza (View) -> Command Bar, incolla tutto lo script e premi Invio.
	  Puoi rieseguirlo: cancella e ricostruisce il piano da zero.
	  Poi salva il place (Ctrl+S).
]]

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local rng = Random.new(42) -- seme fisso: il bosco esce sempre uguale

-- Cartelle --------------------------------------------------------------
local function folder(name, parent)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local root = folder("TowerOfAria", Workspace)
local old = root:FindFirstChild("Piano01_SelveErimanto")
if old then old:Destroy() end

local piano = folder("Piano01_SelveErimanto", root)
piano:SetAttribute("Floor", 1)
piano:SetAttribute("DisplayName", "Le Selve d'Erimanto")

local fTerreno  = folder("Terreno", piano)
local fArena    = folder("Arena", piano)
local fForesta  = folder("Foresta", piano)
local fSpawn    = folder("Spawn", piano)
local fPortale  = folder("Portale", piano)
local fAmbiente = folder("Ambiente", piano)
local fMarker   = folder("Marcatori", piano)

-- Helper ----------------------------------------------------------------
local function part(props)
	local p = Instance.new(props.ClassName or "Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		if k ~= "ClassName" and k ~= "Parent" then
			p[k] = v
		end
	end
	p.Parent = props.Parent
	return p
end

local SNOW   = Color3.fromRGB(240, 244, 248)
local STONE  = Color3.fromRGB(128, 132, 138)
local MARBLE = Color3.fromRGB(232, 228, 218)
local GOLD   = Color3.fromRGB(242, 182, 50)
local BARK   = Color3.fromRGB(86, 62, 44)
local PINE   = Color3.fromRGB(44, 82, 60)

-- Terreno ---------------------------------------------------------------
part({
	Name = "Neve", Parent = fTerreno,
	Size = Vector3.new(420, 4, 420), Position = Vector3.new(0, -2, 0),
	Material = Enum.Material.Snow, Color = SNOW,
})

-- Sentiero di pietre dallo spawn (sud) all'arena
for i = 0, 9 do
	part({
		Name = "Sentiero", Parent = fTerreno,
		Size = Vector3.new(rng:NextNumber(7, 9), 0.4, rng:NextNumber(4, 5)),
		CFrame = CFrame.new(rng:NextNumber(-1, 1), 0.2, 48 + i * 5) * CFrame.Angles(0, math.rad(rng:NextNumber(-8, 8)), 0),
		Material = Enum.Material.Slate, Color = STONE,
	})
end

-- Arena -----------------------------------------------------------------
local ARENA_R = 40
part({
	Name = "Pavimento", Parent = fArena, Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(1, ARENA_R * 2, ARENA_R * 2),
	CFrame = CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Slate, Color = STONE,
})
part({
	Name = "Cerchio", Parent = fArena, Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(1.05, 18, 18),
	CFrame = CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Marble, Color = MARBLE,
})

-- Muretto di massi, con un varco a sud (sentiero) e a nord (portale)
local N = 28
for i = 0, N - 1 do
	local a = (i / N) * math.pi * 2
	local deg = math.deg(a)
	local nearSouth = math.abs(deg - 90) < 12
	local nearNorth = math.abs(deg - 270) < 12
	if not nearSouth and not nearNorth then
		local h = rng:NextNumber(3, 6)
		part({
			Name = "Masso", Parent = fArena,
			Size = Vector3.new(rng:NextNumber(5, 7), h, rng:NextNumber(3, 4)),
			CFrame = CFrame.new(math.cos(a) * (ARENA_R + 2), h / 2, math.sin(a) * (ARENA_R + 2))
				* CFrame.Angles(0, -a + math.pi / 2, math.rad(rng:NextNumber(-6, 6))),
			Material = Enum.Material.Rock, Color = STONE,
		})
	end
end

-- Colonne greche spezzate + bracieri
for i = 0, 5 do
	local a = (i / 6) * math.pi * 2 + math.rad(30)
	local x, z = math.cos(a) * (ARENA_R - 5), math.sin(a) * (ARENA_R - 5)
	local h = rng:NextNumber(8, 16)
	part({
		Name = "Colonna", Parent = fArena, Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(h, 3, 3),
		CFrame = CFrame.new(x, h / 2 + 1, z) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Marble, Color = MARBLE,
	})
	part({
		Name = "Base", Parent = fArena,
		Size = Vector3.new(4.5, 1, 4.5), Position = Vector3.new(x, 1.5, z),
		Material = Enum.Material.Marble, Color = MARBLE,
	})
	local brazier = part({
		Name = "Braciere", Parent = fArena,
		Size = Vector3.new(2.5, 1, 2.5), Position = Vector3.new(x, h + 1.5, z),
		Material = Enum.Material.Metal, Color = Color3.fromRGB(90, 70, 50),
	})
	local fire = Instance.new("Fire")
	fire.Size = 5
	fire.Heat = 8
	fire.Parent = brazier
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 170, 90)
	light.Range = 24
	light.Brightness = 2
	light.Parent = brazier
end

-- Foresta ---------------------------------------------------------------
local function tree(x, z, s)
	local m = Instance.new("Model")
	m.Name = "Abete"
	local trunkH = 10 * s
	part({
		Name = "Tronco", Parent = m, Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(trunkH, 2 * s, 2 * s),
		CFrame = CFrame.new(x, trunkH / 2, z) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Wood, Color = BARK,
	})
	local y = trunkH * 0.55
	for t = 1, 3 do
		local w = (13 - t * 3) * s
		local h = 5 * s
		local rot = math.rad(rng:NextNumber(0, 90))
		part({
			Name = "Chioma", Parent = m,
			Size = Vector3.new(w, h, w),
			CFrame = CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, rot, 0),
			Material = Enum.Material.Grass, Color = PINE,
		})
		part({
			Name = "NeveChioma", Parent = m,
			Size = Vector3.new(w * 0.85, 0.6 * s, w * 0.85),
			CFrame = CFrame.new(x, y + h + 0.3 * s, z) * CFrame.Angles(0, rot, 0),
			Material = Enum.Material.Snow, Color = SNOW,
		})
		y += h * 0.8
	end
	m.Parent = fForesta
end

local placed = 0
local tries = 0
while placed < 70 and tries < 2000 do
	tries += 1
	local a = rng:NextNumber(0, math.pi * 2)
	local r = rng:NextNumber(ARENA_R + 16, 195)
	local x, z = math.cos(a) * r, math.sin(a) * r
	local onPath = math.abs(x) < 16 and z > 0 and z < 110         -- sentiero + spawn
	local onPortal = math.abs(x) < 24 and z < -ARENA_R and z > -135 -- zona portale
	if not onPath and not onPortal then
		tree(x, z, rng:NextNumber(0.8, 1.4))
		placed += 1
	end
end

-- Spawn -----------------------------------------------------------------
local spawn = part({
	ClassName = "SpawnLocation",
	Name = "SpawnGiocatori", Parent = fSpawn,
	Size = Vector3.new(14, 1, 14), Position = Vector3.new(0, 0.5, 100),
	Material = Enum.Material.Marble, Color = MARBLE,
})
spawn.Neutral = true
spawn.Duration = 0
part({
	Name = "BordoSpawn", Parent = fSpawn, Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(0.3, 18, 18),
	CFrame = CFrame.new(0, 0.15, 100) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Neon, Color = GOLD,
})

-- Portale verso il Piano 2 (sigillato) -----------------------------------
local PZ = -110
for i = 0, 2 do
	part({
		Name = "Gradino", Parent = fPortale,
		Size = Vector3.new(34 - i * 4, 1, 14 - i * 3),
		Position = Vector3.new(0, 0.5 + i, PZ + i * 0.5),
		Material = Enum.Material.Marble, Color = MARBLE,
	})
end
for _, x in ipairs({ -10, 10 }) do
	part({
		Name = "Pilastro", Parent = fPortale, Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(24, 4, 4),
		CFrame = CFrame.new(x, 3 + 12, PZ) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Marble, Color = MARBLE,
	})
end
part({
	Name = "Architrave", Parent = fPortale,
	Size = Vector3.new(28, 3, 6), Position = Vector3.new(0, 28.5, PZ),
	Material = Enum.Material.Marble, Color = MARBLE,
})
part({
	ClassName = "WedgePart",
	Name = "FrontoneSx", Parent = fPortale,
	Size = Vector3.new(6, 5, 14),
	CFrame = CFrame.new(-7, 32.5, PZ) * CFrame.Angles(0, math.rad(90), 0),
	Material = Enum.Material.Marble, Color = MARBLE,
})
part({
	ClassName = "WedgePart",
	Name = "FrontoneDx", Parent = fPortale,
	Size = Vector3.new(6, 5, 14),
	CFrame = CFrame.new(7, 32.5, PZ) * CFrame.Angles(0, math.rad(-90), 0),
	Material = Enum.Material.Marble, Color = MARBLE,
})

local sigillo = part({
	Name = "Sigillo", Parent = fPortale,
	Size = Vector3.new(16, 24, 1), Position = Vector3.new(0, 15, PZ),
	Material = Enum.Material.ForceField, Color = Color3.fromRGB(120, 190, 255),
	CanCollide = true,
})
sigillo:SetAttribute("Locked", true)
sigillo:SetAttribute("TargetFloor", 2)
sigillo:SetAttribute("UnlockCondition", "Sconfiggi il Cinghiale d'Erimanto")

local gui = Instance.new("BillboardGui")
gui.Size = UDim2.fromOffset(320, 70)
gui.StudsOffset = Vector3.new(0, 16, 0)
gui.AlwaysOnTop = false
gui.MaxDistance = 120
gui.Parent = sigillo
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamBold
label.TextScaled = true
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextStrokeTransparency = 0.4
label.Text = "PIANO II · SIGILLATO\nSconfiggi il Guardiano"
label.Parent = gui

-- Marcatori per i prossimi passi ------------------------------------------
local bossSpawn = part({
	Name = "BossSpawn", Parent = fMarker,
	Size = Vector3.new(4, 1, 4), Position = Vector3.new(0, 1.5, -10),
	Transparency = 1, CanCollide = false,
})
bossSpawn:SetAttribute("Boss", "CinghialeErimanto")

-- Ambiente: neve che cade + luce invernale ------------------------------
local cielo = part({
	Name = "EmettitoreNeve", Parent = fAmbiente,
	Size = Vector3.new(420, 1, 420), Position = Vector3.new(0, 90, 0),
	Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false,
})
local snow = Instance.new("ParticleEmitter")
snow.Rate = 250
snow.Lifetime = NumberRange.new(12, 16)
snow.Speed = NumberRange.new(5, 8)
snow.SpreadAngle = Vector2.new(15, 15)
snow.EmissionDirection = Enum.NormalId.Bottom
snow.Size = NumberSequence.new(0.25)
snow.Color = ColorSequence.new(Color3.new(1, 1, 1))
snow.LightEmission = 0.3
snow.Parent = cielo

Lighting.ClockTime = 15.5
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(120, 130, 150)
Lighting.OutdoorAmbient = Color3.fromRGB(170, 180, 200)
Lighting.FogColor = Color3.fromRGB(220, 230, 240)
Lighting.FogStart = 80
Lighting.FogEnd = 420

local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atm.Density = 0.35
atm.Color = Color3.fromRGB(215, 225, 238)
atm.Decay = Color3.fromRGB(180, 195, 215)
atm.Glare = 0.1
atm.Haze = 1.5
atm.Parent = Lighting

print(("[Tower of Aria] Piano 1 costruito: %d abeti, arena, spawn e portale sigillato. Ricorda di salvare (Ctrl+S)."):format(placed))
