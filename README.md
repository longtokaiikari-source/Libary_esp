
<div align="center">

# 絶対空眼Tokaihub ESP

Thư viện ESP một file cho executor Roblox

![version](https://img.shields.io/badge/version-0.10.0-blue)
![platform](https://img.shields.io/badge/platform-Roblox%20executor-red)
![status](https://img.shields.io/badge/status-untested%20at%20runtime-orange)
![license](https://img.shields.io/badge/license-not%20set-lightgrey)

</div>

> **Trạng thái:** chưa chạy trong Roblox runtime. Đã kiểm tra bằng script tĩnh: cân ngoặc, thứ tự khai báo hàm, số tham số, key config, và việc tài liệu khớp với code. Hãy test trong executor trước khi dùng thật.

Thư viện cung cấp box (Full, Corner, ThreeD, Quad), head dot, thanh máu, tên, khoảng cách, tracer, mũi tên ngoài màn hình, skeleton và chams. Có 18 hook để chỉnh theo từng game, listener để tự thêm object, và lưu hoặc tải config.

## Mục lục

- [Cài đặt nhanh](#cài-đặt-nhanh)
- [Tính năng](#tính-năng)
- [Ví dụ ngắn](#ví-dụ-ngắn)
- [Tài liệu](#tài-liệu)
- [Cấu trúc repo](#cấu-trúc-repo)
- [Kiểm tra](#kiểm-tra)
- [Ghi công](#ghi-công)
- [License](#license)

## Cài đặt nhanh

Cần executor có `Drawing` và `Highlight`.

Nạp từ file local:

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()
```

Nạp trực tiếp từ GitHub:

```lua
local ESP = loadstring(game:HttpGet("https://raw.githubusercontent.com/longtokaiikari-source/Libary_esp/main/Tokaihub_ESP.lua"))()
```

Link trên giả định repo nằm nhánh `main`. Nếu khác, sửa lại đường dẫn.

## Tính năng

| Nhóm | Có gì |
|---|---|
| Box | Full, Corner, ThreeD, Quad. Viền đen, tô nền, khung 3D |
| Đầu | Head dot, vòng tròn ở đầu |
| Máu | Thanh máu ở 4 phía, số máu có đuôi, thanh giáp |
| Chữ | Tên, khoảng cách (m hoặc stud), tốc độ, weapon, label theo template, chữ đậm, chữ nhỏ dần |
| Đường | Tracer từ 5 gốc, snapline, mũi tên ngoài màn hình, skeleton, nón trên đầu |
| Chams | Highlight, hoặc Quad vẽ từng part (R6 và R15) |
| Tự động | `AddListener`, `AddEntities`, `PartsOnly`, `Clear` |
| Tuỳ chỉnh | 18 hook, priority, setting riêng từng mục, nhóm bật tắt, cầu vồng từng phần |
| Hiệu năng | `Throttle`, `RefreshRate`, `NearestLimit`, `UpdateMode` |
| Config | `Export`, `Import`, `SaveConfig`, `LoadConfig` |

Không có sẵn: kiểm tra tường (wall check), team và friends, radar, FOV, crosshair. Nếu cần, tự viết bằng `Filter` hoặc `IsEnabled`.

## Ví dụ ngắn

```lua
local ESP = loadstring(game:HttpGet("https://raw.githubusercontent.com/longtokaiikari-source/Libary_esp/main/Tokaihub_ESP.lua"))()

ESP.Config.BoxStyle = "Corner"
ESP.Config.HeadDot = true
ESP.Config.HealthSide = "Right"
ESP.Config.Tracer = true

ESP:AddEntities({ Group = "NPCs" })
```

Nạp lại script khi đang chạy sẽ tự huỷ bản cũ.

## Tài liệu

| Tài liệu | Nội dung |
|---|---|
| [Bắt đầu](docs/getting-started.md) | Yêu cầu, cách nạp, ESP đầu tiên |
| [Config](docs/config.md) | 106 key, mặc định và ý nghĩa |
| [API](docs/api.md) | Các hàm, opts, field |
| [Hook](docs/hooks.md) | 18 hook và callback theo mục |
| [Ví dụ](docs/examples.md) | 11 đoạn code mẫu |
| [Cách hoạt động](docs/how-it-works.md) | Vòng lặp, thứ tự vẽ, đơn vị |
| [FAQ](docs/faq.md) | Lỗi thường gặp và cách xử lý |
| [CHANGELOG](CHANGELOG.md) | Lịch sử thay đổi |

Đọc nhanh theo thứ tự: Bắt đầu, Config, Ví dụ. Khi cần hook hoặc API thì mở tiếp.

## Cấu trúc repo

```
Libary_esp/
├── Tokaihub_ESP.lua           thư viện, một file
├── Tokaihub_ESP_Example.lua   ví dụ dùng
├── README.md
├── CHANGELOG.md
├── llms.txt                   mục lục ngắn cho LLM
├── llms-full.txt              toàn bộ tài liệu cho LLM
└── docs/
    ├── index.md
    ├── getting-started.md
    ├── config.md
    ├── api.md
    ├── hooks.md
    ├── examples.md
    ├── how-it-works.md
    └── faq.md
```

## Kiểm tra

Đã kiểm tra bằng script tĩnh:

- cân ngoặc, block, thứ tự khai báo hàm, số tham số
- key config có đủ trong code, và không có key thừa
- hook được gọi đúng tên
- các đoạn ví dụ gọi đúng hàm và key

Chưa làm: chạy thật trong Roblox. Nếu gặp lỗi lúc chạy, gửi log `warn` có tiền tố `[絶対空眼Tokaihub]` hoặc nội dung `OnError`.

## Ghi công

Ý tưởng tham khảo từ:

- ESP-Library: Sense, Seere V3, Kiriot22, nomercy.rip, Customizable ESP Library
- Exunys Universal ESP (CC0 1.0): head dot, box corner, quad box, chams R6 và R15, throttle, UpdateMode
- esp_lua.txt: BoxStyle Corner và ThreeD, snapline, cầu vồng từng phần

Code được viết lại, không copy nguyên văn.

## License

Chưa khai báo. Trước khi nhận đóng góp hoặc phát hành công khai, cần thêm file `LICENSE` và kiểm tra license của các nguồn ở trên.
