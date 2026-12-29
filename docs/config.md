
# Config

Mọi giá trị nằm trong `ESP.Config`. Đổi bằng cách gán trực tiếp, có hiệu lực ở frame kế tiếp.

```lua
ESP.Config.BoxStyle = "Quad"
ESP.Config.ChamsStyle = "Quad"
```

Config dùng chung cho mọi mục. Muốn đổi riêng một mục, truyền `Settings` lúc `Add`, hoặc gọi `ESP:SetSettings(key, settings)`.

Thứ tự đè, từ cao xuống thấp:

1. `Settings` của mục.
2. `ESP.Priority`, nếu mục đã được `ESP:SetPriority`.
3. `ESP.Config`.

## Quy ước đơn vị và độ đặc

- Khoảng cách: stud. Hiện mét khi `Meters = true`, 1 stud = 0.28 m.
- Kích thước chữ, viền, cạnh, khoảng cách: px.
- Độ đặc kiểu Drawing (các key `...Transparency` và `...Opacity`): 1 là đặc, 0 là ẩn.
- Độ trong suốt kiểu Highlight (`ChamsFillTransparency` và `ChamsOutlineTransparency`): 0 là đặc, 1 là trong suốt. Đây là hai key dùng kiểu này.
- Với `ChamsStyle = "Quad"`, hai key Highlight vẫn được đọc theo kiểu Highlight, thư viện tự đổi sang độ đặc khi vẽ.

## Các nhóm


### Mục tiêu

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `MaxDistance` | `2000` | Khoảng cách tối đa để vẽ player, tính bằng stud. |
| `ObjectMaxDistance` | `1000` | Khoảng cách tối đa để vẽ object không phải player, tính bằng stud. |
| `PartsOnly` | `false` | Ẩn toàn bộ player, chỉ vẽ object. |
| `NearestLimit` | `0` | Chỉ vẽ N mục gần nhất. 0 là không giới hạn. |
| `ShowDead` | `false` | Vẽ cả mục đã chết (máu <= 0). |
| `Color` | `Color3.fromRGB(255, 80, 80)` | Màu mặc định của mục. |
| `Rainbow` | `false` | Cầu vồng cho mọi phần. |
| `RainbowBox` | `false` | Cầu vồng riêng cho box. |
| `RainbowTracer` | `false` | Cầu vồng riêng cho tracer. |
| `RainbowText` | `false` | Cầu vồng riêng cho chữ. |
| `RainbowChams` | `false` | Cầu vồng cho fill chams. |
| `RainbowSpeed` | `0.25` | Số vòng màu cầu vồng mỗi giây. |
| `RainbowOutline` | `false` | Viền chung đổi màu cầu vồng. |
| `RainbowHeadDot` | `false` | Head dot đổi màu cầu vồng. |
| `RainbowSkeleton` | `false` | Xương đổi màu cầu vồng. |
| `HighlightColor` | `Color3.fromRGB(255, 255, 0)` | Màu của mục đang được ESP:Highlight focus. |
| `MaxBoxSize` | `Vector3.new(15, 15, 15)` | Kẹp kích thước box (stud) khi model quá lớn. Là Vector3. |
| `Throttle` | `false` | Bật thì chỉ vẽ ở một số frame, theo ThrottleStep. |
| `ThrottleStep` | `2` | Khi Throttle bật, vẽ mỗi N frame. Giá trị được kẹp trong 2 đến 4. |
| `RefreshRate` | `0` | Số giây tối thiểu giữa hai lần vẽ. 0 là vẽ mỗi frame. |

### Box

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `Box` | `true` | Bật box. Áp dụng cho Full, Corner và Quad. |
| `BoxStyle` | `"Full"` | Kiểu box: Full (khung đầy), Corner (4 góc), ThreeD (khung 3D), Quad (hộp 3D có mặt). |
| `BoxOutline` | `true` | Vẽ viền đen quanh box. |
| `BoxOutlineSize` | `1` | Viền đen dày thêm bao nhiêu px so với Thickness. |
| `BoxTransparency` | `1` | Độ đặc của box, kiểu Drawing: 1 là đặc, 0 là ẩn. |
| `BoxFill` | `false` | Tô nền box. |
| `BoxFillTransparency` | `0.5` | Độ đặc của nền box, kiểu Drawing: 1 là đặc. |
| `BoxFillColor` | `Color3.fromRGB(255, 255, 255)` | Màu nền box khi BoxFillSameColor là false. |
| `BoxFillSameColor` | `true` | Nền box dùng cùng màu với viền. |
| `BoxFillRainbow` | `false` | Nền box đổi màu cầu vồng. |
| `CornerRatio` | `0.2` | Độ dài góc của BoxStyle Corner, theo tỉ lệ cạnh box. |
| `CornerLength` | `0` | Độ dài góc khi BoxStyle là Corner, tính bằng px, theo công thức của Exunys: theo chiều cao box, kẹp trong khoảng 2 đến max(CornerLength, 20). Góc đứng dài 1.5 lần. 0 là dùng CornerRatio. |
| `Box3D` | `false` | Vẽ thêm khung 3D gồm 12 cạnh. |
| `WidthBoundary` | `1.5` | Với player, chiều rộng box không nhỏ hơn chiều cao chia cho giá trị này. Giá trị nhỏ hơn thì box rộng hơn. 0 là tắt. |

