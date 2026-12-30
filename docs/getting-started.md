
# Bắt đầu

## Yêu cầu

- Executor có `Drawing` (Square, Line, Triangle, Circle, Text) và `Highlight`.
- Không bắt buộc:
  - `gethui`: đặt chams vào chỗ ẩn. Không có thì dùng CoreGui.
  - `getgenv`: chống chạy trùng. Không có thì dùng `_G`.
  - `writefile` và `readfile`: lưu và tải config.
  - `HttpGet`: nạp thư viện trực tiếp từ GitHub.

## Nạp thư viện

Cách 1, từ file local (đặt `Tokaihub_ESP.lua` trong thư mục workspace của executor):

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()
```

Cách 2, nạp trực tiếp từ GitHub:

```lua
local ESP = loadstring(game:HttpGet("https://raw.githubusercontent.com/longtokaiikari-source/Libary_esp/main/Tokaihub_ESP.lua"))()
```

Link trên giả định repo nằm nhánh `main`, file ở thư mục gốc. Nếu khác, sửa lại đường dẫn. Một số executor chặn `HttpGet`, khi đó dùng cách 1.

## ESP đầu tiên

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.Box = true
ESP.Config.Name = true
ESP.Config.Distance = true
ESP.Config.HealthBar = true
```

Player được thêm tự động, không cần gọi `Add`. Đổi `ESP.Config` có hiệu lực ngay ở frame kế tiếp.

## Thêm object

```lua
ESP:Add(workspace.Dummy, {
    Name = "Dummy",
    Color = Color3.fromRGB(255, 200, 0),
})
```

Muốn tự thêm một nhóm object, dùng `AddListener` hoặc `AddEntities`. Xem [API](api.md).

## Bật, tắt và dọn

```lua
ESP:Enable(false)
ESP:Enable(true)
ESP:Destroy()
```

- `Enable(false)` ẩn mọi thứ nhưng giữ các mục, bật lại là hiện lại.
- `ESP.ToggleKey = Enum.KeyCode.Insert` bật hoặc tắt ESP bằng phím. Mặc định không có phím.
- `Destroy()` dừng hẳn, gỡ mọi mục và drawing.

Nạp lại thư viện khi nó đang chạy: bản cũ được `Destroy` tự động, không cần dọn tay.

## Bước tiếp theo

- Chỉnh giao diện: [Config](config.md)
- Xem đoạn code mẫu: [Ví dụ](examples.md)
- Gặp lỗi: [FAQ](faq.md)
