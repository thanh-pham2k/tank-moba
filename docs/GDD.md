# Tank Chaos — Game Design Document (V0.1 / MVP)

> **TL;DR:** Game bắn xe tăng phong cách arcade (lấy cảm hứng từ Bang Bang Online) trên **Godot 4**, theo hướng **Full Low-poly 3D + Top-down Orthographic Camera 90° + Single-player PvE**, ưu tiên hoàn thiện gameplay trước khi nâng cấp texture/VFX và mở rộng sang Team Battle / Multiplayer MOBA.

---

## 1. Tổng quan & Phạm vi MVP (V0.1)

| Thành phần | Quyết định đã chốt |
| --- | --- |
| **Game** | Tank Chaos |
| **Inspiration** | Bang Bang Online |
| **Engine** | Godot 4 |
| **Genre** | Arcade Tank Shooter |
| **Visual** | Toy-like Low-poly 3D (không dùng Sprite3D làm visual chính) |
| **Camera** | Orthographic 90° (Smooth Follow, Dead Zone 40%, Map Clamp, Fixed Zoom; tương lai có thể nghiêng 60°–90° và xoay 360°) |
| **World** | Tọa độ XYZ, gameplay trên mặt phẳng XZ, Grid `1×1` |
| **Game Mode** | Single-player PvE |
| **Player** | 1 Blue Tank |
| **Enemy** | 5 Red NPC Tanks |
| **Map** | 1 đấu trường nhỏ |
| **Controls** | `WASD` (di chuyển thân xe), `Mouse` (ngắm nòng súng), `Left Click` (bắn) |
| **Environment** | Tường có thể phá hủy & vật cản |
| **Victory** | Tiêu diệt toàn bộ 5 NPC |
| **Defeat** | Player hết HP |
| **Game Loop** | Victory / Defeat / Restart |
| **Architecture** | Composition + Polymorphism + Data-driven (Godot `Resource`) |

### Ngoài phạm vi V0.1
Multiplayer, MOBA, Headquarters, Defense Towers, Bosses, Special Abilities / Skill System, Shop, Inventory, nhiều map, Directional PNG Atlas (hướng cũ đã bỏ) và complex animation.

---

## 2. Core Gameplay & Game Flow

```mermaid
flowchart TD
    Start([Start]) --> Move[Di chuyển - WASD]
    Move --> AimShoot[Ngắm & Bắn - Mouse / Left Click]
    AimShoot --> Dodge[Né đạn & Tận dụng địa hình / Phá tường]
    Dodge --> Check{Còn giao tranh?}
    Check -->|Còn NPC & Player > 0 HP| Move
    Check -->|Hết NPC| Victory([Victory])
    Check -->|Hết HP| Defeat([Defeat])
    Victory --> Restart([Restart])
    Defeat --> Restart
    Restart --> Start
```

### Gameplay Pillars
- Điều khiển thân xe (Chassis) và nòng súng (Turret) độc lập.
- Ngắm bắn, né đạn và tận dụng vật cản.
- Phá hủy tường để mở đường.
- Combat nhanh, phản hồi tốt, dễ chơi.
- NPC có thể di chuyển, truy đuổi và tấn công.

---

## 3. Quyết định kỹ thuật & Asset Strategy

### Quyết định kiến trúc quan trọng nhất
- **Hướng cũ (đã bỏ):** `PNG Directional Atlas + Sprite3D + 3D Physics`
- **Hướng mới (đã chốt):** `Full 3D Mesh + 3D Physics + Optional PNG Texture`
  - Giảm phụ thuộc vào phối cảnh asset.
  - Hỗ trợ camera linh hoạt (nghiêng 60°–90°, xoay 360° trong tương lai).
  - Dễ nâng cấp đồ họa bằng PNG Texture, Lighting, VFX mà không phải viết lại gameplay.
  - Không bắt buộc dùng Blender (có thể dùng Primitive Mesh như `BoxMesh`, `CylinderMesh`, `PlaneMesh`, Modular Mesh + `GridMap`, `GPUParticles3D`, `Tween`).
  - Chuẩn hóa scale, pivot, collision và UV Mapping.

### Base Asset Sheet — 12 Assets

