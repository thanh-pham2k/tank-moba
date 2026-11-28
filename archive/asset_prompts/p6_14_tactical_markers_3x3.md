# Tank Chaos — Pack 14 · Marker chiến thuật 3×3

## Vì sao làm bộ này tiếp theo

Pack 13 đã phân biệt trúng giáp, khiên chặn đạn và xe bị hạ. Các cảnh báo trước khi bắn và chỉ dấu điều hướng vẫn chủ yếu dùng chữ hoặc hình vẽ đơn giản. Bộ này giúp người chơi biết xe đang tự khóa ai, nhận ra cảnh báo bắn ở màn mở đầu và tìm đối thủ cuối trận mà không phải nhìn thêm một panel.

Đối chiếu [góc camera và HUD trong trận](../../docs/references/visual_qa/p6_pack_1012_forest.png), [cảnh NPC cảnh báo trước khi bắn](../../docs/references/visual_qa/intro_warning.png) và [cơ chế minimap](../../scripts/ui/Minimap.gd). Dấu khóa mục tiêu lấy từ mục tiêu thực tế trong [PlayerController](../../scripts/controllers/PlayerController.gd). Cảnh báo chỉ hiện ở những NPC có trạng thái cảnh báo thực sự. Các dấu trên minimap giữ quy tắc hiển thị hiện có.

## Prompt hoàn chỉnh

Copy nguyên khối tiếng Anh dưới đây để tạo **một PNG**, gồm chín ô theo thứ tự. Lưu bản gốc thành `inbox/p6_14_tactical_markers_3x3.png`.

```text
Create ONE square transparent PNG atlas of nine tactical gameplay markers
for Tank Chaos, a toy-like low-poly tank game with an overhead battlefield
camera. Use exactly three columns by three rows of equal invisible cells,
read left to right, top to bottom. Center one separate marker per cell
with at least 15% transparent padding on every side. Output 1536×1536 or
3072×3072 if supported. Render front-facing, flat vector-like shapes with
hard readable silhouettes and true RGBA transparency.

Use a common dark charcoal outline where applicable. Make every marker
identifiable by shape at 20–32 pixels against bright ochre dirt, muted
green terrain, gray rocks and a dark blue minimap. Use broad strokes,
up to two main colors per marker, and large open gaps. No tiny details.

Row 1, left to right:
1. Auto-lock marker for a tank in the world. Four separated ivory-white
   right-angle corner brackets with dark outlines. Leave the entire
   middle empty so the tank and turret remain unobscured.
2. NPC aiming warning for the world. One bold amber triangle with a
   dark outline and one high-contrast exclamation glyph inside. Keep the
   triangle distinct from a pickup, with no extra rings or arrows.
3. Final enemy marker for the minimap. A red-orange diamond with a thick
   light outline and a small hollow center, clearly distinct from a
   regular red enemy point. No trails or glow.

Row 2, left to right:
4. Player heading on the minimap. Solid light-cyan arrowhead pointing
   straight up, with a dark outline and a small notch at the rear.
5. Regular enemy contact on the minimap. Compact red circular dot with
   a thin dark rim and a flat center. Its silhouette must stay round.
6. Energy contact on the minimap. Small diamond with a white center and
   neutral dark outline. Keep the interior neutral so it can be tinted
   per Energy type in the game. Make it visually lighter than cell 3.

Row 3, left to right:
7. Concealed status. A muted jade stylized eye crossed by one broad
   diagonal bar. Avoid foliage silhouettes and avoid text.
8. Intro direction cue. One hollow warm-ivory upward chevron with a dark
   edge. No arrow stem, numerals or motion streaks. Make its silhouette
   taller and quieter than the green Move Speed pickup icon.
9. Compact auto-lock indicator. Two short ivory-white brackets facing
   inward with a clear gap, suitable for a very small display. Match the
   visual language of cell 1 and omit a filled background.

No tanks, shells, backgrounds, panels, drop shadows, gradients, bloom,
checkerboard, labels, text, watermarks, or visible cell borders. The
single exclamation glyph inside cell 2 is the only glyph allowed.
Save the original PNG as p6_14_tactical_markers_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `icon_tactical_auto_lock.png` | `icon_tactical_aim_warning.png` | `icon_map_final_enemy.png` |
| 2 | `icon_map_player_heading.png` | `icon_map_enemy_contact.png` | `icon_map_energy_contact.png` |
| 3 | `icon_tactical_concealed.png` | `icon_tactical_intro_direction.png` | `icon_tactical_auto_lock_compact.png` |

## Khi adapt và tích hợp

- Xuất từng ô RGBA 64×64, giữ tâm ổn định. Kiểm tra thêm ở 20, 24 và 32 px trên nền cỏ, đất và màu minimap.
- Thử ba marker hàng đầu trước. Khung khóa chỉ xuất hiện trên đối thủ được chọn, ẩn khi mất mục tiêu hoặc khi người chơi chuyển sang ngắm tay. Dấu cảnh báo đi theo trạng thái cảnh báo hiện có. Marker địch cuối chỉ dùng cho chế độ lộ địch cuối đã cấu hình.
- Ưu tiên cảnh báo NPC nếu cảnh báo và khung khóa chồng nhau. Giữ thanh máu và nòng súng dễ đọc. Hàng 2 và 3 là biến thể để thử theo từng giao diện, dùng khi vẫn dễ phân biệt ở kích thước thực.
- Màu Energy và phạm vi lộ đối thủ lấy từ game. Không đặt dấu lên địch đang ẩn hoặc ngoài phạm vi phát hiện trừ trường hợp luật địch cuối hiện có. Mũi tên hướng dẫn chỉ dùng trong đoạn mở đầu nếu cần.
- Sau khi adapt thành công, chuyển PNG gốc từ `inbox/` và prompt này vào archive theo quy trình dự án.
