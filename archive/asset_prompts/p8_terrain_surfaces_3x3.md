# P8 · Các atlas bề mặt môi trường 3×3

Mỗi mục tạo một PNG độc lập. Dùng như vật liệu albedo trên địa hình và mô hình 3D đang chơi được trong Godot. Tên ô nằm trong prompt để người adapt đối chiếu vị trí khi cắt.

- Lưu PNG nguồn theo tên ghi ở từng mục vào [inbox](../../inbox/).
- Mỗi ô vuông được tách thành texture RGB 512×512. Các texture phủ kín ô đến sát mép để có thể lát lặp. Giữ lưới cắt chính xác ở pixel 512 và 1024.
- Trước khi adapt, kiểm tra mép lặp và độ tương phản trong camera 80° của game. Giữ màu nhận diện vùng trượt, mìn, bùn, dung nham và cầu như ảnh chơi thử.

[Ảnh concept gốc](../references/map_concepts/) · [Ảnh các map trong Godot](../VISUAL_QA.md#p8--eight-selectable-3d-arenas) · [Đặc tả asset](../ASSET_SPEC.md#p8--preview-tám-concept-arena)

## Green Frontier

Tệp nguồn `p8_green_frontier_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_green_frontier_surfaces_3x3.png for the Green Frontier arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Warm earth, mossy slate, meadow green and forest green. Keep roads ochre and concealed vegetation darker than the grass.

Cell 1 (row 1, col 1 → tex_p8_green_frontier_meadow.png). Short meadow grass with irregular subtle color islands, open ground reads clearly underneath a blue tank.
Cell 2 (row 1, col 2 → tex_p8_green_frontier_woodland_floor.png). Dark loam with tiny leaves and restrained pine litter, brown-green rather than black.
Cell 3 (row 1, col 3 → tex_p8_green_frontier_path_dirt.png). Warm compact dirt with fine mottling and sparse small pale pebbles.
Cell 4 (row 2, col 1 → tex_p8_green_frontier_mossy_slate_top.png). Light gray angular stone crown with broad muted olive moss in the fissures.
Cell 5 (row 2, col 2 → tex_p8_green_frontier_slate_layer_side.png). Gray-brown side of a rocky outcrop with two or three broken sediment bands aligned horizontally.
Cell 6 (row 2, col 3 → tex_p8_green_frontier_mossy_boundary_stone.png). Aged gray masonry with occasional sage moss along understated cracks.
Cell 7 (row 3, col 1 → tex_p8_green_frontier_pine_bark.png). Dark warm bark with irregular shallow vertical grooves.
Cell 8 (row 3, col 2 → tex_p8_green_frontier_needle_clusters.png). Olive evergreen needle fans rendered as broad low-poly foliage masses on a green base.
Cell 9 (row 3, col 3 → tex_p8_green_frontier_outpost_roof.png). Aged dark-tan roof boards with a few charcoal fasteners and narrow wooden grain.
```

## Desert Outpost

Tệp nguồn `p8_desert_outpost_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_desert_outpost_surfaces_3x3.png for the Desert Outpost arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Honey-beige sand against red-orange sandstone and warm dark brown outpost wood. Keep the sandy center legible against warning markings.

Cell 1 (row 1, col 1 → tex_p8_desert_outpost_compact_sand.png). Matte ochre sand with subtle fine-grain variation and very small pebble flecks.
Cell 2 (row 1, col 2 → tex_p8_desert_outpost_dune_ripples.png). Dry beige sand with gentle horizontal wind ripples and restrained contrast.
Cell 3 (row 1, col 3 → tex_p8_desert_outpost_sandstone_top.png). Light terracotta sandstone crown, broad flat facets and small angular chips.
Cell 4 (row 2, col 1 → tex_p8_desert_outpost_sandstone_strata.png). Red-orange sandstone cliff face with irregular mostly horizontal layers.
Cell 5 (row 2, col 2 → tex_p8_desert_outpost_outpost_wall.png). Pale ochre rammed-earth wall with scattered muted dark rust seams.
Cell 6 (row 2, col 3 → tex_p8_desert_outpost_outpost_roof.png). Baked brown roof boards interleaved with occasional dark metal strips.
Cell 7 (row 3, col 1 → tex_p8_desert_outpost_mine_face.png). Matte dark copper steel lid face with a bold warm amber identification center and sparse fastener details.
Cell 8 (row 3, col 2 → tex_p8_desert_outpost_canyon_rubble.png). Red-brown gravel fragments embedded in sand and kept at small readable scale.
Cell 9 (row 3, col 3 → tex_p8_desert_outpost_outpost_paving.png). Weathered warm sandstone slabs with shallow dim seams, a few unbroken panels.
```

## Frozen Valley

Tệp nguồn `p8_frozen_valley_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_frozen_valley_surfaces_3x3.png for the Frozen Valley arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Cool blue snow banks against pale cobalt ice and slate-blue stone. Preserve clear separation between powder snow, compacted track and slippery ice.

Cell 1 (row 1, col 1 → tex_p8_frozen_valley_powder_snow.png). Fine off-white powder snow with soft blue-gray shadows in shallow natural dimples.
Cell 2 (row 1, col 2 → tex_p8_frozen_valley_snow_track.png). Packed pale-blue snow with minimal broad compression marks and no explicit tire tracks.
Cell 3 (row 1, col 3 → tex_p8_frozen_valley_ice_lake.png). Medium cool-blue ice with broad translucent frosted regions and sparse branching fine cracks.
Cell 4 (row 2, col 1 → tex_p8_frozen_valley_ice_shelf_top.png). White-blue snow cap with pale-blue chipped facets and a few tiny fissures.
Cell 5 (row 2, col 2 → tex_p8_frozen_valley_ice_shelf_side.png). Azure ice rim with vertical fractures and darker blue layers.
Cell 6 (row 2, col 3 → tex_p8_frozen_valley_switchback_rock.png). Cold slate stone with irregular frost deposits, steel-blue base remains visible.
Cell 7 (row 3, col 1 → tex_p8_frozen_valley_frozen_roof.png). Weathered muted blue-gray plank roof, each plank has broad pale frost deposits.
Cell 8 (row 3, col 2 → tex_p8_frozen_valley_frosted_border.png). Blue-gray cliff stone with light snow caught on uneven natural breaks.
Cell 9 (row 3, col 3 → tex_p8_frozen_valley_snow_gravel.png). Icy soil blending cold gray gravel and thin snow cover for the underside of a bank.
```

## Industrial Zone

Tệp nguồn `p8_industrial_zone_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_industrial_zone_surfaces_3x3.png for the Industrial Zone arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Coal gray, blue steel and restrained amber. Amber safety accents mark machinery and the conveyor, leaving the open floor subdued.

Cell 1 (row 1, col 1 → tex_p8_industrial_zone_service_floor.png). Dark cool concrete with sparse small chips and soft scuffed patches.
Cell 2 (row 1, col 2 → tex_p8_industrial_zone_conveyor_tread.png). Flat charcoal rubber belt with horizontal traction ridges and small matte wear marks.
Cell 3 (row 1, col 3 → tex_p8_industrial_zone_machine_shell.png). Slate-blue plated machine shell with one broad panel pattern and quiet thin joints.
Cell 4 (row 2, col 1 → tex_p8_industrial_zone_machine_vent.png). Cool gray grille with open dark slots in a repeatable narrow pattern.
Cell 5 (row 2, col 2 → tex_p8_industrial_zone_pipe_shell.png). Dull orange-brown industrial pipe metal with restrained band seams and lightly worn finish.
Cell 6 (row 2, col 3 → tex_p8_industrial_zone_safety_plate.png). Amber and charcoal diagonal hazard striping at a uniform angle with restrained edge wear.
Cell 7 (row 3, col 1 → tex_p8_industrial_zone_drum_body.png). Desaturated red-orange rolled steel with horizontal reinforcement bands.
Cell 8 (row 3, col 2 → tex_p8_industrial_zone_loading_paving.png). Mid-gray industrial paving panels with narrow expansion joints.
Cell 9 (row 3, col 3 → tex_p8_industrial_zone_drain_grate.png). Dark graphite drainage grate with a readable parallel-slot pattern.
```

## Volcanic Wasteland

Tệp nguồn `p8_volcanic_wasteland_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_volcanic_wasteland_surfaces_3x3.png for the Volcanic Wasteland arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Charcoal and muted purple basalt against bright orange-red lava. The cool, dark steel bridge should read as solid ground.

Cell 1 (row 1, col 1 → tex_p8_volcanic_wasteland_basalt_ground.png). Matte dark charcoal ground with weak violet tint and sparse small dim chips.
Cell 2 (row 1, col 2 → tex_p8_volcanic_wasteland_basalt_top.png). Angular purple-gray basalt crown with large coarse fracture planes.
Cell 3 (row 1, col 3 → tex_p8_volcanic_wasteland_basalt_side.png). Near-black basalt side with vertical column breaks and restrained red-brown streaks.
Cell 4 (row 2, col 1 → tex_p8_volcanic_wasteland_scorched_bank.png). Warm dark basalt at the river bank with small, thin orange fissures.
Cell 5 (row 2, col 2 → tex_p8_volcanic_wasteland_lava_albedo.png). Saturated vermilion lava with irregular orange heat channels and very restrained pale yellow crests.
Cell 6 (row 2, col 3 → tex_p8_volcanic_wasteland_bridge_plate.png). Blue-gray steel deck plate with wide horizontal seam pattern and shallow rough wear.
Cell 7 (row 3, col 1 → tex_p8_volcanic_wasteland_bridge_trim.png). Gunmetal rail finish with intermittent warm amber safety accents along one repeated axis.
Cell 8 (row 3, col 2 → tex_p8_volcanic_wasteland_black_gravel.png). Low-contrast crushed charcoal rock embedded in cooled soil.
Cell 9 (row 3, col 3 → tex_p8_volcanic_wasteland_arena_paving.png). Warm muted anthracite paving with understated neutral joins for the encounter yard.
```

## Abandoned City

Tệp nguồn `p8_abandoned_city_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_abandoned_city_surfaces_3x3.png for the Abandoned City arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Asphalt charcoal, warm dusty concrete and muted red masonry. Reserve amber accents for breachable shortcuts and pale stripes for street markings.

Cell 1 (row 1, col 1 → tex_p8_abandoned_city_road_asphalt.png). Dark neutral worn asphalt with low-key fine aggregate and subtle cracks.
Cell 2 (row 1, col 2 → tex_p8_abandoned_city_sidewalk_concrete.png). Warm gray sidewalk slabs divided by restrained shallow seams.
Cell 3 (row 1, col 3 → tex_p8_abandoned_city_facade_plaster.png). Pale warm concrete facade with broad chipped plaster regions and exposed gray patches.
Cell 4 (row 2, col 1 → tex_p8_abandoned_city_facade_masonry.png). Muted brick-red mortar surface with irregular chipped masonry and restrained contrast.
Cell 5 (row 2, col 2 → tex_p8_abandoned_city_facade_cut_concrete.png). Weathered cross-section of cracked gray concrete with sparse rusty embedded rod marks.
Cell 6 (row 2, col 3 → tex_p8_abandoned_city_roof_gravel.png). Dusty gray rooftop gravel and crushed concrete kept fine enough to read at gameplay zoom.
Cell 7 (row 3, col 1 → tex_p8_abandoned_city_breach_panel.png). Neutral concrete with sparse amber painted dash fragments that signal breakable street cover.
Cell 8 (row 3, col 2 → tex_p8_abandoned_city_street_marking_white.png). Charcoal road with broad pale parallel zebra bars running vertically and slight wear.
Cell 9 (row 3, col 3 → tex_p8_abandoned_city_roundabout_stone.png). Muted warm-gray curb stone paving with an understated geometric joint pattern.
```

## Toxic Swamp

Tệp nguồn `p8_toxic_swamp_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_toxic_swamp_surfaces_3x3.png for the Toxic Swamp arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Wet olive and umber ground, amber brown boards and clearly toxic chartreuse liquid. Keep safe routes earth-toned.

Cell 1 (row 1, col 1 → tex_p8_toxic_swamp_dry_bank.png). Low-contrast olive brown soil with mildly pebbled texture and small dry moss flecks.
Cell 2 (row 1, col 2 → tex_p8_toxic_swamp_slow_mud.png). Dark cool mud with broad dull streaks and muted wet-looking low spots.
Cell 3 (row 1, col 3 → tex_p8_toxic_swamp_wet_shore.png). Olive-brown silt with thin irregular dark wet fissures and small lime residue flecks.
Cell 4 (row 2, col 1 → tex_p8_toxic_swamp_toxic_pool.png). Clear chartreuse-green liquid surface with shallow olive swirls and restrained larger ripple bands.
Cell 5 (row 2, col 2 → tex_p8_toxic_swamp_boardwalk_top.png). Weathered medium-brown timber boards oriented across horizontal travel, thin dark transverse seams.
Cell 6 (row 2, col 3 → tex_p8_toxic_swamp_boardwalk_edge.png). Narrow dark timber material with fibrous lengthwise grain and a few small dull fasteners.
Cell 7 (row 3, col 1 → tex_p8_toxic_swamp_roots_and_bark.png). Dark coarse bark with mid-brown tangled raised root pattern.
Cell 8 (row 3, col 2 → tex_p8_toxic_swamp_reeds_surface.png). Matte muted yellow-green reed colors in vertical fine streaks on a green base.
Cell 9 (row 3, col 3 → tex_p8_toxic_swamp_swamp_stone.png). Olive-gray rocks with broad moss clusters on patches of exposed matte stone.
```

## Iron Fortress

Tệp nguồn `p8_iron_fortress_surfaces_3x3.png`.

```text
Create exactly one original 1536 × 1536 PNG texture atlas named p8_iron_fortress_surfaces_3x3.png for the Iron Fortress arena in Tank Chaos, a toy-like low-poly top-down 3D tank action game.

Grid: 3 columns × 3 rows. Each square is exactly 512 × 512 pixels. All squares are full-bleed opaque RGB albedo swatches. Cut boundaries are exactly at 512 and 1024 pixels on both axes. Each swatch tiles seamlessly with itself horizontally and vertically. Align each pattern to the axes unless the cell calls for diagonal markings. No gaps, white background, grid lines, border frames, labels, letters, numbers or watermark. Use flat straight-on material views with restrained stylized details. Avoid baked scene lighting, cast shadows, camera perspective, objects, tank silhouettes, interface elements and environment renders. Preserve the intended material contrast at an orthographic 80-degree gameplay camera.

Charcoal armor, blue-gray steel and worn amber marking. Keep the gate and turret mounts immediately legible against the road.

Cell 1 (row 1, col 1 → tex_p8_iron_fortress_approach_paving.png). Muted gray reinforced approach slabs with sparse surface wear and thin dark joins.
Cell 2 (row 1, col 2 → tex_p8_iron_fortress_rampart_shell.png). Dark blue-gray stacked armor slabs with recessed rustless seams.
Cell 3 (row 1, col 3 → tex_p8_iron_fortress_rampart_cap.png). Mid-tone steel upper plate with broad beveled plate bands and sparse dark vents.
Cell 4 (row 2, col 1 → tex_p8_iron_fortress_gate_plate.png). Brushed medium-dark steel with broad armored slats and only restrained horizontal joints.
Cell 5 (row 2, col 2 → tex_p8_iron_fortress_gate_safety.png). Weathered amber and charcoal angled safety stripe pattern for repeated gate trim.
Cell 6 (row 2, col 3 → tex_p8_iron_fortress_turret_mount.png). Dark neutral steel deck plate with subtle radially usable abrasion and sparse wear.
Cell 7 (row 3, col 1 → tex_p8_iron_fortress_service_bulkhead.png). Blue-gray locking panel pattern with inset seams and a faint cool accent.
Cell 8 (row 3, col 2 → tex_p8_iron_fortress_yard_paving.png). Warm cool-gray combination of concrete and steel patio slabs for the inner arena.
Cell 9 (row 3, col 3 → tex_p8_iron_fortress_lamp_trim.png). Gunmetal housing finish with distinct small amber light strips and controlled color intensity.
```