### Head dot

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `HeadDot` | `false` | Vẽ vòng tròn ở đầu, cần part tên Head. |
| `HeadDotFilled` | `false` | Tô đầy vòng tròn ở đầu. |
| `HeadDotSides` | `30` | Số cạnh của vòng tròn ở đầu. |
| `HeadDotOutline` | `true` | Vẽ viền đen cho vòng tròn ở đầu. |
| `HeadDotTransparency` | `1` | Độ đặc của head dot, kiểu Drawing. |

### Thanh máu

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `HealthBar` | `true` | Vẽ thanh máu. Chỉ hiện với player, mục có Humanoid, hoặc khi đã gán GetHealth. |
| `HealthSide` | `"Left"` | Vị trí thanh máu: Left, Right, Top hoặc Bottom. |
| `HealthOffset` | `5` | Khoảng cách từ thanh máu tới box, tính bằng px. |
| `HealthBarThickness` | `2` | Độ dày phần máu, tính bằng px. |
| `HealthBarTransparency` | `1` | Độ đặc của thanh máu, kiểu Drawing. |
| `HealthText` | `false` | Hiện số máu bên cạnh thanh máu. Cùng điều kiện với HealthBar. |
| `HealthSuffix` | `""` | Chuỗi thêm sau số máu, ví dụ " HP". |
| `HealthTextColor` | `Color3.fromRGB(0, 255, 0)` | Màu chữ số máu. |
| `HealthyColor` | `Color3.fromRGB(0, 255, 0)` | Màu thanh máu khi đầy. |
| `DyingColor` | `Color3.fromRGB(255, 0, 0)` | Màu thanh máu khi gần chết. |

### Giáp

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `ArmorBar` | `false` | Vẽ thanh giáp. Cần hook GetArmor trả về giá trị. |
| `ArmorColor` | `Color3.fromRGB(80, 160, 255)` | Màu thanh giáp. |

### Chữ

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `TextOffset` | `3` | Khoảng cách từ chữ tới box, tính bằng px. |
| `TextTransparency` | `1` | Độ đặc của chữ, kiểu Drawing. |
| `Name` | `true` | Hiện tên. |
| `DisplayName` | `false` | Dùng DisplayName của player thay cho Name. |
| `NameHealth` | `false` | Thêm [máu] vào sau tên. |
| `MaxNameLength` | `0` | Cắt tên dài hơn số ký tự này. 0 là không cắt. |
| `Distance` | `true` | Hiện khoảng cách. |
| `DistanceColor` | `Color3.fromRGB(200, 200, 200)` | Màu chữ khoảng cách. |
| `Meters` | `true` | Hiện khoảng cách theo mét, 1 stud = 0.28 m. false thì hiện stud. |
| `Speed` | `false` | Hiện tốc độ, đơn vị stud/giây. |
| `Weapon` | `false` | Hiện tên weapon. Cần hook GetWeapon. |
| `WeaponSide` | `"Bottom"` | Vị trí tên weapon: Bottom (dưới box) hoặc Right (bên phải box). |
| `Label` | `""` | Chuỗi template vẽ tại thân. Biến: {name} {distance} {health} {weapon} {addition}. Để trống thì tắt. |
| `Bold` | `false` | Vẽ chữ hai lần, lệch 1 px để đậm hơn. |
| `TextOutline` | `true` | Viền đen cho chữ. |
| `NameResize` | `false` | Chữ nhỏ dần theo khoảng cách. |
| `ResizeWeight` | `0.05` | Khi NameResize bật, mỗi mét làm chữ nhỏ đi bao nhiêu px. |
| `MinTextSize` | `8` | Cỡ chữ nhỏ nhất khi NameResize bật. |

