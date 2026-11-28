# Tank Chaos

**Tank Chaos** là game bắn xe tăng phong cách arcade (Arcade Tank Shooter) lấy cảm hứng từ **Bang Bang Online**, phát triển bằng **Godot 4**.

- **Hướng đi:** Full Low-poly 3D + Camera Orthographic 80° + Single-player PvE (MVP)
- **Triết lý phát triển:** `Make it work → Make it fun → Make it beautiful` (`Gameplay First → Visual Second → Multiplayer Last`)

## Chạy & Kiểm thử (Godot 4.7+)

- **Mở game:** Mở thư mục dự án bằng Godot 4.7+ hoặc chạy:
  ```sh
  /Applications/Godot.app/Contents/MacOS/Godot --path .
  ```
- **Bắt đầu:** Chọn `Start match` để vào trận. Lái tới vật phẩm Rapid Fire màu vàng và theo đường đất. Khi xe địch hiện dấu `!`, lái ngang hoặc lùi vào chỗ nấp. Hạ xe tuần tra để bắt đầu phần còn lại của trận.
- **Điều khiển:** `WASD` / Phím mũi tên (di chuyển), tự ngắm và bắn đối thủ trong tầm, giữ `Left Click` / `Space` để ngắm chuột và bắn tay, `ESC` (tạm dừng), cuộn chuột (zoom).
- **Chạy bộ test tự động (Headless):**
  ```sh
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tests/test_gameplay.gd
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --fixed-fps 60 --script res://tests/test_match_smoke.gd
  ```

## Tài liệu

- [Game Design Document (GDD)](./docs/GDD.md) — Tổng hợp thiết kế V0.1, kiến trúc, danh sách 12 base assets, roadmap P0–P7 và checklist triển khai.

- [Báo cáo gameplay P5.7–P5.12](./docs/VISUAL_QA.md) — Cân bằng, kết quả kiểm thử, ảnh gameplay và điều kiện chuyển sang P6.
