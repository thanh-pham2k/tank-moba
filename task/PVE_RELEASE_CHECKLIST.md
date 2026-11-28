# Tank Chaos — Checklist hoàn thiện bản PvE

**Phạm vi** · Bản chơi đơn hiện tại với một Arena, hướng dẫn đầu trận, lên cấp trong trận, Victory, Defeat và Restart. Multiplayer, Team Battle, thêm bản đồ và thêm lớp xe thuộc roadmap sau bản này.

## 1. Asset cần bàn giao

Đã nhận và adapt đủ **6 PNG**. Chạy từng prompt độc lập. Người dùng cung cấp PNG gốc trong `inbox/`; Codex kiểm tra, adapt và tích hợp. [Prompt Pack 14](../archive/asset_prompts/p6_14_tactical_markers_3x3.md) · [Prompt Pack 15–16](../archive/asset_prompts/p6_15_16_finish_pve_visuals.md).

| Ưu tiên | File gốc | Đầu ra hoặc tiêu chí nhận |
| --- | --- | --- |
| Gameplay | `p6_14_tactical_markers_3x3.png` | Một atlas RGBA chín ô. Khung khóa có tâm trống, cảnh báo vàng rõ và dấu địch cuối phân biệt được với địch thường. |
| Gameplay | `p6_15a_energy_collect_3x3.png` | Flipbook RGBA chín frame, hiệu ứng trung tính để tô màu theo Energy. |
| Gameplay | `p6_15b_crate_break_3x3.png` | Flipbook RGBA chín frame, mảnh gỗ và bụi phân biệt với gạch vỡ. |
| Phát hành | `p7_16a_tank_chaos_logo.png` | Wordmark ngang nền trong suốt. Đọc đúng dòng chữ TANK CHAOS ở kích thước nhỏ. |
| Phát hành | `p7_16b_tank_chaos_app_icon.png` | PNG vuông 1024×1024. Dáng xe xanh rõ ở 32 px. |
| Phát hành | `p7_16c_tank_chaos_key_art.png` | PNG 16:9, tối thiểu 1920×1080. Bố cục có khoảng đặt logo. Dùng lại cho splash nếu cần. |

Ảnh gameplay phát hành chụp từ build thật. Định dạng icon và crop theo kênh xuất bản lấy từ nguồn trên. Bộ texture, props, mask cỏ–đất, icon Energy và flipbook giao tranh chính đã có sẵn. Âm thanh hiện phát cue tổng hợp. Nếu mở lại hạng mục âm thanh, dùng [bộ 9 prompt WAV riêng](../docs/sfx_prompts/p6_09_gameplay_sfx.md). Đợt hoàn thiện đồ họa hiện tại giữ âm thanh tạm hoãn.

## 2. Khép phần triển khai đồ họa

- [x] **Pack 14:** cắt 9 marker, thử ba dấu chính ở kích thước gameplay trước. Khung khóa bám mục tiêu thực và ẩn khi mất mục tiêu hoặc chuyển ngắm tay. Cảnh báo ưu tiên khi trùng khung khóa. Địch cuối tuân theo luật minimap hiện có. Marker phụ chỉ dùng khi có chỗ và giúp đọc thông tin.
- [x] **Pack 15:** nhặt Energy chỉ phát một clip tại điểm nhặt và tô màu theo loại. Thùng chỉ phát clip khi bị phá, giữ thời điểm rơi loot. Kiểm tra phân biệt bốn tín hiệu trúng giáp, khiên chặn, vỡ thùng và vỡ gạch khi bắn nhanh.
- [ ] **Mép đường toàn map:** thử cả mask góc và đoạn cong của Pack 11 đã adapt, kiểm tra chuyển tiếp ở rừng, vùng đá và kho. Đối chiếu giao lộ, cung đường hẹp và góc trong/ngoài để giữ rõ đường đi.
- [ ] **Kiểm tra nhận diện:** đọc nhanh xe xanh, đỏ, cam, hướng thân và nòng, viền khiên, đạn và Energy ở zoom mặc định. Chụp trước/sau cùng camera. Xem ở 1280×720, 1920×1080 và các tỷ lệ đã kiểm tra như 1920×540, 900×900.
- [x] **Archive:** sau khi đã ghi đủ đầu ra, chuyển ảnh gốc từ `inbox/` và prompt dùng chung sau khi đủ file. Prompt ảnh và prompt SFX ở hai thư mục riêng.

