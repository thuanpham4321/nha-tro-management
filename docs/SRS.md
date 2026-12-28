# SRS — Functional & Non-functional Requirements
Mỗi FR có acceptance criteria. Priority theo PRD. Business rule chi tiết ở BUSINESS_RULES; test matrix ở TESTING_PLAN. Baseline chưa thay cho PO sign-off.

| FR | Yêu cầu | Acceptance criteria tối thiểu |
|---|---|---|
| FR-01 | Login, user nội bộ, role + scope nhiều dãy, logout/revoke, reset nội bộ | Không public signup; tài khoản deaktivated không đăng nhập/refresh; request ngoài scope 403/404 nhất quán; owner tạo/khóa user và audit |
| FR-02 | Dãy A–H, room A001–H100, list/grid, search mã/tên/phone, filter, pagination, bulk create, QR, status | Seed đủ 800 unique; filter counts khớp; không tạo mã trùng; QR bất khả đoán hoặc định danh không PII, yêu cầu auth; phòng có hợp đồng không được xóa |
| FR-03 | Tenant, contact, CCCD optional masked, cư trú, thành viên, người đại diện, vehicle optional, search/history | Trùng phone/CCCD cảnh báo, không tự gộp; khách đã rời đi vẫn truy ra nợ; access CCCD riêng; không tự khai báo cơ quan |
| FR-04 | Reservation optional, cọc, hợp đồng draft/active, bàn giao, chỉ số đầu, tài liệu | Giữ chỗ hết hạn không tự mất cọc; nhận phòng atomic; không overlap; chuyển cọc giữ chỗ không ghi tiền lần hai; thiếu điều kiện báo lỗi rõ |
| FR-05 | Gia hạn/phụ lục, chuyển phòng, trả phòng/settlement, bỏ trọ | Gia hạn giữ lịch sử; chuyển phòng chốt cũ và tạo kỳ mới atomic; công nợ vẫn gắn tenant cũ; hoàn/cấn cọc audit và không trừ hai lần; room ready/repair tách |
| FR-06 | Giá hiệu lực theo dãy/phòng/hợp đồng, rental prorate, water/rác theo modes, kỳ thu | Preview trước áp dụng; rate version snapshot; thay giá không đổi hóa đơn cũ; kỳ không overlap cho cùng chu kỳ; cấu hình user duyệt |
| FR-07 | Meter điện/nước, reading đầu/cuối, ảnh, người/giờ, consumption, tiến độ, replace, anomaly, approve/lock | Decimal không float; reject reading giảm trừ khi có rollover/replacement; ảnh hoặc exception; missing reading chặn charge phụ thuộc; phòng trống có reading chi phí; đã chốt/issued sửa qua correction |
| FR-08 | Shop order nhiều dòng/quick amount, khách theo hợp đồng hiện hành, cash/credit/partial, ghi chú/ảnh, history, nợ theo nguồn | Tạo order + charge + payment (nếu có) atomic; không nợ nhầm tenant mới; gộp bill chỉ link charge; trả riêng không double; sửa posted bằng reversal/correction |
| FR-09 | Charge, invoice draft/preview/issue, batch chọn dãy/kỳ, missing/duplicate, PDF/in, adjustment | Batch cho phòng đủ điều kiện, skip lỗi; issue unique periodic invoice & recurring charge; invoice snapshot hiển thị nợ cũ riêng; old debt/shop đã thu không nhân đôi; hủy invoice không tự xóa charge |
| FR-10 | Payment, nhiều khoản, nhiều lần, phần còn lại/advance, allocation, refund/correction, nợ quá hạn, lịch sử | Tổng allocation ≤ payment; paid amount không vượt charge balance; overpay credit; debt sống sau checkout; retry không nhân đôi; 2 cashier đồng thời lock, explicit conflict/credit theo chính sách |
| FR-11 | Cash/bank account, ledger, deposit, expense, chuyển quỹ, đối soát manual/CSV, đóng kỳ | Payment sinh cash movement một lần; deposit separate liability; chi phí không duplicate repair; bank proof không tự posted; chuyển quỹ net=0; đóng kỳ lock, reversal kỳ sau hoặc reopen owner có lý do |
| FR-12 | Repair/task, photo, assignee, priority, status, cost | Phòng đang thuê sửa chữa vẫn occupied; room availability riêng; expense link duy nhất; lịch sử sự cố |
| FR-13 | Dashboard scope & date, reports occupancy, receivables, arrears, collection, cash, deposit, utility, shop, cost, export | KPI drill-down cùng filter/as-of/cohort; số liệu reconcile charge/payment; report tách accrual/cash; Excel/CSV masked & authorized |
| FR-14 | Task/reminder, thông báo nội bộ, mẫu share invoice, sự kiện sắp hết hạn | Không gửi ngoài tự động nếu chưa tích hợp/ủy quyền; task idempotent; share gồm đúng khoản, không PII thừa; history trạng thái gửi |
| FR-15 | Import Excel/CSV staging, opening debt/cọc/reading, validation & review, backup & restore | Không import trực tiếp posted; dry run lỗi từng dòng, checksum/import idempotent; approved import creates opening entries (không doanh thu mới); backup/restore thử trên môi trường khác |
| FR-16 | Offline local draft, outbox, sync, attachment queue, conflict, explicit state | Local saved != server posted; UUID client_operation_id, retry dedupe; 409 version conflict, giữ draft; revoked permission reject; reconnect upload+finalize; no duplicate |
| FR-17 | Admin config, audit log, sensitive access, closed periods, approval | Audit append-only before/after đã redact; immutable posted; owner-only config và unlock, lý do; version checks |
| FR-18 | Responsive Web + Flutter, Simple Mode mobile, QR, big typography, numeric keyboard, confirm, read-back | 3 thao tác ghi nợ/điện/thu tiền với thử UAT; touch target ≥48dp, mục tiêu 52–60; enlarge text 200%, không chỉ màu; error/empty/loading/offline states |
    
