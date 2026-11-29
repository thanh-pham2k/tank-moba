# Tank Chaos — Base Asset Sheet & Asset Pipeline Spec

> [Base Asset Sheet (12 Low-Poly Assets)](references/base_assetsheet_lowpoly.png)
>
> Dùng [Arena.tscn](../scenes/Arena.tscn) làm chuẩn cho bố cục và gameplay, và xem [ảnh QA](references/visual_qa/) để đối chiếu kết quả trong Godot. Ba ảnh concept khung cảnh đã được lưu trong [archive](../archive/scene_references/) để tra cứu lịch sử. Checklist bên dưới áp dụng cho các asset riêng lẻ.
>
> **Workflow:** Agent viết prompt ở `docs/asset_prompts/` → Tạo batch asset vào `inbox/` → Chạy `tools/adapt_assets.py` chuẩn hóa vào `assets/` → Chuyển cả **file raw** (`inbox/`) và **file prompt đã dùng** (`docs/asset_prompts/`) vào `archive/` cho gọn.
> **Chiến lược Visual:** Full Low-poly 3D Mesh + 3D Physics + Optional PNG Texture (không dùng Sprite3D làm visual chính).

---

## 1. Quy Trình Xử Lý Asset (Inbox → Assets → Archive)

1. **`docs/asset_prompts/`**: Lưu prompt tạo ảnh đang chờ xử lý. Prompt hiệu ứng âm thanh nằm riêng trong [docs/sfx_prompts](sfx_prompts/).
2. **`inbox/`**: Nhận file raw / batch grid pack mới do agent tạo asset sinh ra.
3. **`assets/`**: Lưu asset đã chuẩn hóa (`textures/`, `ui/`, `vfx/`), đặt tên `snake_case` để Godot 4 nạp trực tiếp.
4. **`archive/`**: Sau khi adapt xong, chuyển cả file raw từ `inbox/` sang `archive/` và chuyển file prompt đã dùng từ `docs/asset_prompts/` sang `archive/asset_prompts/` để repo luôn gọn.

---

### Điều kiện lưu trữ sau khi adapt

Ảnh dùng quy trình bên dưới. Khi triển khai batch âm thanh, prompt đã xử lý sẽ lưu riêng trong `archive/sfx_prompts/`.

- Chỉ chuyển ảnh nguồn khỏi `inbox/` sau khi pipeline đã ghi đủ file đầu ra. Atlas P6 chuyển vào `archive/p6_atlases/`. Ảnh chưa nhận diện hoặc xử lý lỗi giữ ở `inbox/`.
- Prompt nhiều ảnh chuyển sang `archive/asset_prompts/` khi tất cả ảnh nguồn đã adapt thành công, kể cả khi được giao qua nhiều lượt. Prompt còn thiếu ảnh hoặc chưa có cấu hình giữ ở `docs/asset_prompts/`.
- Khi thêm bộ mới vào `tools/adapt_assets.py`, đăng ký nhóm tên file nguồn tương ứng trong `PROMPT_SOURCES`. Cập nhật liên kết Markdown khi chuyển prompt có đường dẫn tương đối. Phiên bản archive trùng tên được giữ riêng.

## 2. Danh Mục 12 Base Assets (MVP V0.1)

### A. Tank (1 Base + 2 Material Variants)
| Ưu tiên | ID | Thành phần | Mô tả & Vai trò | Trạng thái |
| :---: | :--- | :--- | :--- | :---: |
| **P0** | `base_tank` | `Chassis`, `Tracks`, `Turret`, `Barrel` | 3D Low-poly Mesh chuẩn hóa scale/pivot | [ ] |
| **P0** | `mat_tank_blue` | Material / Optional Texture | Biến thể màu xanh cho Player | [ ] |
| **P0** | `mat_tank_red` | Material / Optional Texture | Biến thể màu đỏ cho 5 NPC | [ ] |

