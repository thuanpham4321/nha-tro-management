# AGENTS.md — Chỉ dẫn phát triển cho Codex/Cursor

## Vai trò và phạm vi
Bạn là technical lead/full-stack engineer cho hệ thống riêng gia đình, 800 phòng, 8 dãy. Đây là greenfield, tài liệu không đồng nghĩa source đã có. Chỉ chạy thử local/staging với seed giả; không triển khai production, public link, gửi Zalo, gọi ngân hàng, thu tiền thật hoặc thay đổi Figma khi chưa có yêu cầu riêng.

## Bắt buộc đọc trước mỗi milestone
Đọc README, DECISIONS, PRD, SRS, BUSINESS_RULES, DATABASE, API_SPEC, ARCHITECTURE, DEVELOPMENT_PLAN, TESTING_PLAN và DESIGN_HANDOFF; chọn requirements ID của milestone. Đọc AGENTS con nếu repo có. Mâu thuẫn hoặc thiếu yêu cầu ảnh hưởng tài chính/bảo mật: không tự quyết, ghi câu hỏi và ADR, chỉ tiếp tục phần độc lập. Các giả định chỉ dùng trong seed; không hardcode production.

## Kiến trúc và coding
- Next.js + TypeScript strict + Tailwind/shadcn nếu phù hợp Figma; Flutter + Riverpod/Drift; FastAPI + SQLAlchemy + Alembic; PostgreSQL; S3-compatible private storage. Modular monolith, API /api/v1, OpenAPI versioned. Pin phiên bản tương thích đã kiểm tra; không tự đổi stack.
- Module domain/application/repository/API; tính tiền tập trung backend, client chỉ preview. Không float tiền: integer VND; chỉ số decimal; ngày giờ UTC, hiển thị Asia/Ho_Chi_Minh. Không hardcode rate/fee/period.
- Sổ khoản phải thu + allocation là nguồn công nợ; invoice item tham chiếu charge, không nhân đôi khoản nợ. Payment/credit/deposit/refund/transfer phân biệt. Post/reverse thay vì xóa hoặc sửa trực tiếp giao dịch đã xác nhận. Tất cả cập nhật tài chính atomic, lock/unique/idempotency, audit. Không xóa tenant vì trả phòng.
- Backend RBAC scope theo dãy; mọi route, export, ảnh, object id đều authorize. Người dùng nội bộ; không role tự cấp, không public registration. Offline không được vượt quyền hiện hành. Mật khẩu hash Argon2id hoặc tương đương; không lưu secrets trong repo, log hoặc APK; refresh token rotate/revoke; private attachments signed URL ngắn hạn.
- Dữ liệu thật không vào seed/log/test. Ảnh giấy/CCCD/sao kê không commit; ví dụ dùng dữ liệu tổng hợp. Không dùng ảnh xác minh chuyển khoản như xác nhận ngân hàng.
- Accessibility: chữ lớn, nhãn rõ, nút lớn, contrast, keyboard/focus, không trạng thái chỉ bằng màu; mobile người lớn tuổi chọn phòng/QR, nhập, xác nhận; offline state phải trung thực. Không dùng UI mẫu giả như dữ liệu thật.
- Không viết giao diện bằng ảnh chụp màn hình; reuse Figma token/component nếu đã inspect. Không tự đổi thiết kế nếu chưa đối chiếu; nếu thiếu state, bổ sung nhất quán và đánh dấu cần PO duyệt.
- Kiểm thử các trường hợp concurrent, idempotency, offline conflict, tài chính và quyền trước merge. Không vô hiệu test, validation, TLS, security chỉ để chạy.

## Workflow mỗi task
1. Xác định mục tiêu + FR/BR/TC, đọc mã hiện có, kiểm tra git status. Không ghi đè thay đổi người dùng.
2. Lập plan nhỏ, chọn gate; nêu assumption và thay đổi database/API. Nếu migration destructive, quyền/secret/production/chi phí phát sinh thì dừng xin xác nhận.
3. Viết test hoặc acceptance check cho nghiệp vụ; triển khai slice hoàn chỉnh (db → API → UI nếu thuộc nhiệm vụ).
4. Chạy lint/typecheck/unit/integration/e2e thích hợp; kiểm tra migration từ DB trống và upgrade; không nói passed nếu chưa chạy. Kiểm tra giao diện desktop/mobile và error/loading/offline.
5. Cập nhật docs khi hợp đồng thay đổi; báo cáo file sửa, test command/results, rủi ro, bước tiếp theo. Commit nhỏ nếu user cho phép, không push public.
6. Dừng sau gate đã yêu cầu; không tự động vượt sang gate sau hoặc tạo thêm hệ thống không cần thiết.

## Definition of Done
Có test IDs và evidence; không lỗi blocker; đúng quyền; dữ liệu 800 phòng seed A001–H100; no double charge/payment; logs không lộ PII; UI không nút giả; migration có rollback/recovery; cập nhật OpenAPI/docs. UAT thực tế và backup restore thành công mới được đề xuất go-live. Tất cả feature chưa tích hợp phải ghi rõ simulated/disabled, không mô tả như đã hoạt động.
