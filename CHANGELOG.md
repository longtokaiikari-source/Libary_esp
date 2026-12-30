# CHANGELOG

Thay đổi của `Tokaihub_ESP.lua`. Phiên bản theo semver.

## [0.12.0] - 2026-12-28

### Thêm
- `ESP.ToggleKey` (mặc định `nil`): phím bật hoặc tắt ESP, ví dụ `Enum.KeyCode.Insert`. Ý tưởng lấy từ MinimizeKey của esp_lua.txt, áp cho ESP thay vì menu.

### Không làm
- Đã kiểm tra lại toàn bộ esp_lua.txt và ESP_lua__1_.txt. Không còn tính năng nào khác chưa port, ngoài các mục đã ghi ở 0.10.0 và 0.11.0.
- Team, wall check, crosshair, radar, FOV: đã bỏ theo yêu cầu, cũng không có trong các file này dưới dạng dùng được.
- `ChamsOccludedColor` và `DepthMode = Occluded`: đều là wall check.
- `TracerStyle`, `SnaplineStyle`, `ChamsOutlineThickness` của esp_lua: khai báo nhưng code không dùng.
- Không có image, trail hay glow trong các file này.
- Chưa chạy thử trong Roblox runtime.

## [0.11.0] - 2026-12-28

### Thêm
- `CornerLength` (mặc định 0): độ dài góc của BoxStyle Corner theo công thức của Exunys, tính bằng px. 0 thì dùng `CornerRatio`.
- Viền chữ lấy màu từ `OutlineColor`, và đổi cầu vồng khi bật `RainbowOutline`. Lấy từ Exunys.

### Đổi
- Thanh máu, chữ máu và chams theo máu chỉ hiện với player, mục có Humanoid, hoặc khi đã gán `GetHealth`. Trước đây object không có Humanoid hiện thanh máu đầy. Hành vi này lấy từ Exunys.

## [0.10.0] - 2026-12-28

### Thêm
- `WidthBoundary` (mặc định 1.5): với player, chiều rộng box không nhỏ hơn chiều cao chia cho giá trị này. Lấy từ Exunys.
- `ESP.ConfigPrefix` (mặc định `TokaiESP_`): tiền tố tên file cho `SaveConfig` và `LoadConfig`. Lấy từ Path trong DeveloperSettings của Exunys.

### Không làm
- `HealthColorBlue` của Exunys: trùng với `HealthyColor`. Muốn màu máu đầy có kênh xanh dương thì gán `HealthyColor` là đủ.
- `SkeletonR6HeightModifier`, `CachePositions`, `UnwrapOnCharacterAbsence` của Exunys: không cần với cách lấy xương và cập nhật của lib này.
- `Restart` của Exunys: dùng `Clear` rồi thêm lại.
- `ChamsOutlineThickness`, `TracerStyle`, `SnaplineStyle` của esp_lua: khai báo nhưng code của file đó không dùng.
- Chưa chạy thử trong Roblox runtime.

## [0.9.1] - 2026-12-27

### Đổi
- Bỏ toàn bộ ghi chú trong `Tokaihub_ESP.lua`. Code giữ nguyên, đã kiểm tra bằng so sánh chuỗi token.
- Ghi chú của từng config chuyển sang bảng Config trong README.md và llms-full.txt.

## [0.9.0] - 2026-12-27

### Thêm
- `BoxStyle = "Quad"`: hộp 3D có mặt tô nền và viền, lấy từ Quad box của Exunys. Drawing không có Quad nên mỗi mặt vẽ bằng hai tam giác.
- `ChamsStyle = "Quad"`: chams vẽ từng part của model bằng hộp, kiểu Chams R6 và R15 của Exunys. Đi kèm `ChamsFilled` (tô mặt, mặc định chỉ vẽ cạnh) và `ChamsThickness`.
- `ChamsRainbowOutline`: viền của highlight đổi cầu vồng.

### Khác với Exunys
- Quad box dùng bounding box của model, không nhân chiều cao 1.5 như Exunys. Bounding box đã bao cả nhân vật.
- Quad chams bỏ HumanoidRootPart và các part trong suốt.

