# 絶対空眼Tokaihub ESP

Thư viện ESP một file cho executor Roblox. Không cần UI library.

> **Trạng thái: chưa chạy trong Roblox.** Đã kiểm tra bằng script tĩnh (cân ngoặc, thứ tự khai báo, số tham số, tên config). Hãy test trong executor trước khi dùng thật.

Phiên bản: 0.9.1

## Yêu cầu

- Executor có `Drawing` (Square, Line, Triangle, Circle, Text) và `Highlight`.
- Không bắt buộc: `gethui`, `getgenv` (chống chạy trùng), `writefile`, `readfile` (lưu và tải config).

## Dùng nhanh

```lua
local ESP = loadstring(readfile("Tokaihub_ESP.lua"))()

ESP.Config.HeadDot = true
ESP.Config.BoxStyle = "Corner"
ESP:Add(workspace.Dummy, { Name = "Dummy", Color = Color3.fromRGB(255, 200, 0) })
```

Xem thêm `Tokaihub_ESP_Example.lua`.

## Tính năng

- Player tự động được thêm. Object thêm bằng `Add` hoặc `AddListener`.
- Box: Full, Corner, 3D. Viền đen, tô nền.
- Head dot: vòng tròn ở đầu, bán kính theo chiều cao đầu.
- Thanh máu ở 4 phía, chữ máu có đuôi, thanh armor.
- Tên (DisplayName, cắt, resize theo khoảng cách, kèm máu), khoảng cách (m hoặc st), tốc độ, weapon, dòng phụ `Addition`, label template.
- Tracer từ 5 gốc (Bottom, Middle, Center, Top, Mouse), có viền.
- Mũi tên khi mục ra ngoài màn hình, có tên và độ mờ chỉnh được.
- Skeleton (Motor6D hoặc hook `GetBones`), chỉnh độ trong suốt.
- Chams bằng Highlight, fill đổi theo máu tuỳ chọn.
- Fade theo khoảng cách, chữ đậm, viền chữ.
- Cầu vồng cho tất cả hoặc riêng box, tracer, chữ, fill chams.
- Snapline (đường tới giữa thân), màu riêng cho chữ khoảng cách và chữ máu.
- Màu và độ dày xương riêng. Khung 3D bằng `BoxStyle = "ThreeD"`.
- Màu nền box tách khỏi viền, và độ trong suốt từng phần (box, tracer, chữ, head dot, thanh máu).
- `RefreshRate` tính bằng giây, `SetUpdateMode` để đổi RenderStepped, Heartbeat, Stepped.
- `Quiet` để tắt warn, lỗi vẫn gửi qua `OnError`.
- `PartsOnly` ẩn player, chỉ vẽ object. `AddEntities` tự thêm NPC và mọi model có Humanoid. `Clear` gỡ mọi mục.
- Viền chung đổi được bằng `OutlineColor`, và có thể bật `RainbowOutline`. Cầu vồng riêng cho head dot, xương và nền box.
- Quad box (`BoxStyle = "Quad"`): hộp 3D có mặt tô nền. Quad chams (`ChamsStyle = "Quad"`): vẽ từng part của model bằng hộp, kiểu chams R6 và R15 của Exunys.
- Throttle: chỉ vẽ mỗi 2 đến 4 frame.
- Priority, setting riêng từng mục, nhóm bật tắt, `IsEnabled` theo từng mục.
- Export, Import, SaveConfig, LoadConfig.
- 18 hook để chỉnh theo game.

## Hook

Gán hàm lên `ESP`, ví dụ `ESP.GetHealth = function(model) ... end`. Hook lỗi chỉ báo một lần và không làm dừng vòng vẽ.