## 3. Playtest và cân bằng

- [ ] Chạy tối thiểu một trận hoàn chỉnh bằng điều khiển người chơi, từ Start qua hướng dẫn, nhặt Energy, giao tranh ở rừng/vùng đá và đánh cứ điểm tới Victory hoặc Defeat.
- [ ] Ghi thời điểm hạ NPC đầu, thời điểm có Multi-Shot, thời lượng trận và lượng HP còn lại. Chốt độ khó và nhịp tiến triển. Mục tiêu ban đầu là 5–10 phút, số liệu chạy script chỉ dùng làm kiểm tra kỹ thuật.
- [ ] Thử ngắm tự động, giữ nút bắn tay để phá cover, hồi máu, khiên, piercing, nhặt loot và ẩn nấp. Kiểm tra cửa tắt mở sau khi phá tường, địch cuối tìm được và Restart đặt lại toàn bộ trận.
- [ ] Kiểm tra Pause/Resume, Victory/Defeat, thoát và mở lại game. Chốt các lỗi cản chơi trước khi khóa bản phát hành.

## 4. QA và hiệu năng

- [ ] Import và chạy `test_gameplay.gd` cùng `test_match_smoke.gd` trên bản checkout sạch. Kiểm tra log khởi chạy, lúc giao tranh và lúc thoát.
- [ ] Chạy stress có render với năm NPC và Five-Way tối đa. So frame time p95, mức đỉnh đạn/hiệu ứng và draw calls với báo cáo QA gần nhất. Nếu giảm hiệu năng, kiểm tra VFX chồng, bóng đổ và các lớp nền trước.
- [ ] Rà khả năng đọc HUD, không tràn mép hay che vùng ngắm ở những kích thước cửa sổ được hỗ trợ. Kiểm tra cả chuột và phím, trong lúc chuyển tiêu điểm cửa sổ và khi resize.
- [ ] Ghi kết quả thực tế, ảnh và lỗi còn mở vào `docs/VISUAL_QA.md`.

## 5. Build và phát hành PvE

- [ ] Chốt nền tảng/kênh phát hành cho lượt đầu. Repo hiện chưa có `export_presets.cfg`. Thêm preset cho nền tảng đã chọn và kiểm tra yêu cầu riêng về ký, đóng gói hoặc hosting nếu áp dụng.
- [x] Gắn icon ứng dụng, logo ở menu và key art ở splash.
- [ ] Chốt số phiên bản, tên file gói và hướng dẫn chạy.
- [ ] Test bản export độc lập trên môi trường đích. Mở game ngoài editor, vào trận, bật/tắt Pause, tới màn kết quả, Restart và thoát. Kiểm tra texture/VFX có mặt và log sạch.
- [ ] Chụp bộ ảnh phát hành từ build đã kiểm tra. Chuẩn bị mô tả ngắn, điều khiển, phạm vi bản PvE, cấu hình đã thử, ghi công asset và các giới hạn đã biết.
- [ ] Commit bản ứng viên phát hành và xác minh có thể build lại từ checkout sạch. Khi có yêu cầu phát hành, dùng bản đã kiểm tra và tag tương ứng.

**Điều kiện đóng checklist:** Bản export PvE chạy được trên nền tảng đích, vòng đời trận và điều khiển được thử bằng người chơi, QA tự động và stress đạt, hình ảnh dễ đọc ở camera mặc định và tài liệu phát hành khớp với build.
