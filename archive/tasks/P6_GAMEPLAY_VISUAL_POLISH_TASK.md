# P6 — Chỉnh đồ họa gameplay

**Trạng thái** · Đã triển khai và chạy QA tự động. Bản thử mép đường hiện áp dụng ở rìa rừng.

## Mục tiêu

Giữ phong cách low-poly và cải thiện độ rõ của xe, hiệu ứng khiên, địa hình và giao tranh ở camera gameplay mặc định. Thử với asset hiện có trước khi quyết định đặt thêm ảnh.

## Thứ tự thực hiện khi mở lại task

1. **Xe tăng và khiên.** Vát mép các khối chính, dùng độ cao và sắc độ để tách thân, xích và tháp pháo. Giữ màu xanh, đỏ và cam cho ba vai trò. Chuyển khiên sang viền sáng mảnh với phần giữa trong hơn. Dùng texture giáp, xích và nòng hiện có cùng mesh và material dựng trong Godot. Giữ collider, pivot nòng và cơ chế khiên. Chụp trước/sau cùng camera và zoom cho xe thường và xe bật khiên. Tiêu chí đạt là đọc được hướng thân và nòng trong cả hai trường hợp.
2. **Nền và mép đường.** Dùng các biến thể nền đã adapt để giảm nhịp lặp. Thử dải chuyển tiếp cỏ–đất ở rìa rừng bằng màu và texture hiện có. Đường đi phải dễ nhận ra, xe, đạn và Energy vẫn nổi rõ. Chỉ đặt thêm atlas chuyển tiếp nếu mép đường vẫn cứng khi nhìn ở zoom gameplay.
3. **Hiệu ứng giao tranh.** Gắn flipbook va đá và vỡ tường đã có. Cân kích thước và thời lượng khi bắn liên tục với Triple và Five-Way. Kiểm tra người chơi vẫn theo dõi được xe và đạn khi hiệu ứng xuất hiện.

## Kiểm tra khi triển khai

Chạy Godot import và test gameplay. Chụp các cặp ảnh ở cùng camera, zoom và vị trí. Sau lượt 1, dùng ảnh so sánh để chốt mức chi tiết trước khi mở rộng. Âm thanh để lại cho đợt khác.

## Kết quả triển khai

- Xe có giáp vát, vòng chân tháp pháo và nắp tháp để tách các lớp hình khối. Khiên dùng vòng sáng có tâm để trống. Collider, pivot nòng và thời lượng khiên giữ nguyên.
- Mép đường ở rìa rừng dùng lớp chuyển tiếp dựng theo lưới và texture nền hiện có. Đường đi và collider tiếp tục lấy từ Arena. Các khu còn lại giữ cách hiển thị nền hiện có để có thể đối chiếu.
- Flipbook va đá và vỡ gạch đã gắn vào va chạm và phá hủy. Va xe và vỡ thùng vẫn dùng hiệu ứng hạt hiện có. Âm thanh giữ nguyên.
- Ảnh Godot 1920×1080 cho xe thường [trước](../../docs/references/visual_qa/p6_polish_normal_before.png) và [sau](../../docs/references/visual_qa/p6_polish_normal_after.png), xe có khiên [trước](../../docs/references/visual_qa/p6_polish_shield_before.png) và [sau](../../docs/references/visual_qa/p6_polish_shield_after.png), [rìa rừng](../../docs/references/visual_qa/p6_polish_forest.png) và [tường vỡ](../../docs/references/visual_qa/p6_polish_brick.png).
- Chưa thấy điểm nào trong lượt thử buộc phải tạo thêm ảnh. Sau khi người dùng xem và chơi thử, mới quyết định có mở rộng mép chuyển tiếp hoặc cần atlas mask riêng.
