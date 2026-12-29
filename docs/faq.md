
# FAQ

## Không thấy gì trên màn hình

Kiểm tra lần lượt:

1. `ESP.Enabled` có là `true` không.
2. Có ít nhất một cờ hiển thị đang bật: `Box`, `Name`, `HealthBar`, `Tracer`, `Skeleton`, `Chams`.
3. Khoảng cách: `MaxDistance` cho player, `ObjectMaxDistance` cho object. Thử tăng lên để kiểm tra.
4. `Filter` có trả về `false` không.
5. Nhóm có đang bị tắt không. Xem `ESP.Groups`.
6. Mục có model và có part gốc không.
7. Executor có `Drawing` không.

## Hook báo lỗi

Gán `OnError` để xem nội dung lỗi:

```lua
ESP.OnError = function(message)
    warn("[ESP] " .. tostring(message))
end
```

Mỗi hook chỉ báo một lần, nên sau lần đầu sẽ không còn thông báo lặp lại. Lỗi trong vẽ một mục được báo kèm tên mục.

## Thanh máu không hiện trên object

Thanh máu và chữ máu chỉ hiện với player, mục có Humanoid, hoặc khi đã gán `GetHealth`. Object không có Humanoid không có máu để vẽ. Muốn hiện thì gán `GetHealth` trả về giá trị của object đó.

## Box sai kích thước

- Model quá to: kẹp bằng `MaxBoxSize`.
- Bounding box của model không đúng: gán `GetBounds`, hoặc dùng `Size` với `BoxShift` khi `Add`.
- Object nhỏ hoặc không có kích thước: dùng `Size`.

## Không có xương

Skeleton lấy từ Motor6D. Model không có Motor6D thì xương trống. Gán `GetBones` để trả về các cặp part tự chọn.

## Không có head dot

Head dot cần một part tên `Head` trong model. Model không có part này thì không vẽ.

## Chams không hiện

- Kiểm tra `Chams = true`.
- Với `ChamsStyle = "Highlight"`, executor phải hỗ trợ Highlight.
- Chams đặt trong folder `TokaiChams`. Nếu executor không có `gethui`, folder nằm trong `CoreGui`.

## FPS thấp

Thử theo thứ tự:

1. Đặt `RefreshRate` lên 0.05 hoặc 0.1.
2. Bật `Throttle`, tăng `ThrottleStep` lên 3 hoặc 4.
3. Đặt `NearestLimit` về 10 đến 20.
4. Tắt những thứ tốn nhất: `ChamsStyle = "Quad"` với R15, `Skeleton`, `ChinaHat`, `Box3D`.
5. Đổi `UpdateMode` sang `"Heartbeat"` nếu không cần đồng bộ với render.

## Config lưu ở đâu

`SaveConfig(name)` ghi file `<ConfigPrefix><name>.json` vào thư mục workspace của executor, mặc định là `TokaiESP_<name>.json`. Cần `writefile`. `LoadConfig` đọc lại file này, cần `readfile`. Đổi `ESP.ConfigPrefix` để đặt tên khác.

## Nạp từ GitHub báo lỗi

- Executor có thể chặn `HttpGet`. Dùng cách nạp từ file local.
- Repo phải là public. Repo private thì `HttpGet` không đọc được.
- Kiểm tra lại nhánh và đường dẫn file trong link raw.

## Có kiểm tra tường (wall check) không

Không có sẵn trong thư viện. Nếu cần, viết điều kiện riêng bằng `Filter` hoặc `IsEnabled`, dùng `Workspace:Raycast` từ camera tới mục.

## Có team và friends không

Không có sẵn. Dùng `Filter` hoặc `GetColor` để tự xử lý theo logic của game.

## Có chạy trên mobile không

Chưa kiểm tra.

## Báo lỗi như thế nào

Gửi kèm: tên executor, phiên bản thư viện (`ESP.Version`), đoạn code gây lỗi, và nội dung lỗi từ `OnError` hoặc dòng `warn` có tiền tố `[絶対空眼Tokaihub]`.
