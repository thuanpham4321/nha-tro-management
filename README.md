# Rental Management — Developer Package
Version 1.0 • 28/12/2026 • Vietnamese • Greenfield

Bộ tài liệu bàn giao để khởi tạo Web App + Flutter App quản lý nhà trọ nội bộ gia đình. Đây là đặc tả, không phải ứng dụng đã lập trình.

## Bắt đầu trong Codex
1. Giải nén ZIP vào thư mục dự án mới, ví dụ ~/Projects/rental-management. Mở chính thư mục chứa AGENTS.md.
2. Đảm bảo có Git; kiểm tra Node, Python, Flutter, Docker theo ARCHITECTURE. Không cài đặt hoặc triển khai production tự động khi chưa được cấp quyền.
3. Mở file Figma (đã kiểm tra metadata trang 17): https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=154-262&t=m67IiBmZsJ4yhSaE-1. Không thay đổi Figma. Xem DESIGN_HANDOFF để biết phạm vi xác minh.
4. Mở Codex, chọn workspace này. Dùng START_CODEX.md. Bắt đầu Gate 0, không yêu cầu sinh tất cả code cùng lúc.
5. Dùng Git, commit theo milestone; chỉ thử với dữ liệu giả lập trước khi nhập dữ liệu thật. Không đưa CCCD, số tài khoản, ảnh thực tế lên Git.

## Thứ tự đọc
| File | Mục đích |
|---|---|
| AGENTS.md | Quy tắc bắt buộc làm việc với coding agent |
| docs/PRD.md | Mục tiêu, phạm vi và ưu tiên |
| docs/SRS.md | Yêu cầu phần mềm có ID và acceptance criteria |
| docs/BUSINESS_RULES.md | Bất biến dữ liệu, tiền, vòng đời |
| docs/USER_FLOW.md | 24 flow nghiệp vụ, edge cases |
| docs/DESIGN_HANDOFF.md | Figma, UX lớn tuổi, route và các state |
| docs/DATABASE.md | ERD, schema logic, index/constraint |
| docs/API_SPEC.md | API contract, payload, error, RBAC, idempotency |
| docs/ARCHITECTURE.md | Stack, triển khai và bảo mật |
| docs/DEVELOPMENT_PLAN.md | Gate, backlog, DoD |
| docs/TESTING_PLAN.md | Test matrix và UAT |
| docs/DECISIONS.md | Các quyết định còn mở, giả định cấu hình |
| START_CODEX.md | Prompt khởi tạo |

## Nguyên tắc nguồn sự thật
PRD mô tả what/why; SRS là yêu cầu kiểm thử; BUSINESS_RULES là quy tắc nghiệp vụ; DATABASE/API chi tiết kỹ thuật phải tuân thủ quy tắc; Figma là nguồn tham chiếu UI đã duyệt, import không tự suy đoán state thiếu; AGENTS điều hành cách làm. Nếu mâu thuẫn, dừng phần bị ảnh hưởng và ghi ADR, xin PO xác nhận. Không dùng số liệu demo làm dữ liệu thực.

## Phạm vi đã xác nhận
800 phòng, 8 dãy A–H, 100 phòng/dãy, phòng không nội thất, gia đình vận hành, không app cho khách thuê, Web + Mobile; thu tiền trọ, điện, nước, rác, mua hàng thiếu tại quán; chuyển sổ giấy sang số, có ảnh minh chứng, đối chiếu, dễ dùng cho người lớn tuổi. Mọi đơn giá, ngày thu, phương thức tính nước/rác, quy định cọc và quy trình quán còn phải xác nhận.

## Gate 1 đang phát triển

Xem [GATE_1_RUN.md](GATE_1_RUN.md) để chạy Web, API, PostgreSQL và chuẩn bị Mobile. Gate 1 còn các hạng mục chưa hoàn thành được ghi trong tài liệu này.
