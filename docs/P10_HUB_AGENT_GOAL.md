# Goal · Triển khai HUB, Garage, Shop, vũ khí và kỹ năng Tank Chaos

Tiếp tục trong repo Tank Chaos tại `/Users/thanhpv/Documents/Work/tank-moba`. Triển khai thành tính năng chơi được từ entry point bình thường của Godot. Đọc `archive/tasks/P10_HUB_GARAGE_SHOP_ABILITIES_TASK.md` để lấy phạm vi, phụ thuộc và tiêu chí nghiệm thu HUB-01 đến HUB-08. Đối chiếu worktree, các test hiện có và ảnh thật trong `inbox/` trước khi thay đổi. Dùng `archive/asset_prompts/p10_hub_garage_combat_3x3.md` làm danh mục bàn giao ảnh.

## Kết quả cần đạt

- HUB mở được Garage/Arsenal, Shop và Play. Play dùng bộ chọn tám map hiện có. Người chơi chọn tank, vũ khí, tối đa hai kỹ năng chủ động Q/E và một trang bị thụ động. Loadout đã chọn hoạt động trong trận và được giữ khi Restart.
- Lát cắt đầu dùng Vanguard, Scout và Bulwark; Standard Cannon, Gatling Gun và Rocket Launcher; Shield Pulse, Turbo Boost và Field Repair; Armor Plate, Grippy Tracks và Loader Kit. Giữ một loadout mặc định chơi được ngay cho hồ sơ mới hoặc cũ.
- Credits kiếm từ kết quả trận và được lưu cùng quyền sở hữu/loadout. Mua, gắn, nhận thưởng và mở lại game phải nhất quán. Kiểm tra thiếu Credits, mua trùng và nhận lặp thưởng. Giữ Energy và nâng cấp trong trận theo vòng đời hiện tại.
- Tự bắn, khóa mục tiêu, hướng dẫn Green Frontier, map selection và quy tắc hazard tiếp tục hoạt động. Kỹ năng có HUD, thời lượng và hồi chiêu đúng, hỗ trợ Pause và dọn trạng thái khi kết thúc hoặc Restart.
- Hoàn tất HUB-01–07 thành một vòng lặp chơi được trước. Tiếp tục HUB-08 theo tiêu chí trong task, gồm tích hợp asset đã nhận và mở rộng năm vũ khí còn lại. Dùng asset dự án và mesh có sẵn để phần gameplay tiến triển trong khi chờ ảnh. Ghi chính xác tên PNG và ô còn thiếu. Người dùng cung cấp ảnh mới.

## Xử lý ảnh đã nhận

- Kiểm kê PNG trong `inbox/` rồi đối chiếu với tên tệp, nội dung và thứ tự ô trong prompt. Một số ảnh có tên do công cụ tạo tự đặt, vì vậy xác nhận bằng nội dung trước khi phân loại. Chỉ xử lý ảnh thuộc batch P10 trong goal này.
- Dùng quy trình batch-asset-pipeline. UI và VFX cần alpha sạch. Flipbook phải giữ tỷ lệ và tâm giữa các frame. Hai atlas chassis và turret dùng làm tham chiếu để dựng 3D. Kiểm tra pivot, muzzle và HUD ở camera trong trận.
- Sau khi từng PNG nguồn được adapt và kiểm tra đủ đầu ra, đưa PNG đó vào archive theo batch. Chuyển file prompt sang `archive/asset_prompts/` sau khi cả bộ đã adapt xong. File ảnh đang thiếu hoặc lỗi và prompt còn dang dở ở vị trí active. Giữ các ảnh concept đang dùng để dựng map trong thư mục tham chiếu dự án.

## Kiểm tra và đóng task

1. Chạy Godot headless import, gameplay suite và smoke test tám map. Thêm test cho vòng đời kỹ năng, dữ liệu lưu, giao dịch mua và thưởng cuối trận. Chơi thử luồng nhận Credits, mua, gắn, chọn map, dùng vũ khí/kỹ năng, xem kết quả và mở lại hồ sơ. Lưu ảnh HUB, Garage, Shop và HUD trong trận.
2. Sau mỗi hạng mục, cập nhật checkbox và bằng chứng trong file task. Nếu còn hạng mục hoặc asset thuộc task chưa hoàn tất, ghi rõ phần còn mở và đường dẫn liên quan, đồng thời tiếp tục phần triển khai có thể làm.
3. Khi toàn bộ tiêu chí của một file task đã được xác minh, ghi trạng thái hoàn thành và kết quả test trong file, rồi chuyển file đó từ `task/` sang `archive/tasks/`. Cập nhật các liên kết liên quan, kể cả liên kết tương đối bên trong file đã chuyển. Roadmap dùng chung giữ mở nếu vẫn còn hạng mục khác.
4. Báo các tính năng đã chơi được, kết quả kiểm thử, ảnh QA, task/asset đã archive và phần còn mở nếu có. Chỉ đóng Goal khi các tiêu chí trong phạm vi đều có bằng chứng.

Tiến hành trực tiếp qua kiểm tra, triển khai, chạy thử và sửa hồi quy. Giữ phạm vi theo file task. Ưu tiên gameplay và đồ họa, để âm thanh cho đợt riêng.
