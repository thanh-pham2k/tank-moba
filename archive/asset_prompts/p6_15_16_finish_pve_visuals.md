# Tank Chaos — Danh sách bàn giao hình ảnh còn lại cho bản PvE

## Kết quả kiểm kê và phạm vi

Bộ này chốt phần hình ảnh cần xin thêm cho bản **single-player PvE hiện tại**. Arena đã có texture nền và props. Xe đã có giáp theo vai trò, chi tiết xích/nòng và decal. HUD và tám Energy đã có icon. Chớp đầu nòng, va đá, vỡ gạch, trúng giáp, khiên chặn đạn và xe bị hạ đã có flipbook trong game. Mask góc cỏ–đất đã adapt và có thể dùng để mở rộng phần mép đường.

Các phần còn lại được chia thành ba nhóm.

| Pack | File PNG gốc cần bàn giao | Mục đích |
| --- | --- | --- |
| 14 | `p6_14_tactical_markers_3x3.png` | Tín hiệu chiến thuật. Một atlas cho khóa mục tiêu, cảnh báo NPC, địch cuối và marker phụ. |
| 15a | `p6_15a_energy_collect_3x3.png` | Hiệu ứng nhặt Energy dùng chung, tô theo màu của từng Energy trong game. |
| 15b | `p6_15b_crate_break_3x3.png` | Hiệu ứng gỗ vỡ, phân biệt với gạch vỡ và xe nổ. |
| 16a | `p7_16a_tank_chaos_logo.png` | Logo chính cho menu, trang phát hành và ảnh bìa. |
| 16b | `p7_16b_tank_chaos_app_icon.png` | Icon ứng dụng, dùng được ở kích thước nhỏ. |
| 16c | `p7_16c_tank_chaos_key_art.png` | Key art ngang cho ảnh bìa hoặc splash. Godot đặt logo và chữ riêng. |

**Tổng bàn giao một lần: 6 PNG.** Pack 14 là ưu tiên gameplay. Pack 15 là lượt hoàn thiện hai hiệu ứng đang dùng hạt đơn giản. Pack 16 dành cho phát hành và có thể giao sẵn cùng đợt. Prompt âm thanh vẫn nằm riêng trong [docs/sfx_prompts](../../docs/sfx_prompts/), theo trạng thái tạm hoãn.

## Tham chiếu

- [Góc nhìn xe trong Godot](../../docs/references/visual_qa/p6_pack_10_tanks_after.png) để đối chiếu xanh dương người chơi, đỏ tuần tra và cam cứ điểm.
- [Toàn map PvE](../../docs/references/visual_qa/p6_pack_1012_full.png) để đối chiếu địa hình, đường và các vật cản.
- [Energy và HUD trong trận](../../docs/references/visual_qa/p6_ui_energy.png) và [xe bị hạ](../../docs/references/visual_qa/p6_13_destroyed.png) để đối chiếu độ nổi của hiệu ứng.

Lưu PNG gốc vào `inbox/` với tên trong bảng. Copy từng khối tiếng Anh riêng. Các khối đã ghi đầy đủ chủ thể và tên đầu ra.

## Pack 14 — Marker chiến thuật

Dùng [prompt 3×3 đầy đủ cho Pack 14](p6_14_tactical_markers_3x3.md). Hàng ưu tiên gồm khung khóa mục tiêu, cảnh báo NPC sắp bắn và dấu đối thủ cuối. Các ô còn lại bổ sung marker minimap, ẩn nấp và hướng dẫn mở đầu.

## Pack 15a — Nhặt Energy

```text
Create ONE square transparent RGBA PNG sprite sheet of a fast energy
pickup effect for Tank Chaos, a toy-like low-poly tank game with a
near-overhead orthographic camera. Arrange nine equal square cells in
one invisible 3×3 grid, chronological order left to right and top to
bottom. Output 1536×1536 or 3072×3072 if supported. Keep the pivot fixed
at the center of each cell. Leave at least 15% transparent padding
around the largest frame. Use only neutral white and light gray so
the game can tint the same effect for eight different Energy types.

Show a small inward gathering pulse, then a brief outward confirmation.
Draw chunky angled flecks and a thin, broken expanding ring. Leave the
center open during the brightest phase so the tank remains visible.
Use true transparency between shapes. Keep the overall silhouette
compact enough to show just around a single pickup.

Frame 1: two faint neutral sparks approaching the center.
Frame 2: three small sparks converge above the pickup point.
Frame 3: a short white point as the Energy is collected.
Frame 4: one thin broken ring and four small flecks expand outward.
Frame 5: the ring gets wider and dimmer, with a clear center.
Frame 6: a few short dim ring segments and two flecks.
Frame 7: two fading segments.
Frame 8: one faint fleck.
Frame 9: nearly transparent tail.

No Energy icon, tank, projectile, text, floor, a filled flash disk,
shield bubble, colored glow, cast shadow, checkerboard or visible grid.
Save as p6_15a_energy_collect_3x3.png.
```

**Tích hợp dự kiến:** Một lần tại điểm nhặt thật, khoảng 0,9–1,1 ô, 0,18–0,24 giây. Tô bằng màu Energy từ catalog. Đối chiếu với khiên để hai hiệu ứng đọc khác nhau.

## Pack 15b — Thùng gỗ vỡ

