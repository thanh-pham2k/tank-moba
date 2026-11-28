# Tank Chaos — Ba atlas bổ sung chi tiết đồ họa gameplay

Tank Chaos dùng mesh 3D low-poly, camera orthographic nghiêng 80° và lưới 1×1. Các atlas này bổ sung chi tiết cho xe, mép cỏ–đất và props hiện có. Đọc từng prompt như một yêu cầu độc lập. Mỗi prompt tạo **một PNG**, tổng cộng **ba PNG, 27 ô**.

| Pack | File gốc trong `inbox/` | Định dạng |
| --- | --- | --- |
| 10 · Decal giáp xe | `p6_10_tank_decals_3x3.png` | RGBA, nền trong suốt |
| 11 · Mask cỏ–đất | `p6_11_grass_dirt_masks_3x3.png` | PNG grayscale 8-bit, đen/trắng/xám |
| 12 · Chi tiết props | `p6_12_prop_detail_overlays_3x3.png` | RGBA, nền trong suốt |

Ảnh tham chiếu: [xe ở zoom mặc định](../../docs/references/visual_qa/p6_polish_normal_after.png), [mép đường rìa rừng](../../docs/references/visual_qa/p6_polish_forest.png), [bộ prop low-poly](../../docs/references/props/) và [kho tiếp tế](../../docs/references/visual_qa/p6_texture_detail_supply.png). Bên cung cấp tạo và giao PNG gốc. Khi adapt, giữ nguyên atlas gốc, tên file và thứ tự các ô.

## Pack 10 — Decal giáp xe

```text
Create ONE square 3×3 PNG atlas of nine individual gameplay decals for
Tank Chaos, a toy-like low-poly 3D tank game viewed from 80 degrees above
the ground. Use nine equal invisible square cells, ordered left to right
and top to bottom. Target 1536×1536, or 3072×3072 if supported. Center one
decal per cell with at least 15% transparent padding on each edge.

Draw flat orthographic surface overlays with strong simple silhouettes,
clean edges and broad strokes. The decal will be shrunk and laid on top
of an existing blue, red or burnt-orange material. Keep details readable
at small in-game size. Use charcoal, muted steel and restrained accent
colors. Render true RGBA and leave the background and cutouts transparent.
Textures must lay flat on the existing vehicle mesh.

Row 1, left to right:
1. Armor seam: two simple dark-edged panel seams, one straight and one
   angled, designed to run across a top armor plate.
2. Front glacis detail: compact trapezoid plate with a shallow steel
   edge and two short broad marks identifying the front of the hull.
3. Engine vent: three broad parallel slots in a compact rectangle,
   dark charcoal with a muted rim.

Row 2, left to right:
4. Turret hatch: one small circular rim with a single hinge mark and
   transparent center, readable from overhead.
5. Track guard: one narrow rectangular overlay with two large shallow
   sections, oriented vertically for application along a side of the hull.
6. Track link band: one long narrow strip of large, evenly spaced
   rectangular links, oriented vertically. Use muted metal and rubber.

Row 3, left to right:
7. Blue player insignia: cyan or pale blue double chevron with a dark
   edge, with no characters or logos.
8. Red patrol insignia: off-white or muted coral split bar with a dark
   edge, different in silhouette from the player chevron.
9. Orange fortress insignia: amber block shield with three small dark
   rectangular divisions, visually heavier than the patrol insignia.

No complete vehicles, rendered props, terrain, backgrounds, shadow,
strong specular highlights, tiny scratches, text, numbers, logos,
checkerboard, or visible grid.
Save as p6_10_tank_decals_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `decal_armor_seam.png` | `decal_front_glacis.png` | `decal_engine_vent.png` |
| 2 | `decal_turret_hatch.png` | `decal_track_guard.png` | `decal_track_link_band.png` |
| 3 | `decal_role_player.png` | `decal_role_patrol.png` | `decal_role_fortress.png` |

## Pack 11 — Mask chuyển tiếp cỏ–đất

```text
Create ONE square 3×3 atlas of nine grayscale terrain blend masks.
This is input data for blending existing grass and dirt textures in
a low-poly tank game. Use the full area of each equal square cell,
edge to edge. Use exactly 3 columns and 3 rows with no outer padding,
internal gutters, separators, outlines, labels, or any drawn grid.
Output an opaque 8-bit grayscale PNG at exactly 1536×1536 if supported.

