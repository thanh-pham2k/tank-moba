# P8 · Prompts 3×3 cho hình khối và chi tiết gameplay

Mỗi khối tiếng Anh bên dưới là một prompt độc lập để copy sang agent tạo ảnh. Ưu tiên Frozen Valley, Industrial Zone, rồi sáu map còn lại. Có thể gửi ảnh concept của đúng map cùng prompt để đối chiếu silhouette, bố cục sản phẩm vẫn là chín ô độc lập.

- **Bộ 01–08** tạo ảnh tham chiếu để dựng module Godot. PNG thể hiện thể tích, cao độ, mặt trên/mặt bên và cách ghép. Agent tích hợp dựng mesh, vật liệu và collider từ các tham chiếu này.
- **Bộ 09–12** tạo mask, đề-can, dải vật liệu và tham chiếu đọc hình trong trận. Giữ texture P8 hiện có làm nền và ưu tiên sửa phối màu Frozen Valley theo task riêng.
- Lưu ảnh nguồn đúng tên PNG vào [inbox](../../inbox/). Giữ ảnh concept gốc tại thư mục đang dùng để dựng map. Khi adapt xong mới archive prompt và ảnh nguồn của batch mới.

[Ảnh concept](../references/map_concepts/) · [Texture P8 đã có](../ASSET_SPEC.md#p8--preview-tám-concept-arena) · [Task Frozen Valley và Industrial Zone](../../task/P8_FROZEN_INDUSTRIAL_VISUAL_READABILITY_TASK.md)

## 01 · Frozen Valley

Tệp nguồn `p8_frozen_valley_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_frozen_valley_module_refs_3x3.png, a modeling reference sheet for the Frozen Valley arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Cool navy rock, steel-blue ice, pale blue-gray snow, restrained warm wood. Preserve texture in pale snow. Dark rock faces clearly separate solid cover from flat slippery ice.

Cell 1 (row 1, col 1 → ref_p8_frozen_valley_ice_bank_straight.png): Straight raised lake-bank segment with a dark blue vertical fracture face, a pale snow cap and broad top edge.
Cell 2 (row 1, col 2 → ref_p8_frozen_valley_ice_bank_corner.png): Convex ninety-degree corner compatible with the straight bank, same height and cross section.
Cell 3 (row 1, col 3 → ref_p8_frozen_valley_ice_bank_end.png): Tapered end segment, snow cap stepping down toward the lake, blue rock face still visible.
Cell 4 (row 2, col 1 → ref_p8_frozen_valley_lake_ice_outcrop.png): Tall solid faceted ice outcrop with two or three unequal broken spires, deep blue bases and restrained pale tips.
Cell 5 (row 2, col 2 → ref_p8_frozen_valley_snowy_pine_low.png): Short broad layered pine, dark trunk and muted green undersides visible under broken blue-gray snow bands.
Cell 6 (row 2, col 3 → ref_p8_frozen_valley_snowy_pine_tall.png): Tall narrow pine with three stepped bough tiers and visibly separated snow caps.
Cell 7 (row 3, col 1 → ref_p8_frozen_valley_snow_station.png): Small lookout cabin with wooden walls, steep pitched snow-covered roof, visible eaves, braces and a readable entrance.
Cell 8 (row 3, col 2 → ref_p8_frozen_valley_snow_steps_and_landing.png): Low stone stair module with broad visible treads, dark blue risers and compact snow on the landing.
Cell 9 (row 3, col 3 → ref_p8_frozen_valley_lake_rail_end.png): Short timber lakeside rail with two posts, an end cap and a shallow snow-covered footing, open silhouette.
```

## 02 · Industrial Zone

Tệp nguồn `p8_industrial_zone_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_industrial_zone_module_refs_3x3.png, a modeling reference sheet for the Industrial Zone arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Slate steel, charcoal rubber, blue-gray cast metal and restrained amber safety paint. Keep yellow for conveyor direction and warnings. Design machinery to read as solid cover.

Cell 1 (row 1, col 1 → ref_p8_industrial_zone_machine_low.png): Low wide machine cover with an armored casing, visible top service panel and inset side vents.
Cell 2 (row 1, col 2 → ref_p8_industrial_zone_machine_tall.png): Layered central factory machine with stepped steel housing, two top cooling fans, broad side louvers and sturdy feet.
Cell 3 (row 1, col 3 → ref_p8_industrial_zone_joined_pipe_elbow.png): Large elbow pipe with two bolted flanges, clean open silhouette and one steel support saddle.
Cell 4 (row 2, col 1 → ref_p8_industrial_zone_tank_and_support.png): Vertical industrial vessel with a domed cap, one thick pipe return and a simple steel support frame.
Cell 5 (row 2, col 2 → ref_p8_industrial_zone_steel_frame_corner.png): Right-angle steel frame with a single diagonal brace, substantial feet and readable joints.
Cell 6 (row 2, col 3 → ref_p8_industrial_zone_conveyor_straight.png): Straight conveyor body with flat charcoal tread, shallow side guards and an open support frame, belt runs from bottom to top.
Cell 7 (row 3, col 1 → ref_p8_industrial_zone_conveyor_terminal.png): Conveyor end cap matching cell 6 with an exposed large roller, compatible belt height, side guards and service access.
Cell 8 (row 3, col 2 → ref_p8_industrial_zone_conveyor_support.png): Isolated low support module with cross brace and protective end plate, same width as conveyor in cells 6 and 7.
Cell 9 (row 3, col 3 → ref_p8_industrial_zone_machine_damaged.png): Damaged short machine casing with bent corner, one open vent housing and compact debris within its footprint.
```

## 03 · Green Frontier

Tệp nguồn `p8_green_frontier_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_green_frontier_module_refs_3x3.png, a modeling reference sheet for the Green Frontier arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Warm soil, sage moss, gray slate and deep forest greens, with clear bands of light and shadow on each prop.

Cell 1 (row 1, col 1 → ref_p8_green_frontier_pine_low.png): Short broad layered pine with visible trunk, a sturdy base and widely spaced boughs.
Cell 2 (row 1, col 2 → ref_p8_green_frontier_pine_tall.png): Tall stepped pine with three uneven crown tiers and open negative space revealing the trunk.
Cell 3 (row 1, col 3 → ref_p8_green_frontier_round_bush_cover.png): Rounded dense bush with three big uneven foliage lobes and a dark leafy base, readable as concealment.
Cell 4 (row 2, col 1 → ref_p8_green_frontier_low_rubble_grass.png): Very low scatter of a few slate fragments, tufts of grass and a small exposed soil patch for a ground-edge accent.
Cell 5 (row 2, col 2 → ref_p8_green_frontier_moss_rock_low.png): Low gray slate pile with angular fractured cap and a few broad olive moss patches.
Cell 6 (row 2, col 3 → ref_p8_green_frontier_moss_rock_tall.png): Towering three-piece rock formation with varied slab heights, moss lodged in creases and clear vertical side faces.
Cell 7 (row 3, col 1 → ref_p8_green_frontier_lookout_hut.png): Small raised wooden watch hut with a pitched roof, clear eaves and four chunky posts.
Cell 8 (row 3, col 2 → ref_p8_green_frontier_rock_platform_steps.png): Low raised lookout platform with stone block risers and three broad readable steps.
Cell 9 (row 3, col 3 → ref_p8_green_frontier_moss_wall_corner.png): Right-angle stone boundary corner with uneven capstones, a visibly lower broken end and restrained grass at its foot.
```

## 04 · Desert Outpost

Tệp nguồn `p8_desert_outpost_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_desert_outpost_module_refs_3x3.png, a modeling reference sheet for the Desert Outpost arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Layered rust-red sandstone against honey-beige sand, warm canvas and dark dry timber. Sparse green scrub.

Cell 1 (row 1, col 1 → ref_p8_desert_outpost_sandstone_terrace.png): Three-step sandstone mesa with broad horizontal layers, one dark fractured side and readable flat terraces.
Cell 2 (row 1, col 2 → ref_p8_desert_outpost_cracked_sandstone_end.png): Low fractured end of a sandstone wall section, irregular split silhouette and a few chips at its base.
Cell 3 (row 1, col 3 → ref_p8_desert_outpost_sand_drift_rubble.png): Low sandy drift bank with embedded rock fragments and a small dry scrub tuft, readable as ground dressing.
Cell 4 (row 2, col 1 → ref_p8_desert_outpost_watchtower.png): Compact desert outpost watchtower with platform, shaded canopy, braced legs and a clear ladder silhouette.
Cell 5 (row 2, col 2 → ref_p8_desert_outpost_supply_canopy.png): Low stretched canvas canopy with two posts, short stone footing and folded fabric edges.
Cell 6 (row 2, col 3 → ref_p8_desert_outpost_outpost_steps.png): Worn sandstone steps up to a simple flat landing, dark joints and lightly sanded tread edges.
Cell 7 (row 3, col 1 → ref_p8_desert_outpost_low_barrier_corner.png): Segmented low sandstone barrier with a ninety-degree corner and distinct cap blocks, clear solid footprint.
Cell 8 (row 3, col 2 → ref_p8_desert_outpost_game_mine_lid.png): Stylized fictional flat circular trap marker with a dark ring, wide amber center and three chunky surface tabs, no writing.
Cell 9 (row 3, col 3 → ref_p8_desert_outpost_supply_crates_and_scrub.png): Compact cluster of two differently sized timber supply crates, a dry grass tuft and sparse sandstone chips.
```

## 05 · Volcanic Wasteland

Tệp nguồn `p8_volcanic_wasteland_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_volcanic_wasteland_module_refs_3x3.png, a modeling reference sheet for the Volcanic Wasteland arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Muted violet-gray and charcoal basalt, amber steel warnings and restrained orange heat accents. Keep most stone dark and matte.

Cell 1 (row 1, col 1 → ref_p8_volcanic_wasteland_basalt_bank_straight.png): Layered straight lava-bank segment with broad dark rock strata and two narrow orange cracks near the foot.
Cell 2 (row 1, col 2 → ref_p8_volcanic_wasteland_basalt_bank_corner.png): Convex ninety-degree basalt bank corner matching the straight section, visible layer depth.
Cell 3 (row 1, col 3 → ref_p8_volcanic_wasteland_basalt_bank_broken_end.png): Broken taper at the end of a basalt bank, fractured layers and compact cooled chips.
Cell 4 (row 2, col 1 → ref_p8_volcanic_wasteland_slag_cover_cluster.png): Solid low cluster of charcoal angular slag, one larger boulder and two small dull orange mineral seams.
Cell 5 (row 2, col 2 → ref_p8_volcanic_wasteland_hot_mineral_cluster.png): Small group of uneven angular orange mineral shards embedded in matte black slag, restrained highlights.
Cell 6 (row 2, col 3 → ref_p8_volcanic_wasteland_bridge_steel_span.png): Short reusable straight bridge deck module, trussed side beam, large rivet heads and narrow amber safety edges, axis bottom to top.
Cell 7 (row 3, col 1 → ref_p8_volcanic_wasteland_bridge_steel_abutment.png): Stone bridge abutment with dark steel plate and heavy bearing beam, matching cell 6 deck width and height.
Cell 8 (row 3, col 2 → ref_p8_volcanic_wasteland_bridge_guard_end.png): Short low steel guard end with visible brackets and an amber hazard cap, same steel profile as cell 6.
Cell 9 (row 3, col 3 → ref_p8_volcanic_wasteland_basalt_arena_dais.png): Low basalt dais for an encounter yard, stepped stone rim and wide clear center, one chipped corner.
```

## 06 · Abandoned City

Tệp nguồn `p8_abandoned_city_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_abandoned_city_module_refs_3x3.png, a modeling reference sheet for the Abandoned City arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Warm dusty concrete, exposed terracotta brick, charcoal road details and amber accents reserved for breachable cover.

Cell 1 (row 1, col 1 → ref_p8_abandoned_city_facade_low_ruin.png): Low collapsed facade segment with visibly broken cap, exposed bricks and a few compact fragments at its foot.
Cell 2 (row 1, col 2 → ref_p8_abandoned_city_facade_tall_window.png): Taller ruined facade section with one deep dark upper window recess, pale chipped plaster and broad supports.
Cell 3 (row 1, col 3 → ref_p8_abandoned_city_facade_corner_l.png): Right-angle corner ruin with two wall heights, visible brick courses and irregular broken edge.
Cell 4 (row 2, col 1 → ref_p8_abandoned_city_breach_wall_intact.png): Low intact breakable wall panel with one broad amber marking and a readable fractured seam, simple footprint.
Cell 5 (row 2, col 2 → ref_p8_abandoned_city_breach_wall_broken.png): Collapsed version of cell 4 showing two low rubble shoulders and a visibly open central passage.
Cell 6 (row 2, col 3 → ref_p8_abandoned_city_curb_straight_corner.png): Single modular raised right-angle curb with concrete sidewalk paving and bevels at the road-facing edge.
Cell 7 (row 3, col 1 → ref_p8_abandoned_city_roundabout_planter.png): Small raised traffic-island planter with a stone curb, one compact tree and a narrow soil strip.
Cell 8 (row 3, col 2 → ref_p8_abandoned_city_abandoned_vehicle.png): Compact roof-damaged abandoned service vehicle with four quiet wheel shapes, faded paint and no badges.
Cell 9 (row 3, col 3 → ref_p8_abandoned_city_roadwork_barrier.png): Short battered construction barrier with open supports and a modest striped warning panel, clear standalone silhouette.
```

## 07 · Toxic Swamp

Tệp nguồn `p8_toxic_swamp_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_toxic_swamp_module_refs_3x3.png, a modeling reference sheet for the Toxic Swamp arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Olive marsh bank, warm brown timber and rotted umber roots. Keep lime-green for toxic liquid references and keep ground props muted.

Cell 1 (row 1, col 1 → ref_p8_toxic_swamp_mud_bank_straight.png): Raised marsh bank with a soft angular lip, dark mud side and sparse muted moss on top.
Cell 2 (row 1, col 2 → ref_p8_toxic_swamp_mud_bank_corner.png): Curved convex outer bank module matching cell 1, small exposed stones on one shoulder.
Cell 3 (row 1, col 3 → ref_p8_toxic_swamp_roots_and_stump.png): Low rotten stump with tapered spreading roots and a split silhouette, muted wood grain.
Cell 4 (row 2, col 1 → ref_p8_toxic_swamp_reeds_and_moss_stone.png): Cluster of tall and short reed blades around a dark moss-covered stone with visible space between stems.
Cell 5 (row 2, col 2 → ref_p8_toxic_swamp_boardwalk_straight.png): Straight reusable timber span with varied planks, chunky side beams and two short visible support piles, axis bottom to top.
Cell 6 (row 2, col 3 → ref_p8_toxic_swamp_boardwalk_curve.png): Modular gently turning boardwalk span with identical width, visible side beam and plank directions following the bend.
Cell 7 (row 3, col 1 → ref_p8_toxic_swamp_boardwalk_approach.png): Low timber bridge approach on a mud footing with sturdy end posts and a smooth deck-height transition.
Cell 8 (row 3, col 2 → ref_p8_toxic_swamp_raised_swamp_hut.png): Small elevated marsh shelter with a pitched plank roof, open understructure and short visible step ladder.
Cell 9 (row 3, col 3 → ref_p8_toxic_swamp_retaining_wall_supply.png): Short log retaining wall with two pegged posts and a muted timber supply box at one end.
```

## 08 · Iron Fortress

Tệp nguồn `p8_iron_fortress_module_refs_3x3.png`.

```text
Create exactly one original PNG named p8_iron_fortress_module_refs_3x3.png, a modeling reference sheet for the Iron Fortress arena of Tank Chaos, a stylized low-poly 3D action game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Put exactly one isolated prop or inseparable prop module in each cell. Use a flat solid white #FFFFFF background with at least 16 percent blank margin on every side. No cast shadows on the background, diorama, ground square, characters, or HUD. Render all props from the same orthographic 60-degree downward angle so their tops and side faces are visible. Use the same azimuth and unit scale across cells, with forward pointing toward image top. Straight wall, bridge and belt pieces must have square mating ends at the same width and height as their matching corner and end pieces. Low details should remain readable from an 80-degree downward gameplay view. Use chunky bevels and broad material separation, with small details concentrated near joints and broken edges.

Charcoal armored steel, graphite paving, desaturated blue-gray planes and small amber lights at active military features.

Cell 1 (row 1, col 1 → ref_p8_iron_fortress_rampart_straight.png): Straight layered armored wall section with a broad top cap and visible stepped plate joins.
Cell 2 (row 1, col 2 → ref_p8_iron_fortress_rampart_corner_tower.png): Ninety-degree taller corner tower with stepped armor and a small amber corner light.
Cell 3 (row 1, col 3 → ref_p8_iron_fortress_gate_pier.png): Reinforced gate pier with overlapping blue-gray armor, a broad base and one recessed amber light.
Cell 4 (row 2, col 1 → ref_p8_iron_fortress_gate_panel_closed.png): Closed destructible gate panel with wide steel slats, heavy hinges and clear amber breach markings.
Cell 5 (row 2, col 2 → ref_p8_iron_fortress_gate_panel_breached.png): Broken version of cell 4 leaving a clean passable gap, torn tabs remaining at the edges, same orientation and span.
Cell 6 (row 2, col 3 → ref_p8_iron_fortress_turret_base_and_ring.png): Octagonal raised emplacement with armored foot, visible circular rotation ring and a small amber orientation mark.
Cell 7 (row 3, col 1 → ref_p8_iron_fortress_yard_dais.png): Low central encounter platform with chunky angled edge panels and a wide neutral flat upper face.
Cell 8 (row 3, col 2 → ref_p8_iron_fortress_fortress_supply_box.png): Reinforced low supply case with beveled armored corners, broad lid seam and muted amber latch.
Cell 9 (row 3, col 3 → ref_p8_iron_fortress_fortress_channel_end.png): Standalone modular approach drain with a visible grate, chunky end cover and a small inset amber edge light.
```

## 09 · Mask chuyển tiếp địa hình

Tệp nguồn `p8_terrain_transition_masks_3x3.png`.

```text
Create exactly one original PNG named p8_terrain_transition_masks_3x3.png for the Tank Chaos 3D game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Create nine grayscale transition masks for Godot terrain blend, viewed straight overhead as pure data, not color art. Every square is opaque full-bleed grayscale RGB. Black is the existing base surface; white is the overlay surface. Use gray only for transition coverage. For a straight edge, hold the stated start and end borders completely black/white and keep left/right edges horizontally tileable. At corners, keep the designed pivot centered and use firm opaque areas with a thin broken gray transition. No gutters, paper grain, gradients across the entire cell, frames, captions, or shadows.

Cell 1 (row 1, col 1 → mask_p8_terrain_transition_masks_grass_dirt.png): Straight edge. Grass black on top, dirt white at bottom. Soft short irregular tongues of dirt.
Cell 2 (row 1, col 2 → mask_p8_terrain_transition_masks_snow_ice.png): Straight edge. Snow black on top, blue-ice overlay white at bottom. Fine rounded snow drifts along the edge.
Cell 3 (row 1, col 3 → mask_p8_terrain_transition_masks_sand_rock.png): Straight edge. Sand black on top, rock white at bottom. Broken angular shoreline with small isolated specks kept near the edge.
Cell 4 (row 2, col 1 → mask_p8_terrain_transition_masks_mud_water.png): Straight edge. Mud black on top and water white at bottom. Subtle crenellated wet bank scallops.
Cell 5 (row 2, col 2 → mask_p8_terrain_transition_masks_basalt_lava.png): Straight edge. Basalt black on top and lava white at bottom. Sharply broken lava margin with sparse angular recesses.
Cell 6 (row 2, col 3 → mask_p8_terrain_transition_masks_asphalt_sidewalk.png): Straight edge. Asphalt black on top and sidewalk white at bottom. Clean deliberate seam with slight chips.
Cell 7 (row 3, col 1 → mask_p8_terrain_transition_masks_edge_outer_corner.png): Convex outer corner. White in lower-right corner with a rounded irregular ninety-degree turn, black elsewhere.
Cell 8 (row 3, col 2 → mask_p8_terrain_transition_masks_edge_inner_corner.png): Concave inner corner. Black in upper-left corner with a rounded irregular ninety-degree turn, white elsewhere.
Cell 9 (row 3, col 3 → mask_p8_terrain_transition_masks_shore_small_island.png): Compact irregular white overlay island centered in black, narrow feathered border, all exterior edges black.
```

## 10 · Đề-can sử dụng trong trận

Tệp nguồn `p8_gameplay_decals_3x3.png`.

```text
Create exactly one original PNG named p8_gameplay_decals_3x3.png for the Tank Chaos 3D game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Create isolated original top-down decals, exactly orthographic 90 degrees. Use transparent RGBA background and leave at least 16 percent margin on each side. Keep colors opaque on the artwork itself, edges clean and shadows absent. Use large flat forms, no text or numerals. Keep color accents compact so tanks and projectiles remain readable. These are flat graphics usable on top of existing floors, walls and props.

Cell 1 (row 1, col 1 → decal_p8_gameplay_decals_drain_grate.png): Rectangular dark floor drain with four broad muted steel ribs and subtly worn corners.
Cell 2 (row 1, col 2 → decal_p8_gameplay_decals_concrete_cracks.png): A compact group of three branching cracks in medium charcoal for pale concrete or asphalt.
Cell 3 (row 1, col 3 → decal_p8_gameplay_decals_road_wear.png): Two soft broken dusty wheel-wear bands, no lane content or baked lighting.
Cell 4 (row 2, col 1 → decal_p8_gameplay_decals_moss_at_wall_foot.png): Broken olive moss strip with an irregular straight side aligned to the top edge, spare leaves.
Cell 5 (row 2, col 2 → decal_p8_gameplay_decals_fasteners_strip.png): Four broad steel bolt heads with a matching oval backing plate, isolated.
Cell 6 (row 2, col 3 → decal_p8_gameplay_decals_warning_stripes.png): Short amber-and-charcoal stripe band with large diagonal chevrons, axis left to right.
Cell 7 (row 3, col 1 → decal_p8_gameplay_decals_breach_corners.png): Two separated amber corner ticks for the sides of a destructible wall footprint.
Cell 8 (row 3, col 2 → decal_p8_gameplay_decals_hazard_border.png): Two separated thin warning brackets with warm amber marks and a clear empty center, no filled danger zone.
Cell 9 (row 3, col 3 → decal_p8_gameplay_decals_safe_crossing.png): Two muted ivory boundary lines with subtle end caps for a safe crossing, clear central opening.
```

## 11 · Dải hiệu chỉnh vật liệu hai map ưu tiên

Tệp nguồn `p8_frozen_industrial_trim_3x3.png`.

```text
Create exactly one original PNG named p8_frozen_industrial_trim_3x3.png for the Tank Chaos 3D game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Create nine opaque full-bleed RGB game albedo swatches. Every swatch tiles seamlessly with itself and touches all four edges. Show flat material surfaces with no perspective or baked lighting. Maintain meaningful contrast in large bands, restrained microdetail, and no pure-white snow field. This is a calibration palette and trim selection for existing material slots.

Cell 1 (row 1, col 1 → tex_p8_frozen_industrial_trim_frozen_powder_snow.png): Pale cool blue-gray powder snow. Keep near-white accents sparse and preserve fine tonal variation.
Cell 2 (row 1, col 2 → tex_p8_frozen_industrial_trim_frozen_compacted_lane.png): Medium-light muted greyer blue packed snow, unmistakably darker than cell 1 with very soft compression marks.
Cell 3 (row 1, col 3 → tex_p8_frozen_industrial_trim_frozen_ice_surface.png): Clear mid sapphire-blue ice with subdued frosty veins, visually distinct from cells 1 and 2.
Cell 4 (row 2, col 1 → tex_p8_frozen_industrial_trim_frozen_rock_edge_trim.png): Horizontal stratified trim. Dark slate-blue fracture face below and a narrow cool snow cap above, readable cliff profile.
Cell 5 (row 2, col 2 → tex_p8_frozen_industrial_trim_industrial_concrete.png): Neutral mid-dark graphite service concrete with sparse broad worn mottling, no white speckle.
Cell 6 (row 2, col 3 → tex_p8_frozen_industrial_trim_industrial_service_lane.png): Lighter desaturated cool gray lane slabs, shallow expansion joints and subdued non-yellow finish.
Cell 7 (row 3, col 1 → tex_p8_frozen_industrial_trim_industrial_machine_trim.png): Dark blue-gray machine edge trim with bold panel ridges and one dark inset band.
Cell 8 (row 3, col 2 → tex_p8_frozen_industrial_trim_industrial_roller_metal.png): Warm dark gunmetal with wide horizontal roller wear and a restrained steel highlight.
Cell 9 (row 3, col 3 → tex_p8_frozen_industrial_trim_industrial_beam_joints.png): Charcoal steel makes the broad repeating joints clear. Inset vents and marks stay subordinate.
```

## 12 · Tank, Energy và trạng thái dễ đọc

Tệp nguồn `p8_combat_readability_reference_3x3.png`.

```text
Create exactly one original PNG named p8_combat_readability_reference_3x3.png for the Tank Chaos 3D game.

Exactly 1536 × 1536 pixels, 3 columns × 3 rows, 512 × 512 pixels per cell, ordered left to right and top to bottom. No drawn grid lines, labels, frames, watermark, or overlapping subjects. Filenames in the cell list are handoff metadata only and must never appear in the image.
Create nine isolated top-down game-art references showing clear functional silhouettes at an orthographic camera angled 80 degrees downward from horizontal. Center each subject on pure flat #FFFFFF with at least 16 percent margin on each side. Preserve pale Energy details with a dark outline. Use broad lighting on the object, no background shadows, lettering or arrows superimposed over the object. These images are modeling and UI references for existing roles, with no fictional new weapon, gameplay effect, or stat implied.

Cell 1 (row 1, col 1 → ref_p8_combat_readability_reference_player_hull_tracks.png): Blue player tank body with two dark exposed track assemblies, chunky track guards and a bright front plate, turret omitted.
Cell 2 (row 1, col 2 → ref_p8_combat_readability_reference_player_turret_barrel.png): Blue player turret with faceted top and dark clearly separated barrel and muzzle, forward toward the top of the cell.
Cell 3 (row 1, col 3 → ref_p8_combat_readability_reference_enemy_hull_turret.png): Red enemy tank with darker tracks and strong separate turret and barrel silhouette, forward toward the top of the cell.
Cell 4 (row 2, col 1 → ref_p8_combat_readability_reference_energy_dark_base.png): Neutral dark octagonal Energy pickup base with a shallow bevel and spare accent rim, center ready for the existing icon.
Cell 5 (row 2, col 2 → ref_p8_combat_readability_reference_energy_ice_contrast.png): Energy pickup using a vivid warm yellow icon and dark-rimmed base readable against ice and snow, no snow background.
Cell 6 (row 2, col 3 → ref_p8_combat_readability_reference_energy_factory_contrast.png): Energy pickup using an existing-style bright cyan icon and clear light rim intended for graphite floors, no factory background.
Cell 7 (row 3, col 1 → ref_p8_combat_readability_reference_cover_solid.png): Solid tall cover marker design as a compact chunky gray masonry block with one visible dark side plane.
Cell 8 (row 3, col 2 → ref_p8_combat_readability_reference_cover_breakable.png): Breakable cover marker design as a low block with a clearly visible fractured seam and restrained amber band.
Cell 9 (row 3, col 3 → ref_p8_combat_readability_reference_concealment_bush_low.png): Dense squat olive-green concealment brush as a clustered silhouette with an open lower edge, dark center and pale leaf tips.
```

## Khi nhận ảnh để adapt

- Kiểm tra có đúng chín ô, đúng thứ tự, không đứt chân mô-đun, mặt trắng của tuyết và Energy còn nguyên sau khi tách nền. Kiểm tra các module nối được khi đặt cùng tỷ lệ trong Godot.
- Dùng mask ở bộ 09 như dữ liệu grayscale, giữ nguyên giá trị đen, trắng và xám. Giữ alpha của bộ 10. Cắt bộ 11 theo lưới đều và kiểm tra nối mép.
- Tạo roughness theo vật liệu và normal nhẹ từ hình học, bake hoặc height map hiệu chỉnh. Làm bóng tiếp xúc theo cảnh trong Godot để tank và vật cản có độ bám nền.
- Duyệt ở camera trong trận. Bề mặt an toàn, hazard, cover chắn đạn, mảng phá được và bụi che khuất cần phân biệt theo hình dáng lẫn sắc độ.
