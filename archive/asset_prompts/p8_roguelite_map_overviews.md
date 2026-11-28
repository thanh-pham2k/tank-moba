# Tank Chaos — 8 prompt concept toàn cảnh map

Ảnh feedback dùng làm tham chiếu phong cách low-poly kiểu đồ chơi, màu và tỷ lệ props. Bố cục từng Arena sẽ được graybox trong Godot theo footprint, collider và luật gameplay. Mỗi prompt dưới đây tạo **một PNG toàn cảnh độc lập**. Toàn cảnh cần thấy trọn biên bản đồ, nên bộ này dùng **8 ảnh riêng** thay vì nhét các map vào grid 3×3. Atlas 3×3 phù hợp ở lượt sau cho texture, props và dấu hiệu hazard riêng lẻ.

[Toàn cảnh Arena hiện tại](../../docs/references/visual_qa/mvp_full_map_current.png) là mốc về góc nhìn và tỷ lệ. Green Frontier là concept nâng cấp Arena đã có. Bảy map còn lại là concept mới. Đặt PNG gốc theo đúng tên trong `inbox/` khi bàn giao. Hình minh họa không quy định chính xác vị trí collider hay số địch.

| # | Map | PNG gốc |
| --- | --- | --- |
| 1 | Green Frontier | `p8_01_green_frontier_overview.png` |
| 2 | Desert Outpost | `p8_02_desert_outpost_overview.png` |
| 3 | Frozen Valley | `p8_03_frozen_valley_overview.png` |
| 4 | Industrial Zone | `p8_04_industrial_zone_overview.png` |
| 5 | Volcanic Wasteland | `p8_05_volcanic_wasteland_overview.png` |
| 6 | Abandoned City | `p8_06_abandoned_city_overview.png` |
| 7 | Toxic Swamp | `p8_07_toxic_swamp_overview.png` |
| 8 | Iron Fortress | `p8_08_iron_fortress_overview.png` |

## 01 — Green Frontier

```text
Create ONE original full-map concept image for "Green Frontier" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A temperate forest frontier with muted meadow grass, warm dirt tracks, a modest ruined watchpost and clusters of low-poly trees and shrubs.

Layout: Put a safe staging clearing in the southwest, a broad open fighting space at the center and a stone overlook in the northeast. Give players a direct dirt road through the center and a curved western route with dense traversable brush pockets beside a clear tank lane. Connect the two routes with a clear opening above the center.

Gameplay readability: Use short sparse bright bushes for decoration, broad dark low brush for concealment, and separate tree trunks and stone clusters for hard cover. Keep dense foliage away from the continuous driveable lane. Preserve some open space to dodge shells.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_01_green_frontier_overview.png.
```

## 02 — Desert Outpost

```text
Create ONE original full-map concept image for "Desert Outpost" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A warm sand-and-sandstone outpost with low orange rock formations, matte canvas structures, weathered outpost platforms and dry open terrain.

Layout: Place the sheltered entry in the southwest and an outpost yard in the northeast. A wide central basin offers a faster route. A bent canyon-side route around the west provides readable hard cover. Join these paths just before the yard and keep a broad open combat pocket in the north.

Gameplay readability: Suggest localized sand gusts with low-opacity ribbons in the open basin while keeping the paths and cover readable. Show a few stylized flashing toy trap discs in one exposed pocket, with a visibly clear detour. Avoid covering the entire map in dust.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_02_desert_outpost_overview.png.
```

## 03 — Frozen Valley

```text
Create ONE original full-map concept image for "Frozen Valley" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A snowy mountain valley with pale blue ice, white snow banks, slate rock and a few low timber shelters.

Layout: Put a short route across a broad frozen basin, plus non-icy snow routes along both banks. Connect both routes to a northern plateau with room to turn and evade. Show wide approach ramps and enough space to come off the ice without hitting cover.

Gameplay readability: Use large clean glossy blue patches to signal slippery areas, matte pale snow for traction and bulky blue-gray rocks for cover. Make the safe route legible by material and shape. Avoid dense snow or ice reflections that obscure vehicle routes.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_03_frozen_valley_overview.png.
```

## 04 — Industrial Zone

```text
Create ONE original full-map concept image for "Industrial Zone" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A toy-like factory yard with steel gantries, muted concrete, machine housings and a compact assembly line.

Layout: Place an entry yard in the lower left, a central production hall and a broad cargo yard toward the upper right. Provide a direct route beside the machines and a quieter service lane around the perimeter. Use open-sided structures so the driving lanes remain visible from above.

Gameplay readability: Show two short conveyor segments with broad painted directional chevrons and a clear drive-around lane. Use small orange-banded fictional exploding drums in two cover pockets, distinct from ordinary crates. Keep cooling pipes and raised gantries visually clear of driveable areas.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_04_industrial_zone_overview.png.
```