```text
Create ONE square transparent RGBA PNG sprite sheet for a wooden supply
crate breaking in Tank Chaos, a toy-like low-poly tank game viewed
from near overhead. Layout: invisible 3×3 grid, nine equal square cells,
chronological order left to right, top to bottom. Output 1536×1536 or
3072×3072 if supported. Use the same center pivot, orientation and scale
on all frames. Leave at least 15% transparent padding around the biggest
frame.

Show a short break of broad honey-brown wooden slats and a little beige
dust. Fragment silhouette should be long and thin enough to read as
wood at gameplay zoom. Use muted brown edge detail and clear negative
space. Keep it smaller and less bright than tank destruction.

Frame 1: two short wooden slats separate at the center.
Frame 2: three or four broad pieces start moving away.
Frame 3: peak scatter, with a small pale dust puff at the center.
Frame 4: wood pieces spread outward with visible gaps.
Frame 5: dust disperses; pieces are smaller and lower contrast.
Frame 6: a few short splinters and two faint puffs.
Frame 7: only two pieces and a soft trace of dust.
Frame 8: one faint splinter.
Frame 9: nearly transparent tail.

No intact crate, tank, shell, drops, gold coins, brick fragments,
orange explosion, smoke wall, floor, cast shadows, text, checkerboard
or visible grid. Save as p6_15b_crate_break_3x3.png.
```

**Tích hợp dự kiến:** Một lần khi HP thùng về 0, khoảng 1,1–1,3 ô, 0,22–0,30 giây. Loot và thời điểm rơi vẫn do game xử lý.

## Pack 16a — Logo Tank Chaos

```text
Create one original game wordmark logo for the exact title “TANK CHAOS”.
The game is a toy-like low-poly 3D tank arcade game with bold silhouettes
and a blue-versus-red battlefield palette. Set the title on one horizontal
line with custom sturdy block lettering, chamfered corners, generous
letter spacing and carefully aligned baselines. Use a warm ivory or
pale steel face with a deep blue-gray outline and one restrained amber
accent. Keep letter forms highly readable and do not add a second line.
Make the mark suitable over dark menus, pale terrain and illustrated cover art.

Output a wide transparent RGBA PNG, target 2048×1024. Center the wordmark
and keep at least 10 percent clear space around its edge. Keep the letter
counters and outside area genuinely transparent. Verify the exact spelling
TANK CHAOS. No tagline, publisher mark, trademark symbol, background panel,
scene, battle effects, watermark or checkerboard.
Save as p7_16a_tank_chaos_logo.png.
```

## Pack 16b — Icon ứng dụng

```text
Create one original square app icon for Tank Chaos, a low-poly toy tank
arcade game. Draw a single blue tank viewed from a slightly elevated
three-quarter angle. Use a chunky blue hull, a clear turret and
barrel, and dark tracks. Keep the silhouette simple enough to recognize
at 32 pixels. The tank sits on a matte dark slate-blue square with a
restrained lighter center. Use two or three broad tones with one small
warm amber accent. Make the barrel and tread silhouette read without text.

Output one 1024×1024 PNG. Use a full-bleed background with square corners.
Keep the tank and all key details inside the middle 72 percent. Avoid a
large cast shadow, high-frequency wear, weapons fire, real-world branding,
letters, numbers, a second tank, framing rings, rounded corners and
watermarks. Save as p7_16b_tank_chaos_app_icon.png.
```

## Pack 16c — Key art ngang

```text
Create one original wide 16:9 cover illustration for Tank Chaos, a
toy-like low-poly 3D single-player tank arena game. Produce one coherent
scene with a clear blue player tank in the foreground, one or two red
enemy tanks deeper in the scene, and a gritty orange fortress tank farther
away if the scene still reads clearly. Build the environment from elements
found in the game: warm dirt paths, low green shrubs, gray rocks, brick
cover and one wooden supply crate. Use stylized faceted shapes, bright
directional lighting and a restrained midair projectile or small impact
to communicate arcade combat. Keep the image readable at thumbnail size.

Put the main tank and focal action in the middle-right. Leave the upper-left
quarter visually quiet and dark enough for a separate wordmark. Keep key
subjects away from the outer edges for safe cropping. Render at 1920×1080
or higher in 16:9. This is illustrated cover art, separate from gameplay
screenshots. No lettering, title treatment, logos, HUD, health bars,
minimap, text, border or watermark.
Save as p7_16c_tank_chaos_key_art.png.
```

## Hoàn thiện trong dự án

- Dùng lại mask và texture hiện có để mở rộng mép đường. Chốt qua playtest và ảnh so sánh ở camera mặc định.
- Ảnh màn hình phát hành lấy từ bản build Godot thật, gồm mở màn, giao tranh, rừng hoặc vùng đá và cứ điểm. Key art có thể dùng lại cho splash khi cần.
- Menu, kết quả, tooltip, nút và các giá trị HUD dùng hệ UI hiện có. Logo, icon và key art được gắn khi chuẩn bị export. Kích thước crop theo nền tảng sẽ chốt khi chọn kênh phát hành.
- Khi nhận asset, kiểm tra alpha, thứ tự ô và kích thước trước khi ghi đầu ra. Atlas và prompt chuyển vào archive theo quy trình của dự án sau khi adapt đủ bộ.