## NFR
| ID | Requirement / target đề xuất | Verification |
|---|---|---|
| NFR-01 | Security: HTTPS, restricted origin/VPN or private access, auth rate-limit, password hashing, token revoke, secrets env, no public signup, backend RBAC/IDOR, CSRF nếu cookie | Security tests, production readiness review; không lưu PII vào logs |
| NFR-02 | Privacy: tối thiểu PII, mask, object private, short URL, retention approved, access log, device lock/cache clear | Role/direct URL tests, expiry, export tests |
| NFR-03 | Integrity: transactions, unique constraints, optimistic version, locked allocations, immutable events, exact VND | Concurrency tests/integration trên PostgreSQL thật |
| NFR-04 | Performance: 800 phòng, 10 simultaneous internal users baseline, 20–50 records/page, p95 read ≤500ms excluding network, batch 800 no duplicates; async batch progress | Load staging seed ≥800 + nhiều kỳ lịch sử; đo p95 và batch time; targets điều chỉnh |
| NFR-05 | Availability/DR: daily encrypted backup DB, objects and config, RPO ≤24h/RTO ≤4h dự kiến; offsite backup + restore rehearsal | Restore to fresh staging; counts, checksums, balance reconciliation |
| NFR-06 | Accessibility/Usability: Vietnamese, date local, readable, contrast >=4.5:1 text normal, avoid color-only, keyboard focus and screen reader labels, clear status | Web keyboard/a11y checks; Android/iOS actual supported; UAT ba mẹ |
| NFR-07 | Observability: structured redacted logs, request id, job progress/fail, health/readiness, alert storage/failed backup | Simulate backend failure and restoration; check no PII |
| NFR-08 | Maintainability: versioned OpenAPI, modular monolith, migration review, unit/integration/e2e, config/feature flags, no secrets in Git | CI checks, code review, migration upgrade & restore |
| NFR-09 | Offline/security: local DB protected by platform; sensitive cache minimal encrypted where applicable; no token in SQLite plain; explicit manual sync; outbox survives crash | Airplane mode, kill/relaunch, token expiry, lost device policy |
| NFR-10 | Compatibility: desktop Chrome/Safari/Edge and target Android/iOS verified, locale vi-VN, UTC storage and Asia/Ho_Chi_Minh | Browser/device test matrix; print/CSV Unicode |

## Common states
Loading skeleton, empty message + next action, permission denied, validation inline, conflict reload/review, partial batch result, network offline/queue/error, commit confirmation, retry, canceled/archived. No fake progress or success until server response; when local only say “Đã lưu trên máy, chờ đồng bộ”.
