# Tank Chaos · Prompt tạo asset HUB, Garage, Shop và kỹ năng

Mỗi khối tiếng Anh là một prompt hoàn chỉnh để copy sang agent tạo ảnh. Tạo trước bộ 01–06, các flipbook 07–09 và nền HUB 10. Dùng [task triển khai](../tasks/P10_HUB_GARAGE_SHOP_ABILITIES_TASK.md) để hiểu luồng và trạng thái.

- **01–02, 05–06** là ảnh UI có nền trong suốt. Game dựng layout, tên, giá, phím, số, chỉ số và trạng thái bằng Godot. Các khung dùng vùng giữa thoáng để đặt nội dung động.
- **03–04** là tham chiếu dựng chassis và turret 3D tách rời. Dùng cùng chiều trước, vị trí vòng xoay và tỷ lệ gắn. PNG dùng để đối chiếu hình khối khi dựng mesh.
- **07–09** là flipbook. Từng hiệu ứng có một tệp nguồn, tâm cố định và đủ chín frame theo thứ tự. **10** là nền HUB toàn cảnh.
- Đặt PNG đúng tên vào [inbox](../../inbox/). Dùng lại logo, icon Energy, khung và VFX hiện có nếu đã phù hợp. Xem [asset hiện tại](../ASSET_SPEC.md). Sau khi adapt đủ mới archive prompt và các PNG nguồn của bộ này.

## 01 · HUB · Biểu tượng điều hướng

Tệp nguồn `p10_hub_navigation_3x3.png`.

```text
Create an original Tank Chaos low-poly arcade asset sheet named p10_hub_navigation_3x3.png.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use a transparent RGBA background, crisp edges and no ground plane or cast shadow.

Nine original HUD and menu glyphs in the same toy-like arcade visual language. Slate-blue steel and off-white silhouettes; amber is used sparingly for highlighted navigation. Use broad recognition shapes, even visual weight and no lettering.

Cell 1 (row 1, col 1 → ui_p10_hub_navigation_play.png): Forward play triangle built into a rounded armored plate, clear at small sizes.
Cell 2 (row 1, col 2 → ui_p10_hub_navigation_garage.png): Compact tank parked beneath a two-post garage gantry, minimal silhouette.
Cell 3 (row 1, col 3 → ui_p10_hub_navigation_arsenal.png): Turret block paired with a detached short barrel, obvious mechanical inventory symbol.
Cell 4 (row 2, col 1 → ui_p10_hub_navigation_shop.png): Compact supply crate with a small coin at its lower corner, no lettering.
Cell 5 (row 2, col 2 → ui_p10_hub_navigation_chassis.png): Tank hull and parallel dark track outlines seen from overhead.
Cell 6 (row 2, col 3 → ui_p10_hub_navigation_abilities.png): Angular four-point energy pulse with a thick glowing core.
Cell 7 (row 3, col 1 → ui_p10_hub_navigation_equipment.png): Single steel armor plate with a large bolt and one small tool notch.
Cell 8 (row 3, col 2 → ui_p10_hub_navigation_back.png): Simple broad left-pointing chevron in cool white-blue.
Cell 9 (row 3, col 3 → ui_p10_hub_navigation_settings.png): Six-tooth steel gear with an open circular center.
```

## 02 · HUB/Garage · Khung và trạng thái UI

Tệp nguồn `p10_garage_ui_components_3x3.png`.

