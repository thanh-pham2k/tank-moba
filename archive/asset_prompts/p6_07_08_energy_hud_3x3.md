# Tank Chaos — Atlas Energy và HUD 3×3

## Kiểm kê trước khi tạo thêm ảnh

Repo hiện có 40 PNG texture, ba flipbook 3×3 và bốn ảnh VFX rời. Props và các biến thể nền đã có asset gắn trong Arena. Bộ vật liệu xe, muzzle flash, va chạm đá, vỡ tường, nổ, tia lửa và khói đã có PNG để thử tích hợp. Ưu tiên dùng các file đó để kiểm tra trực tiếp trước khi đặt thêm ảnh cùng loại.

Khoảng trống rõ nhất là **biểu tượng Energy**. Game có tám loại Energy với mesh và ký hiệu chữ, còn HUD đang dùng panel, thanh máu và nút của Godot. Tạo Pack 07 trước. Làm Pack 08 nếu muốn đồng bộ giao diện sau khi thử icon trong HUD.

## Bối cảnh và bàn giao

Tank Chaos là game xe tăng low-poly 3D kiểu đồ chơi, xem từ camera orthographic gần thẳng đứng. Xe xanh và xe đỏ phải dễ phân biệt. UI nằm trên nền rừng xanh, đường đất nâu và vùng đá xám, nên hình khối đơn giản và độ tương phản quan trọng hơn chi tiết nhỏ.

- [Ảnh HUD và nền rừng trong Godot](../../docs/references/visual_qa/p6_texture_detail_forest.png)
- [Ảnh kho tiếp tế và Energy trên đường đất](../../docs/references/visual_qa/p6_texture_detail_supply.png)
- [Màu gốc của tám Energy](../../scripts/resources/EnergyCatalog.gd)
- [Scene HUD hiện có](../../scenes/ui/HUD.tscn)

Mỗi khối tiếng Anh bên dưới là một prompt hoàn chỉnh cho **một PNG**. Giữ thứ tự trái sang phải rồi từ trên xuống. Xuất bản gốc vào `inbox/`. Dùng ảnh vuông 1536×1536 hoặc 3072×3072, chia đều cho ba. Ưu tiên alpha thật. Tránh nền caro được vẽ vào ảnh. Các tên trong bảng là tên PNG sau khi cắt.

## Pack 07 — Biểu tượng Energy

**PNG gốc** `inbox/p6_07_energy_icons_3x3.png`

```text
Create ONE square PNG atlas containing nine separate game UI icons for
Tank Chaos, a toy-like low-poly 3D tank game. Use exactly 3 columns by
3 rows, with nine equal invisible cells. Arrange the icons in the order
below, left to right and top to bottom. Center one icon per cell with
at least 15% empty padding on all sides. Target 1536×1536 or 3072×3072.

Make simple front-facing symbols with clean angular silhouettes, broad
solid shapes, and the same dark charcoal outline weight on every icon.
Each icon must remain identifiable by silhouette alone when shrunk to
24×24 px. Limit each icon to two or three color tones. Use soft, small
highlights only if they remain legible at that size. Keep colors
saturated enough for a dark HUD but avoid glow and bloom.

Row 1:
1. Rapid Fire — orange #FF8514. Two staggered short shells and a
   compact angular muzzle burst, to convey repeated firing.
2. Move Speed — green #2EE059. A broad right-pointing chevron with
   a short wide motion streak. Use no shell shape.
3. Multi-Shot — purple #B840F5. Three clearly separated wedges
   spreading from one point in a wide fan.

Row 2:
4. Damage — red #F23338. A single heavy impact star with a bold center.
5. Bullet Speed — yellow #FAE029. One long narrow shell with two
   horizontal speed trails. Use a stronger horizontal silhouette
   than the orange Rapid Fire icon.
6. Shield — blue #339EFF. A compact shield silhouette with a simple
   inner face. Use no cross or spark.

Row 3:
7. Repair — ivory white #F5FAFF. A single bold medical plus with a
   charcoal outline to keep it visible over light terrain.
8. Piercing Shot — cyan #26EBF2. A narrow pointed shell passing
   through a split plate, with a visible gap at the penetration point.
9. Generic Energy — neutral teal. A simple faceted diamond used only
   as a fallback power-up symbol, distinct from all eight abilities.

Render with true transparent RGBA outside the symbols. If transparent
export is unavailable, use a pure flat #FF00FF background with no magenta
inside any icon. Do not add letters, numbers, labels, frames, badges,
cast shadows, backgrounds within icons, watermarks, or visible grid lines.
Save the original PNG as p6_07_energy_icons_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `icon_energy_rapid_fire.png` | `icon_energy_move_speed.png` | `icon_energy_multi_shot.png` |
| 2 | `icon_energy_damage.png` | `icon_energy_bullet_speed.png` | `icon_energy_shield.png` |
| 3 | `icon_energy_repair.png` | `icon_energy_piercing.png` | `icon_energy_generic.png` |

**Khi adapt:** Xuất từng icon RGBA 64×64 vào `assets/ui/`, căn tâm đồng nhất. Kiểm tra thêm ở 24×24 trên cả nền tối lẫn nền đường đất. Ô 9 là biểu tượng dự phòng, không tạo thêm loại Energy. Gắn thử vào bảng chỉ số, thông báo nhặt Energy và hướng dẫn đầu trận. Đối chiếu màu với catalog trước khi dùng thay ký hiệu trên map. Nếu dùng nền magenta, xử lý riêng phần nền khi cắt để giữ nguyên nét tím và viền của Multi-Shot.

## Pack 08 — Nền và khung HUD

**PNG gốc** `inbox/p6_08_hud_chrome_3x3.png`

```text
Create ONE square 3×3 PNG atlas with nine individual blank interface
surfaces for Tank Chaos. This is a readable tactical arcade tank HUD.
Use exactly nine equal invisible cells, ordered left to right then top
to bottom. Place one centered square sample in each cell with at least
15% transparent padding on every side. Target 1536×1536 or 3072×3072.