White (#FFFFFF) reveals grass. Black (#000000) reveals dirt.
Gray is only for the narrow soft blend between them. Make broad
shape changes visible from a top-down view, with a gently irregular
grass line. No painted grass blades, pebbles, dirt patterns, lighting,
or colored pixels. Do not add alpha transparency. North is the top of
each cell. Keep the named edge zones unambiguous for modular placement.

Row 1, left to right:
1. Straight edge: north white, south black, with a near-horizontal
   blend centered vertically. Make the left and right edge profiles match.
2. Wavy edge: north white, south black. One shallow organic wave,
   with the same left and right edge profiles as cell 1.
3. Broken edge: north white, south black. Two broad tooth-like lobes,
   same endpoint heights as cell 1 and a soft continuous transition.

Row 2, left to right:
4. Inside corner: white across north and west, black in the southeast
   quadrant. Blend the white-to-black boundary through a concave corner.
5. Outside corner: white in the northwest quadrant, black across
   south and east. Blend through a rounded convex corner.
6. Wide curve: northeast black, southwest white. One broad curved arc
   through the cell. No small islands or secondary lines.

Row 3, left to right:
7. Slight grass intrusion: north white, south black, with one low white
   bulge into the black region and a narrow feathered edge.
8. Clustered grass intrusion: north white, south black, with two
   connected larger white patches pushing south. Keep the south edge black.
9. Dirt intrusion: north white, south black, with a single black tongue
   extending north into the white region. Keep the north edge white.

Use solid black and white for the interior regions. Along shared edges,
keep side colors stable so masks can be rotated and joined in-engine.
Save as p6_11_grass_dirt_masks_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `mask_edge_straight.png` | `mask_edge_wavy.png` | `mask_edge_broken.png` |
| 2 | `mask_corner_inside.png` | `mask_corner_outside.png` | `mask_curve_wide.png` |
| 3 | `mask_grass_intrusion_small.png` | `mask_grass_intrusion_cluster.png` | `mask_dirt_intrusion.png` |

Cắt lưới theo tọa độ cố định. Vùng trắng và đen là dữ liệu mask, giữ nguyên khi adapt. Dùng bản xoay để tạo hướng khác trong Godot. Kiểm tra mối nối thực tế giữa các ô trước khi áp dụng rộng.

## Pack 12 — Chi tiết bề mặt props

```text
Create ONE square 3×3 PNG atlas containing nine isolated transparent
surface-detail overlays for existing low-poly 3D props in Tank Chaos.
Use exactly 3 columns and 3 rows of equal invisible cells. Read left to
right and top to bottom. Target 1536×1536, or 3072×3072 if supported.
Center one detail per cell with at least 15% transparent edge padding.

Draw flat orthographic marks with chunky shapes and restrained contrast.
These overlays will sit on existing textured objects at a near-overhead
gameplay camera. Use real RGBA and keep the empty space transparent.
Make each detail read at low resolution. Use one cohesive patch per cell
with at most a few broad marks. No full prop renders or solid backplates.

Row 1, left to right:
1. Brick edge chips: a few warm terracotta chips and short dark notches
   for the top edge of a destructible brick wall.
2. Steel seam: a clean cool blue-gray panel joint with two broad muted
   rivets for an indestructible boundary wall.
3. Crate joinery: honey-brown plank join marks with two dark nail heads.
   Leave the wooden cross brace to the existing mesh.

Row 2, left to right:
4. Rounded boulder grain: broad neutral-gray mottling in a small patch.
5. Angular outcrop grain: two subdued slate-colored fracture lines
   meeting at a clear angle.
6. Stone slab layers: two broad, low-contrast cool-gray parallel strata.

Row 3, left to right:
7. Trunk bark grooves: two broad warm brown vertical grain marks.
8. Low bush detail: three small light olive patches suggesting
   sparse leaf clusters.
9. Dense bush detail: two broad deep-green lobes with a subdued olive
   accent. The overlay should stay darker than the low bush.

No new mesh silhouettes, no floor, cast shadows, lighting gradients,
thin noise, tiny scratches, colored backgrounds, text, checkerboard,
watermarks, or visible grid.
Save as p6_12_prop_detail_overlays_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 | `decal_prop_brick_chips.png` | `decal_prop_steel_joint.png` | `decal_prop_crate_joinery.png` |
| 2 | `decal_prop_round_rock_grain.png` | `decal_prop_angular_rock_fracture.png` | `decal_prop_slab_layers.png` |
| 3 | `decal_prop_bark_grooves.png` | `decal_prop_low_bush_leaves.png` | `decal_prop_dense_bush_lobes.png` |

## Kiểm tra khi bàn giao

- Mỗi file có đúng 9 ô và đúng thứ tự theo bảng. Ưu tiên PNG gốc với kích thước chia hết cho 3.
- Pack 10 và 12 dùng alpha thật. Nếu công cụ không giữ alpha, ghi rõ để xử lý khi adapt. Pack 11 là mask grayscale phủ kín từng ô.
- Khi tích hợp, thử ở camera và zoom mặc định, với cảnh rừng, đường đất và giao tranh. Ưu tiên dấu nhận diện xe, nòng súng, đạn và Energy còn dễ đọc.