| Hook | Gọi khi | Tham số | Trả về | Ghi chú |
|---|---|---|---|---|
| `Filter` | mỗi frame, với từng mục | `(model, player)` | `false` để ẩn mục | player là nil với object |
| `GetCharacter` | mỗi frame, với player | `(player)` | Model hoặc nil | mặc định là `player.Character` |
| `GetRoot` | khi chọn root | `(model)` | BasePart hoặc nil | sau `PrimaryPart` chỉ định, trước HumanoidRootPart |
| `GetBounds` | khi tính box | `(model)` | `CFrame, Vector3` hoặc nil | dùng khi bounding box của model sai |
| `GetBones` | khi quét xương | `(model)` | `{ {BasePart, BasePart}, ... }` hoặc nil | mặc định là các Motor6D |
| `GetHealth` | mỗi frame | `(model)` | `hp, maxhp` | mặc định là Humanoid, không có thì 100/100 |
| `GetWeapon` | khi cần tên weapon | `(model)` | string hoặc nil | mặc định là Tool đang cầm |
| `GetArmor` | khi ArmorBar bật | `(model)` | `value, max` hoặc nil | mặc định đọc attribute hoặc NumberValue `Armor` |
| `GetColor` | khi chọn màu | `(model, player)` | Color3 hoặc nil | đứng sau màu riêng của mục |
| `FormatName` | khi vẽ tên | `(model, player, name)` | string hoặc nil | đổi chữ hiển thị |
| `FormatDistance` | khi vẽ khoảng cách | `(studs)` | string hoặc nil | đổi cách hiện khoảng cách |
| `GetLocalRoot` | mỗi frame | `()` | BasePart, Vector3 hoặc nil | gốc để tính khoảng cách; mặc định là HRP của mình |
| `OnTargetAdded` | sau khi Add thành công | `(instance)` | - |  |
| `OnTargetRemoved` | khi mục bị gỡ | `(key)` | - | key là Player hoặc instance |
| `OnFrameBegin` | đầu mỗi frame | `(cam)` | - | chạy cả khi ESP tắt |
| `OnFrameEnd` | cuối mỗi frame | `(cam)` | - | chạy cả khi ESP tắt; dùng cùng `NewDrawing` |
| `OnTargetDrawn` | sau khi vẽ một mục | `(key, cam, info)` | - | `info` có `inView` và `rect` |
| `OnError` | khi hook hoặc vẽ lỗi | `(message)` | - | không gán thì warn một lần |

Callback riêng của từng mục (truyền trong opts): `IsEnabled(model)`, `ColorDynamic(model)`, `PrimaryPart(model)`, `Addition(model)`, và `OnAdded(instance)` của AddListener.

## API

| Hàm | Tác dụng |
|---|---|
| `ESP:Enable(bool)` | bật hoặc tắt toàn bộ ESP |
| `ESP:Add(instance, opts)` | thêm một Model hoặc BasePart, xem bảng opts |
| `ESP:AddListener(parent, opts)` | tự thêm con của parent khớp điều kiện (hoặc mọi cháu nếu Recursive), tự gỡ khi bị xoá |
| `ESP:Remove(instance)` | gỡ một mục |
| `ESP:AddEntities(opts)` | tự thêm mọi model có Humanoid trong workspace, trừ nhân vật player; nhận opts của AddListener (trừ Type và Recursive) |
| `ESP:Clear(players)` | gỡ mọi mục hiện có; `players = true` thì gỡ cả player |
| `ESP:SetObjectEnabled(instance, bool)` | tạm ẩn một mục, không gỡ |
| `ESP:SetSettings(key, settings)` | đè setting riêng cho một mục; nil để xoá |
| `ESP:SetPlayerSettings(key, settings)` | tên cũ của SetSettings, vẫn dùng được |
| `ESP:SetPriority(key, bool)` | áp `ESP.Priority` lên mục |
| `ESP:Highlight(instance)` | focus một mục, đổi sang `HighlightColor`; nil để bỏ |
| `ESP:SetGroup(name, bool)` | `false` ẩn cả nhóm, `nil` bật lại |
| `ESP:SetUpdateMode(mode)` | đổi vòng lặp cập nhật: `RenderStepped`, `Heartbeat` hoặc `Stepped` |
| `ESP:GetInfo(key)` | dữ liệu frame gần nhất: root, dist, hp, maxhp, inView, rect; nil nếu không vẽ |
| `ESP:NewDrawing(kind)` | tạo Drawing để vẽ thêm, tự dọn khi Destroy |
| `ESP:Export()` | trả về chuỗi JSON của Config |
| `ESP:Import(json)` | nạp config từ JSON; trả về `true`, hoặc `false` kèm lý do |
| `ESP:SaveConfig(name)` | ghi `TokaiESP_<name>.json` bằng writefile |
| `ESP:LoadConfig(name)` | đọc `TokaiESP_<name>.json` bằng readfile |
| `ESP:Destroy()` | dừng, gỡ mọi mục và drawing |

