
# Cách hoạt động

## Vòng lặp mỗi frame

Sự kiện cập nhật do `UpdateMode` quyết định (mặc định là `RenderStepped`). Mỗi lần sự kiện bắn, thư viện chạy:

1. Gọi `OnFrameBegin(cam)`.
2. Kiểm tra `Throttle` và `RefreshRate`. Nếu frame này bị bỏ qua thì không vẽ gì, nhưng hook vẫn được gọi.
3. Nếu `ESP.Enabled` là false: ẩn mọi drawing và tắt chams.
4. Nếu bật:
   - Với mỗi player, hỏi `GetCharacter` để lấy character hiện tại.
   - Với mỗi mục, kiểm tra theo thứ tự: mục có đang tắt không, nhóm, `IsEnabled`, `Filter`, root, máu, khoảng cách.
   - Nếu `NearestLimit` lớn hơn 0, giữ lại N mục gần nhất.
   - Với mỗi mục còn lại: ẩn drawing cũ, vẽ lại, gọi `OnTargetDrawn`.
5. Gọi `OnFrameEnd(cam)`.

## Thứ tự lớp khi vẽ

Drawing nằm theo thứ tự tạo lần đầu: cái tạo trước nằm dưới. Vì vậy viền luôn được tạo trước màu chính, và nền được tạo trước khung.

Drawing tạo bằng `NewDrawing` nằm theo thứ tự tạo như mọi drawing khác. Muốn nó nằm dưới ESP, tạo trước khi nạp mục đầu tiên.

## Hệ tọa độ

- `WorldToViewportPoint` trả về một Vector3. Trục Z là khoảng cách trước camera. Z nhỏ hơn hoặc bằng 0 nghĩa là điểm nằm sau lưng camera, thư viện bỏ điểm đó.
- Box 2D là bao của 8 góc bounding box, bỏ các góc sau camera.
- Mũi tên dùng hướng trên camera phẳng (chỉ yaw và roll), giống Sense. Đầu mũi tên kẹp cách mép màn hình 25 px.

## Đơn vị

| Đại lượng | Đơn vị | Ghi chú |
|---|---|---|
| Khoảng cách | stud | Hiện mét khi `Meters = true`, 1 stud = 0.28 m |
| Kích thước chữ, viền, cạnh | px | |
| Kích thước box tối đa | stud | `MaxBoxSize` |
| Thời gian | giây | `RefreshRate` |

## Độ đặc

Hai kiểu độ đặc khác nhau. Xem chi tiết trong [config.md](config.md).

- Drawing (`...Transparency`, `...Opacity`): 1 là đặc, 0 là ẩn.
- Highlight (`ChamsFillTransparency`, `ChamsOutlineTransparency`): 0 là đặc, 1 là trong suốt.

## Chams

- `ChamsStyle = "Highlight"`: tạo Highlight của Roblox, đặt trong folder `TokaiChams` (trong `gethui` hoặc `CoreGui`), `Adornee` trỏ vào model. Không sửa character.
- `ChamsStyle = "Quad"`: vẽ từng part của model bằng đường thẳng và tam giác. Không dùng Highlight. Bỏ qua HumanoidRootPart và part trong suốt.

## Bộ nhớ

- Mỗi mục giữ một bảng drawing riêng và dùng lại qua các frame. Drawing không được xoá mỗi frame, chỉ ẩn.
- `Remove`, `Clear` và `Destroy` gỡ toàn bộ drawing và Highlight của mục.
- Drawing do `NewDrawing` tạo được gỡ khi `Destroy`.

## Singleton

Thư viện ghi instance đang chạy vào `getgenv().TokaiESP`. Khi nạp lại, bản cũ được `Destroy` trước rồi mới nạp bản mới. Nếu không có `getgenv`, dùng `_G`.

## Lỗi trong hook

Hook lỗi không làm dừng vòng lặp. Lỗi được gửi qua `OnError`, mỗi hook chỉ báo một lần. Nếu không gán `OnError`, lỗi được `warn` một lần, trừ khi `ESP.Quiet` là true.
