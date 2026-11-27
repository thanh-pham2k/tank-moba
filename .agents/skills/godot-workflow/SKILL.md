---
name: godot-workflow
description: >-
  Standard Godot 4 development, headless testing, Visual QA, and Web export workflow
  adapted from edo-garden-defense for Tank Chaos (Full Low-poly 3D + Top-down 90°).
---

# Tank Chaos — Godot 4 Workflow & QA Standard

Bộ chuẩn phát triển, kiểm thử và đóng gói Godot 4 cho **Tank Chaos**, kế thừa từ quy trình của `edo-garden-defense`.

---

## 1. Nguyên tắc kiến trúc (Tank Chaos)
- **Full 3D:** Dùng 3D Mesh (`BoxMesh`, `CylinderMesh`, `PlaneMesh`, Modular Mesh + `GridMap`) + 3D Physics + Optional PNG Texture. Không dùng `Sprite3D` làm visual chính.
- **Camera:** Orthographic 90° (Top-down), Smooth Follow, Dead Zone 40%, Map Clamp, Fixed Zoom. Tọa độ gameplay trên mặt phẳng `XZ` (Grid `1×1`).
- **Composition + Data-driven:**
  - `BaseTank` tách biệt controller (`PlayerController` / `NPCController`), `MovementComponent`, `HealthComponent`, `WeaponComponent`, `Collision`, và `Visual`.
  - Thông số tank, vũ khí, màn chơi quản lý bằng Godot `Resource` (`.tres` / `.gd`).
- **Separate Gameplay & Visual:** Không gắn chặt logic combat vào mesh hay texture cụ thể.

---

## 2. Cấu trúc thư mục chuẩn
```text
tank-moba/
├── project.godot
├── assets/               # Asset đã chuẩn hóa cho Godot nạp trực tiếp
│   ├── textures/         # PNG texture cho Ground, Wall, Crate, Tank
│   ├── ui/               # HUD, buttons, banners
│   └── vfx/              # Muzzle flash, explosion, debris textures/sheets
├── scenes/               # .tscn (tanks, arena, projectiles, ui)
├── scripts/              # .gd (components, controllers, resources, systems)
├── tests/                # Headless GDScript test suite (test_*.gd)
├── tools/                # Python/Shell scripts (adapt_assets.py, build_web.sh)
├── docs/                 # GDD.md, ASSET_SPEC.md, VISUAL_QA.md, asset_prompts/ (chờ tạo)
├── inbox/                # (.gdignore) Raw batch assets mới tạo
└── archive/              # (.gdignore) Raw assets & asset_prompts/ đã adapt xong
```

> **Lưu ý:** Luôn đặt file `.gdignore` rỗng trong `docs/`, `inbox/`, `archive/`, và `build/` để Godot không import nhầm tài nguyên ngoài luồng.

---

## 3. Quy trình kiểm thử Headless (Bắt buộc sau mỗi thay đổi logic)

Chạy import và bộ test gameplay bằng Godot 4 từ thư mục gốc dự án:

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/test_gameplay.gd
```

### Tiêu chuẩn test suite (`tests/test_gameplay.gd`)
- Kiểm tra movement & turret aiming độc lập.
- Kiểm tra projectile collision, damage, và phá hủy tường (không xuyên mục tiêu ở frame dài).
- Kiểm tra điều kiện Victory (tiêu diệt đủ 5 NPC), Defeat (Player hết HP), và Restart sạch state.
- Kiểm tra mọi đường dẫn tài nguyên khai báo trong scene/script đều tồn tại.

---

## 4. Quy trình Visual QA (`docs/VISUAL_QA.md`)
- Chụp ảnh đối chiếu **before / after** ở độ phân giải chuẩn (`1280×720`) và kiểm tra các tỉ lệ khung hình khác (`1920×540`, `900×900` nếu hỗ trợ responsive HUD).
- Đo hiệu năng ở 60 FPS (kiểm tra FPS trung bình, `p95` frame time, số draw calls).
- Xác nhận VFX (explosion, muzzle flash, debris) không che khuất tank hoặc thanh máu.
- Lưu ảnh bằng chứng vào `docs/references/visual_qa/`.

---

## 5. Đóng gói & Build Web
- Tham chiếu pipeline build Web đơn luồng (`tools/build_web.sh`) xuất ra `build/web`.
- Kiểm tra chạy thử cục bộ qua HTTP server trước khi deploy:
  ```sh
  python3 -m http.server 8000 --directory build/web
  ```