### B. Environment (7 Assets)
| Ưu tiên | ID | Tên | Loại / Vai trò | Trạng thái |
| :---: | :--- | :--- | :--- | :---: |
| **P0** | `env_grass_ground` | Grass Ground | Mặt nền cỏ đấu trường (Grid `1×1`) + `assets/textures/tex_grass_ground.png` | [x] |
| **P0** | `env_dirt_ground` | Dirt Ground | Mặt nền đất / lối đi + `assets/textures/tex_dirt_ground.png` | [x] |
| **P0** | `env_brick_wall` | Destructible Brick Wall | Tường gạch phá hủy được + `assets/textures/tex_brick_wall.png` | [x] |
| **P0** | `env_boundary_wall` | Indestructible Boundary Wall | Tường biên đấu trường không thể phá | [ ] |
| **P0** | `env_wooden_crate` | Wooden Crate | Thùng gỗ vật cản (có thể phá hủy) + `assets/textures/tex_wooden_crate.png` | [x] |
| **P0** | `env_rock` | Rock | Tảng đá vật cản cứng | [ ] |
| **P0** | `env_bush` | Bush | Bụi cây trang trí / che phủ | [ ] |

### C. Combat & VFX (5 Assets)
| Ưu tiên | ID | Tên | Chuẩn kỹ thuật | Trạng thái |
| :---: | :--- | :--- | :--- | :---: |
| **P0** | `vfx_projectile` | Projectile | 3D Primitive Mesh + material phát sáng | [x] |
| **P0** | `vfx_muzzle_flash` | Muzzle Flash | Primitive burst (P5.6) / `assets/vfx/vfx_muzzle_flash.png` (P6) | [x] |
| **P0** | `vfx_explosion` | Explosion | `GPUParticles3D` / `assets/vfx/vfx_explosion.png` (P6) | [x] |
| **P0** | `vfx_debris` | Debris | Modular 3D debris + `vfx_hit_spark.png`, `vfx_smoke_puff.png` (P6) | [x] |
| **P5** | `energy_pickup` | Energy Pickup | `EnergyPickup.tscn` (8 màu & hình khối primitive riêng biệt) | [x] |

### D. UI & HUD (P0 MVP)
| Ưu tiên | ID | Mô tả | Trạng thái |
| :---: | :--- | :--- | :---: |
| **P0** | `ui_hud_pack` | Thanh HP Player, bộ đếm NPC còn lại (`5/5`), crosshair | [ ] |
| **P0** | `ui_result_pack` | Banner `Victory`, `Defeat`, nút `Restart`, menu `Pause` | [ ] |


## P6 — Batch atlas 3×3

Hai atlas texture đã được cắt thành 18 tile RGB 256×256. Ba flipbook được chuẩn hóa thành atlas RGBA 384×384, 9 ô 128×128, giữ tỷ lệ và pivot giữa frame. Muzzle flash từ bản giao được lật ngang để khớp hướng sang phải trong prompt. File gốc đã xử lý nằm trong [archive/p6_atlases](../archive/p6_atlases/).

Godot dùng một vùng thử texture ở rìa rừng phía tây, điều khiển bằng `terrain_texture_preview` trong Arena. [Ảnh QA trong Godot](references/visual_qa/p6_terrain_preview.png) cho thấy đường đất và forest floor trong lúc giao tranh. Vật liệu xe và flipbook đã import để chờ tích hợp. Preview giữ một lần lặp texture mỗi ô, vì vậy họa tiết lặp vẫn có thể thấy khi nhìn cả vùng.