## Opts khi Add

| Opt | Kiểu | Ghi chú |
|---|---|---|
| `Name` | string, hoặc `function(instance) -> string` | tên hiển thị |
| `Color` | Color3 | màu riêng của mục |
| `Group` | string | tên nhóm, bật tắt bằng `SetGroup` |
| `IsEnabled` | string hoặc `function(model) -> bool` | string là tên nhóm; function là kiểm tra riêng |
| `ColorDynamic` | `function(model) -> Color3` | màu đổi theo từng frame |
| `PrimaryPart` | string tên part, hoặc `function(model) -> BasePart` | part dùng làm root |
| `Size` | Vector3 | box cố định quanh root, không dùng bounding box |
| `BoxShift` | CFrame | lệch của box so với root, mặc định `CFrame.new(0, -1.5, 0)` |
| `FaceCamera` | bool | box cố định luôn quay về camera |
| `RenderInNil` | bool | vẫn vẽ khi model chưa nằm trong workspace |
| `Addition` | string, hoặc `function(model) -> string` | dòng chữ phụ dưới box |
| `Label` | string template | ghi đè Label của Config cho mục này |
| `Settings` | table | đè bất kỳ key nào của Config cho mục này |

## Opts thêm khi AddListener

| Opt | Kiểu | Ghi chú |
|---|---|---|
| `Type` | string | tên class, ví dụ `Model` |
| `Name` | string | tên chính xác của instance |
| `Validator` | `function(instance) -> bool` | điều kiện tuỳ ý |
| `Recursive` | bool | lắng nghe cả cháu, không chỉ con trực tiếp |
| `CustomName` | `function(instance) -> string` | tên hiển thị cho từng instance |
| `OnAdded` | `function(instance)` | chạy sau khi instance được thêm |

## Config

Sinh tự động từ `Tokaihub_ESP.lua`. Đổi giá trị bằng `ESP.Config.<Key> = ...`.

