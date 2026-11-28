# Tank Chaos — Pack 18–20 · Chỉnh hình ảnh xe ở góc gameplay

## Đọc ảnh hiện tại

[Ảnh Godot sau Pack 17](../../docs/references/visual_qa/p6_pack17_normal_after.png) là mốc so sánh. Thân xe còn giống một khối tròn nhỏ nằm giữa hai dải xích thẳng. Các mảng giáp sáng, viền tháp và huy hiệu dồn vào vùng nhỏ nên khó đọc hướng tiến. Hướng chỉnh là thân dài có mũi rõ, tháp gọn và dải xích nhìn thành một cụm cơ khí. Dùng ít mảng màu hơn trên mỗi mặt. Vòng khiên và icon Energy cần đủ rõ trên nền đất mà vẫn để xe là điểm nhìn chính.

Mỗi khối tiếng Anh là một prompt hoàn chỉnh cho **một PNG atlas 3×3**. Bàn giao PNG gốc trong `inbox/`. Pack 18 và 20 là ảnh tham chiếu để dựng lại phần nhìn trong Godot. Pack 19 là texture có thể cắt và gắn sau khi chốt hình khối.

| Thứ tự | File gốc | Mục đích |
| --- | --- | --- |
| 18 | `p6_18_tank_shape_studies_3x3.png` | Chốt silhouette thân–tháp–xích và kiểm tra ở camera mặc định. |
| 19 | `p6_19_tank_refined_surfaces_3x3.png` | Thử lại chất liệu giáp với ít mảng màu, giữ một điểm nhấn chính. |
| 20 | `p6_20_tank_shield_pickup_studies_3x3.png` | Thử viền khiên và đế Energy gọn, ít che xe. |

## Pack 18 — Tham chiếu hình khối xe