## 05 — Volcanic Wasteland

```text
Create ONE original full-map concept image for "Volcanic Wasteland" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A dark basalt wasteland with cooled slate rock, warm rust soil and contained luminous orange lava channels.

Layout: Divide the field with a bent lava channel. Provide a wide stable crossing and a separate longer route around the channel, each with usable exits at both ends. Put a large cooled-rock arena in the far corner with room to dodge and retreat.

Gameplay readability: Show lava as bright bounded channels and dangerous heated ground as flat dull orange fissure patches. Keep safe lanes dark and continuous. Avoid full-screen glow, ash clouds and crossings that visually disappear into the lava.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_05_volcanic_wasteland_overview.png.
```

## 06 — Abandoned City

```text
Create ONE original full-map concept image for "Abandoned City" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: An original toy-like abandoned city with subdued asphalt, dusty sidewalks, low ruined buildings and blocky rubble.

Layout: Show a broad avenue through the center, a secondary back alley wide enough for tanks and one cross street linking both. Place an open plaza where both routes converge. Keep building walls low or roofs absent so alley paths are visible.

Gameplay readability: Show breakable brick facades in warm muted red, hard structural remains in cool concrete gray, and thin debris along the edges. Put one visibly breakable facade along a potential shortcut. Keep large piles away from the main lanes.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_06_abandoned_city_overview.png.
```

## 07 — Toxic Swamp

```text
Create ONE original full-map concept image for "Toxic Swamp" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A muted olive swamp with soft muddy ground, stylized reed clusters, raised causeways and sharply bounded lime-accented toxic pools.

Layout: Provide a stable winding causeway and a shorter slower muddy route with several staging pockets. Link the routes by dry ground at both ends. Add a solid northern clearing for a mobile fight. Leave enough passing space on the causeway.

Gameplay readability: Use dark wet brown mud to signal reduced speed and distinct enclosed lime-green pools with a few bubbles for damage zones. Separate reeds, muddy ground and toxic water by both silhouette and color. Avoid a blanket green fog.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_07_toxic_swamp_overview.png.
```

## 08 — Iron Fortress

```text
Create ONE original full-map concept image for "Iron Fortress" in Tank Chaos,
a toy-like low-poly 3D top-down tank action roguelite. Use a fixed
orthographic view from 80 degrees above ground, north at the top,
with the entire square arena and every boundary visible. Output one
1920×1080 or larger 16:9 PNG. Center the square map and leave a small
even margin around all four edges. Design at the scale of a game
arena with a 1×1 tile convention. Keep routes visibly wide relative
to a small tank and use low props and restrained, matte materials.

Environment: A fictional armored toy fortress with cool gunmetal walls, matte concrete approaches, orange accent panels and armored courtyards.

Layout: Build a heavy gate on the direct approach. Add a flanking service passage visible from above, rejoining behind the gate. Use an inner yard with multiple exits and a broad rear boss arena with distinct cover islands. Leave the inner arena mostly clear for phase changes and dodge lanes.

Gameplay readability: Show a small number of automated toy turret silhouettes on raised pads with clear lines across the approaches. Make defensive gates, breakable cover and permanent wall segments distinguishable. Keep warning lights tight and leave safe staging outside turret lanes.

Use a modest number of highly readable prop groups. Use two or three
small tank silhouettes only as scale references if needed. No hero
close-up, cropped boundary, perspective vanishing point, readable
text, logo, legend, UI, arrows over the image, labels, watermark,
or multiple panels. Save as p8_08_iron_fortress_overview.png.
```

## Duyệt và adapt về sau

1. Kiểm tra đủ toàn biên, nhìn ra tuyến chính, đường vòng, vùng an toàn và vùng nguy hiểm ở kích thước thu nhỏ.
2. Chọn bố cục để graybox. Trong Godot, đo đường đi bằng collider thực tế và kiểm tra camera, minimap, spawn, loot và đường tới boss.
3. Dùng lại vật liệu và prefab phù hợp. Khi cần texture/prop mới, soạn atlas riêng cho từng nhóm từ concept đã duyệt. Sau khi xử lý, đặt ảnh concept gốc trong [map_concepts](../../docs/references/map_concepts/) và lưu prompt đã dùng theo quy trình archive.