```text
Create an original Tank Chaos low-poly arcade asset sheet named p10_garage_ui_components_3x3.png.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use a transparent RGBA background, crisp edges and no ground plane or cast shadow.

Nine isolated blank UI components for a Godot interface. Use dark navy graphite, softened steel borders and subtle bevels. Design for nine-slicing where appropriate. Leave the central 65 percent flat and neutral so live text and icons have contrast. Use consistent corner radii, border thickness and quiet accents. No mockup screen and no embedded text.

Cell 1 (row 1, col 1 → ui_p10_garage_ui_components_panel_frame.png): Large blank beveled panel with evenly spaced corner casing, same quiet treatment on all edges.
Cell 2 (row 1, col 2 → ui_p10_garage_ui_components_item_card.png): Neutral empty inventory card with a big center window and subtle edge stroke.
Cell 3 (row 1, col 3 → ui_p10_garage_ui_components_item_card_selected.png): Exact silhouette of cell 2 with a crisp narrow amber selected outline and quiet inner fill.
Cell 4 (row 2, col 1 → ui_p10_garage_ui_components_item_card_locked.png): Exact silhouette of cell 2 with muted graphite border and modest darkened treatment.
Cell 5 (row 2, col 2 → ui_p10_garage_ui_components_action_default.png): Blank blue-gray rectangular primary button skin with generous stretchable center.
Cell 6 (row 2, col 3 → ui_p10_garage_ui_components_action_focused.png): Exact silhouette of cell 5 with clear thin pale cyan keyboard-focus outline.
Cell 7 (row 3, col 1 → ui_p10_garage_ui_components_action_pressed.png): Exact silhouette of cell 5 with restrained inset shading.
Cell 8 (row 3, col 2 → ui_p10_garage_ui_components_slot_frame.png): Square equipment socket with inset dark center and four broad corner brackets.
Cell 9 (row 3, col 3 → ui_p10_garage_ui_components_stat_bar_track.png): Long blank horizontal stat-bar track on dark graphite, neutral center and no filled indicator.
```

## 03 · Garage · Chassis Vanguard, Scout và Bulwark

Tệp nguồn `p10_chassis_model_refs_3x3.png`.

```text
Create an original Tank Chaos low-poly arcade asset sheet named p10_chassis_model_refs_3x3.png.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use a perfectly flat solid white #FFFFFF background. Keep shadowing on the object only, with no ground plane, cast shadow or pedestal.

Modeling references in three rows, one tank family per row. Within every row show the same vehicle chassis from top, right side and 60-degree overhead three-quarter views in that order. Keep forward toward the image top for overhead views and toward image right in side view. Leave a visible circular empty turret mounting collar centered in the same relative fore-aft position. No turret or weapon attached. Use exposed dark tracks, faceted toy-like armor, coherent blue paint and broad light-dark planes. Game footprints remain comparable across classes.

Cell 1 (row 1, col 1 → ref_p10_chassis_model_refs_vanguard_top.png): Vanguard top view with balanced width, easy-to-read glacis and two dark track strips.
Cell 2 (row 1, col 2 → ref_p10_chassis_model_refs_vanguard_side.png): Exact Vanguard right profile with three road-wheel relief masses and a broad level hull.
Cell 3 (row 1, col 3 → ref_p10_chassis_model_refs_vanguard_three_quarter.png): Same Vanguard with an armor bevel, empty mount and visible track guard on the near side.
Cell 4 (row 2, col 1 → ref_p10_chassis_model_refs_scout_top.png): Scout top view with a visibly tapered upper hull and slim guards within a comparable footprint.
Cell 5 (row 2, col 2 → ref_p10_chassis_model_refs_scout_side.png): Exact Scout right profile, low hull and light rear engine profile.
Cell 6 (row 2, col 3 → ref_p10_chassis_model_refs_scout_three_quarter.png): Same Scout with tapered nose, wedge guards and centered empty mount.
Cell 7 (row 3, col 1 → ref_p10_chassis_model_refs_bulwark_top.png): Bulwark top view with wide layered cheek plates and reinforced guards.
Cell 8 (row 3, col 2 → ref_p10_chassis_model_refs_bulwark_side.png): Exact Bulwark right profile with taller slab armor and chunky track relief.
Cell 9 (row 3, col 3 → ref_p10_chassis_model_refs_bulwark_three_quarter.png): Same Bulwark with stepped side armor and broad plate seams.
```

## 04 · Arsenal · Tám cụm vũ khí và vòng lắp

Tệp nguồn `p10_weapon_model_refs_3x3.png`.

