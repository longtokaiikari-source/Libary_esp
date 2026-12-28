
# Ví dụ

Mỗi ví dụ là một đoạn độc lập. Dòng đầu luôn là lệnh nạp thư viện, bạn có thể đổi sang cách nạp từ GitHub.

## 1. ESP người chơi cơ bản

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.Box = true
ESP.Config.Name = true
ESP.Config.Distance = true
ESP.Config.HealthBar = true
```

## 2. Box Corner, head dot và máu bên phải

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.BoxStyle = "Corner"
ESP.Config.CornerRatio = 0.25
ESP.Config.HeadDot = true
ESP.Config.HealthSide = "Right"
ESP.Config.HealthText = true
ESP.Config.HealthSuffix = " HP"
```

## 3. Xương và chams đổi theo máu

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.Skeleton = true
ESP.Config.SkeletonSameColor = false
ESP.Config.SkeletonColor = Color3.fromRGB(255, 255, 255)
ESP.Config.Chams = true
ESP.Config.ChamsHealthColor = true
```

## 4. Quad box và quad chams

Tốn hiệu năng, nên giới hạn số mục bằng `NearestLimit`.

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.BoxStyle = "Quad"
ESP.Config.BoxFill = true
ESP.Config.BoxFillTransparency = 0.25
ESP.Config.Chams = true
ESP.Config.ChamsStyle = "Quad"
ESP.Config.ChamsFilled = false
ESP.Config.NearestLimit = 10
```

## 5. Tự thêm NPC và loot

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP:AddEntities({
    Group = "NPCs",
    Color = Color3.fromRGB(255, 120, 60),
})

ESP:AddListener(workspace:FindFirstChild("Loot") or workspace, {
    Type = "Model",
    Name = "Chest",
    Group = "Loot",
    Label = "{name} {distance}",
})

ESP:SetGroup("NPCs", false)
```

## 6. Object có box cố định, luôn quay về camera

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP:Add(workspace:FindFirstChild("Dummy"), {
    Name = "Dummy",
    Size = Vector3.new(4, 6, 0),
    BoxShift = CFrame.new(0, -1.5, 0),
    FaceCamera = true,
    Settings = { Skeleton = true, SkeletonThickness = 2 },
})
```

## 7. Focus một người chơi và đổi priority

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

local target = game.Players:GetPlayers()[2]

ESP.Priority.Color = Color3.fromRGB(255, 0, 255)
ESP.Priority.Chams = true
ESP:SetPriority(target, true)
ESP:Highlight(target)
```

`Highlight` đổi màu mục sang `HighlightColor`. `Priority` đè các key còn lại cho mục đó, không ảnh hưởng người khác.

## 8. Chỉnh theo game có hệ thống riêng

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.GetHealth = function(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health, hum.MaxHealth end
    return 100, 100
end

ESP.GetWeapon = function(model)
    local tool = model:FindFirstChildOfClass("Tool")
    return tool and tool.Name or nil
end

ESP.Filter = function(model, player)
    return model.Name ~= "Hidden"
end
```

## 9. Vẽ thêm một dòng chữ mỗi frame

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

local hud = ESP:NewDrawing("Text")
hud.Position = Vector2.new(10, 30)
hud.Size = 14
hud.Color = Color3.new(1, 1, 1)
hud.Outline = true
hud.Visible = true

local watch = game.Players:GetPlayers()[2]

ESP.OnFrameEnd = function(cam)
    local info = ESP:GetInfo(watch)
    hud.Text = info and string.format("%dm", math.floor(info.dist * 0.28)) or "ngoài tầm"
end
```

## 10. Lưu, tải và chia sẻ config

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.BoxStyle = "Corner"
ESP:SaveConfig("main")

ESP:LoadConfig("main")

local preset = ESP:Export()
ESP:Import(preset)
```

## 11. Tốc độ và hiệu năng

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP:SetUpdateMode("Heartbeat")
ESP.Config.RefreshRate = 0.05
ESP.Config.Throttle = true
ESP.Config.ThrottleStep = 3
ESP.Config.NearestLimit = 15
```

Dọn sau khi dùng:

```lua
ESP:Clear()
ESP:Clear(true)
ESP:Destroy()
```
