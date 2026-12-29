-- Tokaihub_ESP_Example.lua
-- Đặt cạnh Tokaihub_ESP.lua trong thư mục workspace của executor.

local UIS = game:GetService("UserInputService")

local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

-- ===== bật các phần cần dùng =====
ESP.Config.Box = true
ESP.Config.WidthBoundary = 1.5
ESP.Config.BoxStyle = "Corner"          -- "Full" | "Corner" | "ThreeD" | "Quad"
ESP.Config.CornerLength = 14
ESP.Config.BoxOutline = true
ESP.Config.OutlineColor = Color3.fromRGB(0, 0, 0)   -- viền chung
ESP.Config.RainbowOutline = false       -- true thì viền đổi cầu vồng
ESP.Config.BoxFill = true
ESP.Config.BoxFillRainbow = false       -- true thì nền box đổi cầu vồng
ESP.Config.BoxFillSameColor = false
ESP.Config.BoxFillColor = Color3.fromRGB(255, 80, 80)
ESP.Config.BoxFillTransparency = 0.2
ESP.Config.HeadDot = true
ESP.Config.RainbowHeadDot = false
ESP.Config.HealthBar = true
ESP.Config.HealthSide = "Left"          -- "Left" | "Right" | "Top" | "Bottom"
ESP.Config.HealthBarThickness = 3
ESP.Config.HealthText = true
ESP.Config.HealthSuffix = " HP"
ESP.Config.Name = true
ESP.Config.Distance = true
ESP.Config.Tracer = true
ESP.Config.TracerOrigin = "Mouse"       -- "Bottom" | "Middle" | "Center" | "Top" | "Mouse"
ESP.Config.Snapline = true
ESP.Config.Skeleton = false
ESP.Config.RainbowSkeleton = false
ESP.Config.OffScreenArrow = true
ESP.Config.OffScreenArrowInfo = true
ESP.Config.NameResize = true
ESP.Config.Fade = true
ESP.Config.Weapon = true
ESP.Config.RainbowText = true
ESP.Config.Chams = false
ESP.Config.ChamsStyle = "Highlight"    -- "Highlight" | "Quad" (Quad vẽ từng part bằng hộp, kiểu Exunys)
ESP.Config.ChamsFilled = false         -- chỉ với ChamsStyle = "Quad": true thì tô mặt
ESP.Config.ChamsThickness = 1
ESP.Config.ChamsRainbowOutline = false
ESP.Config.ChamsHealthColor = true
ESP.Config.RefreshRate = 0
ESP.Config.Throttle = false
ESP.Config.PartsOnly = false            -- true thì ẩn player, chỉ còn object

-- ===== hook theo game của bạn =====
ESP.GetCharacter = function(player)
	return player.Character
end

ESP.GetRoot = function(model)
	return model:FindFirstChild("HumanoidRootPart")
end

ESP.GetArmor = function(model)
	local nv = model:FindFirstChild("Kevlar")
	if nv then return nv.Value, 150 end
	return nil
end

ESP.Filter = function(model, player)
	return model.Name ~= "Hidden"       -- false thì ẩn
end

ESP.FormatDistance = function(studs)
	return string.format("%dm", math.floor(studs * 0.28))
end

ESP.OnTargetAdded = function(instance)
	print("[ESP] thêm:", instance.Name)
end

ESP.OnTargetRemoved = function(key)
	print("[ESP] gỡ:", tostring(key))
end

ESP.OnError = function(msg)
	warn("[ESP lỗi] " .. tostring(msg))
end

-- vẽ thêm thứ riêng bằng NewDrawing, chạy sau mỗi frame
local marker = ESP:NewDrawing("Text")
marker.Text = "ESP on"
marker.Position = Vector2.new(10, 10)
marker.Size = 14
marker.Color = Color3.new(1, 1, 1)
marker.Outline = true
marker.Visible = true

-- ===== tự thêm object =====
-- AddEntities: mọi model có Humanoid trong workspace, trừ nhân vật player
ESP:AddEntities({
	Group = "NPCs",
	Color = Color3.fromRGB(255, 120, 60),
	Validator = function(model)
		return model.Name ~= "Ignored"
	end,
})

-- AddListener: mọi Model tên "Chest" dưới workspace
ESP:AddListener(workspace, {
	Type = "Model",
	Name = "Chest",
	Color = Color3.fromRGB(255, 220, 60),
	Group = "Loot",
	Label = "{name} {distance}",
	IsEnabled = function(model)
		return model:GetAttribute("Locked") ~= true
	end,
})

-- object đơn lẻ: box cố định quanh root, luôn quay về camera
ESP:Add(workspace:FindFirstChild("Dummy"), {
	Name = "Dummy",
	Color = Color3.fromRGB(255, 180, 60),
	Size = Vector3.new(4, 6, 0),
	BoxShift = CFrame.new(0, -1.5, 0),
	FaceCamera = true,
	Settings = { Skeleton = true, HeadDot = true, SkeletonThickness = 2 },
})

-- ===== điều khiển khi chạy =====
-- ESP:SetGroup("NPCs", false)              -- ẩn cả nhóm NPC
-- ESP:SetGroup("NPCs", nil)                -- bật lại
-- ESP:Clear()                              -- gỡ mọi object, giữ player
-- ESP:Clear(true)                          -- gỡ cả player
-- ESP:Highlight(workspace:FindFirstChild("Dummy"))
-- ESP:SetPriority(game.Players:GetPlayers()[2], true)
-- ESP:SetUpdateMode("Heartbeat")           -- RenderStepped | Heartbeat | Stepped
-- local info = ESP:GetInfo(game.Players:GetPlayers()[2])   -- dữ liệu frame gần nhất

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Insert then
		ESP:Enable(not ESP.Enabled)
	end
end)

-- lưu config ra TokaiESP_main.json, tải lại khi chạy lần sau
-- ESP.ConfigPrefix = "Tokai/"          -- đổi tiền tố tên file config
-- ESP:SaveConfig("main")
-- ESP:LoadConfig("main")
