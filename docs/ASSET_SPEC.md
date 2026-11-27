# Tank Chaos — Base Asset Sheet & Asset Pipeline Spec

> [Base Asset Sheet (12 Low-Poly Assets)](references/base_assetsheet_lowpoly.png)
>
> Dùng [Arena.tscn](../scenes/Arena.tscn) làm chuẩn cho bố cục và gameplay, và xem [ảnh QA](references/visual_qa/) để đối chiếu kết quả trong Godot. Ba ảnh concept khung cảnh đã được lưu trong [archive](../archive/scene_references/) để tra cứu lịch sử. Checklist bên dưới áp dụng cho các asset riêng lẻ.
>
> **Workflow:** Agent viết prompt ở `docs/asset_prompts/` → Tạo batch asset vào `inbox/` → Chạy `tools/adapt_assets.py` chuẩn hóa vào `assets/` → Chuyển cả **file raw** (`inbox/`) và **file prompt đã dùng** (`docs/asset_prompts/`) vào `archive/` cho gọn.
> **Chiến lược Visual:** Full Low-poly 3D Mesh + 3D Physics + Optional PNG Texture (không dùng Sprite3D làm visual chính).

---

## 1. Quy Trình Xử Lý Asset (Inbox → Assets → Archive)

1. **`docs/asset_prompts/`**: Lưu prompt đang chờ tạo cho đợt batch hiện tại.
2. **`inbox/`**: Nhận file raw / batch grid pack mới do agent tạo asset sinh ra.
3. **`assets/`**: Lưu asset đã chuẩn hóa (`textures/`, `ui/`, `vfx/`), đặt tên `snake_case` để Godot 4 nạp trực tiếp.
4. **`archive/`**: Sau khi adapt xong, chuyển cả file raw từ `inbox/` sang `archive/` và chuyển file prompt đã dùng từ `docs/asset_prompts/` sang `archive/asset_prompts/` để repo luôn gọn.

---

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

Pack 02 vẫn chờ ảnh prop đúng dạng. File được giao dưới tên pack 02 là ảnh toàn map, được giữ nguyên trong `inbox/`. [Bộ prompt 3×3](asset_prompts/01_p6_atlas_3x3.md) vẫn dùng để yêu cầu ảnh thay thế.