```text
Create an original Tank Chaos low-poly arcade asset sheet named p10_weapon_model_refs_3x3.png.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use a perfectly flat solid white #FFFFFF background. Keep shadowing on the object only, with no ground plane, cast shadow or pedestal.

Create original detached stylized turret assemblies for a fictional low-poly tank game. All cells use the same 65-degree overhead orthographic view, with muzzle pointing toward the image top. Each weapon has a visible underside mounting ring of the same diameter and a compact rotation footprint. Match graphite casings with muted blue accents. Broad recognizable silhouettes and simple secondary details.

Cell 1 (row 1, col 1 → ref_p10_weapon_model_refs_standard_cannon.png): Single conventional medium-length barrel, angular mantlet and readable muzzle cap.
Cell 2 (row 1, col 2 → ref_p10_weapon_model_refs_gatling_gun.png): Compact rotating cluster of short parallel barrels, round front cap and small side motor housing.
Cell 3 (row 1, col 3 → ref_p10_weapon_model_refs_rocket_launcher.png): Box-like pod with four clearly separate short capped ports and a thick mounting saddle.
Cell 4 (row 2, col 1 → ref_p10_weapon_model_refs_railgun.png): Long narrow rail-shaped housing with paired fins and clean dark negative space down the center.
Cell 5 (row 2, col 2 → ref_p10_weapon_model_refs_tesla_cannon.png): Pair of broad fork electrodes and a compact blue-violet coil around the housing.
Cell 6 (row 2, col 3 → ref_p10_weapon_model_refs_cryo_cannon.png): Wide short emitter with icy cyan heat-exchanger fins and blunt muzzle.
Cell 7 (row 3, col 1 → ref_p10_weapon_model_refs_flamethrower.png): Short shrouded nozzle and compact fictional amber canister silhouettes integrated at the back.
Cell 8 (row 3, col 2 → ref_p10_weapon_model_refs_plasma_cannon.png): Chunky luminous blue energy chamber with broad outer brackets and a short tubular emitter.
Cell 9 (row 3, col 3 → ref_p10_weapon_model_refs_mounting_ring.png): Standalone neutral empty circular turret mounting ring, common interface for all eight assemblies.
```

## 05 · Shop · Credits, trang bị và trạng thái

Tệp nguồn `p10_shop_equipment_icons_3x3.png`.

```text
Create an original Tank Chaos low-poly arcade asset sheet named p10_shop_equipment_icons_3x3.png.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use a transparent RGBA background, crisp edges and no ground plane or cast shadow.

Nine consistent original inventory glyphs, broad beveled shapes with navy shadows, quiet steel and one controlled accent per subject. Icons are centered and readable at 48 pixels. Invent a fictional Credit token with no currency symbol or text. Keep status glyphs visually distinct from item illustrations.

Cell 1 (row 1, col 1 → ui_p10_shop_equipment_icons_credit.png): Single thick alloy token with a centered angular notch motif and warm brass rim.
Cell 2 (row 1, col 2 → ui_p10_shop_equipment_icons_armor_plate.png): Low beveled layered steel armor plate with a large corner fastener.
Cell 3 (row 1, col 3 → ui_p10_shop_equipment_icons_grippy_tracks.png): Short isolated dark tank-track strip with three broad raised traction lugs.
Cell 4 (row 2, col 1 → ui_p10_shop_equipment_icons_loader_kit.png): Compact mechanical feed cartridge with a dark slot and a stout pale retaining clasp.
Cell 5 (row 2, col 2 → ui_p10_shop_equipment_icons_owned.png): Clear ownership checkmark centered inside a small blue-gray rounded stamp.
Cell 6 (row 2, col 3 → ui_p10_shop_equipment_icons_locked.png): Rounded padlock with broad pale shackle and empty body silhouette.
Cell 7 (row 3, col 1 → ui_p10_shop_equipment_icons_equipped.png): Simple fitting clasp snapping onto a dark equipment socket, cool pale highlight.
Cell 8 (row 3, col 2 → ui_p10_shop_equipment_icons_reward.png): Open compact supply box with two visible alloy tokens and restrained glint.
Cell 9 (row 3, col 3 → ui_p10_shop_equipment_icons_insufficient_credits.png): Outlined Credit token and a compact amber warning triangle, no text.
```

## 06 · Kỹ năng · Icon và trạng thái HUD

Tệp nguồn `p10_ability_hud_icons_3x3.png`.

