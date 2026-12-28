# Gate 0 — Báo cáo khảo sát

## Kết quả
Đã đọc bộ tài liệu, kiểm tra thư mục và runtime, mở được canvas Figma trang 17 và xem A01–A04. Chưa xác minh token, tương tác hoặc từng frame. Chưa có ứng dụng, chưa chạy build. Gate 0 chờ PO duyệt phạm vi và các quyết định dưới đây.

## Nghiệp vụ
800 phòng A001–H100; nợ gắn khách/hợp đồng, không gắn người thuê mới. Charge là khoản phải thu duy nhất; invoice tham chiếu charge; payment phân bổ, cọc là nghĩa vụ riêng. Ví dụ quán 85.000, thu 35.000, còn 50.000; gộp hóa đơn không tạo nợ lần hai. Chuyển phòng giữ nợ cũ; cọc chuyển/cấn không sinh tiền mặt. Offline chỉ là nháp/chờ gửi đến khi server xác nhận.

## Điểm cần PO xác nhận
- D05–07: thu trước/sau, ngày thu/hạn, cách tính đầu/cuối kỳ và ngày biên; đơn giá, cách tính nước/rác, làm tròn.
- D08–10: nhập quán, thu riêng/gộp, thứ tự phân bổ, tiền dư, cọc giữ chỗ/cấn/hoàn.
- D11–12, D24: ảnh bắt buộc và ngoại lệ, thời hạn giữ; ai kiêm vai, duyệt sửa/hoàn và hạn mức nợ quán.
- D13–14, D20: loại phiếu nội bộ, yêu cầu pháp lý/thuế/cư trú cần chuyên gia xác minh; đối soát chuyển khoản thủ công.
- D15–19: nơi chạy, thiết bị và kết nối thực tế, ngày chuyển sổ và người đối chiếu, thử chữ/nút với ba mẹ, phạm vi offline và Android/iOS.
- D21–23: định nghĩa báo cáo, mục tiêu RPO 24h/RTO 4h/p95 500ms với 10 người, duyệt thiết kế các trạng thái còn thiếu.
- D01: xác minh mã giấy thực tế trước nhập. Chưa dùng giá demo làm giá thật.

## Kiến trúc đề xuất
Monolith FastAPI/SQLAlchemy/Alembic/PostgreSQL, Next.js TypeScript, Flutter Riverpod/Drift, object storage S3 tương thích, worker dùng DB. Giao dịch tài chính cùng transaction, khóa và khóa duy nhất, idempotency, sửa qua bút toán đảo. Web/mobile dùng chung API và nguồn số dư. Giữ cấu trúc apps/{backend,web,mobile}, packages/api-contract, infrastructure/{compose,nginx,backup}, docs.
ADR cần chốt: stack và phiên bản, cách tính kỳ, phân bổ/cọc, đồng bộ, thiết bị/hosting. Ưu tiên Gate 1: skeleton, migration, health, tài khoản/vai trò và seed giả theo DEVELOPMENT_PLAN; không triển khai nghiệp vụ tiếp.

## Figma
Canvas trang 17 mở được; A01–A04 cho thấy PIN mở khóa, 6 nút trang chủ, chọn dãy/phòng bằng hình. Giữ 4 tab mobile và 9 mục web theo DESIGN_HANDOFF. W17/W19 cùng node 163:3521 trong tài liệu: cần xác minh ID W19. Gia hạn/chuyển/trả, trạng thái lỗi/loading/permission cần đối chiếu và PO duyệt bổ sung. Token màu/font và từng tương tác chưa kiểm chứng.

## Môi trường
macOS arm64; Git 2.54.0, Node 24.0.1, npm 11.3.0, Python 3.12.6. Thư mục hiện chưa là Git repository; Flutter và Docker/Compose không có trong PATH. Chưa cài đặt. Chọn phiên bản tương thích sau khi kiểm tra tài liệu chính thức khi bắt đầu scaffold; khóa dependency và image. Lệnh dự kiến sau Gate 1: docker compose up -d, alembic upgrade head, npm run dev, flutter run (đường dẫn và cấu hình sẽ chốt khi tạo scaffold).

## Kế hoạch kiểm tra
TC01–04, TC39, TC43 cho nền tảng; sau đó TC07–38 theo gate. Seed chạy lại vẫn 8 dãy/800 phòng; migration từ trống, health, kiểm tra web và Flutter khi có toolchain. Chưa chạy test vì chưa có source. Chỉ chuyển Gate 1 sau PO xác nhận.
