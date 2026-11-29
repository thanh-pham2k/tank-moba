# Tank Chaos — Bộ Prompt Tạo Asset Bổ Sung

Tài liệu này tổng hợp bộ prompt tạo asset nhằm đưa hình ảnh game tiệm cận bộ ảnh tham chiếu chuẩn lưu tại [`docs/references/style_guide/`](../docs/references/style_guide/README.md).

> **Phong cách chung:** **Stylized 3D Mobile Game Art (kiểu Brawl Stars / Tank Stars)** — màu sắc rực rỡ có độ tương phản cao, viền sáng sạch, bóng đổ mềm, **không có chữ (`NO TEXT`)** trên ảnh UI/banner để game tự render chữ tiếng Việt sắc nét.

---

## 1. Thứ tự ưu tiên bổ sung

1. **Banner Chiến Thắng / Thất Bại & Khung Tạm Dừng** *(Ưu tiên cao nhất)* — thay thế hộp `StyleBoxFlat` đơn giản bằng banner có vòng nguyệt quế, ruy-băng cánh vàng và khung vát góc kim loại.
2. **8 Ảnh Card Bản Đồ Full-Bleed** *(Ưu tiên cao)* — thay các ảnh `assets/maps/previews/*_overview.png` đang bị lộ viền nền trắng trong Map Selector.
3. **7 Seamless Tileable Ground Textures** *(Ưu tiên cao)* — khắc phục lặp ô / phẳng màu trên Frozen Valley, Industrial Zone, Volcanic Wasteland, Abandoned City và Toxic Swamp.
4. **Rương Kho Báu Cửa Hàng & Nhiệm Vụ** *(Ưu tiên trung bình)* — tạo điểm nhấn thị giác cho Shop và Missions.
5. **Decal Mặt Đất `2x2`** *(Ưu tiên nâng cao)* — phá lưới lặp trên sàn đấu trường (băng nứt, vũng axit, vạch cảnh báo, cụm đá/hoa).

---

## 2. Nhóm A — UI Banners, Frame & Rương (Nền trong suốt / PNG tách nền)

### A1. Banner Chiến Thắng (`ui_victory_banner.png`)
- **Tỷ lệ / Kích thước đề xuất:** `2:1` hoặc `16:9` (`1280x640`), nền trong suốt.
```text
Stylized 3D mobile game UI victory ribbon banner and medal crest, isolated on pure solid magenta or transparent background, NO TEXT, blank center banner area. Top center features a glossy gold laurel wreath framing a beveled dark navy-blue shield with a golden 5-point star and warm radiant golden light rays behind it. Below the crest is a wide metallic navy-blue hexagonal banner ribbon with bright polished gold trim, silver rivets, and stylized golden wing accents extending horizontally on both left and right sides. Crisp hand-painted PBR mobile game UI style like Brawl Stars, high contrast, sharp specular highlights, clean silhouette, perfectly centered and symmetrical, front view, 2D game UI asset.
```

### A2. Banner Thất Bại (`ui_defeat_banner.png`)
- **Tỷ lệ / Kích thước đề xuất:** `2:1` (`1280x640`), nền trong suốt.
```text
Stylized 3D mobile game UI defeat ribbon banner and emblem, isolated on pure solid magenta or transparent background, NO TEXT, blank center banner area. Top center features a cracked dark steel shield emblem with crimson red core and weathered metallic wings. Below is a wide beveled dark slate-steel banner ribbon with sharp crimson-red and dark bronze trim, subtle battle scratches and rivets. Crisp hand-painted PBR mobile game UI style like Brawl Stars, high contrast, clean silhouette, perfectly centered and symmetrical, front view, 2D game UI asset.
```

### A3. Khung Modal / Pause 9-slice (`ui_pause_frame_9slice.png`)
- **Tỷ lệ / Kích thước đề xuất:** `1:1` (`1024x1024`), nền trong suốt.
```text
Stylized 3D mobile game UI modal dialog frame, octagonal chamfered dark navy-blue steel panel (#121f33) with thick beveled metallic border, bright polished amber-gold corner brackets (#f5b82e) on all four chamfered corners, subtle inner blue-steel rim light, clean solid dark interior ready for 9-slice scaling, NO TEXT, NO ICONS inside. Isolated on transparent background, front orthographic view, crisp mobile game UI asset, symmetrical, sharp edges.
```

