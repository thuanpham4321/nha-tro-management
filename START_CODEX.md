# Prompt gửi Codex — Gate 0/1
Mở workspace chứa AGENTS.md và docs. Đọc đầy đủ theo README. Dự án mới, mục tiêu quản lý nhà trọ gia đình 800 phòng/8 dãy, có Web và Mobile. File thiết kế trong DESIGN_HANDOFF. Đừng tự đổi thiết kế hoặc build production.

Trong lượt này chỉ thực hiện Gate 0:
1. Kiểm tra thư mục, Git, runtime Node/Python/Flutter/Docker, quyền truy cập Figma; ghi rõ cái thiếu. Không cài ứng dụng hệ thống hay kết nối paid service khi chưa được phép.
2. Review docs: đặc biệt charge/invoice/payment allocations, offline, quyền, dữ liệu nhạy cảm. Liệt kê mâu thuẫn và quyết định còn mở. Xác định task gate. Nêu framework versions dự kiến và cách kiểm chứng.
3. Đề xuất cây repo và lệnh local, ADR, plan tests. Không tạo database production, không dùng dữ liệu thật.
4. Nếu PO xác nhận Gate 1, khởi tạo repo skeleton, .gitignore, .env.example không secret, compose dev (PostgreSQL/object storage), migrations cơ bản, health endpoint, web shell và Flutter skeleton nếu toolchain sẵn sàng; seed synthetic chính xác 8×100 phòng, test seed/health, cập nhật README lệnh chạy. Không phát triển nghiệp vụ khác.
5. Báo cáo kết quả thực tế: file, commands đã chạy, test, blocker, quyết định cần duyệt. Dừng ở gate.

## Prompt cho mỗi gate tiếp theo
Thực hiện Gate [ID] theo DEVELOPMENT_PLAN.md. Liệt kê FR/BR/TC liên quan trước khi code. Implementation phải khớp API/database và Figma; không mock thành tính năng thật. Viết test, chạy kiểm tra phù hợp, cập nhật docs và báo cáo. Không vượt gate.