### Chưa làm
- Highlight occluded (`DepthMode = Occluded`) của Exunys. Đây là wall check nên không làm.
- Hiệu năng: `ChamsStyle = "Quad"` vẽ 12 cạnh cho mỗi part, R15 là khoảng 180 cạnh cho mỗi mục. Nên bật cho ít mục, hoặc giới hạn bằng `NearestLimit`.
- Chưa chạy thử trong Roblox runtime.

## [0.8.0] - 2026-12-27

### Thêm
- `PartsOnly`: ẩn player, chỉ vẽ object. Lấy từ Exunys.
- `Tokai:AddEntities(opts)`: tự thêm mọi model có Humanoid trong workspace, trừ nhân vật player. Lấy từ EntityESP của Exunys.
- `Tokai:Clear(players)`: gỡ mọi mục hiện có. `players = true` thì gỡ cả player. Lấy từ UnwrapAll của Exunys.
- `OutlineColor` và `RainbowOutline`: màu viền chung cho box, tracer, arrow, head dot và thanh máu.
- `RainbowHeadDot`, `RainbowSkeleton`, `BoxFillRainbow`: cầu vồng riêng cho head dot, xương và nền box.

### Sửa
- Viền và nền thanh máu, armor đổi sang `OutlineColor` thay cho màu đen cố định.

### Chưa làm
- `CachePositions` và `UnwrapOnCharacterAbsence` của Exunys. Lib tính lại vị trí mỗi frame nên không cần cache. Mục của player đã được ẩn khi không có character, không cần gỡ.
- `WidthBoundary` và `SkeletonR6HeightModifier` của Exunys: lib này lấy xương bằng Motor6D nên không dùng đến.
- Chams quad 3D kiểu Exunys: cần Quad drawing.
- Chưa chạy thử trong Roblox runtime.

## [0.7.0] - 2026-12-27

### Thêm
- `Snapline`: đường từ gốc tới giữa thân, khác tracer. Lấy từ esp_lua.txt.
- Màu riêng cho chữ khoảng cách (`DistanceColor`) và chữ máu (`HealthTextColor`). Lấy từ esp_lua.txt.
- Xương có màu và độ dày riêng: `SkeletonSameColor`, `SkeletonColor`, `SkeletonThickness`.
- `RefreshRate`: số giây tối thiểu giữa hai lần vẽ. Lấy từ esp_lua.txt.
- `Tokai.UpdateMode` và `Tokai:SetUpdateMode(mode)`: chọn RenderStepped, Heartbeat hoặc Stepped. Lấy từ Exunys.
- `RainbowChams`: fill chams đổi màu cầu vồng.
- `BoxFillColor` và `BoxFillSameColor`: màu nền box tách khỏi màu viền.
- Độ trong suốt từng phần: `BoxTransparency`, `TracerTransparency`, `TextTransparency`, `HeadDotTransparency`, `HealthBarTransparency`. Lấy từ Exunys.
- `HealthBarThickness`: độ dày phần máu của thanh máu.
- `Tokai.Quiet`: tắt warn, lỗi vẫn gửi qua `OnError`. Lấy từ Exunys (DisableWarnings).
- `BoxStyle = "ThreeD"`: vẽ khung 3D thay cho box 2D. Lấy từ esp_lua.txt.

### Đổi
- `HealthTextColor` mặc định xanh lá, `DistanceColor` mặc định xám, `SkeletonThickness` mặc định 1.5. Ba giá trị này lấy từ esp_lua.txt. Muốn giữ như v0.6.0 thì gán lại.

### Chưa làm
- `PartsOnly`, `EntityESP`, `CachePositions` của Exunys. Add và AddListener đã đủ cho object.
- Chams occluded và `ChamsOutlineThickness` của esp_lua. Occluded là wall check nên đã bỏ, còn Highlight không có độ dày viền.
- `UnwrapOnCharacterAbsence`, `WidthBoundary`, `SkeletonR6HeightModifier` của Exunys. Lib này lấy xương bằng Motor6D nên không cần.
- Chưa chạy thử trong Roblox runtime.

## [0.6.0] - 2026-12-27