Pack 02 đã được tách thành [9 ảnh tham chiếu prop](references/props/) dạng PNG RGBA 512×512, nền trong suốt và cùng đường căn đáy. Đã dùng bộ ảnh để dựng mesh 3D low-poly cho bụi thấp, bụi rậm, cây, ba dáng đá, tường gạch, tường biên và thùng gỗ. Các biến thể đá dùng cùng footprint và được chọn theo seed. Kích thước collider, HP, loot, cơ chế ẩn nấp và đường đi vẫn theo prefab và map hiện tại. Xem ảnh QA ở [rừng](references/visual_qa/p6_props_forest.png), [vùng đá](references/visual_qa/p6_props_rocks.png), [kho](references/visual_qa/p6_props_supply.png) và [cứ điểm](references/visual_qa/p6_props_fortress.png). Atlas gốc được lưu cùng các pack P6 trong archive. [Bộ prompt 3×3](../archive/asset_prompts/01_p6_atlas_3x3.md) dùng cho các lần tạo lại.

### Pack 05–06 — Chi tiết bề mặt và biến thể nền

Đã adapt 18 texture RGB 256×256. Bề mặt mới đã gắn vào tường gạch, tường biên, thùng gỗ, ba dáng đá, thân cây và hai loại bụi. Godot chọn ba biến thể theo seed cho từng nhóm nền rừng, đường đất và vùng đá. Các tile trong cùng một nhóm dùng chung mép ngoài để ghép liền nhau. `terrain_texture_preview` hiện bật texture nền trên toàn Arena.

Ảnh Godot 1920×1080: [Toàn map](references/visual_qa/p6_texture_detail_full.png), [rừng](references/visual_qa/p6_texture_detail_forest.png), [vùng đá](references/visual_qa/p6_texture_detail_rocks.png), [kho](references/visual_qa/p6_texture_detail_supply.png) và [cứ điểm](references/visual_qa/p6_texture_detail_fortress.png). Hai ảnh nguồn nằm trong [archive/p6_atlases](../archive/p6_atlases/).

### Pack 07–08 — Icon Energy và giao diện HUD

Hai atlas đã được cắt thành 18 ảnh RGBA trong [assets/ui](../assets/ui/). Tám icon Energy 64×64 hiện hiển thị trên pickup và thông báo nhặt vật phẩm. Icon thứ chín dùng dự phòng. Panel, nút và thanh máu dùng StyleBoxTexture. Thanh khiên hiển thị thời gian còn lại và ẩn lúc hết hiệu lực. Giữ chữ và số do Godot hiển thị.

Ảnh QA: [Start](references/visual_qa/p6_ui_start.png), [Energy](references/visual_qa/p6_ui_energy.png), [khiên và thông báo](references/visual_qa/p6_ui_shield.png), [1920×540](references/visual_qa/p6_ui_1920x540.png) và [900×900](references/visual_qa/p6_ui_900x900.png). Hai atlas gốc đã chuyển vào [archive/p6_atlases](../archive/p6_atlases/).

### Vật liệu xe và chớp đầu nòng trong game

Đã dùng texture giáp xanh, đỏ và cam cho ba vai trò xe, cùng texture xích và nòng súng trong prefab chung. Hiệu ứng trúng đạn vẫn nháy trắng và trả lại texture sau đó. Mỗi lượt bắn phát một clip chớp đầu nòng 3×3 theo hướng nòng súng. Bước đồ họa kế tiếp là thử flipbook va đá và vỡ tường đã có trong cùng tình huống giao tranh.


### Pack 10–12 — Decal xe, mask nền và chi tiết props

Đã adapt 27 ô từ ba atlas nguồn. Năm decal xe được gắn lên giáp mũi, cửa thông gió và dấu hiệu của ba vai trò. Chín overlay props đã được ghép nhẹ lên texture bề mặt riêng, giữ lại texture gốc. Sáu mask dạng mép được dùng thử ở rìa rừng. Ba mask góc và đường cong, cùng bốn decal xe còn lại, đã cắt để dùng khi mở rộng. Thay đổi chỉ ở phần hiển thị.

[Toàn map](references/visual_qa/p6_pack_1012_full.png) · [Xe](references/visual_qa/p6_pack_10_tanks_after.png) · [Rìa rừng](references/visual_qa/p6_pack_1012_forest.png) · [Kho](references/visual_qa/p6_pack_1012_supply.png). [Prompt đã dùng](../archive/asset_prompts/p6_10_12_gameplay_texture_polish_3x3.md) và [PNG gốc](../archive/p6_atlases/) đã vào archive.