| Key | Mặc định | Ghi chú |
|---|---|---|
| `MaxDistance` | `2000` | studs, cho player |
| `ObjectMaxDistance` | `1000` | studs, cho object không phải player |
| `PartsOnly` | `false` | true thì ẩn player, chỉ vẽ object (kiểu Exunys) |
| `NearestLimit` | `0` | 0 = không giới hạn |
| `ShowDead` | `false` |  |
| `Color` | `Color3.fromRGB(255, 80, 80)` |  |
| `Rainbow` | `false` | cầu vồng cho mọi phần |
| `RainbowBox` | `false` | cầu vồng riêng cho box |
| `RainbowTracer` | `false` | cầu vồng riêng cho tracer |
| `RainbowText` | `false` | cầu vồng riêng cho chữ |
| `RainbowChams` | `false` | cầu vồng cho fill chams |
| `RainbowSpeed` | `0.25` | số vòng hue mỗi giây |
| `RainbowOutline` | `false` | cầu vồng cho viền đen (OutlineColor) |
| `RainbowHeadDot` | `false` | cầu vồng cho head dot |
| `RainbowSkeleton` | `false` | cầu vồng cho xương |
| `HighlightColor` | `Color3.fromRGB(255, 255, 0)` |  |
| `MaxBoxSize` | `Vector3.new(15, 15, 15)` | studs, kẹp kích thước box |
| `Throttle` | `false` | true thì chỉ vẽ mỗi ThrottleStep frame (2..4) |
| `ThrottleStep` | `2` |  |
| `RefreshRate` | `0` | giây giữa hai lần vẽ, 0 = không giới hạn |
| `Box` | `true` |  |
| `BoxStyle` | `"Full"` | "Full" \| "Corner" \| "ThreeD" \| "Quad" |
| `BoxOutline` | `true` | viền đen quanh box |
| `BoxOutlineSize` | `1` | độ dày viền đen thêm |
| `BoxTransparency` | `1` | kiểu Drawing: 1 = đặc, 0 = ẩn |
| `BoxFill` | `false` |  |
| `BoxFillTransparency` | `0.5` |  |
| `BoxFillColor` | `Color3.fromRGB(255, 255, 255)` |  |
| `BoxFillSameColor` | `true` | true thì tô nền cùng màu box |
| `BoxFillRainbow` | `false` | nền box đổi màu cầu vồng |
| `CornerRatio` | `0.2` | độ dài góc của BoxStyle Corner, theo tỉ lệ box |
| `Box3D` | `false` | vẽ thêm khung 3D |
| `HeadDot` | `false` |  |
| `HeadDotFilled` | `false` |  |
| `HeadDotSides` | `30` |  |
| `HeadDotOutline` | `true` |  |
| `HeadDotTransparency` | `1` |  |
| `HealthBar` | `true` |  |
| `HealthSide` | `"Left"` | "Left" \| "Right" \| "Top" \| "Bottom" |
| `HealthOffset` | `5` | khoảng cách thanh máu tới box |
| `HealthBarThickness` | `2` | độ dày phần máu |
| `HealthBarTransparency` | `1` |  |
| `HealthText` | `false` |  |
| `HealthSuffix` | `""` | đuôi sau số máu, ví dụ "HP" |
| `HealthTextColor` | `Color3.fromRGB(0, 255, 0)` |  |
| `HealthyColor` | `Color3.fromRGB(0, 255, 0)` |  |
| `DyingColor` | `Color3.fromRGB(255, 0, 0)` |  |
| `ArmorBar` | `false` |  |
| `ArmorColor` | `Color3.fromRGB(80, 160, 255)` |  |
| `TextOffset` | `3` | khoảng cách chữ tới box |
| `TextTransparency` | `1` | kiểu Drawing: 1 = đặc |
| `Name` | `true` |  |
| `DisplayName` | `false` |  |
| `NameHealth` | `false` | thêm [hp] vào tên |
| `MaxNameLength` | `0` | 0 = không cắt |
| `Distance` | `true` |  |
| `DistanceColor` | `Color3.fromRGB(200, 200, 200)` |  |
| `Meters` | `true` | false thì hiện studs |
| `Speed` | `false` |  |
| `Weapon` | `false` |  |
| `WeaponSide` | `"Bottom"` | "Bottom" \| "Right" |
| `Label` | `""` | template {name} {distance} {health} {weapon} {addition}, để trống thì tắt |
| `Bold` | `false` | vẽ chữ 2 lần lệch 1px |
| `TextOutline` | `true` |  |
| `NameResize` | `false` | chữ nhỏ dần theo khoảng cách |
| `ResizeWeight` | `0.05` | mỗi mét giảm bao nhiêu px |
| `MinTextSize` | `8` |  |
| `Tracer` | `true` |  |
| `TracerOrigin` | `"Bottom"` | "Bottom" \| "Middle" \| "Center" \| "Top" \| "Mouse" |
| `TracerOutline` | `true` | viền đen dưới tracer |
| `TracerTransparency` | `1` |  |
| `Snapline` | `false` | đường từ gốc tới giữa thân (kiểu esp_lua) |
| `OffScreenArrow` | `true` |  |
| `OffScreenArrowSize` | `15` |  |
| `OffScreenArrowRadius` | `150` |  |
| `OffScreenArrowOutline` | `true` |  |
| `OffScreenArrowOpacity` | `1` | kiểu Drawing: 1 = đặc |
| `OffScreenArrowInfo` | `false` | ghi tên cạnh mũi tên |
| `Skeleton` | `false` |  |
| `SkeletonSameColor` | `true` | true thì xương cùng màu với mục |
| `SkeletonColor` | `Color3.fromRGB(255, 255, 255)` |  |
| `SkeletonThickness` | `1.5` |  |
| `SkeletonTransparency` | `1` |  |
| `ChinaHat` | `false` |  |
| `ChinaHatHeight` | `0.5` |  |
| `ChinaHatRadius` | `1` |  |
| `ChinaHatOffset` | `1` |  |
| `ChinaHatSegments` | `12` |  |
| `ChinaHatTransparency` | `0.5` |  |
| `Chams` | `false` |  |
| `ChamsFillColor` | `Color3.fromRGB(51, 51, 51)` |  |
| `ChamsFillTransparency` | `0.5` |  |
| `ChamsOutlineColor` | `Color3.fromRGB(255, 0, 0)` |  |
| `ChamsOutlineTransparency` | `0` |  |
| `ChamsRainbowOutline` | `false` | viền highlight đổi cầu vồng |
| `ChamsStyle` | `"Highlight"` | "Highlight" \| "Quad" (Quad: vẽ từng part bằng hộp, kiểu Exunys) |
| `ChamsFilled` | `false` | chỉ với ChamsStyle = "Quad": true thì tô mặt |
| `ChamsThickness` | `1` | độ dày cạnh khi ChamsStyle = "Quad" |
| `ChamsHealthColor` | `false` | fill đổi theo máu |
| `Fade` | `false` |  |
| `FadeFactor` | `20` |  |
| `OutlineColor` | `Color3.fromRGB(0, 0, 0)` | màu viền chung: box, tracer, arrow, head dot, thanh máu |
| `Thickness` | `1` |  |
| `TextSize` | `13` |  |
| `Font` | `(Drawing.Fonts and (Drawing.Fonts.Plex or Drawing.Fonts.UI)) or 0` |  |

