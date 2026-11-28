# Tank Chaos — Backlog mở rộng Top-down Tank Action Roguelite

**Trạng thái** · Lập kế hoạch cho bản sau MVP. Mục tiêu đề xuất là 8 map, 7 boss, 8 vũ khí, 8 chế độ, giữ 8 loại Energy và hướng tới 30+ nâng cấp. Số lượng là mục tiêu nội dung; chia theo lát cắt để đánh giá gameplay trước khi mở rộng.

## Mốc hiện tại và cách mở rộng

`Main.gd` đang tạo một `Arena.tscn` và quản lý Ready/Playing/Pause/Victory/Defeat. `MapGenerator.gd` tạo map theo lưới và seed. Tank dùng các component di chuyển, máu, vũ khí và nâng cấp Energy. Reuse Arena, AStarGrid2D, camera, HUD và collider để làm nền. Bản PvE hiện tại vẫn có [checklist riêng](PVE_RELEASE_CHECKLIST.md).

**Lát cắt đề xuất:** Chọn Green Frontier hoặc Desert Outpost → vào trận → nhặt Energy và chọn một nâng cấp → gặp Goliath → nhận thưởng hoặc quay về Garage → chơi lại. Tiếp tục với Frozen Valley nếu hai map đầu tạo ra các quyết định chiến đấu khác nhau. Ghép Goliath với Desert Outpost là quyết định đề xuất để có một boss sớm; quan hệ boss–map có thể đổi khi cân bằng.

## P8 · Hệ thống nhiều map và chọn map (P0)

- [x] **P8.1a — Nhận và adapt concept.** Đủ 8 PNG theo [bộ prompt toàn cảnh](../archive/asset_prompts/p8_roguelite_map_overviews.md). Preview đã gắn vào mục Map concepts ở màn Start.
- [ ] **P8.1b — Duyệt bố cục để graybox.** Đối chiếu độ rõ đường đi, chỗ nấp, nhánh vòng, nguy hiểm và vùng giao tranh. Dùng Arena hiện tại làm mốc.
- [ ] **P8.2 — Cấu hình map.** Đề xuất Resource cho ID, tên, scene hoặc layout, seed, spawn, vùng camera, terrain, điều kiện thắng và encounter. Tách cấu hình Green Frontier ra từ Arena hiện tại. Giữ phiên khởi chạy mặc định ổn định.
- [x] **P8.3 — Chọn map và vòng đời.** UI chọn map có ảnh preview, mô tả cơ chế, Start, Back và Restart đúng map. Khi chuyển map, tạo lại Arena, minimap, các node của trận và reset hiệu ứng đang hoạt động.
- [x] **P8.4 — Graybox hai map đầu.** Green Frontier và Desert Outpost. Dùng asset sẵn để kiểm tra bố cục, thử hazard với bản đơn giản trước. Tiêu chí đạt gồm chuyển map qua lại, tất cả spawn và phần thưởng đi tới được, NPC đi đường hợp lý, thắng/thua/restart vẫn chạy.
- [x] **P8.5 — Mở rộng sáu map còn lại.** Đã dựng trên lưới 1×1, chạy một trận tự động mỗi map, xác nhận thắng, Restart và cơ chế riêng. Duyệt độ khó bằng người chơi và duyệt art theo concept còn mở.

