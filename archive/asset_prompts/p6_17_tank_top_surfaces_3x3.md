# Tank Chaos — Pack 17 · Texture mặt trên xe tăng 3×3

## Bối cảnh cho agent tạo ảnh

Trong Godot, chassis là khối giáp vát kéo dài, tháp pháo là khối tám cạnh xoay độc lập và hai dải xích dùng mesh riêng. Giáp thân và tháp hiện dùng chung một texture theo vai trò, nên khi xem từ camera orthographic 80° ở zoom mặc định, hai khối nhìn khá đồng màu. Pack 17 tách màu bề mặt theo từng bộ phận và chủ đích dùng **chi tiết lớn**, dễ đọc khi xe chỉ chiếm vài chục pixel.

- [Ba vai trò xe ở góc nhìn gameplay](../../docs/references/visual_qa/p6_pack_10_tanks_after.png)
- [Prefab xe dùng chung](../../scenes/tanks/BaseTank.tscn)
- [Khiên và dáng xe nhìn từ trên](../../docs/references/visual_qa/p6_polish_shield_after.png)

Xe người chơi màu xanh dương, NPC tuần tra màu đỏ và NPC cứ điểm màu cam đất. Dấu nhận diện, nắp tháp pháo, decal giáp mũi, cửa thông gió và hướng nòng đã có trong Godot. Atlas bổ sung nền giáp và đường ghép tấm lớn, để trống vùng đặt các chi tiết đó.

## Prompt hoàn chỉnh

Copy nguyên khối tiếng Anh dưới đây. Tạo **một PNG atlas 3×3**, lưu file gốc thành `inbox/p6_17_tank_top_surfaces_3x3.png`.

```text
Create ONE square PNG atlas of nine flat top-surface albedo textures
for the existing 3D tank meshes in Tank Chaos, a toy-like low-poly arcade
game. Gameplay uses an orthographic near-overhead camera. These are
square material swatches that will be UV-mapped onto meshes.

Use exactly three columns by three rows of equal invisible square cells,
read left to right then top to bottom. Create one centered square swatch
per cell, with 15% pure white (#FFFFFF) padding on every side. Fill each
inner swatch edge to edge with opaque paint. Keep the swatch outline
perfectly square for cropping. Output 1536×1536 or 3072×3072 if supported.
The top edge of each cell is the forward direction, toward the front
of the hull or toward the barrel for the turret.

Use only two or three broad blocks of value per surface. Paint large flat
shapes, wide panel seams and occasional broad, restrained wear. The tank
must remain readable on ochre dirt, muted green grass and gray rock
when shown only a few dozen pixels wide. Keep the same panel layout,
value hierarchy, dimensions, orientation and seam placement across
all three rows. Vary the team colors only. Preserve recognizability
in the blue, red and amber-orange families at gameplay zoom.

Row 1, left to right — BLUE PLAYER:
1. Hull upper armor. Rich cobalt-blue main plate, a darker rear band
   and one lighter broad trapezoidal front plate in the upper third.
   Use at most two wide seam marks. Leave the central region visually quiet
   under the rotating turret and leave room on the front and rear plates
   for existing game decals.
2. Turret upper armor. Medium cobalt-blue base, one broad lighter
   forward band and a slightly deeper band toward the rear.
   Use a broad shallow angular panel seam, with calm clear space in the
   middle and lower center for the existing hatch and role decal.
3. Track-guard top. Dark desaturated blue slate with two or three broad
   transverse divisions across its length. Keep it darker than the hull.
   Keep both long side edges visually equivalent so the same texture
   can be used on left and right.

Row 2, left to right — RED PATROL:
4. Hull upper armor. Repeat the exact layout of cell 1 in warm medium
   red, dark muted red at the rear and lighter red at the front.
5. Turret upper armor. Repeat the exact layout and reserved center of
   cell 2 in warm red, with a slightly lighter forward band.
6. Track-guard top. Repeat the exact divisions and symmetry of cell 3
   in dark red-brown slate. Keep it darker than the hull.

Row 3, left to right — ORANGE FORTRESS:
7. Hull upper armor. Repeat the exact layout of cell 1 in deep
   amber-orange, burnt-orange rear and a lighter muted amber front.
   Keep it clearly warmer and more orange than the patrol red.
8. Turret upper armor. Repeat the exact layout and reserved center of
   cell 2 in burnt orange, with a broad warm amber forward band.
9. Track-guard top. Repeat the exact divisions and symmetry of cell 3
   in dark warm graphite with a subtle amber undertone.

Render only flat color information. No tanks, part silhouettes, barrel,
hatch, holes, silhouette-shaped alpha, drop shadows, lighting gradients,
metallic reflections, bloom, numbers, text, symbols, camouflage, tiny
scratch noise, visible grid, checkerboard, frames, or watermarks.
Save the original PNG as p6_17_tank_top_surfaces_3x3.png.
```

## Thứ tự ô và tên sau khi cắt

| Vai trò | Cột 1 — Thân | Cột 2 — Tháp pháo | Cột 3 — Che xích |
| --- | --- | --- | --- |
| Hàng 1 · Xe xanh | `tex_tank_player_hull_top.png` | `tex_tank_player_turret_top.png` | `tex_tank_player_track_guard_top.png` |
| Hàng 2 · Xe đỏ | `tex_tank_patrol_hull_top.png` | `tex_tank_patrol_turret_top.png` | `tex_tank_patrol_track_guard_top.png` |
| Hàng 3 · Xe cứ điểm cam | `tex_tank_fortress_hull_top.png` | `tex_tank_fortress_turret_top.png` | `tex_tank_fortress_track_guard_top.png` |

## Khi adapt và thử trong Godot

- Cắt theo thứ tự trên, bỏ lề trắng và xuất ảnh màu RGB 256×256 hoặc 512×512. Đây là ảnh bản đồ từng mặt. Đừng xử lý mép như tile nền lặp.
- Thử hàng xe xanh trước. Đặt các texture lên mặt trên tương ứng. Mặt tháp bám theo pivot tháp, mặt giáp và che xích bám theo thân. Mặt bên giữ vật liệu hiện có. Bố trí và kích thước UV sẽ được cân theo prefab sau khi nhận ảnh.
- Kiểm tra trước/sau ở cùng vị trí, camera và zoom mặc định, cả lúc quay nòng và bật khiên. Giữ màu phe rõ, decal vai trò dễ thấy và đường ghép không lẫn với cạnh tháp. Sau đó áp cùng cách lên hai hàng xe còn lại.
- Bên cung cấp bàn giao một PNG gốc. Sau khi adapt đủ chín ảnh, chuyển PNG nguồn và prompt vào archive theo quy trình dự án.
