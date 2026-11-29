---
name: batch-asset-pipeline
description: >-
  Batch asset generation and adaptation pipeline (inbox -> adapt_assets -> assets -> archive)
  adapted from edo-garden-defense for Tank Chaos textures, UI packs, and VFX sheets.
---

# Tank Chaos — Batch Asset Creation & Adaptation Pipeline

Quy trình tạo và chuẩn hóa asset theo batch (`inbox/ → assets/ → archive/`), kế thừa từ `edo-garden-defense` và tinh chỉnh cho **Tank Chaos (Full Low-poly 3D + Optional PNG Texture + UI + VFX)**.

---

## 1. Luồng xử lý 3 bước (Inbox → Assets → Archive)

`docs/asset_prompts/` dành cho prompt tạo ảnh. Prompt sound effect đặt trong `docs/sfx_prompts/` và lưu vào `archive/sfx_prompts/` sau khi batch âm thanh được adapt.

1. **Tạo batch vào `inbox/`:**
   - Viết prompt theo từng pack trong `docs/asset_prompts/<nn>_<pack_name>.md`.
   - Sinh ảnh pack (nhiều sub-assets xếp theo lưới đều nhau) vào `inbox/<pack_name>.png`.
2. **Chuẩn hóa sang `assets/`:**
   - Chạy script chuẩn hóa (`python3 tools/adapt_assets.py`) để:
     - Tách nền trắng `#FFFFFF` thành PNG nền trong suốt (`RGBA`), không dính viền trắng/caro.
     - Cắt lưới (`rows × cols`) theo thung lũng mật độ pixel (valley detection) hoặc grid đều.
     - Căn tâm đồng nhất (center-center cho texture/VFX/icon; bottom-center cho props/UI đứng) và resize về kích thước chuẩn.
     - Đặt tên file `snake_case` và xuất vào `assets/textures/`, `assets/ui/`, `assets/vfx/`.
3. **Lưu trữ cả Prompt & Raw Asset về `archive/`:**
   - Sau khi adapt xong, di chuyển **cả file raw asset** từ `inbox/` sang `archive/` **và file prompt đã dùng** từ `docs/asset_prompts/` sang `archive/asset_prompts/` để giữ `docs/` và `inbox/` luôn gọn, đồng thời tránh Godot import trùng.

---

### Điều kiện lưu trữ sau khi adapt

- Chỉ chuyển ảnh nguồn khỏi `inbox/` sau khi pipeline đã ghi đủ file đầu ra. Atlas P6 chuyển vào `archive/p6_atlases/`. Ảnh chưa nhận diện hoặc xử lý lỗi giữ ở `inbox/`.
- Prompt nhiều ảnh chuyển sang `archive/asset_prompts/` khi tất cả ảnh nguồn đã adapt thành công, kể cả khi được giao qua nhiều lượt. Prompt còn thiếu ảnh hoặc chưa có cấu hình giữ ở `docs/asset_prompts/`.
- Khi thêm bộ mới vào `tools/adapt_assets.py`, đăng ký nhóm tên file nguồn tương ứng trong `PROMPT_SOURCES`. Cập nhật liên kết Markdown khi chuyển prompt có đường dẫn tương đối. Phiên bản archive trùng tên được giữ riêng.

## 2. Quy chuẩn viết Prompt theo Batch (`docs/asset_prompts/`)

Mỗi prompt tạo **1 ảnh đứng riêng** (standalone text-to-image) chứa nhiều subimages theo lưới cố định:

- **Bố cục lưới:** Ghi rõ `Grid: C columns × R rows` (ví dụ `2×2`, `3×2`, `4×3`), các ô vuông bằng nhau, đọc từ trái sang phải, trên xuống dưới, khoảng trắng an toàn (ít nhất `15–16%` lề mỗi ô), không chạm hoặc chồng lấn giữa các ô.
- **Nền sạch:** `Pure flat solid white background (#FFFFFF)`, không đổ bóng lên nền, **không đường kẻ lưới**, **không viền khung**, **không chữ / số / watermark**.
- **Phong cách mỹ thuật (Tank Chaos):** Toy-like Low-poly / Stylized Arcade, màu sắc tươi rõ (Blue Tank vs Red NPC), tương phản tốt trên nền cỏ/đất khi nhìn từ Top-down Orthographic 90°.
- **Tài liệu hóa từng ô:** Liệt kê rõ `Cell 1 (row 1, col 1 -> <output_filename>.png): ...` để script adapt cắt và đặt tên tự động.

Với bộ tham chiếu chassis và vũ khí, dùng chuẩn [Premium Stylized Toy-like](../../../docs/ASSET_SPEC.md#tank-và-phụ-kiện-3d--premium-stylized-toy-like). Giữ mặt satin sạch, silhouette rõ, mép vát lớn và các hướng lắp ghép nhất quán. Adapter giữ crop làm ảnh tham chiếu. Render lại card bằng `godot --path . --script res://tools/render_tank_catalog.gd` từ mesh thật sau khi cập nhật model.

---

## 3. Quy chuẩn kích thước cho Tank Chaos

| Nhóm Asset | Thư mục đích | Kích thước chuẩn | Ghi chú |
| --- | --- | --- | --- |
| **Ground & Surface Textures** (`grass`, `dirt`, `brick_wall`, `crate`) | `assets/textures/` | `256×256` hoặc `512×512` px | Seamless tileable (1:1), không nền trắng |
| **Tank Material / Camo Textures** (`blue`, `red`) | `assets/textures/` | `256×256` px | Dùng làm optional texture cho `BaseTank` |
| **VFX Flipbook Sheets** (`muzzle_flash`, `explosion`, `debris`) | `assets/vfx/` | Grid `4×3` (12f) hoặc `4×4` (16f), ô `128×128` px | Transparent PNG, căn **center-center** |
| **UI & HUD Packs** (`buttons`, `panels`, `icons`, `banners`) | `assets/ui/` | Icon `64×64` px, Button/Banner giữ tỉ lệ | Transparent PNG, giữ nguyên chi tiết bên trong (`preserve interior`) |

---

## 4. Kiểm tra sau khi Adapt
- Mở hoặc chạy `godot --headless --path . --import` để xác nhận toàn bộ PNG trong `assets/` import sạch không lỗi.
- Kiểm tra trực quan alpha channel: không có lỗ thủng trắng bên trong UI/vật thể sáng màu, không có pixel rìa bị cắt mất.
- Cập nhật trạng thái checklist `[x]` trong `docs/ASSET_SPEC.md`.
