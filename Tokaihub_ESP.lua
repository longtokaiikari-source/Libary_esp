local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

if typeof(Drawing) ~= "table" or type(Drawing.new) ~= "function" then
	error("[絶対空眼Tokaihub] Drawing API không có trong executor này")
end

local STUD_TO_METER = 0.28

local CORNERS = {
	{ -1, -1, -1 }, { -1, -1, 1 }, { -1, 1, -1 }, { -1, 1, 1 },
	{ 1, -1, -1 }, { 1, -1, 1 }, { 1, 1, -1 }, { 1, 1, 1 },
}
local EDGES = {
	{ 1, 2 }, { 3, 4 }, { 5, 6 }, { 7, 8 },
	{ 1, 3 }, { 2, 4 }, { 5, 7 }, { 6, 8 },
	{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}

local QUAD_FACES = {
	{ 1, 2, 4, 3 },
	{ 5, 6, 8, 7 },
	{ 1, 2, 6, 5 },
	{ 3, 4, 8, 7 },
	{ 1, 3, 7, 5 },
	{ 2, 4, 8, 6 },
}
local UPDATE_MODES = { RenderStepped = true, Heartbeat = true, Stepped = true }

local Tokai = {}
Tokai.Name = "絶対空眼Tokaihub"
Tokai.Version = "0.12.0"
Tokai.Enabled = true
Tokai.Destroyed = false
Tokai.UpdateMode = "RenderStepped"
Tokai.Quiet = false
Tokai.ConfigPrefix = "TokaiESP_"
Tokai.ToggleKey = nil

Tokai.Config = {
	MaxDistance = 2000,
	ObjectMaxDistance = 1000,
	PartsOnly = false,
	NearestLimit = 0,
	ShowDead = false,
	Color = Color3.fromRGB(255, 80, 80),
	Rainbow = false,
	RainbowBox = false,
	RainbowTracer = false,
	RainbowText = false,
	RainbowChams = false,
	RainbowSpeed = 0.25,
	RainbowOutline = false,
	RainbowHeadDot = false,
	RainbowSkeleton = false,
	HighlightColor = Color3.fromRGB(255, 255, 0),
	MaxBoxSize = Vector3.new(15, 15, 15),
	Throttle = false,
	ThrottleStep = 2,
	RefreshRate = 0,

	Box = true,
	BoxStyle = "Full",
	BoxOutline = true,
	BoxOutlineSize = 1,
	BoxTransparency = 1,
	BoxFill = false,
	BoxFillTransparency = 0.5,
	BoxFillColor = Color3.fromRGB(255, 255, 255),
	BoxFillSameColor = true,
	BoxFillRainbow = false,
	CornerRatio = 0.2,
	CornerLength = 0,
	Box3D = false,

	WidthBoundary = 1.5,
	HeadDot = false,
	HeadDotFilled = false,
	HeadDotSides = 30,
	HeadDotOutline = true,
	HeadDotTransparency = 1,

	HealthBar = true,
	HealthSide = "Left",
	HealthOffset = 5,
	HealthBarThickness = 2,
	HealthBarTransparency = 1,
	HealthText = false,
	HealthSuffix = "",
	HealthTextColor = Color3.fromRGB(0, 255, 0),
	HealthyColor = Color3.fromRGB(0, 255, 0),
	DyingColor = Color3.fromRGB(255, 0, 0),

	ArmorBar = false,
	ArmorColor = Color3.fromRGB(80, 160, 255),

	TextOffset = 3,
	TextTransparency = 1,
	Name = true,
	DisplayName = false,
	NameHealth = false,
	MaxNameLength = 0,
	Distance = true,
	DistanceColor = Color3.fromRGB(200, 200, 200),
	Meters = true,
	Speed = false,
	Weapon = false,
	WeaponSide = "Bottom",
	Label = "",
	Bold = false,
	TextOutline = true,
	NameResize = false,
	ResizeWeight = 0.05,
	MinTextSize = 8,

	Tracer = true,
	TracerOrigin = "Bottom",
	TracerOutline = true,
	TracerTransparency = 1,
	Snapline = false,
	OffScreenArrow = true,
	OffScreenArrowSize = 15,
	OffScreenArrowRadius = 150,
	OffScreenArrowOutline = true,
	OffScreenArrowOpacity = 1,
	OffScreenArrowInfo = false,
	Skeleton = false,
	SkeletonSameColor = true,
	SkeletonColor = Color3.fromRGB(255, 255, 255),
	SkeletonThickness = 1.5,
	SkeletonTransparency = 1,

	ChinaHat = false,
	ChinaHatHeight = 0.5,
	ChinaHatRadius = 1,
	ChinaHatOffset = 1,
	ChinaHatSegments = 12,
	ChinaHatTransparency = 0.5,

	Chams = false,
	ChamsFillColor = Color3.fromRGB(51, 51, 51),
	ChamsFillTransparency = 0.5,
	ChamsOutlineColor = Color3.fromRGB(255, 0, 0),
	ChamsOutlineTransparency = 0,
	ChamsRainbowOutline = false,
	ChamsStyle = "Highlight",
	ChamsFilled = false,
	ChamsThickness = 1,
	ChamsHealthColor = false,

	Fade = false,
	FadeFactor = 20,

	OutlineColor = Color3.fromRGB(0, 0, 0),
	Thickness = 1,
	TextSize = 13,
	Font = (Drawing.Fonts and (Drawing.Fonts.Plex or Drawing.Fonts.UI)) or 0,
}

Tokai.GetCharacter = function(player)
	return player.Character
end
local function defaultGetHealth(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then return hum.Health, hum.MaxHealth end
	return 100, 100
end
Tokai.GetHealth = defaultGetHealth
Tokai.GetWeapon = function(model)
	local tool = model:FindFirstChildOfClass("Tool")
	return tool and tool.Name or nil
end
Tokai.GetArmor = function(model)
	local attr = model:GetAttribute("Armor")
	if type(attr) == "number" then return attr, 100 end
	local nv = model:FindFirstChild("Armor")
	if nv and (nv:IsA("NumberValue") or nv:IsA("IntValue")) then return nv.Value, 100 end
	return nil
end

Tokai.Groups = {}
Tokai.Priority = {}
Tokai.Highlighted = nil

local targets = {}
local connections = {}
local extraDrawings = {}
local hookErrored = {}
local curAlpha = 1
local frameNo = 0
local frameErrored = false
local lastDrawAt = 0
local frameConn = nil

local chamsFolder = Instance.new("Folder")
chamsFolder.Name = "TokaiChams"
chamsFolder.Parent = (gethui and gethui()) or CoreGui

local function track(conn)
	table.insert(connections, conn)
	return conn
end

local function report(msg)
	if type(Tokai.OnError) == "function" then
		pcall(Tokai.OnError, tostring(msg))
	elseif not Tokai.Quiet then
		warn("[絶対空眼Tokaihub] " .. tostring(msg))
	end
end

local function hookCall(name, fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, a, b = pcall(fn, ...)
	if ok then return a, b end
	if not hookErrored[name] then
		hookErrored[name] = true
		report(name .. ": " .. tostring(a))
	end
	return nil
end

local function opt(t, key)
	local v = t.settings[key]
	if v ~= nil then return v end
	if t.priority then
		v = Tokai.Priority[key]
		if v ~= nil then return v end
	end
	return Tokai.Config[key]
end

local function rainbowColor()
	return Color3.fromHSV((os.clock() * Tokai.Config.RainbowSpeed) % 1, 1, 1)
end

local function outlineColor()
	if Tokai.Config.RainbowOutline then return rainbowColor() end
	return Tokai.Config.OutlineColor
end

local function getDrawing(t, key, kind)
	local d = t.draw[key]
	if not d then
		d = Drawing.new(kind)
		d.Visible = false
		t.draw[key] = d
	end
	return d
end

local function paint(d, props, opacity)
	for k, v in pairs(props) do d[k] = v end
	d.Transparency = (opacity or 1) * curAlpha
	d.Visible = true
	return d
end

local function resetDrawings(t)
	for _, d in pairs(t.draw) do d.Visible = false end
end

local function stackText(t, prefix, lines, x, y, step, color, font, size, bold, outline, opacity)
	for i, line in ipairs(lines) do
		local txt, col = line, color
		if type(line) == "table" then
			txt = line.text
			col = line.color or color
		end
		local props = {
			Text = txt,
			Position = Vector2.new(x, y),
			Size = size,
			Color = col,
			Center = true,
			Outline = outline,
			OutlineColor = outlineColor(),
			Font = font,
		}
		paint(getDrawing(t, prefix .. i, "Text"), props, opacity)
		if bold then
			props.Position = Vector2.new(x + 1, y)
			paint(getDrawing(t, prefix .. i .. "b", "Text"), props, opacity)
		end
		y = y + step
	end
end

local function scanBones(t)
	t.bones = {}
	if not t.model then return end
	local custom = hookCall("GetBones", Tokai.GetBones, t.model)
	if type(custom) == "table" then
		for _, pair in ipairs(custom) do
			if type(pair) == "table" and typeof(pair[1]) == "Instance" and typeof(pair[2]) == "Instance"
				and pair[1]:IsA("BasePart") and pair[2]:IsA("BasePart") then
				table.insert(t.bones, { pair[1], pair[2] })
			end
		end
		return
	end
	for _, m in ipairs(t.model:GetDescendants()) do
		if m:IsA("Motor6D") and m.Part0 and m.Part1 then
			table.insert(t.bones, { m.Part0, m.Part1 })
		end
	end
end

local function newTarget(key, data)
	local t = {
		key = key,
		player = data.player,
		model = data.model,
		name = data.name or "",
		display = data.display or data.name or "",
		color = data.color,
		colorDynamic = data.colorDynamic,
		isEnabled = data.isEnabled,
		group = data.group,
		primaryPart = data.primaryPart,
		renderInNil = data.renderInNil,
		addition = data.addition,
		faceCamera = data.faceCamera,
		size = data.size,
		shift = data.shift,
		settings = data.settings or {},
		draw = {},
		bones = {},
		conns = {},
		highlight = nil,
		disabled = false,
		priority = false,
		last = nil,
	}
	targets[key] = t
	scanBones(t)
	return t
end

local function destroyTarget(key)
	local t = targets[key]
	if not t then return end
	for _, c in ipairs(t.conns) do c:Disconnect() end
	for _, d in pairs(t.draw) do d:Remove() end
	if t.highlight then t.highlight:Destroy() end
	targets[key] = nil
	hookCall("OnTargetRemoved", Tokai.OnTargetRemoved, key)
end

local function localOrigin(cam)
	local custom = hookCall("GetLocalRoot", Tokai.GetLocalRoot)
	if typeof(custom) == "Vector3" then return custom end
	if typeof(custom) == "Instance" and custom:IsA("BasePart") then return custom.Position end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return root and root.Position or cam.CFrame.Position
end

local function pickRoot(t, model)
	local pp = t.primaryPart
	if type(pp) == "string" then
		local p = model:FindFirstChild(pp, true)
		if p and p:IsA("BasePart") then return p end
	elseif type(pp) == "function" then
		local p = hookCall("PrimaryPart", pp, model)
		if typeof(p) == "Instance" and p:IsA("BasePart") then return p end
	end

	local hr = hookCall("GetRoot", Tokai.GetRoot, model)
	if typeof(hr) == "Instance" and hr:IsA("BasePart") then return hr end

	if model:IsA("BasePart") then return model end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then return hrp end
	if model:IsA("Model") and model.PrimaryPart then return model.PrimaryPart end
	return model:FindFirstChildWhichIsA("BasePart")
end

local function healthOf(model)
	local hp, maxhp = hookCall("GetHealth", Tokai.GetHealth, model)
	if type(hp) ~= "number" then return 100, 100 end
	if type(maxhp) ~= "number" then maxhp = 100 end
	return hp, math.max(maxhp, 1)
end

local function refreshCharacter(t)
	local ch = hookCall("GetCharacter", Tokai.GetCharacter, t.player)
	if typeof(ch) ~= "Instance" then ch = nil end
	if ch ~= t.model then
		t.model = ch
		scanBones(t)
	end
end

local function classify(t, cam, origin)
	if t.disabled then return nil end
	if t.group and Tokai.Groups[t.group] == false then return nil end

	local model = t.model
	if not model then return nil end
	if not model.Parent and not t.renderInNil then return nil end
	if opt(t, "PartsOnly") and t.player then return nil end

	if t.isEnabled and hookCall("IsEnabled", t.isEnabled, model) == false then return nil end
	if hookCall("Filter", Tokai.Filter, model, t.player) == false then return nil end

	local root = pickRoot(t, model)
	if not root then return nil end

	local hp, maxhp = healthOf(model)
	if hp <= 0 and not opt(t, "ShowDead") then return nil end

	local dist = (root.Position - origin).Magnitude
	local maxD = t.player and opt(t, "MaxDistance") or opt(t, "ObjectMaxDistance")
	if dist > maxD then return nil end

	return { root = root, dist = dist, hp = hp, maxhp = maxhp }
end

local function boundsOf(t, root, model, cam)
	local cf, size
	if t.size then
		cf = root.CFrame * t.shift
		if t.faceCamera then
			cf = CFrame.new(cf.Position, cam.CFrame.Position)
		end
		size = t.size
	else
		local hcf, hsize = hookCall("GetBounds", Tokai.GetBounds, model)
		if typeof(hcf) == "CFrame" and typeof(hsize) == "Vector3" then
			cf, size = hcf, hsize
		elseif model:IsA("BasePart") then
			cf, size = model.CFrame, model.Size
		elseif model:IsA("Model") then
			local ok, c, s = pcall(model.GetBoundingBox, model)
			if not ok then return nil end
			cf, size = c, s
		else
			return nil
		end
	end

	local cap = Tokai.Config.MaxBoxSize
	size = Vector3.new(math.min(size.X, cap.X), math.min(size.Y, cap.Y), math.min(size.Z, cap.Z))
	return cf, size
end

local function cornerPoints(cf, size, cam)
	local pts = {}
	for i, s in ipairs(CORNERS) do
		pts[i] = cam:WorldToViewportPoint((cf * CFrame.new(s[1] * size.X * 0.5, s[2] * size.Y * 0.5, s[3] * size.Z * 0.5)).Position)
	end
	return pts
end

local function rectFrom(pts)
	if not pts then return nil end
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local any = false
	for _, p in ipairs(pts) do
		if p.Z > 0 then
			any = true
			minX = math.min(minX, p.X); minY = math.min(minY, p.Y)
			maxX = math.max(maxX, p.X); maxY = math.max(maxY, p.Y)
		end
	end
	if not any then return nil end
	return minX, minY, maxX, maxY
end

local function fadeAlpha(dist, maxDist, factor)
	factor = math.max(factor, 1)
	return 1 - math.clamp((dist - (maxDist - factor)) / factor, 0, 1)
end

local function healthLerp(t, pct)
	return opt(t, "DyingColor"):Lerp(opt(t, "HealthyColor"), pct)
end


local function colorFor(t, part)
	if Tokai.Highlighted ~= nil and t.key == Tokai.Highlighted then
		return opt(t, "HighlightColor")
	end
	if t.colorDynamic then
		local c = hookCall("ColorDynamic", t.colorDynamic, t.model)
		if typeof(c) == "Color3" then return c end
	end
	if t.color then return t.color end
	local g = hookCall("GetColor", Tokai.GetColor, t.model, t.player)
	if typeof(g) == "Color3" then return g end
	if opt(t, "Rainbow") or (part and opt(t, "Rainbow" .. part)) then
		return rainbowColor()
	end
	return opt(t, "Color")
end

local function syncChams(t, show, fillOverride)
	local hl = t.highlight
	if not show then
		if hl then hl.Enabled = false end
		return
	end
	if not hl then
		hl = Instance.new("Highlight")
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = chamsFolder
		t.highlight = hl
	end
	hl.Adornee = t.model
	hl.FillColor = fillOverride or opt(t, "ChamsFillColor")
	hl.FillTransparency = opt(t, "ChamsFillTransparency")
	hl.OutlineColor = opt(t, "ChamsRainbowOutline") and rainbowColor() or opt(t, "ChamsOutlineColor")
	hl.OutlineTransparency = opt(t, "ChamsOutlineTransparency")
	hl.Enabled = true
end

local function tracerOrigin(mode, vp)
	if mode == "Mouse" then return UIS:GetMouseLocation() end
	if mode == "Middle" or mode == "Center" then return vp * 0.5 end
	if mode == "Top" then return Vector2.new(vp.X * 0.5, 0) end
	return Vector2.new(vp.X * 0.5, vp.Y)
end

local function hasHealth(t)
	if t.player then return true end
	if Tokai.GetHealth ~= nil and Tokai.GetHealth ~= defaultGetHealth then return true end
	return t.model ~= nil and t.model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function weaponOf(t)
	local w = hookCall("GetWeapon", Tokai.GetWeapon, t.model)
	if w ~= nil then return tostring(w) end
	return nil
end

local function additionText(t)
	local a = t.addition
	if type(a) == "function" then
		local s = hookCall("Addition", a, t.model)
		if s ~= nil then return tostring(s) end
		return nil
	end
	if a ~= nil then return tostring(a) end
	return nil
end

local function displayName(t)
	local nm = opt(t, "DisplayName") and t.display or t.name
	local custom = hookCall("FormatName", Tokai.FormatName, t.model, t.player, nm)
	if type(custom) == "string" then nm = custom end
	local maxLen = opt(t, "MaxNameLength")
	if maxLen > 0 and #nm > maxLen then nm = nm:sub(1, maxLen) end
	return nm
end

local function distanceText(t, studs)
	local custom = hookCall("FormatDistance", Tokai.FormatDistance, studs)
	if type(custom) == "string" then return custom end
	if opt(t, "Meters") then
		return string.format("%dm", math.floor(studs * STUD_TO_METER))
	end
	return string.format("%dst", math.floor(studs))
end

local function rotate2(v, r)
	local c, s = math.cos(r), math.sin(r)
	return Vector2.new(c * v.X - s * v.Y, s * v.X + c * v.Y)
end

local function arrowDirection(cam, pos)
	local _, yaw, roll = cam.CFrame:ToOrientation()
	local flat = CFrame.Angles(0, yaw, roll) + cam.CFrame.Position
	local obj = flat:PointToObjectSpace(pos)
	local angle = math.atan2(obj.Z, obj.X)
	return Vector2.new(math.cos(angle), math.sin(angle))
end

local function drawArrow(t, cam, pos, color, ts, font)
	local vp = cam.ViewportSize
	local dir = arrowDirection(cam, pos)
	local size = opt(t, "OffScreenArrowSize")

	local p = vp * 0.5 + dir * opt(t, "OffScreenArrowRadius")
	p = Vector2.new(math.clamp(p.X, 25, vp.X - 25), math.clamp(p.Y, 25, vp.Y - 25))
	local b = p - rotate2(dir, 0.45) * size
	local c = p - rotate2(dir, -0.45) * size
	local op = opt(t, "OffScreenArrowOpacity")

	local outline = getDrawing(t, "arrowOutline", "Triangle")
	local fill = getDrawing(t, "arrow", "Triangle")
	if opt(t, "OffScreenArrowOutline") then
		paint(outline, {
			PointA = p, PointB = b, PointC = c,
			Color = outlineColor(), Thickness = 3, Filled = false,
		}, op)
	end
	paint(fill, {
		PointA = p, PointB = b, PointC = c,
		Color = color, Filled = true,
	}, op)

	if opt(t, "OffScreenArrowInfo") then
		paint(getDrawing(t, "arrowInfo", "Text"), {
			Text = t.name,
			Position = p - dir * (size + 14),
			Size = ts, Color = color, Center = true,
			Outline = opt(t, "TextOutline"), OutlineColor = outlineColor(), Font = font,
		}, opt(t, "TextTransparency"))
	end
end

local function drawCorners(t, minX, minY, maxX, maxY, color, thick, outlineOn)
	local ratio = opt(t, "CornerRatio")
	local bop = opt(t, "BoxTransparency")
	local cl = opt(t, "CornerLength")
	local cw, ch
	if cl > 0 then
		local len = math.clamp((maxY - minY) - 3, 2, math.max(cl, 20))
		cw = len
		ch = len * 1.5
	else
		cw = (maxX - minX) * ratio
		ch = (maxY - minY) * ratio
	end
	local segs = {
		{ Vector2.new(minX, minY), Vector2.new(minX + cw, minY) },
		{ Vector2.new(minX, minY), Vector2.new(minX, minY + ch) },
		{ Vector2.new(maxX, minY), Vector2.new(maxX - cw, minY) },
		{ Vector2.new(maxX, minY), Vector2.new(maxX, minY + ch) },
		{ Vector2.new(minX, maxY), Vector2.new(minX + cw, maxY) },
		{ Vector2.new(minX, maxY), Vector2.new(minX, maxY - ch) },
		{ Vector2.new(maxX, maxY), Vector2.new(maxX - cw, maxY) },
		{ Vector2.new(maxX, maxY), Vector2.new(maxX, maxY - ch) },
	}
	for i = 1, #segs do
		local edge = getDrawing(t, "cornerEdge" .. i, "Line")
		if outlineOn then
			paint(edge, {
				From = segs[i][1], To = segs[i][2],
				Color = outlineColor(), Thickness = thick + opt(t, "BoxOutlineSize") + 1,
			}, bop)
		end
	end
	for i = 1, #segs do
		paint(getDrawing(t, "corner" .. i, "Line"), {
			From = segs[i][1], To = segs[i][2],
			Color = color, Thickness = thick,
		}, bop)
	end
end

local function drawHeadDot(t, cam, color, thick)
	local head = t.model:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end

	local vp = cam.ViewportSize
	local c = cam:WorldToViewportPoint(head.Position)
	if c.Z <= 0 or c.X < 0 or c.Y < 0 or c.X > vp.X or c.Y > vp.Y then return end

	local hy = head.Size.Y * 0.5
	local top = cam:WorldToViewportPoint((head.CFrame * CFrame.new(0, hy, 0)).Position)
	local bot = cam:WorldToViewportPoint((head.CFrame * CFrame.new(0, -hy, 0)).Position)
	local radius = math.max(math.abs(top.Y - bot.Y) - 3, 1)
	local center = Vector2.new(c.X, c.Y)
	local sides = math.max(3, math.floor(opt(t, "HeadDotSides")))
	local hop = opt(t, "HeadDotTransparency")

	local edge = getDrawing(t, "headDotOutline", "Circle")
	local dot = getDrawing(t, "headDot", "Circle")
	if opt(t, "HeadDotOutline") then
		paint(edge, {
			Position = center, Radius = radius, NumSides = sides,
			Filled = false, Color = outlineColor(), Thickness = thick + 1,
		}, hop)
	end
	paint(dot, {
		Position = center, Radius = radius, NumSides = sides,
		Filled = opt(t, "HeadDotFilled"), Color = color, Thickness = thick,
	}, hop)
end

local function draw2D(t, cam, info, colors, minX, minY, maxX, maxY, ts, font, thick)
	local w, h = maxX - minX, maxY - minY
	local cx = (minX + maxX) * 0.5
	local hp, maxhp, dist = info.hp, info.maxhp, info.dist
	local bold = opt(t, "Bold")
	local outline = opt(t, "TextOutline")
	local gap = opt(t, "TextOffset")
	local top_ = opt(t, "TextTransparency")
	local bop = opt(t, "BoxTransparency")

	local tsz = ts
	if opt(t, "NameResize") then
		local meters = dist * STUD_TO_METER
		tsz = math.max(ts - meters * opt(t, "ResizeWeight"), opt(t, "MinTextSize"))
		tsz = math.min(tsz, ts)
	end

	local style = opt(t, "BoxStyle")
	local fill = getDrawing(t, "boxFill", "Square")
	local boxOutline = getDrawing(t, "boxOutline", "Square")
	local box = getDrawing(t, "box", "Square")
	if opt(t, "BoxFill") then
		local fillColor = opt(t, "BoxFillRainbow") and rainbowColor() or (opt(t, "BoxFillSameColor") and colors.box or opt(t, "BoxFillColor"))
		paint(fill, {
			Position = Vector2.new(minX, minY), Size = Vector2.new(w, h),
			Color = fillColor, Filled = true,
		}, opt(t, "BoxFillTransparency"))
	end
	if opt(t, "Box") and style ~= "ThreeD" and style ~= "Quad" then
		if style == "Corner" then
			drawCorners(t, minX, minY, maxX, maxY, colors.box, thick, opt(t, "BoxOutline"))
		else
			if opt(t, "BoxOutline") then
				paint(boxOutline, {
					Position = Vector2.new(minX - 1, minY - 1), Size = Vector2.new(w + 2, h + 2),
					Color = outlineColor(), Thickness = thick + opt(t, "BoxOutlineSize"), Filled = false,
				}, bop)
			end
			paint(box, {
				Position = Vector2.new(minX, minY), Size = Vector2.new(w, h),
				Color = colors.box, Thickness = thick, Filled = false,
			}, bop)
		end
	end

	local pct = math.clamp(hp / maxhp, 0, 1)
	local side = opt(t, "HealthSide")
	local horizontal = (side == "Top" or side == "Bottom")
	local hOff = opt(t, "HealthOffset")
	local hbt = math.max(opt(t, "HealthBarThickness"), 1)
	local hop = opt(t, "HealthBarTransparency")
	local hColor = healthLerp(t, pct)
	local tx, ty

	if horizontal then
		local by = (side == "Top") and (minY - hOff) or (maxY + hOff)
		if opt(t, "HealthBar") and hasHealth(t) then
			paint(getDrawing(t, "hpBg", "Square"), {
				Position = Vector2.new(minX - 1, by - 1), Size = Vector2.new(w + 2, hbt + 2),
				Color = outlineColor(), Filled = true,
			}, hop)
			paint(getDrawing(t, "hpFill", "Square"), {
				Position = Vector2.new(minX, by), Size = Vector2.new(w * pct, hbt),
				Color = hColor, Filled = true,
			}, hop)
		end
		tx, ty = maxX + 4, by
	else
		local bx = (side == "Right") and (maxX + hOff) or (minX - hOff)
		if opt(t, "HealthBar") and hasHealth(t) then
			paint(getDrawing(t, "hpBg", "Square"), {
				Position = Vector2.new(bx - hbt * 0.5 - 1, minY - 1), Size = Vector2.new(hbt + 2, h + 2),
				Color = outlineColor(), Filled = true,
			}, hop)
			paint(getDrawing(t, "hpFill", "Square"), {
				Position = Vector2.new(bx - hbt * 0.5, minY + h * (1 - pct)), Size = Vector2.new(hbt, h * pct),
				Color = hColor, Filled = true,
			}, hop)
		end
		tx = (side == "Right") and (bx + 4) or (bx - 4)
		ty = minY + h * (1 - pct)
	end
	if opt(t, "HealthText") and hasHealth(t) then
		paint(getDrawing(t, "hpText", "Text"), {
			Text = tostring(math.floor(hp)) .. tostring(opt(t, "HealthSuffix")),
			Position = Vector2.new(tx, ty - tsz * 0.5),
			Size = tsz - 2, Color = opt(t, "HealthTextColor"),
			Center = true, Outline = outline, OutlineColor = outlineColor(), Font = font,
		}, top_)
	end

	if opt(t, "ArmorBar") then
		local armor, maxArmor = hookCall("GetArmor", Tokai.GetArmor, t.model)
		if type(armor) == "number" then
			local mx = type(maxArmor) == "number" and maxArmor or 100
			local apct = math.clamp(armor / math.max(mx, 1), 0, 1)
			local ax = (side == "Left" or horizontal) and (maxX + 3) or (minX - 3)
			paint(getDrawing(t, "amBg", "Square"), {
				Position = Vector2.new(ax - 1, minY - 1), Size = Vector2.new(4, h + 2),
				Color = outlineColor(), Filled = true,
			}, hop)
			paint(getDrawing(t, "amFill", "Square"), {
				Position = Vector2.new(ax, minY + h * (1 - apct)), Size = Vector2.new(2, h * apct),
				Color = opt(t, "ArmorColor"), Filled = true,
			}, hop)
		end
	end

	local top = {}
	if opt(t, "Name") then
		local nm = displayName(t)
		if opt(t, "NameHealth") then nm = nm .. " [" .. math.floor(hp) .. "]" end
		table.insert(top, nm)
	end
	stackText(t, "top", top, cx, minY - tsz - gap, -tsz, colors.text, font, tsz, bold, outline, top_)

	local bottom = {}
	if opt(t, "Distance") then
		table.insert(bottom, { text = distanceText(t, dist), color = opt(t, "DistanceColor") })
	end
	if opt(t, "Speed") then
		table.insert(bottom, string.format("%d st/s", math.floor(info.root.AssemblyLinearVelocity.Magnitude)))
	end
	local weapon = opt(t, "Weapon") and weaponOf(t) or nil
	local weaponRight = opt(t, "WeaponSide") == "Right"
	if weapon and not weaponRight then table.insert(bottom, weapon) end
	local add = additionText(t)
	if add then table.insert(bottom, add) end
	stackText(t, "bot", bottom, cx, maxY + gap, tsz, colors.bottom, font, tsz - 1, bold, outline, top_)

	if weapon and weaponRight then
		paint(getDrawing(t, "weaponSide", "Text"), {
			Text = weapon,
			Position = Vector2.new(maxX + 6, minY + h * 0.5 - tsz * 0.5),
			Size = tsz - 1, Color = colors.bottom,
			Center = false, Outline = outline, OutlineColor = outlineColor(), Font = font,
		}, top_)
	end

	local tracerEdge = getDrawing(t, "tracerOutline", "Line")
	local tracerLine = getDrawing(t, "tracer", "Line")
	if opt(t, "Tracer") then
		local from = tracerOrigin(opt(t, "TracerOrigin"), cam.ViewportSize)
		local to = Vector2.new(cx, maxY)
		local top2 = opt(t, "TracerTransparency")
		if opt(t, "TracerOutline") then
			paint(tracerEdge, {
				From = from, To = to, Color = outlineColor(), Thickness = thick + 2,
			}, top2)
		end
		paint(tracerLine, {
			From = from, To = to, Color = colors.tracer, Thickness = thick,
		}, top2)
	end
end

local function drawBox3D(t, pts, color, thick)
	for i, e in ipairs(EDGES) do
		local a, b = pts[e[1]], pts[e[2]]
		if a.Z > 0 and b.Z > 0 then
			paint(getDrawing(t, "edge" .. i, "Line"), {
				From = Vector2.new(a.X, a.Y),
				To = Vector2.new(b.X, b.Y),
				Color = color, Thickness = thick,
			}, opt(t, "BoxTransparency"))
		end
	end
end

local function v2(p)
	return Vector2.new(p.X, p.Y)
end

local function fillQuad(t, key, a, b, c, d, color, opacity)
	paint(getDrawing(t, key .. "a", "Triangle"), {
		PointA = a, PointB = b, PointC = c, Color = color, Filled = true,
	}, opacity)
	paint(getDrawing(t, key .. "b", "Triangle"), {
		PointA = a, PointB = c, PointC = d, Color = color, Filled = true,
	}, opacity)
end

local function drawQuadBox(t, pts, color, thick)
	local bop = opt(t, "BoxTransparency")
	if opt(t, "BoxFill") then
		local fillColor = opt(t, "BoxFillRainbow") and rainbowColor() or (opt(t, "BoxFillSameColor") and color or opt(t, "BoxFillColor"))
		for fi, f in ipairs(QUAD_FACES) do
			local a, b, c, d = pts[f[1]], pts[f[2]], pts[f[3]], pts[f[4]]
			if a.Z > 0 and b.Z > 0 and c.Z > 0 and d.Z > 0 then
				fillQuad(t, "qf" .. fi, v2(a), v2(b), v2(c), v2(d), fillColor, opt(t, "BoxFillTransparency"))
			end
		end
	end
	if opt(t, "BoxOutline") then
		for i, e in ipairs(EDGES) do
			local a, b = pts[e[1]], pts[e[2]]
			if a.Z > 0 and b.Z > 0 then
				paint(getDrawing(t, "qo" .. i, "Line"), {
					From = v2(a), To = v2(b), Color = outlineColor(), Thickness = thick + opt(t, "BoxOutlineSize"),
				}, bop)
			end
		end
	end
	for i, e in ipairs(EDGES) do
		local a, b = pts[e[1]], pts[e[2]]
		if a.Z > 0 and b.Z > 0 then
			paint(getDrawing(t, "qe" .. i, "Line"), {
				From = v2(a), To = v2(b), Color = color, Thickness = thick,
			}, bop)
		end
	end
end

local function drawQuadChams(t, cam, fillColor, outlineCol, fallbackPts)
	local thick = opt(t, "ChamsThickness")
	local fillOp = 1 - opt(t, "ChamsFillTransparency")
	local outOp = 1 - opt(t, "ChamsOutlineTransparency")
	local filled = opt(t, "ChamsFilled")

	local boxes = {}
	for _, part in ipairs(t.model:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Transparency < 1 then
			table.insert(boxes, cornerPoints(part.CFrame, part.Size, cam))
		end
	end
	if #boxes == 0 and fallbackPts then
		table.insert(boxes, fallbackPts)
	end

	for idx, pts in ipairs(boxes) do
		if filled then
			for fi, f in ipairs(QUAD_FACES) do
				local a, b, c, d = pts[f[1]], pts[f[2]], pts[f[3]], pts[f[4]]
				if a.Z > 0 and b.Z > 0 and c.Z > 0 and d.Z > 0 then
					fillQuad(t, "cf" .. idx .. "_" .. fi, v2(a), v2(b), v2(c), v2(d), fillColor, fillOp)
				end
			end
		end
		for ei, e in ipairs(EDGES) do
			local a, b = pts[e[1]], pts[e[2]]
			if a.Z > 0 and b.Z > 0 then
				paint(getDrawing(t, "ce" .. idx .. "_" .. ei, "Line"), {
					From = v2(a), To = v2(b), Color = outlineCol, Thickness = thick,
				}, outOp)
			end
		end
	end
end
local function drawSkeleton(t, cam, color, thick)
	local op = opt(t, "SkeletonTransparency")
	for i, pair in ipairs(t.bones) do
		local pa = cam:WorldToViewportPoint(pair[1].Position)
		local pb = cam:WorldToViewportPoint(pair[2].Position)
		if pa.Z > 0 and pb.Z > 0 then
			paint(getDrawing(t, "bone" .. i, "Line"), {
				From = Vector2.new(pa.X, pa.Y),
				To = Vector2.new(pb.X, pb.Y),
				Color = color, Thickness = thick,
			}, op)
		end
	end
end

local function drawChinaHat(t, cam, color, thick)
	local head = t.model:FindFirstChild("Head")
	if not head then return end

	local seg = math.max(3, math.floor(opt(t, "ChinaHatSegments")))
	local r = opt(t, "ChinaHatRadius")
	local base = head.Position + Vector3.new(0, opt(t, "ChinaHatOffset"), 0)

	local topP = cam:WorldToViewportPoint(base + Vector3.new(0, opt(t, "ChinaHatHeight"), 0))
	if topP.Z <= 0 then return end
	local top = Vector2.new(topP.X, topP.Y)
	local alpha = opt(t, "ChinaHatTransparency")

	for i = 1, seg do
		local a1 = (i - 1) / seg * math.pi * 2
		local a2 = i / seg * math.pi * 2
		local p1 = cam:WorldToViewportPoint(base + Vector3.new(math.cos(a1) * r, 0, math.sin(a1) * r))
		local p2 = cam:WorldToViewportPoint(base + Vector3.new(math.cos(a2) * r, 0, math.sin(a2) * r))
		if p1.Z > 0 and p2.Z > 0 then
			local s1 = Vector2.new(p1.X, p1.Y)
			local s2 = Vector2.new(p2.X, p2.Y)
			paint(getDrawing(t, "hatL" .. i, "Line"), {
				From = s1, To = s2, Color = color, Thickness = thick,
			}, alpha)
			paint(getDrawing(t, "hatT" .. i, "Triangle"), {
				PointA = top, PointB = s1, PointC = s2, Color = color, Filled = true,
			}, alpha)
		end
	end
end

local function drawLabel(t, cam, info, colors, ts, font)
	local tpl = opt(t, "Label")
	if type(tpl) ~= "string" or tpl == "" then return end

	local p = cam:WorldToViewportPoint(info.root.Position)
	local vp = cam.ViewportSize
	if p.Z <= 0 or p.X < 0 or p.Y < 0 or p.X > vp.X or p.Y > vp.Y then return end

	local vars = {
		name = displayName(t),
		distance = distanceText(t, info.dist),
		health = tostring(math.floor(info.hp)),
		weapon = weaponOf(t) or "",
		addition = additionText(t) or "",
	}
	local text = tpl:gsub("{(%w+)}", function(k) return vars[k] or "" end)

	paint(getDrawing(t, "label", "Text"), {
		Text = text, Position = Vector2.new(p.X, p.Y), Size = ts, Color = colors.text,
		Center = true, Outline = opt(t, "TextOutline"), OutlineColor = outlineColor(), Font = font,
	}, opt(t, "TextTransparency"))
end

local function drawTarget(t, cam, info)
	local ts = opt(t, "TextSize")
	local font = opt(t, "Font")
	local thick = opt(t, "Thickness")
	local vp = cam.ViewportSize

	curAlpha = opt(t, "Fade") and fadeAlpha(info.dist, opt(t, "MaxDistance"), opt(t, "FadeFactor")) or 1

	local base = colorFor(t, nil)
	local colors = {
		base = base,
		box = colorFor(t, "Box"),
		tracer = colorFor(t, "Tracer"),
		text = colorFor(t, "Text"),
	}
	local rainbowText = opt(t, "Rainbow") or opt(t, "RainbowText")
	colors.bottom = rainbowText and colors.text or Color3.new(1, 1, 1)

	local pct = math.clamp(info.hp / info.maxhp, 0, 1)
	local fillOverride = nil
	if opt(t, "ChamsHealthColor") and hasHealth(t) then
		fillOverride = healthLerp(t, pct)
	elseif opt(t, "RainbowChams") then
		fillOverride = rainbowColor()
	end
	local quadChams = opt(t, "ChamsStyle") == "Quad"
	syncChams(t, opt(t, "Chams") and not quadChams, fillOverride)

	local cf, size = boundsOf(t, info.root, t.model, cam)
	local pts = cf and cornerPoints(cf, size, cam) or nil
	local minX, minY, maxX, maxY = rectFrom(pts)
	if minX ~= nil and t.player and opt(t, "WidthBoundary") > 0 then
		local need = (maxY - minY) / opt(t, "WidthBoundary")
		if need > maxX - minX then
			local midX = (minX + maxX) * 0.5
			minX = midX - need * 0.5
			maxX = midX + need * 0.5
		end
	end
	local inView = minX ~= nil and maxX >= 0 and maxY >= 0 and minX <= vp.X and minY <= vp.Y
	info.inView = inView
	info.rect = inView and { minX = minX, minY = minY, maxX = maxX, maxY = maxY } or nil

	if inView then
		draw2D(t, cam, info, colors, minX, minY, maxX, maxY, ts, font, thick)
	elseif opt(t, "OffScreenArrow") then
		drawArrow(t, cam, info.root.Position, base, ts, font)
	end

	local style = opt(t, "BoxStyle")
	if pts and (opt(t, "Box3D") or (opt(t, "Box") and style == "ThreeD")) then
		drawBox3D(t, pts, colors.box, thick)
	end
	if pts and opt(t, "Box") and style == "Quad" then
		drawQuadBox(t, pts, colors.box, thick)
	end
	if opt(t, "Chams") and quadChams then
		local outlineCol = opt(t, "ChamsRainbowOutline") and rainbowColor() or opt(t, "ChamsOutlineColor")
		drawQuadChams(t, cam, fillOverride or opt(t, "ChamsFillColor"), outlineCol, pts)
	end
	if opt(t, "HeadDot") then drawHeadDot(t, cam, opt(t, "RainbowHeadDot") and rainbowColor() or base, thick) end
	if opt(t, "Skeleton") then
		local sk = opt(t, "RainbowSkeleton") and rainbowColor() or (opt(t, "SkeletonSameColor") and base or opt(t, "SkeletonColor"))
		drawSkeleton(t, cam, sk, opt(t, "SkeletonThickness"))
	end
	if opt(t, "Snapline") then
		local rp = cam:WorldToViewportPoint(info.root.Position)
		if rp.Z > 0 then
			paint(getDrawing(t, "snapline", "Line"), {
				From = tracerOrigin(opt(t, "TracerOrigin"), vp),
				To = Vector2.new(rp.X, rp.Y),
				Color = base, Thickness = thick,
			}, opt(t, "TracerTransparency"))
		end
	end
	if opt(t, "ChinaHat") then drawChinaHat(t, cam, base, thick) end
	drawLabel(t, cam, info, colors, ts, font)
end

local function hideAll()
	for _, t in pairs(targets) do
		resetDrawings(t)
		syncChams(t, false)
		t.last = nil
	end
end

local function drawAll(cam)
	local origin = localOrigin(cam)

	local list = {}
	for _, t in pairs(targets) do
		if t.player then refreshCharacter(t) end
		local info = classify(t, cam, origin)
		if info then table.insert(list, { t = t, info = info }) end
	end

	local limit = Tokai.Config.NearestLimit
	if limit > 0 and #list > limit then
		table.sort(list, function(a, b) return a.info.dist < b.info.dist end)
		for i = #list, limit + 1, -1 do table.remove(list, i) end
	end

	local active = {}
	for _, e in ipairs(list) do active[e.t] = e.info end

	for _, t in pairs(targets) do
		resetDrawings(t)
		local info = active[t]
		t.last = info
		if info then
			local ok, err = pcall(drawTarget, t, cam, info)
			if ok then
				hookCall("OnTargetDrawn", Tokai.OnTargetDrawn, t.key, cam, info)
			elseif not t.errored then
				t.errored = true
				report(t.name .. ": " .. tostring(err))
			end
		else
			syncChams(t, false)
		end
	end
end

local function frame()
	local cam = Workspace.CurrentCamera
	if not cam then return end

	frameNo = frameNo + 1
	hookCall("OnFrameBegin", Tokai.OnFrameBegin, cam)

	local now = os.clock()
	local step = math.clamp(math.floor(Tokai.Config.ThrottleStep), 2, 4)
	local skipThrottle = Tokai.Config.Throttle and (frameNo % step ~= 0)
	local skipRate = Tokai.Config.RefreshRate > 0 and (now - lastDrawAt) < Tokai.Config.RefreshRate
	local skip = skipThrottle or skipRate

	if not Tokai.Enabled then
		hideAll()
	elseif not skip then
		lastDrawAt = now
		local ok, err = pcall(drawAll, cam)
		if not ok and not frameErrored then
			frameErrored = true
			report("frame: " .. tostring(err))
		end
	end

	hookCall("OnFrameEnd", Tokai.OnFrameEnd, cam)
end

local function bindFrame()
	if frameConn then frameConn:Disconnect() end
	local mode = UPDATE_MODES[Tokai.UpdateMode] and Tokai.UpdateMode or "RenderStepped"
	frameConn = RunService[mode]:Connect(frame)
	return frameConn
end

function Tokai:Enable(state)
	self.Enabled = state and true or false
end

function Tokai:SetUpdateMode(mode)
	if not UPDATE_MODES[mode] then
		return false, "mode phải là RenderStepped, Heartbeat hoặc Stepped"
	end
	self.UpdateMode = mode
	bindFrame()
	return true
end

function Tokai:Add(instance, opts)
	if typeof(instance) ~= "Instance" or targets[instance] then return end
	opts = opts or {}

	local name = opts.Name
	if type(name) == "function" then name = name(instance) end
	name = name or instance.Name

	local group = opts.Group
	local isEnabled = nil
	if type(opts.IsEnabled) == "string" then
		group = group or opts.IsEnabled
	elseif type(opts.IsEnabled) == "function" then
		isEnabled = opts.IsEnabled
	end

	local settings = {}
	for k, v in pairs(opts.Settings or {}) do settings[k] = v end
	if opts.Label ~= nil then settings.Label = opts.Label end

	local t = newTarget(instance, {
		model = instance,
		name = name,
		display = name,
		color = opts.Color,
		colorDynamic = opts.ColorDynamic,
		isEnabled = isEnabled,
		group = group,
		primaryPart = opts.PrimaryPart,
		renderInNil = opts.RenderInNil,
		addition = opts.Addition,
		settings = settings,
	})
	if opts.Size then
		t.size = opts.Size
		t.shift = opts.BoxShift or CFrame.new(0, -1.5, 0)
		t.faceCamera = opts.FaceCamera and true or false
	end

	hookCall("OnTargetAdded", Tokai.OnTargetAdded, instance)
end

function Tokai:AddListener(parent, opts)
	if typeof(parent) ~= "Instance" then return end
	opts = opts or {}

	local function accept(inst)
		if opts.Type and not inst:IsA(opts.Type) then return false end
		if opts.Name and inst.Name ~= opts.Name then return false end
		if opts.Validator and not opts.Validator(inst) then return false end
		return true
	end

	local function tryAdd(inst)
		if typeof(inst) ~= "Instance" or targets[inst] then return end
		local okA, pass = pcall(accept, inst)
		if not okA or not pass then return end

		local color = opts.Color
		if type(color) == "function" then
			local okC, c = pcall(color, inst)
			color = okC and c or nil
		end
		local name = opts.CustomName
		if type(name) == "function" then
			local okN, n = pcall(name, inst)
			name = okN and n or nil
		end

		Tokai:Add(inst, {
			Name = name or inst.Name,
			Color = color,
			ColorDynamic = opts.ColorDynamic,
			Group = opts.Group,
			IsEnabled = opts.IsEnabled,
			PrimaryPart = opts.PrimaryPart,
			Size = opts.Size,
			BoxShift = opts.BoxShift,
			FaceCamera = opts.FaceCamera,
			RenderInNil = opts.RenderInNil,
			Addition = opts.Addition,
			Label = opts.Label,
			Settings = opts.Settings,
		})
		if opts.OnAdded then
			task.spawn(opts.OnAdded, inst)
		end
	end

	local addSignal = opts.Recursive and parent.DescendantAdded or parent.ChildAdded
	local removeSignal = opts.Recursive and parent.DescendantRemoving or parent.ChildRemoved
	track(addSignal:Connect(tryAdd))
	track(removeSignal:Connect(function(inst) Tokai:Remove(inst) end))

	local existing = opts.Recursive and parent:GetDescendants() or parent:GetChildren()
	for _, inst in ipairs(existing) do tryAdd(inst) end
end

function Tokai:AddEntities(opts)
	opts = opts or {}
	local custom = opts.Validator
	local o = {}
	for k, v in pairs(opts) do o[k] = v end
	o.Type = "Model"
	o.Recursive = true
	o.Validator = function(inst)
		if not inst:FindFirstChildOfClass("Humanoid") then return false end
		if Players:GetPlayerFromCharacter(inst) then return false end
		if custom then return custom(inst) end
		return true
	end
	self:AddListener(Workspace, o)
end

function Tokai:Clear(players)
	for key in pairs(targets) do
		local isPlayer = typeof(key) == "Instance" and key:IsA("Player")
		if players or not isPlayer then
			destroyTarget(key)
		end
	end
end

function Tokai:Remove(instance)
	destroyTarget(instance)
end

function Tokai:SetObjectEnabled(instance, state)
	local t = targets[instance]
	if t then t.disabled = not state end
end

function Tokai:SetSettings(key, settings)
	local t = targets[key]
	if t then t.settings = settings or {} end
end
Tokai.SetPlayerSettings = Tokai.SetSettings

function Tokai:SetPriority(key, state)
	local t = targets[key]
	if t then t.priority = state and true or false end
end

function Tokai:Highlight(instance)
	self.Highlighted = instance
end

function Tokai:SetGroup(name, state)
	self.Groups[name] = state
end

function Tokai:GetInfo(key)
	local t = targets[key]
	return t and t.last or nil
end

function Tokai:NewDrawing(kind)
	local d = Drawing.new(kind)
	d.Visible = false
	table.insert(extraDrawings, d)
	return d
end

local function colorToTable(c)
	return {
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5),
	}
end

function Tokai:Export()
	local out = {}
	for k, v in pairs(self.Config) do
		if typeof(v) == "Color3" then
			out[k] = colorToTable(v)
		elseif type(v) == "number" or type(v) == "string" or type(v) == "boolean" then
			out[k] = v
		end
	end
	return HttpService:JSONEncode(out)
end

function Tokai:Import(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then
		return false, "json không hợp lệ"
	end
	for k, v in pairs(data) do
		local default = self.Config[k]
		if default ~= nil then
			if typeof(default) == "Color3" and type(v) == "table" then
				self.Config[k] = Color3.fromRGB(v[1] or 0, v[2] or 0, v[3] or 0)
			elseif type(default) == type(v) then
				self.Config[k] = v
			end
		end
	end
	return true
end

function Tokai:SaveConfig(name)
	if type(writefile) ~= "function" then
		return false, "executor không có writefile"
	end
	local ok, err = pcall(writefile, self.ConfigPrefix .. tostring(name) .. ".json", self:Export())
	return ok, err
end

function Tokai:LoadConfig(name)
	if type(readfile) ~= "function" then
		return false, "executor không có readfile"
	end
	local ok, data = pcall(readfile, self.ConfigPrefix .. tostring(name) .. ".json")
	if not ok then
		return false, "không đọc được file"
	end
	return self:Import(data)
end

function Tokai:Destroy()
	self.Enabled = false
	self.Destroyed = true
	self.Highlighted = nil
	if frameConn then
		frameConn:Disconnect()
		frameConn = nil
	end
	for _, c in ipairs(connections) do c:Disconnect() end
	connections = {}
	for key in pairs(targets) do destroyTarget(key) end
	for _, d in ipairs(extraDrawings) do pcall(d.Remove, d) end
	extraDrawings = {}
	chamsFolder:Destroy()
	local env = (getgenv and getgenv()) or _G
	if env.TokaiESP == self then env.TokaiESP = nil end
end

local function bindPlayer(p)
	if p == LocalPlayer or targets[p] then return end
	newTarget(p, {
		player = p,
		name = p.Name,
		display = p.DisplayName,
	})
end

local function init()
	for _, p in ipairs(Players:GetPlayers()) do bindPlayer(p) end
	track(Players.PlayerAdded:Connect(bindPlayer))
	track(Players.PlayerRemoving:Connect(function(p) destroyTarget(p) end))
	track(UIS.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed or Tokai.ToggleKey == nil then return end
		if input.KeyCode == Tokai.ToggleKey then
			Tokai:Enable(not Tokai.Enabled)
		end
	end))
	bindFrame()
end

do
	local env = (getgenv and getgenv()) or _G
	local old = env.TokaiESP
	if type(old) == "table" and old ~= Tokai and type(old.Destroy) == "function" then
		pcall(old.Destroy, old)
	end
	env.TokaiESP = Tokai
end

init()
return Tokai