### Pack 13 — Phản hồi giao tranh

Đã adapt ba atlas RGBA 384×384, mỗi atlas 9 frame. Va giáp hiện khi đạn làm mất HP. Va khiên hiện tại điểm khiên chặn đạn. Xe bị hạ dùng clip nổ riêng. Âm thanh và cơ chế gây sát thương giữ nguyên. [Prompt](../archive/asset_prompts/p6_13_combat_feedback_vfx_3x3.md) và [atlas nguồn](../archive/p6_atlases/) đã vào archive.

Ảnh kiểm tra trong Godot: [trúng giáp](references/visual_qa/p6_13_armor.png), [khiên chặn đạn](references/visual_qa/p6_13_shield.png), [xe bị hạ](references/visual_qa/p6_13_destroyed.png).

### Pack 14–16 — Marker, hiệu ứng phụ và nhận diện PvE

Sáu PNG nguồn đã adapt. Pack 14 dùng khung khóa mục tiêu, cảnh báo NPC, dấu địch cuối và marker minimap. Các dấu phụ trong hàng cuối đã cắt để dùng khi cần. Pack 15 phát flipbook tô theo màu Energy lúc nhặt và mảnh gỗ khi thùng bị phá. Pack 16 gắn logo vào menu, icon vào cấu hình dự án và key art vào splash. Key art giữ kích thước gốc 1672×941.

[Prompt Pack 14](../archive/asset_prompts/p6_14_tactical_markers_3x3.md) và [Pack 15–16](../archive/asset_prompts/p6_15_16_finish_pve_visuals.md) đã vào archive cùng PNG gốc.

### Pack 17 — Mặt trên xe tăng

Đã cắt 9 texture RGB 256×256 từ atlas Pack 17 và gắn lên mặt trên của thân, tháp và che xích theo vai trò. UV mặt trên theo hướng tiến của thân hoặc tháp, với mặt bên và cơ chế va chạm theo prefab hiện tại. Hiệu ứng nháy trắng khi trúng đạn trả về đúng texture từng mặt.

Ảnh cùng camera: [xe trước](references/visual_qa/p6_pack17_normal_before.png), [xe sau](references/visual_qa/p6_pack17_normal_after.png), [khiên trước](references/visual_qa/p6_pack17_shield_before.png), [khiên sau](references/visual_qa/p6_pack17_shield_after.png). [Prompt](../archive/asset_prompts/p6_17_tank_top_surfaces_3x3.md) và [atlas gốc](../archive/p6_atlases/) đã vào archive.

### Pack 18–21 — Hình khối xe, texture tinh chỉnh và chi tiết cơ khí

Pack 18 và 20 đã tách thành 18 ảnh tham chiếu, dùng để dựng thân hướng thẳng, cụm xích vát, tháp gọn, viền khiên mảnh và chân đế Energy tối. Pack 19 cấp 9 texture mặt trên riêng cho ba vai trò. Pack 21 cấp 9 decal cơ khí, hiện dùng móc kéo, viền chân nòng và tấm đệm xích để giữ hình khối dễ đọc. Collider, điểm xoay tháp, cách nhặt Energy và thời gian khiên giữ nguyên.

[Trước khi tinh chỉnh](references/visual_qa/p6_pack17_normal_after.png) · [Sau khi tinh chỉnh](references/visual_qa/p6_pack1821_normal_after.png) · [Khiên và đế Energy](references/visual_qa/p6_pack1821_shield_after.png). [Prompt Pack 18–20](../archive/asset_prompts/p6_18_20_tank_visual_refinement_3x3.md), [Pack 21](../archive/asset_prompts/p6_21_tank_mechanical_details_3x3.md) và các atlas nguồn đã vào archive.

### P8 — Preview tám concept Arena

