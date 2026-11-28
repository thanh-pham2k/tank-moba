# Tank Chaos — Game Design Document (V0.1 / MVP)

> **TL;DR:** Game bắn xe tăng phong cách arcade (lấy cảm hứng từ Bang Bang Online) trên **Godot 4**, theo hướng **Full Low-poly 3D + Orthographic Camera 80° + Single-player PvE**, ưu tiên hoàn thiện gameplay trước khi nâng cấp texture/VFX và mở rộng sang Team Battle / Multiplayer MOBA.

---

## 1. Tổng quan & Phạm vi MVP (V0.1)

| Thành phần | Quyết định đã chốt |
| --- | --- |
| **Game** | Tank Chaos |
| **Inspiration** | Bang Bang Online |
| **Engine** | Godot 4 |
| **Genre** | Arcade Tank Shooter |
| **Visual** | Toy-like Low-poly 3D (không dùng Sprite3D làm visual chính) |
| **Camera** | Orthographic 80° mặc định (70°–90°), vùng chết 12%, giới hạn góc nhìn theo biên bản đồ và zoom bằng chuột |
| **World** | Tọa độ XYZ, gameplay trên mặt phẳng XZ, Grid `1×1` |
| **Game Mode** | Single-player PvE |
| **Player** | 1 Blue Tank |
| **Enemy** | 5 Red NPC Tanks |
| **Map** | Đấu trường 80×80 bất đối xứng, lưới 1×1 |
| **Controls** | `WASD` (di chuyển thân xe), `Mouse` (ngắm nòng súng), `Left Click` (bắn) |
| **Environment** | Tường có thể phá hủy & vật cản |
| **Victory** | Tiêu diệt toàn bộ 5 NPC |
| **Defeat** | Player hết HP |
| **Game Loop** | Ready → Playing ↔ Paused → Victory / Defeat → Restart |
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
| **P5.1–P5.6** | Playable Low-poly MVP | 80×80, 8 loại Energy, progression, loot, AStarGrid2D, HUD |
| **P5.7** | Camera và độ rõ của xe tăng | 80°, zoom mặc định 13, mesh thân/xích/tháp pháo/nòng và giữ collision |
| **P5.8** | Khám phá và chiến thuật | Tuyến xuất phát, rừng, vùng đá, kho tiếp tế, bãi giao tranh và cứ điểm |
| **P5.9** | Energy và loot | Energy có màu, hình khối và ký hiệu riêng, nâng cấp giới hạn, loot theo seed |
| **P5.10** | NPC và cảm giác chiến đấu | Tuần tra theo khu, ngắm trước khi bắn, đạn phân biệt theo đội, âm thanh và hiệu ứng primitive |
| **P5.11** | HUD, minimap và trạng thái trận | Chỉ số có màu, bán kính hiển thị, định vị địch cuối, Ready/Pause/Victory/Defeat/Restart |
| **P5.12** | Cân bằng và QA | Kiểm thử tự động và trận mô phỏng đã chạy. Cần playtest người chơi để xác nhận độ khó, nhịp và thời lượng |
| **P6** | Production Asset, Texture & VFX Integration | Tích hợp asset theo Asset Spec sau khi xác nhận gameplay |
| **P7** | Visual Polish, Optimization & Release | Tối ưu và hoàn thiện bản PvE |

Các ý tưởng nhiều loại xe, Team Battle và Multiplayer MOBA thuộc phạm vi sau bản PvE. P8 hiện đã có tám Arena chọn được trong game. Xem [trạng thái P8–P14](../task/P8_P14_ROGUELITE_EXPANSION.md) và [ảnh từ Godot](VISUAL_QA.md#p8--eight-selectable-3d-arenas).

### V0.1 Implementation Checklist

- [x] Khởi tạo Godot 4 Project (`project.godot`, `scenes/Main.tscn`)
- [x] Orthographic Camera (`80°`, Smooth Follow, Dead Zone `12%`, Map Clamp, Wheel Zoom)
- [x] Player Movement (`WASD` / Arrow keys via `MovementComponent`)
- [x] Turret Aiming (`Mouse` raycast on XZ plane, independent from Chassis)
- [x] Projectile & Shooting (`Left Click` / `Space`, cooldown, ray-swept `Projectile`)
- [x] Collision & Damage (`EnvironmentSolid`, `PlayerTank`, `EnemyTank`, no friendly fire)
- [x] Health System (`HealthComponent` + 3D `HealthBar` + HUD bar)
- [x] NPC AI (`5 Red NPC Tanks` with `NPCController` obstacle avoidance & brick-breaking)
- [x] Destructible Walls (`BrickWall`, `WoodenCrate` via `DestructibleObstacle`)
- [x] Arena Map (`80×80` Grid `1×1`, các khu với đường cong, nhánh vòng và đường tắt phá được)
- [x] HUD (`HP`, `Enemies: 5/5`, `Pause`, `Victory`, `Defeat`)
- [x] Victory / Defeat / Restart (`Main.gd` match state & full arena reset)

---

## 6. Gameplay QA và điều kiện chuyển P6

Xe tăng xuất phát ở phía tây nam, với Rapid Fire ở phía bắc và Movement Speed ở phía đông. Nhánh đường rừng phía tây dẫn tới Bullet Speed và Movement Speed. Đường vòng phía đông qua vùng đá có Repair, cho phép áp sát cứ điểm hoặc vòng về kho tiếp tế. Kho phía nam có thùng gỗ và đường tắt qua tường gạch. Hai cấp Multi-Shot nằm ở bãi giao tranh và cứ điểm đông bắc.

Cụm địa hình có 3–8 vật thể và được tạo theo `map_seed`. Bụi thấp cho xe và đạn đi qua. Bụi rậm che xe khỏi NPC ở khoảng cách trên 4 đơn vị. Khai hỏa làm lộ vị trí trong 1,3 giây. Đá và thân cây chặn xe và đạn. Tán lá mờ khi xe đến sát để giữ rõ xe và hướng nòng súng. Camera có thể nhìn thêm 2,25 đơn vị ngoài tường biên để giữ xe trong khung khi chạy sát tường.

Kết quả kiểm thử, thông số cân bằng và ảnh gameplay nằm trong [báo cáo P5.7–P5.12](VISUAL_QA.md). P6 chờ playtest người chơi xác nhận độ khó, nhịp độ và thời lượng trận mục tiêu 5–10 phút.