### Đường vẽ

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `Tracer` | `true` | Vẽ tracer từ TracerOrigin tới đáy box. |
| `TracerOrigin` | `"Bottom"` | Gốc của tracer: Bottom, Middle, Center, Top hoặc Mouse. |
| `TracerOutline` | `true` | Viền đen dưới tracer. |
| `TracerTransparency` | `1` | Độ đặc của tracer và snapline, kiểu Drawing. |
| `Snapline` | `false` | Đường từ gốc tới giữa thân (HumanoidRootPart). Khác tracer ở điểm đích. |
| `OffScreenArrow` | `true` | Vẽ mũi tên khi mục nằm ngoài màn hình. |
| `OffScreenArrowSize` | `15` | Kích thước mũi tên, tính bằng px. |
| `OffScreenArrowRadius` | `150` | Khoảng cách từ tâm màn hình tới mũi tên, tính bằng px. |
| `OffScreenArrowOutline` | `true` | Viền đen cho mũi tên. |
| `OffScreenArrowOpacity` | `1` | Độ đặc của mũi tên, kiểu Drawing. |
| `OffScreenArrowInfo` | `false` | Ghi tên bên cạnh mũi tên. |
| `Skeleton` | `false` | Vẽ xương. Lấy từ Motor6D, hoặc từ hook GetBones. |
| `SkeletonSameColor` | `true` | Xương cùng màu với mục. |
| `SkeletonColor` | `Color3.fromRGB(255, 255, 255)` | Màu xương khi SkeletonSameColor là false. |
| `SkeletonThickness` | `1.5` | Độ dày xương, tính bằng px. |
| `SkeletonTransparency` | `1` | Độ đặc của xương, kiểu Drawing. |

### Nón (china hat)

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `ChinaHat` | `false` | Vẽ nón trên đầu. |
| `ChinaHatHeight` | `0.5` | Chiều cao nón, tính bằng stud, đo từ đế nón. |
| `ChinaHatRadius` | `1` | Bán kính đế nón, tính bằng stud. |
| `ChinaHatOffset` | `1` | Khoảng cách từ tâm đầu tới đế nón, tính bằng stud. |
| `ChinaHatSegments` | `12` | Số cạnh của đế nón, tối thiểu 3. |
| `ChinaHatTransparency` | `0.5` | Độ đặc của nón, kiểu Drawing. |

### Chams

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `Chams` | `false` | Bật chams. |
| `ChamsFillColor` | `Color3.fromRGB(51, 51, 51)` | Màu fill chams. |
| `ChamsFillTransparency` | `0.5` | Độ trong suốt của fill, kiểu Highlight: 0 là đặc, 1 là trong suốt. |
| `ChamsOutlineColor` | `Color3.fromRGB(255, 0, 0)` | Màu viền chams. |
| `ChamsOutlineTransparency` | `0` | Độ trong suốt của viền, kiểu Highlight: 0 là đặc. |
| `ChamsRainbowOutline` | `false` | Viền chams đổi màu cầu vồng. |
| `ChamsStyle` | `"Highlight"` | Highlight (dùng Highlight của Roblox) hoặc Quad (vẽ từng part bằng hộp). |
| `ChamsFilled` | `false` | Khi ChamsStyle là Quad: tô mặt thay vì chỉ vẽ cạnh. |
| `ChamsThickness` | `1` | Độ dày cạnh khi ChamsStyle là Quad. |
| `ChamsHealthColor` | `false` | Fill chams đổi theo máu. Cùng điều kiện với HealthBar. |

### Mờ dần

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `Fade` | `false` | Mờ dần khi mục ở xa. |
| `FadeFactor` | `20` | Số stud cuối trước MaxDistance mà độ mờ giảm dần về 0. |

### Kiểu chung

| Key | Mặc định | Ý nghĩa |
|---|---|---|
| `OutlineColor` | `Color3.fromRGB(0, 0, 0)` | Màu viền chung: box, tracer, mũi tên, head dot, nền thanh máu, và viền chữ. |
| `Thickness` | `1` | Độ dày nét chung, tính bằng px. |
| `TextSize` | `13` | Cỡ chữ, tính bằng px. |
| `Font` | `(Drawing.Fonts and (Drawing.Fonts.Plex or Drawing.Fonts.UI)) or 0` | Font chữ của Drawing, là một số. Mặc định là Plex nếu executor có, không thì UI. |