### A4. Rương Kho Báu Cửa Hàng & Nhiệm Vụ (`ui_shop_chest.png`)
- **Tỷ lệ / Kích thước đề xuất:** `1:1` (`1024x1024`), nền trong suốt.
```text
Stylized 3D mobile game treasure supply chest, heavy steel-blue armored military crate with thick golden-yellow metal bands, glowing golden star lock latch in front, surrounded by a small pile of shiny gold coins and glowing purple crystal gems on the lower sides. Soft warm studio lighting, crisp hand-painted stylized PBR shading like Brawl Stars, clean silhouette, 3/4 isometric front view, isolated on pure transparent background, NO TEXT, game UI illustration.
```

---

## 3. Nhóm B — 8 Ảnh Card Bản Đồ Full-Bleed (Tràn viền, không nền trắng)

- **Tỷ lệ / Kích thước đề xuất:** `16:10` (`1280x800`) hoặc `4:3` (`1024x768`), tràn viền hoàn toàn (`NO white border, NO frame, NO UI, NO text`).

### B1. Green Frontier (`green_frontier_card.png`)
```text
Elevated 3/4 isometric view of a lush green tank battleground arena in a sunny forest clearing, winding warm ochre dirt roads, dense stylized pine trees, mossy boulders, red brick cover walls, wooden supply crates, wildflowers, wooden fence posts, stylized low-poly 3D mobile game environment art like Brawl Stars, vibrant saturated colors, crisp directional sunlight and soft shadows, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B2. Desert Outpost (`desert_outpost_card.png`)
```text
Elevated 3/4 isometric view of a sunlit desert canyon military tank outpost, golden sand dunes, ancient sandstone temple ruins and stone tiles, blocky red-orange rock mesas, stylized green cacti, sandbags and brick cover walls, wooden watchtower, warm golden hour sunlight, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B3. Frozen Valley (`frozen_valley_card.png`)
```text
Elevated 3/4 isometric view of a crisp snowy winter mountain tank arena, sculpted soft blue-white snowdrifts, glossy cracked turquoise frozen ice ponds, snow-covered pine trees, frosty dark blue-gray boulders, red fuel barrels, small cute snowman near cover walls, bright cool winter sunlight, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B4. Industrial Zone (`industrial_zone_card.png`)
```text
Elevated 3/4 isometric view of a heavy steel factory floor tank arena, dark slate riveted metal floor plates, steel floor grates, yellow-and-black hazard stripes, glowing orange industrial furnace vents on heavy steel walls, yellow cargo crates, thick copper pipes, dramatic cool-blue and warm-orange lighting, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B5. Volcanic Wasteland (`volcanic_wasteland_card.png`)
```text
Elevated 3/4 isometric view of a dramatic volcanic obsidian tank arena, cracked dark purple-charcoal basalt ground, glowing rivers of bright orange-yellow molten lava flowing through deep chasms, sharp jagged volcanic rock walls, glowing amber crystal clusters, heavy reinforced steel bridges, intense warm underglow from lava, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B6. Abandoned City (`abandoned_city_card.png`)
```text
Elevated 3/4 isometric view of an overgrown post-apocalyptic city street tank arena, cracked gray asphalt roads with faded white crosswalk stripes, ruined concrete buildings draped in lush green ivy vines, rusted abandoned pickup truck, broken traffic light, scattered rubble piles, bright overcast daylight, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B7. Toxic Swamp (`toxic_swamp_card.png`)
```text
Elevated 3/4 isometric view of a murky toxic marshland tank arena, deep olive-moss mud ground, glowing neon-green bubbling acid pools, rusted industrial drainage pipe pouring glowing green ooze, weathered wooden plank bridge, twisted dead swamp trees, rusted yellow biohazard drum barrels, moody green-tinted lighting, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

### B8. Iron Fortress (`iron_fortress_card.png`)
```text
Elevated 3/4 isometric view of a fortified medieval-industrial stone citadel tank arena, cool blue-gray cut stone courtyard tiles, massive crenellated fortress battlements and corner watchtowers, glowing warm amber wall sconces and braziers, red-and-gold heraldic banners hanging on stone walls, wooden supply crates, dramatic dusk courtyard lighting, stylized low-poly 3D mobile game environment art like Brawl Stars, full-bleed edge-to-edge composition, NO white border, NO UI, NO text.
```

---

## 4. Nhóm C — Seamless Tileable Ground Textures (`1024x1024`)

> **Lưu ý kỹ thuật:** Tất cả texture mặt đất phải là góc nhìn **90° top-down orthographic**, **seamless trên cả 4 cạnh**, ánh sáng đều không đổ bóng hướng để khi lát lên lưới 3D không bị lộ đường nối ô.

### C1. Frozen Valley — Tuyết sạch (`tex_p8_frozen_grass.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized packed snow ground, soft powder snow with subtle gentle wind-sculpted drifts and faint cool ice-blue shading in recesses, low-frequency natural variation with no repetitive dots or patterns, hand-painted stylized mobile game art like Brawl Stars, crisp, clean, even lighting, flat 2D PBR albedo texture, 1024x1024.
```

### C2. Frozen Valley — Mặt hồ băng nứt (`tex_p8_frozen_hazard.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized frozen turquoise-blue lake ice, glossy translucent cyan-blue ice surface with crisp white spiderweb frost cracks and subtle trapped air bubbles beneath, hand-painted stylized mobile game art, vibrant cool tones, even lighting, flat 2D PBR albedo texture, 1024x1024.
```

### C3. Industrial Zone — Sàn thép đinh tán (`tex_p8_industrial_grass.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized industrial steel deck floor plates, cool dark slate-blue metallic rectangular panels with beveled panel seams, small corner rivets, subtle brushed metal wear and oil smudges, crisp hand-painted stylized mobile game art like Brawl Stars, even lighting, flat 2D PBR albedo texture, 1024x1024.
```

### C4. Volcanic Wasteland — Đá bazan nứt (`tex_p8_volcanic_grass.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized volcanic basalt rock ground, interlocking dark purple-charcoal stone plates with crisp deep dark crevices and faint tiny warm orange ember specks in the deepest cracks, hand-painted stylized mobile game art, high contrast, even lighting, flat 2D PBR albedo texture, 1024x1024.
```

### C5. Volcanic Wasteland — Dung nham nóng chảy (`tex_p8_volcanic_hazard.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized glowing molten lava, bright incandescent yellow-white hot core veins weaving between vivid orange magma and small floating dark obsidian crust islands, hand-painted stylized mobile game art, high contrast emissive look, flat 2D texture, 1024x1024.
```

### C6. Abandoned City — Nhựa đường nứt (`tex_p8_city_road.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized weathered urban asphalt road, cool medium-dark charcoal asphalt with subtle aggregate grain, fine branching cracks, faint tire wear streaks, and tiny tufts of green moss in a few cracks, hand-painted stylized mobile game art, even lighting, flat 2D PBR albedo texture, 1024x1024.
```

### C7. Toxic Swamp — Hồ axit phát sáng (`tex_p8_swamp_hazard.png`)
```text
Seamless tileable top-down 90-degree orthographic game texture of stylized glowing neon-green toxic acid swamp liquid, luminous lime-green and chartreuse swirling ooze with bright glowing bubbles and darker olive-green depth pockets, hand-painted stylized mobile game art, high contrast, flat 2D texture, 1024x1024.
```

---

## 5. Nhóm D — Decal Mặt Đất (`1024x1024`, Sprite Sheet `2x2`, nền trong suốt)

### D1. Ground Decals Pack (`decals_biome_2x2.png`)
```text
2x2 grid sprite sheet of 4 stylized top-down 90-degree game ground decals isolated on pure transparent background, evenly spaced with generous margin, NO grid lines, NO text:
(1) Top-left: jagged glowing turquoise cracked ice puddle with frosty snow rim;
(2) Top-right: bubbling neon-green glowing toxic acid splash puddle;
(3) Bottom-left: weathered yellow-and-black industrial hazard warning floor stripe strip;
(4) Bottom-right: small stylized cluster of mossy stones and tiny yellow/white wildflowers.
Hand-painted stylized mobile game art like Brawl Stars, crisp edges, clean alpha silhouette.
```

---

## 6. Bảng đặt tên file & Quy trình đưa vào dự án

| Nhóm | Tên file gợi ý khi đặt vào `assets/inbox/` | Đích tích hợp trong dự án |
| --- | --- | --- |
| UI Banner | `ui_victory_banner.png`, `ui_defeat_banner.png` | `assets/ui/` (nối vào `GameHUD.gd`) |
| UI Frame & Chest | `ui_pause_frame_9slice.png`, `ui_shop_chest.png` | `assets/ui/` (nối vào Pause, Shop, Missions) |
| Map Cards (`8` map) | `*_card.png` (theo tên map ở Nhóm B) | `assets/maps/previews/*_overview.png` |
| Ground Textures | `tex_p8_*.png` (theo tên ở Nhóm C) | `assets/textures/` (nối vào `Arena.gd`) |
| Ground Decals | `decals_biome_2x2.png` | `assets/textures/` (cắt `2x2` & rải trên sàn) |

Sau khi tạo xong ảnh, chỉ cần lưu vào `assets/inbox/` (hoặc gửi trực tiếp vào chat) để chạy pipeline tách nền/resize và nối vào Godot.