```text
TANK (1)
├── Base Tank
│   ├── Chassis
│   ├── Tracks
│   ├── Turret
│   └── Barrel
└── Blue / Red Material Variants

ENVIRONMENT (7)
├── Grass Ground
├── Dirt Ground
├── Destructible Brick Wall
├── Indestructible Boundary Wall
├── Wooden Crate
├── Rock
└── Bush

COMBAT & VFX (4)
├── Projectile
├── Muzzle Flash
├── Explosion
└── Debris
```

---

## 4. Kiến trúc hệ thống

```text
BaseTank
├── PlayerController / NPCController
├── MovementComponent
├── HealthComponent
├── WeaponComponent
├── Collision
└── Visual
    ├── 3D Geometry (Chassis, Tracks, Turret, Barrel)
    ├── Material (Blue / Red)
    └── Optional PNG Texture
```

- **Composition:** Ghép các component để tạo Player và NPC.
- **Polymorphism:** Dùng chung `BaseTank`, tách biệt điều khiển qua `PlayerController` và `NPCController`.
- **Data-driven:** Quản lý HP, damage, speed, fire rate bằng Godot `Resource`.
- **Separate Gameplay & Visual:** Logic combat không phụ thuộc vào mesh/texture hiển thị.

---

## 5. Development Roadmap & Checklist

| Phase | Mục tiêu | Tương ứng |
| --- | --- | --- |
| **P0** | Graybox Prototype | Khởi tạo Godot 4 Project, Arena Map cơ bản |
| **P1** | Movement, Aiming, Shooting | Orthographic Camera, Player Movement, Turret Aiming, Projectile & Shooting |
| **P2** | NPC AI, Health, Damage | Collision & Damage, Health System, NPC AI |
| **P3** | Destructible Environment | Destructible Walls (Brick Wall, Wooden Crate, Debris) |
| **P4** | Victory, Defeat, Restart | HUD, Victory / Defeat / Restart |
| **P5** | Playable Low-poly MVP | Hoàn thiện V0.1 (5 NPC, 1 đấu trường nhỏ) |
| **P6** | PNG Texture, Lighting, VFX Polish | Tương ứng V0.2 (Recoil, particles, âm thanh, hit feedback, cải thiện AI) |
| **P7** | Multiple Tanks, Skills, Team Battle | Tương ứng V0.4 (Đồng đội NPC, nhiều loại tank, căn cứ, kỹ năng) |
| **P8** | Multiplayer MOBA | Tương ứng V1.0 (PvP, networking, team strategy, trụ và căn cứ) |

### V0.1 Implementation Checklist (0/12)
- [ ] Khởi tạo Godot 4 Project
- [ ] Orthographic Camera (90°, Smooth Follow, Dead Zone 40%, Map Clamp, Fixed Zoom)
- [ ] Player Movement (WASD)
- [ ] Turret Aiming (Mouse)
- [ ] Projectile & Shooting (Left Click)
- [ ] Collision & Damage
- [ ] Health System
- [ ] NPC AI (5 Red NPC Tanks)
- [ ] Destructible Walls
- [ ] Arena Map (Grid 1×1)
- [ ] HUD
- [ ] Victory / Defeat / Restart

---

## 6. Ghi chú & Điểm cần làm rõ khi implement
1. **Spawn & Start:** Vị trí spawn cố định hay random, có countdown trước khi vào giao tranh không?
2. **Tương tác môi trường:**
   - `Bush`: chỉ là vật trang trí hay có cơ chế ẩn thân (stealth)?
   - `Destructible Brick Wall` vs `Wooden Crate`: khác nhau về HP hay có drop item không (ngoài phạm vi V0.1)?
   - Đạn NPC có gây sát thương lên NPC khác (friendly fire) không?
3. **AI Navigation:** Khi gặp tường phá hủy chắn đường, NPC sẽ tìm đường vòng (`NavigationAgent3D`) hay bắn phá tường để mở đường?
4. **Pause State:** Cần thêm menu Pause (`ESC`) ngoài luồng Victory / Defeat / Restart.

---

**Trạng thái:** Đã chốt concept, phạm vi MVP, kiến trúc, camera và danh sách 12 base assets. Chưa kiểm chứng bằng prototype thực tế trong Godot 4.
**Bước tiếp theo:** Implement **P0 — Graybox Prototype** trong Godot 4.
