# Tank Chaos · HUB, Garage, cửa hàng và kỹ năng chủ động

**Trạng thái** · Hoàn thành  
**Liên quan** · P10 Arsenal/Garage và phần tiến trình ngoài trận của P11 trong [roadmap](../../task/P8_P14_ROGUELITE_EXPANSION.md).  
**Asset** · [Bộ prompt HUB, Garage và combat](../asset_prompts/p10_hub_garage_combat_3x3.md) · [Bằng chứng Visual QA](../../docs/VISUAL_QA.md#p10--hub-garage-shop-weapons--active-abilities).

## Hiện trạng và mục tiêu

Game hiện vào màn Start, chọn map và mở trận. `Main.gd` và `HUD.gd` quản lý Start, Pause, Restart và kết quả. Tank người chơi có di chuyển, ngắm và tự bắn; `WeaponComponent.gd`, `TankStats.gd` và hệ Energy đã có. Luồng người chơi mong muốn là **HUB → Garage/Arsenal hoặc Shop → chọn bản đồ → chiến đấu bằng loadout đã chọn → nhận thưởng → về HUB**.

### Lát cắt đầu tiên

| Nhóm | Nội dung đề xuất |
| --- | --- |
| HUB | Play, Garage, Shop và Credits hiện có. Arsenal là một tab trong Garage. Cửa vào trận dùng bộ chọn tám map hiện tại. |
| Thân tank | Vanguard cân bằng và có sẵn, Scout cơ động và ít máu hơn, Bulwark chậm và chịu đòn tốt. |
| Vũ khí | Standard Cannon mặc định, Gatling Gun bắn nhanh và Rocket Launcher có sát thương vùng. Railgun, Tesla Cannon, Cryo Cannon, Flamethrower và Plasma Cannon làm ở đợt sau. |
| Kỹ năng chủ động | Shield Pulse tạo khiên ngắn, Turbo Boost tăng cơ động trong thời gian ngắn, Field Repair hồi máu tức thời có giới hạn. Hai ô linh hoạt dùng Q/E, mỗi kỹ năng chỉ được gắn một lần trong loadout. |
| Trang bị thụ động | Một ô tùy chọn với Armor Plate, Grippy Tracks hoặc Loader Kit. Mỗi món thay đổi một thông số dễ giải thích. |
| Cửa hàng | Một loại Credits kiếm trong game. Mua một lần để mở khóa vĩnh viễn, sau đó gắn vào ô hợp lệ trong Garage. |
| Loadout khởi đầu | Vanguard + Standard Cannon + Shield Pulse. Ô kỹ năng còn lại và ô thụ động có thể để trống. |

Tên, phím và số lượng trên là quyết định cho lát cắt đầu, có thể cân bằng trong dữ liệu. Phiên bản này dùng một hồ sơ local và một loadout đang hoạt động. Các số liệu máu, tốc độ, hồi chiêu, giá và thưởng để trong Resource với giá trị thử nghiệm dễ chỉnh.

## Danh sách task theo thứ tự triển khai

| ID | Ưu tiên | Phụ thuộc | Bàn giao |
| --- | --- | --- | --- |
| HUB-01 | P0 | — | Luồng HUB, chuyển màn và giữ entry point vào trận |
| HUB-02 | P0 | — | Catalog, quyền sở hữu, Credits, loadout và save local |
| HUB-03 | P0 | HUB-01, HUB-02 | Garage và Arsenal có chọn/so sánh/gắn trang bị |
| HUB-04 | P0 | HUB-02 | Shop, giao dịch mua và thưởng cuối trận |
| HUB-05 | P0 | HUB-02 | Ba chassis và ba vũ khí hoạt động trong Arena |
| HUB-06 | P0 | HUB-02, HUB-05 | Hai ô kỹ năng chủ động và một ô thụ động |
| HUB-07 | P0 | HUB-03–06 | Tích hợp end-to-end, test hồi quy và cân bằng lát cắt |
| HUB-08 | P1 | HUB-07 | Adapt UI/mesh/VFX, năm vũ khí còn lại và mở rộng nội dung |

### HUB-01 · Luồng ngoài trận

- [x] Tạo màn HUB và điều hướng Play, Garage, Shop. Back về đúng màn trước, có focus bàn phím và hiển thị ổn ở 1280×720, 900×900 và màn rộng.
- [x] Play mở luồng chọn map hiện có, rồi Start Match tạo đúng Arena. Đóng bộ chọn quay lại điều hướng hợp lý. Cập nhật nút Return to HUB trên màn kết quả và Pause.
- [x] HUB, Garage và Shop dừng toàn bộ gameplay, input bắn và AI phía dưới. Restart giữ map và loadout của trận đang chơi. Phần hướng dẫn Green Frontier vẫn vào được.
- **Nghiệm thu** · Đi từ HUB qua Garage, Shop và map selector bằng chuột và bàn phím. Vào đúng map, Pause, Restart và về HUB mà không còn input hoặc timer từ trận trước.

### HUB-02 · Catalog, loadout và lưu hồ sơ

- [x] Dùng ID ổn định cho chassis, vũ khí, kỹ năng, passive. Resource có tên hiển thị, mô tả, icon/preview, slot, điều kiện mở khóa, giá và các tham số gameplay theo loại.
- [x] Lưu phiên bản schema, Credits, ID đã sở hữu, loadout đang hoạt động ở `user://`. Lưu an toàn qua ghi tạm và thay file sau khi ghi thành công. Với hồ sơ cũ, thiếu trường, ID lạ hoặc lỗi đọc, phục hồi ít nhất bộ khởi đầu dùng được.
- [x] Kiểm tra ownership, đúng slot, kỹ năng trùng, ID đã bị xóa và số dư hợp lệ ở tầng xử lý, kể cả khi UI đã ẩn nút. Chụp bản cấu hình loadout cho mỗi trận.
- **Nghiệm thu** · Mở game mới hoặc nạp hồ sơ cũ vẫn vào trận được. Chọn đồ sở hữu, đóng mở game rồi thấy đúng số dư, bộ đồ và ID hợp lệ đã lưu.

### HUB-03 · Garage và Arsenal

- [x] Garage có preview tank, tabs Chassis/Vũ khí/Kỹ năng/Trang bị và ô tương ứng. Icon có trạng thái mặc định, đang gắn, đã sở hữu và bị khóa.
- [x] Cho chọn trực tiếp món đã sở hữu, xem thông số trước khi gắn và quay về loadout mặc định. Hiển thị rõ chênh lệch máu, tốc độ, nhịp bắn, vai trò và hồi chiêu. Món khóa cho mở chi tiết Shop.
- [x] Preview dùng resource thật, tránh duy trì bản sao số liệu trong UI. Tab Arsenal dùng chung catalog với Shop. Xác nhận khi hành động thay thế một ô đã trang bị nếu tương tác có thể gây nhầm.
- **Nghiệm thu** · Người chơi chọn Scout, Gatling Gun và hai kỹ năng đã sở hữu, thấy preview/trạng thái cập nhật và vào đúng loadout sau khi đổi map.

### HUB-04 · Shop và Credits

- [x] Hiển thị theo nhóm Chassis/Vũ khí/Kỹ năng/Trang bị. Card có giá, quyền sở hữu, yêu cầu mở khóa, số dư và phản hồi mua thành công hoặc thiếu Credits.
- [x] Giao dịch mua trừ Credits và ghi ownership như một thao tác nhất quán. Double click, mua trùng, thiếu Credits hoặc lỗi lưu đều có bài test. Sau mua, cho gắn món từ Garage qua điều hướng rõ ràng.
- [x] Thưởng Credits từ kết quả PvE với mức và điều kiện cấu hình được. Ghi thưởng một lần cho mỗi trận kết thúc, rồi hiển thị trong kết quả. Restart hoặc mở lại màn kết quả không cộng lặp. Rời giữa trận không cấp thưởng.
- [x] Giữ Credits và unlock giữa các trận. Energy và buff nhặt giữa trận vẫn theo vòng đời của trận.
- **Nghiệm thu** · Thắng trận nhận thưởng một lần, mua món hợp lệ, lưu quyền sở hữu, gắn và dùng được món đó sau khi mở lại game.

### HUB-05 · Chassis và vũ khí trong Godot

- [x] Nạp cấu hình chassis khi tạo player. Tận dụng movement, health và weapon hiện có. Lát cắt dùng cùng footprint hợp lệ để giữ các corridor hiện tại.
- [x] Standard Cannon giữ hành vi hiện tại. Gatling Gun có nhịp bắn nhanh và sát thương mỗi viên thấp. Rocket Launcher có vùng tác động đọc rõ, luật nhận sát thương theo team và chống tính trùng cùng một cú nổ.
- [x] Chốt một bảng tương tác cho Rapid Fire, Multi-Shot, Piercing, Damage và Bullet Speed trên từng vũ khí. Tổ hợp không hỗ trợ cần có quy tắc rõ trong Resource/UI.
- **Nghiệm thu** · Đổi vũ khí từ Garage làm thay đổi nhịp và hành vi đạn trong trận. Tự bắn, khóa mục tiêu và Restart vẫn hoạt động trên cấu hình mặc định.

### HUB-06 · Kỹ năng chủ động, trang bị thụ động và HUD

- [x] Tạo component quản lý hai slot, điều kiện dùng, thời lượng, hồi chiêu, kết thúc và dọn hiệu ứng. HUD cho thấy icon, phím, sẵn sàng, đang hiệu lực, vòng hồi và ô trống. Xử lý remap và prompt phím từ InputMap nếu dự án có luồng chỉnh phím.
- [x] Shield Pulse tái dùng nguồn khiên. Chốt tương tác với Energy Shield để tránh nhân đôi giảm sát thương. Turbo Boost áp vào tốc độ thông qua movement hiện có và tuân collider, lực băng tải, bùn và băng. Field Repair dùng cơ chế hồi máu có trần và phản hồi khi HP đã đầy.
- [x] Gắn một passive vào đúng chỉ số khi bắt đầu trận. Chốt cách cộng với stat gốc, kỹ năng và Energy. Chặn kích hoạt khi Pause, trong HUB, đã chết hoặc đang hồi. Reset khi Restart, Victory và Defeat.
- **Nghiệm thu** · Bấm Q/E dùng đúng kỹ năng đang gắn, HUD phản hồi đúng, cooldown không chạy trong Pause, tăng tốc không xuyên tường và Restart khôi phục trạng thái ban đầu.

### HUB-07 · Tích hợp và kiểm thử

- [x] Chạy Godot headless import, gameplay suite, all-map smoke test và test mới cho save/load, mua đồ, ghi thưởng và vòng đời kỹ năng.
- [x] Chạy thử luồng **nhận Credits → mua → gắn → chọn map → dùng kỹ năng và vũ khí → nhận kết quả**. Kiểm tra cả thắng, thua, thoát giữa trận, Restart và thoát game sau khi mua.
- [x] So Vanguard + Standard Cannon với hành vi trước thay đổi. Chơi thử ba chassis/vũ khí, kiểm tra đọc HUD khi bắn và ngắm, hazard vẫn rõ và thử một trận áp sát bằng Turbo Boost. Lưu ảnh HUB, Garage, Shop và HUD trong trận.
- **Nghiệm thu** · Một người chơi mới dùng được bộ mặc định, kiếm và chi Credits, giữ trang bị qua lần khởi động, dùng được kỹ năng và đi hết luồng mà không mất tiến trình hoặc nhận lặp thưởng.

### HUB-08 · Adapt asset và mở rộng

- [x] Adapt các atlas theo [bộ prompt](../asset_prompts/p10_hub_garage_combat_3x3.md). Dựng chassis và turret 3D từ ảnh tham chiếu, tái dùng icon, vật liệu và VFX hiện có khi phù hợp.
- [x] Mở rộng năm vũ khí còn lại theo P10.3, mỗi loại có test hành vi đạn, tương tác Energy và tín hiệu rõ trong combat.
- [x] Sau khi adapt đủ, archive prompt và PNG nguồn theo quy trình dự án. Xác nhận tương phản và kích thước icon trong HUB và trận, với nền tuyết và sàn nhà máy.
- **Nghiệm thu** · Asset đọc rõ ở kích thước trong game. Mesh lắp đúng vị trí xoay/đầu nòng. Các vũ khí bổ sung cấu hình bằng catalog và có test riêng.

**Ngoài phạm vi lát cắt đầu** · Thanh toán tiền thật, tài khoản hoặc đồng bộ cloud, multiplayer, âm thanh mới, Campaign đầy đủ và boss nhiều pha.

## Kết quả kiểm thử & archive

- `godot --headless --path . --import`: Pass (0 errors).
- `godot --headless --path . --script res://tests/test_gameplay.gd`: Pass.
- `godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd`: Pass (2/2 Victory).
- `TANK_ALL_MAPS=1 godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd`: Pass (8/8 Victory & mechanics verified).
- `godot --headless --path . --fixed-fps 60 --script res://tests/test_hub_garage_shop_abilities.gd`: Pass (all P10 unit & integration assertions).
- Visual QA screenshots saved in `docs/references/visual_qa/p10_*.png`; raw P10 PNGs archived in `archive/p10_atlases/`; prompt archived in `archive/asset_prompts/p10_hub_garage_combat_3x3.md`.