[Ảnh chụp và kết quả QA tám Arena](../docs/VISUAL_QA.md#p8--eight-selectable-3d-arenas).

| Map | Việc dựng và cơ chế cần xác nhận |
| --- | --- |
| Green Frontier | Tái dùng rừng và đồng cỏ hiện có. Bụi ẩn nấp tạo đường vòng có lợi, đường chính đủ rộng để né đạn. |
| Desert Outpost | Sa mạc và outpost. Bão cát cục bộ có cửa thoát, bẫy có cảnh báo và tuyến thay thế. |
| Frozen Valley | Băng trượt và tuyết bám tốt. Xe vào, đổi hướng và thoát băng được; NPC có tuyến ổn định. |
| Industrial Zone | Nhà máy và hành lang dịch vụ. Hướng băng chuyền rõ; thùng nổ có vùng báo và đường đi quanh. |
| Volcanic Wasteland | Dung nham và vùng đất nóng. Ranh giới vùng sát thương rõ; có cầu và tuyến vòng. |
| Abandoned City | Đại lộ, hẻm và quảng trường. Phá công trình mở lối, cập nhật AStar và minimap. |
| Toxic Swamp | Bùn làm chậm và hồ độc. Suy giảm tốc độ và mất HP có tín hiệu riêng; có đường nổi an toàn. |
| Iron Fortress | Cổng phòng thủ và tháp pháo. Cho phép áp sát qua cổng hoặc đường vòng; sân boss có đủ không gian né. |

## P9 · Boss framework, AI và giai đoạn đánh (P0)

- [ ] **P9.1 — Khung dùng chung.** Boss dùng Health/Weapon hiện có khi phù hợp. Encounter quản lý bắt đầu, cảnh báo, thực thi, hồi chiêu, chuyển pha và kết quả. Boss chết/hết trận phải xóa telegraph, hazard tạm và đơn vị triệu hồi.
- [ ] **P9.2 — Goliath làm lát cắt.** Giáp nặng, pháo lớn và điểm yếu phía sau. Đánh thử tín hiệu nguy hiểm và cơ hội vòng ra sau. Cần có đủ chỗ để né và phản công.
- [ ] **P9.3 — Sáu boss còn lại.** Thử từng mẫu từ graybox, ghi thời gian cảnh báo, thời gian né và phản ứng phòng thủ trước khi làm art riêng.

| Boss | Cơ chế cần dựng và kiểm tra |
| --- | --- |
| Goliath | Giáp nặng, pháo lớn, điểm yếu phía sau. |
| Artillery | Bắn phá từ xa, vùng rơi đạn báo trước. |
| Spider Tank | Di chuyển nhanh, tấn công đa hướng theo nhịp đọc được. |
| Frost Titan | Vùng đóng băng, hiệu ứng chậm và kết thúc trạng thái rõ. |
| Inferno | Luồng lửa và vùng cháy có ranh giới, có lối né. |
| Drone Core | Triệu hồi drone theo giới hạn đồng thời và dọn drone khi encounter kết thúc. |
| Iron Overlord | Boss cuối nhiều pha, có tín hiệu chuyển pha và ngắt đòn cũ. |

## P10 · Vũ khí, Arsenal và Garage (P0)

- [ ] **P10.1 — Cấu hình vũ khí và loadout.** Đề xuất Resource cho cadence, damage, projectile, VFX, hành vi trúng và tương tác Energy. Giữ Standard Cannon tương đương bản hiện tại; định nghĩa cách Rapid Fire, Multi-Shot và Piercing cộng dồn theo từng loại.
- [ ] **P10.2 — Lát cắt Arsenal.** Standard Cannon, Gatling Gun và Rocket Launcher để so nhịp bắn, sát thương đơn và vùng. Dựng bằng primitive; artwork có thể bổ sung sau khi silhouette và cơ chế đã chốt.
- [ ] **P10.3 — Hoàn thiện 8 vũ khí.** Standard Cannon cân bằng; Gatling Gun bắn nhanh sát thương nhỏ; Rocket Launcher sát thương vùng; Railgun xuyên nhiều đích; Tesla Cannon lan điện; Cryo Cannon làm chậm/đóng băng; Flamethrower sát thương gần theo thời gian; Plasma Cannon đạn năng lượng sát thương cao.
- [ ] **P10.4 — Garage.** Hiện vũ khí đã mở khóa, cách bắn, vai trò và lựa chọn loadout. Có preset mặc định và nghiên cứu vùng bắn thử nếu cần. Kiểm tra chọn trang bị, dùng đúng vũ khí sau Restart và tổng hợp đúng kết quả.

## P11 · Campaign, vòng lặp roguelite và mở khóa (P1)

- [ ] **P11.1 — Campaign thử.** Hai map và một boss, lựa chọn nâng cấp sau mốc phù hợp, kết quả rõ ràng. Dùng thắng/thua hiện có làm hạt giống cho luồng campaign.
- [ ] **P11.2 — Upgrades.** Giữ tám Energy hiện tại. Tạo nhóm vũ khí, cơ động, phòng thủ và hiệu ứng trạng thái. Kiểm tra trần cấp, lựa chọn trùng, tương tác ưu tiên và seed. Chốt một nhóm nhỏ trước, rồi mở rộng hướng tới 30+.
- [ ] **P11.3 — Tiến trình giữa các run.** Lưu unlock, tiến độ và thiết lập trong `user://`. Giữ nâng cấp trong run và mở khóa lâu dài ở hai luồng dữ liệu riêng. Kiểm tra file save thiếu trường, file lỗi và restart sau thất bại.
- [ ] **P11.4 — Campaign đầy đủ.** Chốt thứ tự map và boss qua playtest, thiết kế sự khác nhau giữa các chặng và phần thưởng cuối. Tránh khóa người chơi vào một vũ khí duy nhất để thắng.

**Vòng lặp đề xuất:** Garage/chọn loadout → chọn chặng → giao tranh và nhặt Energy → chọn nâng cấp → vượt encounter hoặc boss → xem kết quả và mở khóa → quay về Garage. Khi thua, giữ unlock đã ghi và kết thúc buff của run theo luật đã chốt.

## P12 · Chế độ bổ sung (P1)

- [ ] **P12.1 — Luật thắng/thua theo chế độ.** Dùng Arena, spawn, combat và HUD chung. Mỗi chế độ có mục tiêu và luồng reset rõ.
- [ ] **P12.2 — Campaign, Survival, Boss Rush.** Campaign qua map và boss (P11); Survival sống qua đợt; Boss Rush nối encounter theo thứ tự đã cấu hình. Tận dụng boss và wave chạy độc lập.
- [ ] **P12.3 — Bốn nhiệm vụ mục tiêu.** Base Defense bảo vệ HP căn cứ; Capture Point giữ vị trí; Escort hộ tống xe tiếp tế; Time Attack hạ mục tiêu trong thời hạn.
- [ ] **P12.4 — Endless.** Sinh đợt, tăng độ khó theo quy tắc, chốt cách tính điểm và kiểm tra reset sau khi thua. Tách rõ Survival có điểm kết thúc với Endless.

## P13 · Hazard, bẫy và vật thể tương tác (P1)

- [ ] **P13.1 — Thành phần dùng chung.** Dùng vùng gameplay để signal vào/ra, tốc độ, lực kéo băng chuyền và sát thương theo nhịp. Dùng dữ liệu theo map để cấu hình mức tác động, tầm và cảnh báo.
- [ ] **P13.2 — Triển khai theo map.** Bão cát và bẫy; băng; thùng nổ và băng chuyền; dung nham; phá công trình; bùn và độc; tháp pháo và cổng. Đưa cơ chế nhỏ cần thiết vào graybox P8 trước, hoàn thiện chung ở P13.
- [ ] **P13.3 — Tín hiệu và QA.** Thấy vùng nguy hiểm từ camera mặc định, luôn có cách phản ứng theo thiết kế. Kiểm tra NPC chọn tuyến, nhiều vùng chồng nhau, pause/reset và thời gian hiệu lực. Viết prompt riêng cho texture, prop và cảnh báo sau khi bố cục graybox chốt.

## P14 · Cân bằng, hiệu ứng, âm thanh và tối ưu (P1)

- [ ] **P14.1 — Cân bằng.** Playtest loadout, nâng cấp, boss, hazard và nhiều chế độ. Đo thời lượng run, tỷ lệ chết theo encounter, khả năng né và các combo vượt trần.
- [ ] **P14.2 — Visual pass và asset.** So độ rõ ở camera mặc định. Dùng lại texture/props, VFX và icon Energy hiện có. Khi còn thiếu mới viết prompt cho atlas môi trường, boss, vũ khí hoặc telegraph. Người dùng cung cấp ảnh, Codex adapt và archive theo quy trình.
- [ ] **P14.3 — Âm thanh.** Chỉ mở lại khi ưu tiên thay đổi. Giữ prompt âm thanh trong `docs/sfx_prompts/`.
- [ ] **P14.4 — QA và build.** Import Godot, test gameplay, stress nhiều unit, test save/restart và export đúng nền tảng. Chụp toàn cảnh và vài góc gameplay từ bản build. Đo hiệu năng trên phần cứng đích trước khi chốt phạm vi phát hành.

## Trình tự bàn giao

1. Người dùng cấp 8 concept PNG. Duyệt Green Frontier và Desert Outpost trước để graybox.
2. P8 + Goliath + nhóm vũ khí đầu + một phần Campaign tạo thành lát cắt chạy được trọn vòng.
3. Mở thêm map, boss, vũ khí, chế độ và nâng cấp theo kết quả chơi thử. Ảnh gốc lưu tại [map_concepts](../docs/references/map_concepts/); asset thực tế có bộ prompt và bước adapt riêng.
