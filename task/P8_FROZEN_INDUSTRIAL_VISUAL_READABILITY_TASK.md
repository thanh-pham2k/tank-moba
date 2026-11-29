# P8 · Cải thiện độ rõ của Frozen Valley và Industrial Zone

**Trạng thái** · Chưa triển khai

**Mục tiêu** · Làm rõ bề mặt di chuyển, vật chắn và cơ chế địa hình ở góc camera trong trận. Tận dụng texture P8 đã tích hợp. Phạm vi gồm hai map.

## Frozen Valley

**Hiện trạng** · Khoảng 85–92% pixel trong hai vùng lấy mẫu của ảnh người chơi gần như trắng hoàn toàn. Tuyết bột, đường tuyết nén và mép băng mất ranh giới. Đá sáng dễ lẫn vào nền.

- Hạ độ sáng của vật liệu tuyết riêng Frozen Valley. Dùng xanh xám nhạt cho tuyết bột và tạo chênh lệch sắc độ đủ rõ cho đường tuyết nén.
- Dùng xanh lam rõ hơn cho băng trượt và làm rõ đường chuyển tiếp giữa tuyết và băng.
- Cho đá và mỏm băng có mặt bên tối hơn, đủ tương phản để nhận ra vật chắn trong lúc di chuyển.

## Industrial Zone

**Hiện trạng** · Mũi tên băng tải dễ đọc. Bê tông, làn bảo trì và các cụm cover có sắc độ gần nhau. Nhiều cụm đá xanh xám lặp lại khiến khu vực trung tâm khó nhận ra là nhà máy.

- Tách sàn bê tông, làn bảo trì và cụm máy bằng ba sắc độ dễ phân biệt.
- Làm lại hình dáng các cụm cover lớn bằng vỏ máy, ống và khung thép, khớp với footprint va chạm hiện có.
- Giữ màu vàng cho mũi tên băng tải và dấu hiệu cảnh báo. Kiểm tra hướng băng tải vẫn đọc rõ khi quan sát từ cả hai đầu.

## Phạm vi triển khai

- Dùng các texture tuyết, băng, bê tông, vỏ máy, ống và vạch an toàn hiện có. Task này chỉ phối lại vật liệu và tinh chỉnh hình khối hiện có.
- Bắt đầu từ [Arena.gd](../scripts/Arena.gd), [BiomeSurface.gdshader](../scripts/Arena/BiomeSurface.gdshader) và [BiomeDressing.gd](../scripts/Arena/BiomeDressing.gd).
- Giữ bố cục, collider, thông số băng trượt, lực đẩy băng tải và thời gian cảnh báo thùng nổ.

## Tiêu chí nghiệm thu

- [ ] Trong ảnh Frozen Valley ở camera mặc định, phân biệt được tuyết bột, đường tuyết nén, băng trượt và vật chắn. Các vùng tuyết rộng vẫn giữ được chi tiết bề mặt.
- [ ] Trong ảnh Industrial Zone ở camera mặc định, phân biệt được ba loại bề mặt, nhận ra cụm cover là máy móc và đọc được hướng băng tải.
- [ ] Tank, đạn, Energy và cảnh báo nguy hiểm đọc rõ ở cả hai map. Kiểm tra trong trận thực tế ở cùng góc camera trước và sau khi chỉnh.
- [ ] Chạy Godot headless import, bộ test gameplay và smoke test cho băng trượt, băng tải, thùng nổ. Ghi kết quả và ảnh trước/sau vào tài liệu QA.

[Concept gốc](../docs/references/map_concepts/) · [QA hiện tại](../docs/VISUAL_QA.md#p8--eight-selectable-3d-arenas) · [Danh mục texture P8](../docs/ASSET_SPEC.md#p8--preview-tám-concept-arena)