```text
Create ONE 3×3 square visual reference sheet for Tank Chaos, an original
toy-like low-poly 3D tank game. Use nine equal invisible cells, in order
left to right and top to bottom. Center one isolated study per cell with
15% padding on every side. Output 1536×1536 or 3072×3072, on pure white.

Redesign the appearance of one shared compact tank platform. Give it an
elongated beveled hull with a clear sloped front, a compact low turret,
one short gun barrel and two dark tread units. Each tread unit is a single
visually connected object with a dark base, chamfered ends and three or
four broad tread divisions. Seats, turret and tracks should fit above the
existing roughly square collision footprint. Avoid large overhangs.

Use the same compact proportions and same part placement in all views.
Use two or three value levels per material, one restrained team mark at
most, and clear height separation between hull, turret and treads. Front
faces the top of the cell in near-overhead views. Use consistent light
from upper left, with clean value separation on bevels. No cast shadow.

Row 1, left to right:
1. Complete cobalt-blue tank, near-overhead orthographic view at 80
   degrees above ground. Barrel points straight up.
2. The same blue tank at the same camera angle, with turret rotated
   45 degrees clockwise. Hull and tracks still point up.
3. The same blue tank from elevated front three-quarter view, showing
   the front slope, tread thickness and clearance below the turret.

Row 2, left to right:
4. Isolated elongated upper hull, same proportions, near-overhead view.
5. Isolated compact turret with short barrel, near-overhead view.
6. One isolated dark tread unit with visible guard, elevated three-quarter
   view, showing how the guard and band form one coherent block.

Row 3, left to right:
7. Complete player version, cobalt blue, at 80 degrees.
8. Complete patrol version in warm muted red, same geometry and camera.
9. Complete fortress version in amber-orange with charcoal tracks,
   same geometry and camera. Use a clear orange rather than yellow.

No scenery, HUD, Energy, glow, lettering, real-world tank markings,
busy camouflage, decorative clutter, grid lines, labels, or watermark.
Save as p6_18_tank_shape_studies_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | Xe xanh nhìn 80° | Cùng xe, tháp xoay 45° | Góc ba phần tư trước |
| 2 | Thân giáp riêng | Tháp và nòng riêng | Một cụm xích riêng |
| 3 | Xe xanh | Xe đỏ | Xe cứ điểm cam |

## Pack 19 — Texture giáp gọn hơn

```text
Create ONE square 3×3 PNG atlas of nine opaque albedo swatches for
a toy-like low-poly tank viewed from near overhead. Use nine equal
invisible square cells, left to right and top to bottom. Keep one
centered square motif per cell with 15% pure white (#FFFFFF) padding
on each side. Output 1536×1536 or 3072×3072. The top of each cell
points toward the front of the hull or barrel.

Use flat paint and a matte finish. Each surface has one dominant base
color and no more than one simple secondary panel plus one wide seam.
Keep the secondary value restrained. Leave a quiet middle for the
existing turret hatch and team decal. No bright rings, wedges pointing
in different directions or a paint pattern that looks like a separate
floating piece. Keep track materials continuously dark from end to end.
Preserve the same layout across roles so only the coloring changes.

Row 1, left to right:
1. Blue hull: deep cobalt main plate, slightly lighter continuous
   front plate and one broad seam.
2. Blue turret: medium cobalt, small muted lighter forward edge and
   clean continuous center.
3. Blue track guard: charcoal blue-gray, subtle longitudinal dark
   divider, two broad short horizontal tread grooves.

Row 2:
4. Patrol hull: same layout as cell 1, muted brick-red instead of blue.
5. Patrol turret: same layout as cell 2, medium warm red.
6. Patrol track guard: same layout as cell 3, neutral charcoal slate
   with a restrained warm undertone.

Row 3:
7. Fortress hull: same layout as cell 1, deep burnt orange, restrained
   amber at the front.
8. Fortress turret: same layout as cell 2, medium amber-orange with
   one muted dark rear strip.
9. Fortress track guard: same layout as cell 3, warm graphite.

Do not render a tank, silhouette, hatch, barrel, role emblem, shadows,
baked light gradients, highlights, numbers, scratches, text, grid
lines, stickers, checkerboard, transparency or watermark.
Save as p6_19_tank_refined_surfaces_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | Giáp thân xanh | Tháp xanh | Che xích xanh than |
| 2 | Giáp thân đỏ | Tháp đỏ | Che xích xám than |
| 3 | Giáp thân cam | Tháp cam | Che xích graphite |

**Khi adapt:** Cắt lề, xuất RGB 256 hoặc 512 px. Giữ hướng mũi ở trên và giữ cạnh riêng của từng vật liệu. Thử trước trên xe xanh cùng mesh và ánh sáng mới, rồi mới áp cho hai vai trò còn lại. Nếu decal cũ cạnh tranh với mảng giáp, giảm số decal nhìn thấy ở camera gameplay.

## Pack 20 — Tham chiếu khiên và đế Energy

```text
Create ONE square 3×3 PNG visual reference sheet for the shield and
Energy pickup presentation in Tank Chaos, a toy-like low-poly arcade
tank game viewed from 80 degrees above the ground. Use nine equal
invisible cells in row-major order, with 15% white padding per cell.
Output 1536×1536 or 3072×3072. Use the same scale across studies
within each row. The background is pure white, with no scenery.

The shield is an active-state indicator around a tank. The center
must remain fully open and must leave the barrel and hull readable.
Use a restrained pale cyan rim, drawn with a simple flat color.
An Energy pickup stands on a small grounded charcoal-neutral base
with a small colored core. Keep large empty space above the base for
the existing game icon. Avoid a large bright block or glossy bubble.

Row 1 — shield shapes, no tanks:
1. One thin continuous pale cyan rim, empty center.
2. One thin cyan rim divided into four quiet arcs with short gaps.
3. One thin cyan rim with two short stronger accents at opposite sides.

Row 2 — Energy base shapes, in muted neutral tones, no icons:
4. Small octagonal low pedestal with a dark rim and flat central inset.
5. Small beveled circular puck with a recessed central socket.
6. Small beveled square platform with a charcoal edge and central inset.

Row 3 — Energy state color studies, same base as cell 4 and no icons:
7. Compact amber core on the dark base.
8. Compact emerald core on the same base.
9. Compact violet core on the same base.

No tank, HUD, arrows, text, exclamation marks, cropped shapes, solid
shield interiors, large halos, bloom, shadows, grid lines or watermark.
Save as p6_20_tank_shield_pickup_studies_3x3.png.
```

Dùng Pack 20 để chọn một kiểu viền khiên và một kiểu chân đế chung. Màu và icon của tám Energy vẫn lấy từ catalog trong Godot.

## Bàn giao và duyệt trong Godot

- Mỗi PNG có đúng chín ô. Giữ file gốc và thứ tự, tránh resize qua ứng dụng chat.
- Pack 18 là ưu tiên vì silhouette quyết định cảm giác khi nhìn nhỏ. Dùng cùng kích thước collider và pivot hiện có làm chuẩn khi dựng hình. Pack 20 chỉ đổi hình thức khiên và pickup.
- Khi nhận đủ, ưu tiên thử một xe xanh và một Energy cạnh nhau. Chụp cùng camera/zoom với mốc hiện tại, gồm xe thường, xe đang xoay tháp và xe có khiên. Mở rộng khi dáng và hướng tiến dễ đọc.