Tám PNG nguồn gần 16:9 đã chuyển thành [preview RGB 1280×720](../assets/maps/previews/) bằng cách thu theo tỷ lệ và thêm nền trắng nếu cần, giữ trọn biên map. Màn Start có bộ chọn map dùng các ảnh preview. Mỗi lựa chọn chạy một Arena 3D với đường đi, va chạm và cơ chế dựng trong Godot. Xem [ảnh từ các Arena chơi được](VISUAL_QA.md#p8--eight-selectable-3d-arenas).

[Prompt P8 đã dùng](../archive/asset_prompts/p8_roguelite_map_overviews.md) · [Ảnh concept gốc](references/map_concepts/) · [Backlog P8–P14](../task/P8_P14_ROGUELITE_EXPANSION.md).

Ảnh nguồn được giữ trong thư mục concept đang dùng làm cơ sở dựng map. Đợt asset môi trường tiếp theo dùng bố cục chơi được và góc camera 80° để chốt vật liệu, silhouette và kích thước từng module.

| Arena | Nhóm asset còn thiếu | Vị trí adapt |
| --- | --- | --- |
| Green Frontier | Vân đá phủ rêu, biến thể cụm thông, mái chòi dẫn vào sân | Mỏm đá giữa sân, nhánh vòng phía tây, lối vào sân phía đông bắc |
| Desert Outpost | Vật liệu sa thạch phân lớp, tường tiền đồn, nắp mìn riêng | Cụm sa thạch 3D, sân đông bắc, rìa vùng bão cát |
| Frozen Valley | Vật liệu bờ tuyết chuyển tiếp, mặt gãy của vách băng, mái trạm phủ tuyết | Viền hồ trượt, mỏm băng 3D, đường vòng an toàn |
| Industrial Zone | Vật liệu băng tải, ốp vỏ máy, mô-đun ống công nghiệp và đề-can an toàn | Hai mép băng tải, cụm máy 3D trung tâm, sàn quanh thùng nổ |
| Volcanic Wasteland | Vật liệu bazan phân lớp, bờ nứt có dung nham, biến thể ốp cầu | Cụm bazan 3D, bờ dòng dung nham và cầu thép |
| Abandoned City | Vật liệu bê tông nứt, chi tiết cốt thép, đống đổ nát và đề-can đường phố | Bốn biến thể mặt tiền 3D, điểm phá tường, vòng xoay và lối sang đường |
| Toxic Swamp | Vân gỗ cũ, chuyển tiếp bờ bùn, biến thể lau sậy và rễ cây | Lối ván xuyên đầm, bờ có lau và đường đất phía ngoài |
| Iron Fortress | Vật liệu giáp phân lớp, chi tiết trụ công sự, bệ tháp pháo và đèn thành | Cổng thép phá được, hai ụ pháo, biên sân phía bắc |

Ưu tiên vật liệu lát lặp cho sàn và mép chuyển tiếp, cùng bề mặt riêng cho props 3D có sẵn. Đối chiếu từng mẫu ở camera trong trận để giữ màu nhận diện hazard và tránh nhầm chi tiết trang trí với vật cản.

- [x] **72 texture bề mặt P8 (`tex_p8_*.png`, 256×256 RGB):** Đã sinh 8 atlas 3×3 (`p8_*_surfaces_3x3.png`), chuẩn hóa qua `tools/adapt_assets.py`, nạp sạch trong Godot và gắn vào cả 8 Arena (`Arena.gd`, `BiomeDressing.gd`, `BiomeSurface.gdshader`, `ExplosiveDrum.tscn`, `FortressGate.tscn`), đồng thời nâng cấp vật liệu triplanar/relief cho tank (`BaseTank.tscn`, `BaseTank.gd`), cây/bụi (`Tree.tscn`, `Bush.tscn`, `DenseBush.tscn`), thùng gỗ (`WoodenCrate.tscn`) và các cụm landmark ngoại vi.
- [x] Lưu trữ 8 atlas nguồn tại `archive/p8_atlases/` và prompt đã dùng tại [p8_terrain_surfaces_3x3.md](../archive/asset_prompts/p8_terrain_surfaces_3x3.md).

### P10 — HUB, Garage, Shop, Chassis, Vũ khí và Kỹ năng

- [x] **Bộ UI điều hướng, UI Chrome, Shop & Ability HUD (36 PNG RGBA trong `assets/ui/`):** `ui_p10_hub_navigation_*.png` (9× 64×64), `ui_p10_garage_ui_components_*.png` (9× nine-slice chrome), `ui_p10_shop_equipment_icons_*.png` (9× 64×64), `ui_p10_ability_hud_icons_*.png` (9× 64×64).
- [x] **Card icons & tham chiếu 3D Chassis / Vũ khí:** 18 ảnh tham chiếu 512×512 (`docs/references/p10_chassis/` và `docs/references/p10_weapons/`) cùng 11 card icons RGBA 128×128 (`ui_p10_chassis_*.png` và `ui_p10_weapon_*.png`).
- [x] **VFX Flipbooks & Nền HUB:** `assets/vfx/vfx_shield_pulse_3x3.png`, `vfx_turbo_boost_3x3.png`, `vfx_field_repair_3x3.png` (384×384 RGBA, 3×3 128×128 giữ tâm), và `assets/ui/ui_p10_hub_hangar_background.png` (1920×1080 RGB).
- [x] Lưu trữ toàn bộ 10 PNG nguồn tại `archive/p10_atlases/` và prompt đã dùng tại [p10_hub_garage_combat_3x3.md](../archive/asset_prompts/p10_hub_garage_combat_3x3.md).

### Tank và phụ kiện 3D · Premium Stylized Toy-like

Mẫu chuẩn là [Vanguard trong Garage](references/tank_shape/premium_toy_vanguard_reference.png). Thân, tháp và cụm xích dùng tỷ lệ to, thấp, gọn. Giữ mặt giáp rộng với mép vát mượt, bánh dẫn chìm, vòng xích liền có ít gân và đầu nòng có lòng lõm. Dùng một vòng màu ở cụm nòng và một tấm nhấn nhỏ trên thân. Dấu hiệu vai trò đặt trên nắp tháp để đọc được từ camera trong trận.

- **Vật liệu** · Giáp satin màu đội, xích graphite nhám hơn, vành bánh xám thép. Dùng màu nhấn có tiết chế. Ưu tiên hình khối và cạnh bắt sáng, giữ bề mặt lớn sạch và tránh phủ vân xước giả. Chừa emissive cho tín hiệu gameplay cần nhận ra như Energy và VFX chủ động.
- **Mô-đun** · Mesh thân thuộc node xoay chassis. Mesh tháp và vũ khí thuộc node xoay turret và hướng trước theo −Z. Dùng lại collider và marker muzzle của vũ khí. Phân biệt Scout thấp gọn, Vanguard cân đối, Bulwark vai rộng, patrol đỏ và fortress cam. Mỗi loại vũ khí giữ silhouette riêng.
- **Chi phí dựng hình** · Tận dụng mesh và vật liệu dùng chung. Gộp các bánh, xích và điểm nhấn cùng vật liệu. Chỉ tách vật liệu giáp theo tank để phản hồi trúng đạn độc lập. Preview dùng cùng mesh với trận, nền trong suốt và bóng tiếp xúc mềm.
- **Quy trình tạo atlas** · Prompt tham chiếu chassis nên có top, side và góc ¾ đồng trục, với vị trí vòng xoay nhất quán. Prompt vũ khí giữ góc và tỷ lệ lắp chung. Dùng pastel satin, mép vát lớn, hốc gọn và ít chi tiết. Adapter cắt ảnh vào thư mục tham chiếu. Icon nội dung render từ mesh thật trong Godot bằng `godot --path . --script res://tools/render_tank_catalog.gd`. Đặt `TANK_CARD_OUTPUT` tới thư mục có sẵn để xem thử trước khi thay card trong game.
