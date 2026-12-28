# PRD — Private Rental & Shop Debt Management
Version 1.0 | Owner: gia đình | Status: baseline để duyệt, không phải cam kết production

## 1. Problem & goals
Quản lý 800 phòng từ sổ giấy: thất lạc, thiếu ảnh, số liệu không đối chiếu, thu thiếu/thu trùng, người lớn tuổi khó dùng phần mềm. Một nguồn dữ liệu chung giúp nhìn tình trạng từng dãy, từng hợp đồng, khoản nợ và người ghi. Không phải SaaS bán cho bên thứ ba. Không cho thuê theo giờ, không quản lý nội thất.

| Mục tiêu | Chỉ số mục tiêu (cần UAT) |
|---|---|
| Số hóa 8×100 phòng | 800 phòng mã duy nhất, khớp 100% danh sách cũ |
| Giảm nhập liệu | Ghi nợ thông thường ≤3 bước sau chọn phòng; ghi điện liên tục |
| Minh chứng | 100% chỉ số có ảnh hoặc ngoại lệ có lý do/duyệt |
| Tài chính | Không double charge, double payment; số dư đầu + phát sinh − phân bổ/điều chỉnh = số dư cuối |
| Người lớn tuổi tự dùng | 3 tác vụ ghi nợ/điện/thu tiền, ≥90% hoàn tất không cần trợ giúp trong phiên UAT thử; đo lại |
| Dữ liệu bền vững | Backup theo NFR và diễn tập restore |

## 2. Personas & jobs
- Owner: kiểm soát tổng 800 phòng, số phải thu, đã thu, nợ, quỹ, tiền cọc, đối chiếu cuối ngày, quyền.
- Manager: chọn dãy, nhận/trả/chuyển phòng, hợp đồng, hóa đơn, xử lý lỗi, sửa chữa.
- Meter Reader: dãy được giao, QR, ghi điện/nước + ảnh, tiến độ, offline.
- Shop Clerk (ba mẹ): tìm phòng hoặc người mua, nhập nội dung/số tiền, thu ngay/thiếu, xem sổ nợ, không cần thuật ngữ kế toán.
- Cashier: tìm hóa đơn, ghi nhận tiền, trả thiếu/dư, nhận chứng từ; không được sửa khoản phải thu tùy tiện.
- Người thuê không có account; nhận phiếu tính tiền qua in/chia sẻ có chủ đích. Thành viên có thể kiêm vai, không dùng chung tài khoản.

## 3. Product navigation
Navigation nghiệp vụ đề xuất (không phải menu màn hình cuối): Tổng quan; Phòng & Dãy; Khách thuê; Hợp đồng & Cọc; Điện nước; Quán & Ghi nợ; Hóa đơn; Công nợ; Thu chi; Sửa chữa; Báo cáo; Cài đặt. Công việc/thông báo nằm ở tổng quan; thành viên trong cài đặt; tab theo module, search global và selector dãy. Mobile giản lược: Trang chủ, Phòng, Quán, Thu tiền, Thêm; shortcut Ghi điện nước/Quét QR/nhận phòng/sổ ghi chép. Chế độ quản lý giữ các tính năng được cấp phép. Navigation thực tế ưu tiên 9 mục Web và 4 tab Mobile trong DESIGN_HANDOFF.md; các chức năng còn lại qua tab, shortcut hoặc thao tác theo ngữ cảnh, PO duyệt bổ sung nếu cần.
   
## 4. Scope backlog
| Epic | P0 pilot / P1 full / P2 optional | SRS |
|---|---|---|
| Auth & scope | P0 account nội bộ, session, RBAC | FR-01 |
| Dãy, phòng, QR | P0 8×100, list/grid, filter, thêm hàng loạt, trạng thái, mã QR | FR-02 |
| Khách & cư trú | P0 hồ sơ, thành viên, lịch sử, P1 phương tiện/hồ sơ cư trú | FR-03 |
| Giữ phòng/nhận phòng/cọc | P0, cọc giữ chỗ/nhận phòng, hợp đồng, bàn giao | FR-04 |
| Gia hạn/chuyển/trả | P0, phụ lục/điều chỉnh, quyết toán giữ công nợ cũ | FR-05 |
| Giá & dịch vụ | P0, versioning, kỳ thu, trọ/điện/nước/rác | FR-06 |
| Điện nước | P0 ghi chỉ số, ảnh, chốt, thay meter, đối chiếu; P2 OCR/voice | FR-07 |
| Quán | P0 nhập giao dịch nhiều dòng, mua thiếu, thanh toán ngay, lịch sử, manual gộp/thu riêng; P2 POS tồn kho | FR-08 |
| Khoản phải thu & hóa đơn | P0, batch preview/issue, bản nháp, điều chỉnh, phiếu in | FR-09 |
| Thu tiền & công nợ | P0, phân bổ, dư/thiếu, nợ cũ, thanh toán nhiều khoản | FR-10 |
| Sổ thu chi & đối soát | P0 thu chi/cọc, cash/bank manual, P1 quỹ, đóng kỳ | FR-11 |
| Sửa chữa | P1 sự cố, ảnh, giao người, chi phí, hoàn thành | FR-12 |
| Dashboard & reports | P0 KPI, P1 report chi tiết/Excel | FR-13 |
| Công việc & reminder | P1 nội bộ, chia sẻ thủ công; P2 tích hợp gửi | FR-14 |
| Nhập dữ liệu/sao lưu | P0 cutover/backup, P1 export/restore UI giới hạn | FR-15 |
| Đồng bộ offline | P0 local drafts/queue/idempotency, P1 conflict UI mở rộng | FR-16 |
| Audit/cấu hình admin | P0 audit, quyền, log | FR-17 |
| UX lớn tuổi | P0 chữ/nút lớn, số, QR, thao tác nhanh | FR-18 |

P0 bắt buộc cho pilot, không triển khai toàn bộ P1/P2 một lần. P2 chỉ thực hiện sau xác nhận giá trị và khả năng tích hợp.

## 5. Data & business
Phòng là điểm tra cứu nhưng nợ thuộc hợp đồng/khách. Một hợp đồng thuê toàn phòng, có nhiều người ở. Chu kỳ thu tiền có thể khác nhau. Tiền cọc không phải doanh thu, chuyển quỹ không phải thu/chi kinh doanh. Tất cả các khoản phải thu tạo đúng một lần, hóa đơn là snapshot/presentment. Thu tiền là payment & allocation. UI không cộng nợ cũ thành doanh thu mới. Dữ liệu thật không công khai. Chụp ảnh công tơ có ngày giờ và người ghi; proof chuyển khoản chưa xác nhận tiền vào. Xem BR và DECISIONS.

## 6. Exclusions
Public website/booking, khách signup, license SaaS, quản lý nhiều chủ độc lập, hotel/short stay, nội thất chuyên sâu, tự khai thuế/cư trú, tự trừ tiền ngân hàng, camera/AI/IoT mặc định. Không thiết kế payment gateway/stock nếu PO chưa yêu cầu.

## 7. Release criteria
Pilot một dãy 100 phòng: baseline/import reconciliation ký xác nhận nội bộ; tất cả P0 pass, quyền 5 vai, kiểm thử tài chính/concurrency/offline/backup/restore, ba mẹ dùng thử, không lỗi Sev1/Sev2, rollback dữ liệu sẵn. Chuyển 7 dãy tiếp theo theo batch và đối soát riêng từng dãy. Chạy song song sổ giấy tối thiểu một chu kỳ do PO chốt. P1/P2 thêm sau khi pilot ổn.
