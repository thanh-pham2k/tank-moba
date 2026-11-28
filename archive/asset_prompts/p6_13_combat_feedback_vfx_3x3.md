# Tank Chaos — Pack 13 · VFX phản hồi giao tranh

## Kết quả kiểm tra

Giáp xe, decal nhận diện, props, HUD và Energy đã được tích hợp. Ba flipbook chớp đầu nòng, va đá và vỡ gạch đã có điểm gọi trong game. Mở rộng mask góc và mép cỏ–đất có thể dùng Pack 11 đã adapt.

Khoảng trống đồ họa phù hợp cho đợt tiếp theo là phân biệt **đạn trúng giáp**, **đạn bị khiên chặn** và **xe bị hạ**. Va xe và xe bị hạ hiện phát hạt primitive. Kiểm tra khiên chặn sát thương nhưng chưa có hiệu ứng riêng tại điểm chạm. Hai ảnh rời hit spark và explosion cũ có thể dùng đối chiếu hình dáng. Pack này cung cấp clip nhiều frame cho ba sự kiện.

Tham chiếu [xe và khiên ở camera gameplay](../../docs/references/visual_qa/p6_pack_10_shield_after.png) và [cảnh vỡ tường](../../docs/references/visual_qa/p6_polish_brick.png). Giữ rõ xe, nòng, đạn và thanh máu. Chất liệu đồ chơi low-poly với mảng màu gọn, camera gần thẳng đứng. Âm thanh nằm ngoài đợt này.

## Bàn giao

Chạy **từng prompt độc lập**. Bàn giao ba PNG gốc trong `inbox/`, đúng thứ tự ô và tên file. Mỗi ảnh **3×3 gồm 9 frame liên tiếp**, đọc từ trái sang phải, trên xuống dưới. Khi adapt, giữ nguyên gốc và tỷ lệ của cả chuỗi; đầu ra dự kiến RGBA 384×384, mỗi frame 128×128. Những kích thước và thời lượng trong bảng là điểm bắt đầu để test trong Godot.

| Pack | PNG gốc | Tích hợp dự kiến |
| --- | --- | --- |
| 13a | `p6_13a_armor_hit_3x3.png` | Tâm tại vị trí đạn làm xe mất HP, rộng khoảng 0,65–0,85 ô, 0,12–0,16 giây |
| 13b | `p6_13b_shield_impact_3x3.png` | Tâm tại điểm khiên chặn đạn, rộng khoảng 0,75–0,95 ô, 0,16–0,22 giây |
| 13c | `p6_13c_tank_destroyed_3x3.png` | Tâm xe bị hạ, rộng khoảng 1,2–1,5 ô, 0,30–0,40 giây |

## 13a — Tia đạn trúng giáp

```text
Generate ONE square 3×3 transparent PNG sprite sheet of a tank shell
hitting armored metal in Tank Chaos, a toy-like low-poly 3D arcade game
with a near-overhead orthographic camera. Use nine equal invisible cells
at 1536×1536, or 3072×3072 if supported. Place frames in chronological
order, left to right, top to bottom. Each cell shows the same event,
with the hit pivot fixed at the cell center and unchanged scale.
Keep at least 15% transparent margin around the largest frame.

Palette: warm amber, pale yellow, and two or three charcoal-gray chips.
Use a tight angular silhouette and short sparks. Keep the hit point
readable at around half a tank width. Draw clear chunky marks.

Frame 1: tiny amber contact point.
Frame 2: sharp short yellow flash grows from the pivot.
Frame 3: peak angular star with three short radial sparks.
Frame 4: star collapses as two metal chips travel outward.
Frame 5: only a few amber streaks and the traveling chips remain.
Frame 6: shorter low-opacity sparks.
Frame 7: two faint separated dots.
Frame 8: one faint ember.
Frame 9: nearly transparent clean tail.

Use true RGBA and transparent negative space. Exclude the tank, shell,
ground, shield, smoke cloud, cast shadow, captions, borders, checkerboard
and grid lines. Save as p6_13a_armor_hit_3x3.png.
```

## 13b — Khiên chặn đạn

```text
Generate ONE square 3×3 transparent PNG sprite sheet of a projectile
being stopped by an energy shield in Tank Chaos, a toy-like low-poly
3D arcade tank game viewed from near overhead. Use nine equal invisible
cells, left to right and top to bottom, at 1536×1536 or 3072×3072.
Each frame shares a fixed central impact pivot and scale. Keep at least
15% transparent margin around the largest frame.

Draw a brief LOCAL shield contact ripple. Use cool cyan, pale blue and
a small bright blue-white edge. Keep the middle and most of each cell
transparent. The effect is a thin broken ring around the impact point
with a few geometric traces attached to it. Keep the ring centered on
the impact, with no orientation that requires rotation at runtime.

Frame 1: a small cyan point at contact.
Frame 2: the point opens into two thin arcs.
Frame 3: one crisp broken cyan ring at peak brightness.
Frame 4: the ring grows with a few short geometric traces.
Frame 5: wider ring with lower brightness.
Frame 6: ring separates into three fading arcs.
Frame 7: arcs shrink in opacity.
Frame 8: a single faint trace.
Frame 9: nearly transparent clean tail.

Use true RGBA. Exclude a full shield bubble, a fill disk, tank, shell,
orange damage sparks, explosion, ground, text, checkerboard, grid lines
and borders. Save as p6_13b_shield_impact_3x3.png.
```

## 13c — Xe tăng bị hạ

```text
Generate ONE square 3×3 transparent PNG sprite sheet of a small toy-like
arcade tank being destroyed. Draw only the stylized destruction effect
for Tank Chaos, viewed from a fixed near-overhead orthographic camera.
Use nine equal invisible cells, left to right and top to bottom, at
1536×1536 or 3072×3072. The center pivot stays fixed in every cell.
Keep at least 15% transparent margin around the largest frame. Keep the
event broad enough to signal a destroyed vehicle yet compact enough
to leave nearby tanks and projectiles visible.

Use warm orange, pale amber, charcoal metal fragments and muted gray
smoke. Use chunky geometric fragments and separated smoke lobes with
transparent gaps. Limit the high-brightness phase to the opening burst.

Frame 1: small bright ignition at the center.
Frame 2: compact orange burst with a few charcoal fragments.
Frame 3: peak angular burst, fragments separating from the center.
Frame 4: flames contract; a few short fragment trails remain.
Frame 5: flames dim and two or three small gray puffs appear.
Frame 6: puffs move outward and begin fading.
Frame 7: sparse low-opacity puffs and fragments.
Frame 8: thin gray traces only.
Frame 9: nearly transparent clean tail.

Use true RGBA. Exclude vehicle silhouettes or wrecks, foliage, ground,
brick rubble, large solid smoke clouds, screen-wide flashes, blood,
cast shadows, text, checkerboard, grid lines and borders.
Save as p6_13c_tank_destroyed_3x3.png.
```

## Kiểm tra trước khi nhận

- Mỗi PNG có đúng chín frame của cùng một clip. Alpha thật, gốc và kích thước không nhảy giữa các frame.
- Giáp dùng tia vàng ấm ngắn. Khiên dùng vòng cyan có tâm trong. Xe bị hạ có mảnh kim loại và khói xám. Ba tín hiệu cần nhận ra ở zoom mặc định.
- Khi tích hợp, thử trước ở một cảnh bắn thường và một cảnh Triple/Five-Way. Hiệu ứng trúng giáp chỉ hiện khi xe thực sự mất HP; hiệu ứng khiên chỉ hiện khi khiên chặn đạn.
