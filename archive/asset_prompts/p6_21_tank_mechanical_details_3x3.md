# Tank Chaos — Pack 21 · Atlas chi tiết cơ khí xe tăng

Bổ sung cho [Pack 18–20](p6_18_20_tank_visual_refinement_3x3.md). Pack 18 chốt dáng thân, tháp và cụm xích. Pack 19 làm gọn các mảng giáp theo phe. Pack 21 bổ sung chi tiết cho các điểm nhìn còn trống sau khi dựng hình, ưu tiên mặt trên và cạnh nghiêng thấy ở camera orthographic 80°. [Ảnh gameplay hiện tại](../../docs/references/visual_qa/p6_pack17_normal_after.png).

Tạo **một PNG atlas 3×3 RGBA**, lưu ảnh gốc thành `inbox/p6_21_tank_mechanical_details_3x3.png`.

## Prompt hoàn chỉnh

```text
Create ONE original transparent PNG atlas of nine flat mechanical detail
decals for Tank Chaos, a toy-like low-poly 3D tank game. These are small
overlays for existing game meshes, viewed at an orthographic camera
angle of roughly 80 degrees above the ground. Use exactly three columns
and three rows of equal invisible cells, ordered left to right and top
to bottom. Center one isolated motif per cell with at least 15% fully
transparent padding on each edge. Output 1536×1536 or 3072×3072.

Use simple manufactured shapes, broad strokes and restrained contrasts.
Use at most three opaque color tones per motif: dark graphite, muted
steel, and a small pale accent when it improves readability. The major
shape of each decal should still read when it is only 12–20 pixels wide.
Use neutral materials suitable for blue, red and orange armor. Keep
transparent negative spaces clean. The top edge of each cell is the
forward direction for motifs mounted horizontally.

Row 1, left to right — upper hull:
1. Tow-eye pair. Two chunky dark steel D-shaped mounts side by side,
   both aligned toward the top of the cell, with large transparent
   openings. Intended for the front edge of the armor.
2. Recessed access plate. One wide shallow rectangular inset with two
   broad chamfered corners. Outline in graphite with one muted steel
   latch, and leave the surrounding space transparent.
3. Rear service handles. Two short raised-looking horizontal dark
   handle silhouettes, with one simple steel accent per handle. No
   hatching, vent slots, labels or surrounding panel.

Row 2, left to right — turret and gun:
4. Mantlet trim. One broad U-shaped graphite bracket with two short
   pale steel shoulders and a transparent center opening. Intended to
   sit around the base of the barrel when viewed from above.
5. Barrel band. A narrow wrap strip of muted dark gunmetal with two
   broad circumferential divisions, shown as a flat rectangle to wrap
   onto a cylindrical barrel. Use clean straight parallel edges.
6. Turret equipment rail. One compact graphite rail with two broad
   mounting blocks, low contrast so it remains subordinate to the
   turret and the existing team emblem.

Row 3, left to right — tracks:
7. Road-wheel hub. One chunky neutral steel circle with a flat dark
   center and one simple broad inner ring. Intended for the outer
   face of a track unit. Keep a clean circular silhouette.
8. Track end cap. One compact dark graphite end plate with chamfered
   corners and two broad wear bands. Make it symmetric left to right
   so the same detail can be mirrored.
9. Track-pad inset. One wide rectangular dark pad with two rubber-grip
   ribs, viewed flat from above. Keep both sides visually equivalent
   so it can be used on either track.

Use real RGBA transparency. No full tank, part renders in perspective,
color-coded emblems, letters, numerals, checkerboard, drop shadows,
baked reflections, thin scratch noise, large warning stripes, outside
frames, grid lines, or watermarks. Do not put decorations into the
transparent centers. Save as p6_21_tank_mechanical_details_3x3.png.
```

| Hàng | Cột 1 | Cột 2 | Cột 3 |
| --- | --- | --- | --- |
| 1 · Thân | `decal_tank_tow_eye_pair.png` | `decal_tank_access_plate.png` | `decal_tank_service_handles.png` |
| 2 · Tháp và nòng | `decal_tank_mantlet_trim.png` | `decal_tank_barrel_band.png` | `decal_tank_turret_rail.png` |
| 3 · Xích | `decal_tank_road_wheel_hub.png` | `decal_tank_track_end_cap.png` | `decal_tank_track_pad_inset.png` |

## Bàn giao và sử dụng

- Gửi PNG gốc giữ alpha và thứ tự chín ô. Khi adapt, cắt từng decal và căn tâm ra RGBA 128×128, giữ vùng rỗng trong chi tiết.
- Thử trên xe xanh trước, bắt đầu với móc kéo, viền chân nòng và tấm đệm xích. Các ô còn lại dùng theo vị trí còn trống sau khi kiểm tra ảnh trong trận.
- So ảnh cùng zoom và camera khi xe chạy, xoay tháp và có khiên. Nếu chi tiết quá nhỏ hoặc làm mờ silhouette, lược ô đó khỏi bản tích hợp. Tránh đặt hai decal đè lên cùng một vùng giáp.