### Thêm
- Hook: `GetRoot`, `GetBounds`, `GetBones`, `GetColor`, `FormatName`, `FormatDistance`, `GetLocalRoot`, `OnTargetAdded`, `OnTargetRemoved`, `OnFrameBegin`, `OnFrameEnd`, `OnTargetDrawn`, `OnError`. Mỗi mục có thêm `PrimaryPart(model)`.
- Head dot: `HeadDot`, `HeadDotFilled`, `HeadDotSides`, `HeadDotOutline`. Lấy ý từ Exunys.
- `BoxStyle = "Corner"` và `CornerRatio`, lấy ý từ esp_lua.txt. `BoxOutline` để tắt viền đen.
- `HealthSide` có thêm `Top` và `Bottom`, kèm `HealthOffset` và `HealthSuffix`.
- Cầu vồng riêng từng phần: `RainbowBox`, `RainbowTracer`, `RainbowText`, `RainbowSpeed`.
- `ChamsHealthColor`: fill chams đổi theo máu.
- `Throttle` và `ThrottleStep` (kẹp 2 đến 4), lấy ý từ Exunys.
- `TracerOrigin` có thêm `Mouse` và `Center`.
- `TextOffset`, `SkeletonTransparency`.
- `Tokai:GetInfo(key)`, `Tokai:NewDrawing(kind)`, `Tokai.Version`.
- Đóng gói: README.md, CHANGELOG.md, llms.txt, llms-full.txt, file zip.

### Sửa
- Skeleton lưu cặp part thay vì Motor6D trực tiếp, để hook `GetBones` dùng được.
- `boundsOf` kiểm tra Model trước khi gọi GetBoundingBox, tránh lỗi với Folder.
- ArmorBar kiểm tra max có phải số không, nếu không dùng 100.
- `colorFor` nhận thêm tham số phần (box, tracer, text) để đổi màu riêng.

### Chưa có
- Chams dạng quad 3D kiểu Exunys. Cần Quad drawing, executor thường không có.
- Visible check và chams occluded, đã bỏ theo yêu cầu.
- Chưa chạy thử trong Roblox runtime.

## [0.5.0]

### Thêm
- `ESP.Priority` và `SetPriority`, kiểu priority_* của Seere V3.
- Hook `GetCharacter`: mỗi frame hỏi lại character của player, đổi thì quét lại xương.
- `MaxBoxSize` (Customizable), `FaceCamera` (Kiriot22), `IsEnabled` nhận hàm (Kiriot22).
- `TracerOutline` (Sense), `OffScreenArrowOpacity` (Seere V3), `ObjectMaxDistance` (nomercy.rip).
- `SaveConfig` và `LoadConfig`.

### Sửa
- Viền đen dưới tracer nằm dưới tracer màu.

## [0.4.0]

### Thêm
- `AddListener` (Customizable, Kiriot22): tự thêm và tự gỡ object.
- Hook `GetHealth`, `GetWeapon`, `GetArmor`.
- Label template `{name} {distance} {health} {weapon} {addition}` (Sense).
- `Addition`, `HealthSide` (Left/Right), `WeaponSide`.
- `Size` + `PrimaryPart` cho box cố định (Kiriot22), `RenderInNil`.
- `OffScreenArrowInfo`, `NameHealth`, `TextOutline`, `BoxOutlineSize`.
- `SetSettings(key, settings)` dùng được cho cả player lẫn object.

## [0.3.0]

### Thêm
- `ArmorBar` (Seere V3), `HighlightColor` và `Highlight`, `ColorDynamic`, `Filter`, nhóm bật tắt (Kiriot22).
- `Bold`, `NameResize`, `MaxNameLength`, `ChinaHat` (nomercy.rip).

## [0.2.0]

### Bỏ (theo yêu cầu)
- FOV, radar, crosshair, team và friends, head dot, wall check.

### Thêm và sửa
- Mũi tên ngoài màn hình, port từ Sense.
- Đổi tên config theo option của Sense.

## [0.1.0]

- Bản đầu. Có nhiều thứ sau này bị bỏ: FOV, radar, crosshair, team và friends, wall check, head dot.
- Box 2D và 3D, thanh máu, tên, khoảng cách, tracer, skeleton, chams, fade, rainbow, export và import.
