# Tank Chaos — Base Asset Sheet & Asset Pipeline Spec

> **Reference Sheets:**
> - [Base Asset Sheet (12 Low-Poly Assets)](references/base_assetsheet_lowpoly.png)
> - [Arena Sample Scene Key Art](references/scene_arena_keyart.png)
> - [Gameplay Flow Preview (8 Scenes)](references/scene_gameplay_flow_8panel.png)
> - [Visual Evolution (6 Stages)](references/scene_visual_evolution_6panel.png)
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

### C. Combat & VFX (4 Assets)
| Ưu tiên | ID | Tên | Chuẩn kỹ thuật | Trạng thái |
| :---: | :--- | :--- | :--- | :---: |
| **P0** | `vfx_projectile` | Projectile | 3D Primitive Mesh + material phát sáng | [ ] |
| **P0** | `vfx_muzzle_flash` | Muzzle Flash | `GPUParticles3D` / `assets/vfx/vfx_muzzle_flash.png` | [x] |
| **P0** | `vfx_explosion` | Explosion | `GPUParticles3D` / `assets/vfx/vfx_explosion.png` | [x] |
| **P0** | `vfx_debris` | Debris | Modular 3D debris + `vfx_hit_spark.png`, `vfx_smoke_puff.png` | [x] |

### D. UI & HUD (P0 MVP)
| Ưu tiên | ID | Mô tả | Trạng thái |
| :---: | :--- | :--- | :---: |
| **P0** | `ui_hud_pack` | Thanh HP Player, bộ đếm NPC còn lại (`5/5`), crosshair | [ ] |
| **P0** | `ui_result_pack` | Banner `Victory`, `Defeat`, nút `Restart`, menu `Pause` | [ ] |