```text
Create an original Tank Chaos low-poly arcade asset sheet named p10_ability_hud_icons_3x3.png.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use a transparent RGBA background, crisp edges and no ground plane or cast shadow.

Nine original clean top-down HUD glyphs for a fictional tank game. Use thick shapes that read at 48 pixels, with consistent borders. Shield cyan, boost amber, repair mint green. Use a neutral shape for overlays so the Godot HUD can tint each state. Empty centers remain transparent where requested.

Cell 1 (row 1, col 1 → ui_p10_ability_hud_icons_shield_pulse.png): Broad cyan shield silhouette with one short outer pulse arc.
Cell 2 (row 1, col 2 → ui_p10_ability_hud_icons_turbo_boost.png): Amber forward double-chevron with two compact speed streaks.
Cell 3 (row 1, col 3 → ui_p10_ability_hud_icons_field_repair.png): Mint-green cross in a steel repair badge, no red medical symbol.
Cell 4 (row 2, col 1 → ui_p10_ability_hud_icons_slot_empty.png): Empty armor socket outline, transparent central opening.
Cell 5 (row 2, col 2 → ui_p10_ability_hud_icons_keycap_blank.png): Neutral empty square keycap plate to receive a live input label.
Cell 6 (row 2, col 3 → ui_p10_ability_hud_icons_cooldown_ring.png): Neutral thin full circular progress-mask ring with transparent center and outside.
Cell 7 (row 3, col 1 → ui_p10_ability_hud_icons_ready_rim.png): Bright even cyan narrow frame with subtly emphasized corners, transparent center.
Cell 8 (row 3, col 2 → ui_p10_ability_hud_icons_active_rim.png): Two compact outward pulse arcs anchored at opposing corners, transparent center.
Cell 9 (row 3, col 3 → ui_p10_ability_hud_icons_blocked_badge.png): Small muted diagonal stop mark inside a graphite circle, readable at small size.
```

## 07 · Shield Pulse · Flipbook

Tệp nguồn `p10_shield_pulse_flipbook_3x3.png`.

```text
Create exactly one original 3×3 Shield Pulse VFX PNG flipbook named p10_shield_pulse_flipbook_3x3.png for the stylized top-down Godot game Tank Chaos.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use fully transparent RGBA background with no matte or checkerboard. Use cool cyan and pale blue-white. Show exactly nine sequential frames of the same one-shot effect. Keep the center anchor, camera and scale fixed across the sheet. The transparent center and alpha falloff must preserve visibility of the tank beneath. No tank, ground, text or extra unrelated particles.

Frame 1 (row 1, col 1): Transparent frame with a tiny cyan point at the exact center.
Frame 2 (row 1, col 2): Small open ring and two faint cyan arc fragments.
Frame 3 (row 1, col 3): Ring expands to one-third of cell width with curved arc fragments.
Frame 4 (row 2, col 1): Ring expands to one-half with three visible separated shield facets.
Frame 5 (row 2, col 2): Peak at two-thirds width, crisp cyan outline and pale edge.
Frame 6 (row 2, col 3): Stable ring slightly dimmer, center transparent.
Frame 7 (row 3, col 1): Ring breaks into four low-opacity curved shards.
Frame 8 (row 3, col 2): Only faint outer arc fragments with clear center.
Frame 9 (row 3, col 3): Two barely visible short arc fragments fading away.
```

## 08 · Turbo Boost · Flipbook

Tệp nguồn `p10_turbo_boost_flipbook_3x3.png`.

```text
Create exactly one original 3×3 Turbo Boost VFX PNG flipbook named p10_turbo_boost_flipbook_3x3.png for the stylized top-down Godot game Tank Chaos.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use fully transparent RGBA background with no matte or checkerboard. Use warm amber and pale ivory. Show exactly nine sequential frames of the same one-shot effect. Keep the center anchor, camera and scale fixed across the sheet. The transparent center and alpha falloff must preserve visibility of the tank beneath. No tank, ground, text or extra unrelated particles.

Frame 1 (row 1, col 1): Tiny bright ignition dots just behind the exact center.
Frame 2 (row 1, col 2): Two short amber streaks extend downward from center.
Frame 3 (row 1, col 3): Two broad brighter streaks taper downward with a small gap.
Frame 4 (row 2, col 1): Peak paired amber streaks extend to lower third with pale cores.
Frame 5 (row 2, col 2): Paired trails slightly separate and thin out.
Frame 6 (row 2, col 3): Lower streaks elongate and lose pale cores.
Frame 7 (row 3, col 1): Two separated translucent trailing ribbons.
Frame 8 (row 3, col 2): Only faint short warm embers near the lower third.
Frame 9 (row 3, col 3): Sparse barely visible dots then clear background.
```