Use near-black blue slate, muted steel edges and small controlled color
accents. The middle of every sample must be flat and visually quiet so
Godot can draw text and icons over it. Design corners for nine-slice
scaling: consistently sized corners, simple uniform straight edge runs,
and construction that remains clean when stretched to a widescreen
panel or button. Use a single restrained border per sample.

Row 1:
1. Status HUD panel — blue-black center, subtle muted steel border.
2. Pickup toast panel — blue-black center and a low-contrast blue-gray border,
   designed for a single line of text.
3. Intro or pause panel — slightly deeper slate center and a thicker
   subdued steel edge, designed for several lines of text.

Row 2:
4. Primary button normal — medium-dark steel blue with a clean edge.
5. Primary button hover or focus — same silhouette as cell 4, brighter
   edge and slightly brighter blue fill.
6. Primary button pressed — same silhouette as cells 4 and 5, darker
   fill and a slightly stronger inner edge.

Row 3:
7. HP bar track — very dark charcoal slate with a small inset edge.
8. HP bar fill — solid muted green, flat center and restrained highlight.
9. Shield bar fill — solid teal-blue, matching the exact shape and
   construction of cell 8.

Keep button samples 4 through 6 pixel-aligned, with matching corner
radius and dimensions. Keep samples 7 through 9 similarly aligned.
Use transparent RGBA outside each sample. If alpha export is unavailable,
use flat #FF00FF as the background. No text, numbers, icons, directional
lighting, cast shadow, noise, patterns, glow, watermarks, or visible grid.
Save the original PNG as p6_08_hud_chrome_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `ui_panel_status.png` | `ui_panel_pickup_toast.png` | `ui_panel_modal.png` |
| 2 | `ui_button_normal.png` | `ui_button_hover.png` | `ui_button_pressed.png` |
| 3 | `ui_bar_track.png` | `ui_bar_health_fill.png` | `ui_bar_shield_fill.png` |

**Khi adapt:** Xuất RGBA. Panel và nút dùng StyleBoxTexture với lề nine-slice đo sau khi cắt. Thanh máu vẫn lấy giá trị từ Godot. Các nhãn, số, lời hướng dẫn và trạng thái trận do UI hiện có render. Kiểm tra độ tương phản của chữ ở 1280×720 và khả năng kéo giãn ở khung rộng.

## Checklist gửi ảnh

- Mỗi PNG có đúng 9 ô. Hai atlas được gửi dưới dạng hai file riêng.
- Không có chữ, số, lưới, watermark hoặc hình bị chạm vào mép ô.
- Kiểm tra silhouette của tám Energy ở kích thước nhỏ, đặc biệt ba loại liên quan đến đạn.
- Giữ đúng màu nền đã dùng và báo nếu file dùng alpha thật hay nền magenta.
