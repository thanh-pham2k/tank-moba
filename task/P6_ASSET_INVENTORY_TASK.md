# P6 — Kiểm kê và chuẩn bị asset đồ họa gameplay

**Trạng thái** · Đã đối chiếu lại sau lượt chỉnh đồ họa. Chưa cần tạo thêm prompt.

Task liên quan: [Chỉnh đồ họa gameplay](P6_GAMEPLAY_VISUAL_POLISH_TASK.md).

## Phân công

- Khi một hạng mục cần asset mới, Codex chỉ soạn prompt, quy cách đầu ra và tên file bàn giao.
- Người dùng tạo hoặc cung cấp file asset gốc. Codex sẽ kiểm tra, adapt, tích hợp và chụp ảnh QA sau khi nhận file và được yêu cầu tiếp tục.
- Các chỉnh sửa mesh, material, ánh sáng hoặc hiệu ứng dựng trực tiếp trong Godot được ghi riêng với phần đặt asset mới.

## Các nhóm cần theo dõi

| Nhóm | Tận dụng trước | Điều kiện cần prompt mới |
| --- | --- | --- |
| Xe tăng | Texture giáp xanh, đỏ, cam, xích và nòng. Chỉnh silhouette, mép vát và độ tách giữa các khối trong Godot. | Soạn bộ decal hoặc dấu nhận diện giáp nếu ba vai trò vẫn khó phân biệt ở zoom mặc định. |
| Khiên | Dựng viền sáng và phần giữa trong bằng mesh/material. | Soạn prompt lóe khiên nếu bản dựng sẵn chưa đủ rõ lúc chặn đạn. |
| Nền và mép đường | Dùng biến thể cỏ, đất, nền rừng và vùng đá hiện có để thử giảm dấu lặp và làm mềm mép. | Ưu tiên atlas mask cỏ–đất nếu ảnh thử ở zoom gameplay vẫn cho thấy mép cứng. Gồm mép thẳng, góc trong, góc ngoài và biến thể tự nhiên. |
| Props và vật cản | Dùng mesh và texture bụi, cây, đá, hai loại tường và thùng gỗ đã có. | Chỉ soạn prompt cho biến thể của prop bị lặp rõ ở khu vực đã kiểm tra. |
| Đạn và VFX giao tranh | Chớp đầu nòng đã gắn. Dùng flipbook va đá, vỡ tường và các ảnh nổ, tia lửa, khói hiện có để thử. | Cân nhắc prompt tia trúng giáp, lóe khiên hoặc xe bị hạ nếu các sự kiện vẫn khó phân biệt sau khi tích hợp. |
| Energy, HUD và minimap | Dùng bộ icon và giao diện hiện có. Minimap lấy dữ liệu từ Arena. | Soạn marker mục tiêu hoặc chỉ dẫn nếu playtest cho thấy cần thêm tín hiệu. |
| Nhận diện và phát hành | Để sau khi đồ họa gameplay được chốt. | Logo, icon ứng dụng, splash nếu cần, key art và ảnh bìa. Ảnh chụp phát hành lấy từ build Godot. |
| Âm thanh | [Đã có bộ prompt âm thanh](../docs/sfx_prompts/p6_09_gameplay_sfx.md). | Tạm hoãn theo ưu tiên hiện tại. |

## Ưu tiên khi mở lại

Thử xe và khiên bằng asset hiện có trước. Nếu có nhu cầu tạo ảnh sau khi đối chiếu trước/sau, xem xét atlas mép cỏ–đất đầu tiên. Mỗi yêu cầu tạo ảnh sẽ có prompt độc lập, ảnh tham chiếu, thứ tự ô nếu dùng atlas và tên file gốc để người dùng bàn giao.

## Kết quả đối chiếu

Xe, khiên, mép đường ở rìa rừng và hai hiệu ứng va đá/vỡ gạch đã thử được với bộ hiện có. Các điều kiện trong bảng vẫn là tiêu chí để quyết định khi cần prompt. Nếu điểm thiếu xuất hiện sau khi người dùng chơi thử, soạn prompt cho đúng hạng mục và chờ file gốc được cấp.

Đã chuẩn bị [Pack 10–12](../archive/asset_prompts/p6_10_12_gameplay_texture_polish_3x3.md) để người dùng có thể cấp đồng thời atlas decal giáp, mask cỏ–đất và chi tiết props. Ba PNG đã adapt và được lưu cùng prompt trong archive.

Đã tích hợp [Pack 13 — Phản hồi giao tranh](../archive/asset_prompts/p6_13_combat_feedback_vfx_3x3.md), gồm ba flipbook cho trúng giáp, khiên chặn đạn và xe bị hạ. Ba PNG nguồn và prompt đã vào archive.

Bộ tiếp theo là [Pack 14 — Marker chiến thuật](../archive/asset_prompts/p6_14_tactical_markers_3x3.md). Ưu tiên khóa mục tiêu, cảnh báo NPC và dấu đối thủ cuối. Atlas đã adapt, các marker chính đã gắn.

Danh sách bàn giao còn lại cho PvE: [Pack 14–16 và prompt](../archive/asset_prompts/p6_15_16_finish_pve_visuals.md). Gồm sáu PNG cho marker, hai hiệu ứng phụ và nhận diện phát hành. Ảnh gameplay sẽ chụp từ Godot.

Xem [checklist hoàn thiện PvE](PVE_RELEASE_CHECKLIST.md) để theo dõi tích hợp, playtest, QA và export sau khi nhận ảnh.

[Pack 17 — Texture mặt trên xe](../archive/asset_prompts/p6_17_tank_top_surfaces_3x3.md) bổ sung ba bề mặt cho mỗi vai trò. Đã adapt một PNG 3×3 và gắn mặt trên cho cả ba vai trò. Đã chụp đối chiếu ở camera gameplay.

Sau khi xem ảnh Pack 17, chuẩn bị [Pack 18–20](../archive/asset_prompts/p6_18_20_tank_visual_refinement_3x3.md) cho silhouette, giáp gọn hơn và tham chiếu khiên/đế Energy. Đã adapt và áp dụng hình khối, texture, khiên và đế Energy. [Pack 21](../archive/asset_prompts/p6_21_tank_mechanical_details_3x3.md) đã cắt. Ba chi tiết cơ khí đang dùng trong game, các ô còn lại để đối chiếu.