## Thứ tự vẽ mỗi frame

1. Gọi `OnFrameBegin(cam)`.
2. Nếu `Throttle` bật và frame không đúng nhịp thì bỏ qua bước vẽ (hook vẫn được gọi).
3. Với mỗi player, hỏi `GetCharacter` để lấy character.
4. Với mỗi mục, kiểm tra: đang tắt không, nhóm, `IsEnabled`, `Filter`, root, máu, khoảng cách.
5. Nếu `NearestLimit` > 0, giữ lại N mục gần nhất.
6. Với mỗi mục: xoá drawing cũ rồi vẽ (fade, màu, chams, box hoặc mũi tên, box 3D, head dot, skeleton, china hat, label), sau đó gọi `OnTargetDrawn`.
7. Gọi `OnFrameEnd(cam)`.

## Lỗi thường gặp

- **Drawing API không có**: executor không hỗ trợ. Lib sẽ báo lỗi ngay khi nạp.
- **Không thấy gì**: kiểm tra `ESP.Enabled`, các `Config.Box`/`Name`/... có bật không, `MaxDistance` (player) hoặc `ObjectMaxDistance` (object), `Filter`, và `Group`.
- **Hook báo lỗi**: xem `OnError`. Mỗi hook chỉ báo một lần để khỏi spam.
- **Skeleton trống**: model không có Motor6D. Dùng hook `GetBones`.
- **Box sai kích thước**: dùng `MaxBoxSize`, hoặc `Size` cùng `BoxShift` cho object.
- **Không có head dot**: model không có part tên `Head`.
- **Chams không hiện**: kiểm tra `Config.Chams` và executor có Highlight không.

## Nguồn ý tưởng

- **ESP-Library** (trong zip): Sense (mũi tên ngoài màn hình, chams, tên option), Seere V3 (fade, armor bar, cắt tên, arrow info, priority), Kiriot22 (highlight, ColorDynamic, Filter, listener, Size và BoxShift, FaceCamera), nomercy.rip (bold, china hat, Addition, GetWeapon, vị trí thanh máu), Customizable ESP Library (AddListener, resize chữ, GetHealth, MaxBoxSize).
- **Exunys Universal ESP** (CC0 1.0): head dot, box corner, vị trí thanh máu, throttle, chams theo máu.
- **esp_lua.txt** (file bạn gửi, không rõ license): BoxStyle Corner, đuôi chữ máu, cầu vồng từng phần, tracer origin Mouse.

Code được viết lại từ đầu, không copy nguyên văn. Trước khi phát hành công khai, kiểm tra license của từng nguồn.

## Cấu trúc gói

- `Tokaihub_ESP.lua`: thư viện.
- `Tokaihub_ESP_Example.lua`: ví dụ dùng.
- `README.md`: tài liệu này.
- `CHANGELOG.md`: lịch sử thay đổi.
- `llms.txt`: mục lục ngắn cho LLM.
- `llms-full.txt`: tài liệu đầy đủ cho LLM.
