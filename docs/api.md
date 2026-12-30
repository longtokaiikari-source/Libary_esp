
# API

Mọi hàm gọi qua `ESP:` (dấu hai chấm). Thư viện trả về bảng `ESP`, giữ nguyên trong suốt phiên chạy.

## Bật, tắt, dọn

| Hàm | Tham số | Trả về | Ghi chú |
|---|---|---|---|
| `ESP:Enable(state)` | bool | | Bật hoặc tắt toàn bộ. Tắt thì ẩn drawing nhưng giữ các mục |
| `ESP:Destroy()` | | | Dừng vòng lặp, gỡ mọi mục, drawing và chams |

## Thêm và gỡ mục

| Hàm | Tham số | Trả về | Ghi chú |
|---|---|---|---|
| `ESP:Add(instance, opts)` | Model hoặc BasePart, bảng opts | | Thêm một object. Trùng instance thì bỏ qua |
| `ESP:AddListener(parent, opts)` | Instance, bảng opts | | Tự thêm con của `parent` khớp điều kiện. Tự gỡ khi bị xoá |
| `ESP:AddEntities(opts)` | bảng opts | | Tự thêm mọi model có Humanoid trong workspace, trừ nhân vật player |
| `ESP:Remove(instance)` | instance | | Gỡ một mục |
| `ESP:Clear(players)` | bool, không bắt buộc | | Gỡ mọi mục. `players = true` thì gỡ cả player |

`Clear` chỉ gỡ các mục hiện có. Listener vẫn chạy, nên object xuất hiện sau đó vẫn được thêm. Muốn dừng hẳn, gọi `Destroy`.

## Chỉnh từng mục

| Hàm | Tham số | Trả về | Ghi chú |
|---|---|---|---|
| `ESP:SetObjectEnabled(instance, state)` | instance, bool | | Tạm ẩn một mục, không gỡ |
| `ESP:SetSettings(key, settings)` | Player hoặc instance, bảng | | Đè setting riêng. `nil` để xoá |
| `ESP:SetPlayerSettings(key, settings)` | như trên | | Tên cũ, giữ để tương thích |
| `ESP:SetPriority(key, state)` | Player hoặc instance, bool | | Áp `ESP.Priority` lên mục |
| `ESP:Highlight(instance)` | instance hoặc `nil` | | Đổi màu mục sang `HighlightColor`. `nil` để bỏ focus |
| `ESP:SetGroup(name, state)` | string, bool hoặc `nil` | | `false` ẩn cả nhóm, `nil` bật lại |

## Đọc dữ liệu và vẽ thêm

| Hàm | Tham số | Trả về | Ghi chú |
|---|---|---|---|
| `ESP:GetInfo(key)` | Player hoặc instance | bảng hoặc `nil` | Dữ liệu frame gần nhất, xem bảng dưới |
| `ESP:NewDrawing(kind)` | tên loại Drawing, ví dụ `"Square"` | Drawing | Drawing tự dọn khi `Destroy` |

Các field trong bảng `GetInfo` trả về:

| Field | Ý nghĩa |
|---|---|
| `root` | BasePart dùng để tính khoảng cách và vị trí |
| `dist` | Khoảng cách tới gốc của mình, tính bằng stud |
| `hp`, `maxhp` | Máu hiện tại và máu tối đa |
| `inView` | Hộp có nằm trong màn hình không. Chỉ có sau khi mục được vẽ |
| `rect` | `{minX, minY, maxX, maxY}` nếu `inView`, ngược lại `nil` |

## Vòng lặp và config

| Hàm | Tham số | Trả về | Ghi chú |
|---|---|---|---|
| `ESP:SetUpdateMode(mode)` | `"RenderStepped"`, `"Heartbeat"` hoặc `"Stepped"` | `true`, hoặc `false` kèm lý do | Đổi sự kiện cập nhật |
| `ESP:Export()` | | string JSON | Xuất toàn bộ `ESP.Config` |
| `ESP:Import(json)` | string | `true`, hoặc `false` kèm lý do | Nạp `ESP.Config` từ JSON |
| `ESP:SaveConfig(name)` | string | `ok`, `lỗi` | Ghi `<ConfigPrefix><name>.json`, mặc định `TokaiESP_<name>.json`. Cần `writefile` |
| `ESP:LoadConfig(name)` | string | `true`, hoặc `false` kèm lý do | Đọc file trên, cần `readfile` |

## Các field

| Field | Ý nghĩa |
|---|---|
| `ESP.Enabled` | Bật hoặc tắt toàn bộ |
| `ESP.Config` | Bảng config dùng chung, xem [config.md](config.md) |
| `ESP.Priority` | Bảng đè cho các mục đã `SetPriority` |
| `ESP.Groups` | `[tên nhóm] = false` để ẩn nhóm |
| `ESP.Highlighted` | Instance đang được focus |
| `ESP.UpdateMode` | Sự kiện cập nhật hiện tại |
| `ESP.Quiet` | `true` thì không `warn`. Lỗi vẫn gửi qua `OnError` |
| `ESP.ToggleKey` | Phím bật hoặc tắt ESP, ví dụ `Enum.KeyCode.Insert`. Mặc định là `nil`, nghĩa là không có phím tắt |
| `ESP.ConfigPrefix` | Tiền tố tên file khi `SaveConfig` và `LoadConfig`, mặc định `"TokaiESP_"` |
| `ESP.Version` | Phiên bản thư viện, hiện là `"0.12.0"` |

## Opts của Add

| Opt | Kiểu | Ý nghĩa |
|---|---|---|
| `Name` | string, hoặc `function(instance) -> string` | Tên hiển thị |
| `Color` | Color3 | Màu riêng của mục |
| `Group` | string | Nhóm để bật tắt bằng `SetGroup` |
| `IsEnabled` | string, hoặc `function(model) -> bool` | string là tên nhóm. Function là kiểm tra riêng cho mục |
| `ColorDynamic` | `function(model) -> Color3` | Màu đổi theo từng frame |
| `PrimaryPart` | string, hoặc `function(model) -> BasePart` | Part dùng làm root |
| `Size` | Vector3 | Box cố định quanh root, không dùng bounding box |
| `BoxShift` | CFrame | Độ lệch của box so với root. Mặc định `CFrame.new(0, -1.5, 0)` |
| `FaceCamera` | bool | Box cố định luôn quay về camera |
| `RenderInNil` | bool | Vẫn vẽ khi model chưa nằm trong workspace |
| `Addition` | string, hoặc `function(model) -> string` | Dòng chữ phụ dưới box |
| `Label` | string | Template, ghi đè `Label` của Config cho mục này |
| `Settings` | bảng | Đè bất kỳ key nào của Config cho mục này |

## Opts của AddListener

Gồm các opt của Add (trừ `Name`, vì `Name` ở đây là bộ lọc) và thêm:

| Opt | Kiểu | Ý nghĩa |
|---|---|---|
| `Type` | string | Tên class cần khớp, ví dụ `"Model"` |
| `Name` | string | Tên instance cần khớp chính xác |
| `Validator` | `function(instance) -> bool` | Điều kiện tuỳ ý |
| `Recursive` | bool | Lắng nghe cả cháu, không chỉ con trực tiếp |
| `CustomName` | `function(instance) -> string` | Tên hiển thị cho từng instance |
| `OnAdded` | `function(instance)` | Chạy sau khi instance được thêm |

## Opts của AddEntities

Giống AddListener, nhưng `Type` và `Recursive` được cố định (`"Model"` và `true`). `Validator` là điều kiện thêm, chạy sau điều kiện mặc định "có Humanoid và không phải nhân vật player".
