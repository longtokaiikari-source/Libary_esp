
# Hook

Hook là hàm bạn gán lên bảng `ESP`. Thư viện gọi hook đúng lúc đã ghi trong bảng. Không gán thì dùng mặc định hoặc bỏ qua.

| Hook | Gọi khi | Tham số | Trả về | Mặc định |
|---|---|---|---|---|
| `Filter` | mỗi frame, với từng mục | `(model, player)` | `false` để ẩn mục | không lọc |
| `GetCharacter` | mỗi frame, với từng player | `(player)` | Model hoặc `nil` | `player.Character` |
| `GetRoot` | khi chọn root | `(model)` | BasePart hoặc `nil` | HumanoidRootPart, rồi PrimaryPart, rồi BasePart đầu tiên |
| `GetBounds` | khi tính box | `(model)` | `CFrame, Vector3` hoặc `nil` | bounding box của model |
| `GetBones` | khi quét xương | `(model)` | `{ {BasePart, BasePart}, ... }` hoặc `nil` | các Motor6D của model |
| `GetHealth` | mỗi frame | `(model)` | `hp, maxhp` | Humanoid. Không có Humanoid thì không hiện thanh máu, trừ khi gán hook này |
| `GetWeapon` | khi cần tên weapon | `(model)` | string hoặc `nil` | Tool đang cầm |
| `GetArmor` | khi ArmorBar bật | `(model)` | `value, max` hoặc `nil` | attribute hoặc NumberValue tên `Armor` |
| `GetColor` | khi chọn màu | `(model, player)` | Color3 hoặc `nil` | đứng sau màu riêng của mục |
| `FormatName` | khi vẽ tên | `(model, player, name)` | string hoặc `nil` | tên gốc |
| `FormatDistance` | khi vẽ khoảng cách | `(studs)` | string hoặc `nil` | `12m` hoặc `12st` |
| `GetLocalRoot` | mỗi frame | `()` | BasePart, Vector3 hoặc `nil` | HumanoidRootPart của mình, rồi camera |
| `OnTargetAdded` | sau khi `Add` thành công | `(instance)` |  |  |
| `OnTargetRemoved` | khi mục bị gỡ | `(key)` |  | `key` là Player hoặc instance |
| `OnFrameBegin` | đầu mỗi frame | `(cam)` |  | chạy cả khi ESP tắt |
| `OnFrameEnd` | cuối mỗi frame | `(cam)` |  | chạy cả khi ESP tắt, dùng cùng `NewDrawing` |
| `OnTargetDrawn` | sau khi vẽ một mục | `(key, cam, info)` |  | `info` có `inView` và `rect` |
| `OnError` | khi hook hoặc vẽ lỗi | `(message)` |  | không gán thì `warn` một lần |

## Quy tắc

- Hook không cần gán hết. Mỗi hook là độc lập.
- Hook lỗi không làm dừng vòng vẽ. Lỗi được báo qua `OnError`, mỗi hook chỉ báo một lần.
- Nếu hook trả về `nil` hoặc kiểu sai, thư viện dùng giá trị mặc định.

## Lọc và chọn đối tượng

```lua
ESP.Filter = function(model, player)
    return model.Name ~= "Hidden"
end

ESP.GetCharacter = function(player)
    return player.Character
end

ESP.GetRoot = function(model)
    return model:FindFirstChild("HumanoidRootPart")
end
```

`GetCharacter` được gọi mỗi frame, nên game có respawn kiểu khác cũng vẫn theo kịp.

## Máu, giáp, vũ khí

```lua
ESP.GetHealth = function(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        return hum.Health, hum.MaxHealth
    end
    return 100, 100
end

ESP.GetArmor = function(model)
    local nv = model:FindFirstChild("Kevlar")
    if nv then
        return nv.Value, 150
    end
    return nil
end

ESP.GetWeapon = function(model)
    local tool = model:FindFirstChildOfClass("Tool")
    return tool and tool.Name or nil
end
```

Nếu game lưu máu ở chỗ khác Humanoid, `GetHealth` là chỗ duy nhất cần sửa. Thanh máu, chữ máu và điều kiện chết đều đọc từ đây. Mục không có Humanoid chỉ hiện thanh máu khi đã gán `GetHealth`, giống Exunys.

## Màu và chữ

```lua
ESP.GetColor = function(model, player)
    if model.Name == "Boss" then
        return Color3.fromRGB(255, 0, 255)
    end
    return nil
end

ESP.FormatName = function(model, player, name)
    return "[" .. name .. "]"
end

ESP.FormatDistance = function(studs)
    return string.format("%dm", math.floor(studs * 0.28))
end
```

## Hình học

```lua
ESP.GetBounds = function(model)
    local part = model:FindFirstChild("Body")
    if part then
        return part.CFrame, Vector3.new(4, 6, 2)
    end
    return nil
end

ESP.GetBones = function(model)
    local bones = {}
    local head = model:FindFirstChild("Head")
    local torso = model:FindFirstChild("Torso")
    if head and torso then
        table.insert(bones, { head, torso })
    end
    return bones
end
```

`GetBounds` trả về `nil` thì thư viện dùng bounding box của model. `GetBones` trả về `nil` thì dùng các Motor6D.

## Gốc tính khoảng cách

```lua
ESP.GetLocalRoot = function()
    local char = game.Players.LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart") or nil
end
```

Dùng khi bạn xem từ một vật khác, ví dụ đang ngồi xe. Khoảng cách được tính từ gốc này.

## Vòng đời và vẽ thêm

```lua
ESP.OnTargetAdded = function(instance)
    print("thêm", instance.Name)
end

ESP.OnTargetRemoved = function(key)
    print("gỡ", tostring(key))
end

ESP.OnFrameEnd = function(cam)
    -- vẽ thêm bằng ESP:NewDrawing ở đây
end

ESP.OnTargetDrawn = function(key, cam, info)
    if info.inView then
        -- việc riêng cho mục đang nằm trong màn hình
    end
end

ESP.OnError = function(message)
    warn("[ESP] " .. tostring(message))
end
```

## Callback theo từng mục

Truyền trong `opts` lúc `Add` hoặc `AddListener`, không gán lên `ESP`:

| Callback | Trả về | Dùng trong |
|---|---|---|
| `IsEnabled(model)` | bool, `false` để ẩn mục | `Add`, `AddListener` |
| `ColorDynamic(model)` | Color3 | `Add`, `AddListener` |
| `PrimaryPart(model)` | BasePart | `Add`, `AddListener` |
| `Addition(model)` | string | `Add`, `AddListener` |
| `OnAdded(instance)` | không | `AddListener` |

```lua
ESP:Add(workspace.Dummy, {
    IsEnabled = function(model)
        return model:GetAttribute("Alive") ~= false
    end,
    ColorDynamic = function(model)
        return model:GetAttribute("Alive") and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
    end,
})
```