## 09 · Field Repair · Flipbook

Tệp nguồn `p10_field_repair_flipbook_3x3.png`.

```text
Create exactly one original 3×3 Field Repair VFX PNG flipbook named p10_field_repair_flipbook_3x3.png for the stylized top-down Godot game Tank Chaos.

Make exactly one square PNG, 1536 × 1536 pixels. Grid: 3 columns × 3 rows, each cell exactly 512 × 512 pixels, ordered left to right and top to bottom. Leave at least 16 percent empty margin on each side. No grid lines, labels, captions, watermarks, decorative frames around the sheet or crossover between cells. Filenames identify the cropped outputs and must never appear in the artwork.
Use fully transparent RGBA background with no matte or checkerboard. Use mint green with a pale desaturated turquoise accent. Show exactly nine sequential frames of the same one-shot effect. Keep the center anchor, camera and scale fixed across the sheet. The transparent center and alpha falloff must preserve visibility of the tank beneath. No tank, ground, text or extra unrelated particles.

Frame 1 (row 1, col 1): One small faint mint glint precisely at center.
Frame 2 (row 1, col 2): Two tiny mint corner marks appear on opposite sides.
Frame 3 (row 1, col 3): Centered soft repair cross grows and remains separated from a thin outer arc.
Frame 4 (row 2, col 1): Cross peaks at one-third cell width with four small mint particles.
Frame 5 (row 2, col 2): Cross dims slightly as particles move outward.
Frame 6 (row 2, col 3): Cross shrinks and four faded particles remain visible.
Frame 7 (row 3, col 1): Only smaller mint cross and two scattered flecks.
Frame 8 (row 3, col 2): One faint cool mint glint close to center.
Frame 9 (row 3, col 3): One barely visible mint fleck, rest fully transparent.
```

## 10 · HUB · Nền nhà chứa tank

Tệp nguồn `p10_hub_hangar_background.png`.

```text
Create exactly one original 1920 × 1080 PNG named p10_hub_hangar_background.png for the Tank Chaos front-end HUB. A stylized low-poly maintenance hangar viewed in a gentle elevated three-quarter angle. Keep the left 42 percent dim, uncluttered navy for navigation and the center-right clear for a live 3D tank preview. Put a low-contrast service gantry, pipes and tool storage near the perimeter, with muted slate steel and restrained amber practical lighting. Render a quiet matte floor with subtle depth and keep the most contrast at the far edges. Full-bleed RGB, no tank, personnel, lettering, emblem, interface, cards or buttons.
```

## Handoff khi adapt

- Kiểm tra đủ ô, đúng thứ tự, alpha sạch và tương phản ở 48–64 px. Giữ nguyên viền sáng và chi tiết trắng trên icon; chỉ bỏ nền trắng trên ảnh tham chiếu nếu cần.
- Cắt các ô UI theo lưới đều. Với các khung co giãn, xác định lề nine-slice trong Godot. Giữ các frame VFX cùng kích thước, không trim riêng lẻ hoặc đổi tâm.
- Dùng thân tank và turret 3D riêng, kiểm tra pivot và muzzle khi xoay tháp. Các giá trị, phím và trạng thái Shop lấy từ Resource/InputMap tại runtime. Kiểm tra HUD kỹ năng trên nền tuyết và sàn nhà máy.
- Rocket Launcher, Gatling và Standard Cannon ưu tiên tái dùng hiệu ứng đầu nòng, va chạm và nổ sẵn có. Duyệt các vũ khí mở rộng trong trận trước khi chốt hiệu ứng riêng.
