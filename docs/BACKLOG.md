# Backlog theo DEVELOPMENT_PLAN

Mỗi slice cần yêu cầu và ca kiểm thử tương ứng trong SRS, BUSINESS_RULES và TESTING_PLAN. Chỉ chuyển trạng thái khi có bằng chứng. Các mục P1/P2 giữ đúng thứ tự ưu tiên PRD. Không triển khai production.

| Gate | Slice và phụ thuộc | Tiêu chí nghiệm thu |
|---|---|---|
| G0 | Khảo sát, quyết định D01–24 | Có xác nhận PO cho các quyết định ảnh hưởng slice, ghi ADR khi có mâu thuẫn. |
| G1 | Nền tảng local, migration, seed, CI | TC01–04/39/43, 8 dãy × 100 mã duy nhất, migration mới và nâng cấp, bằng chứng CI. Đăng nhập và RBAC BLOCKED, chưa nghiệm thu gate. |
| G2 | Tổng hợp dãy và đọc phòng, đang làm | Tổng theo trạng thái khớp DB; EMPTY và READY tính riêng. Test dãy rỗng, trạng thái độc lập, dữ liệu demo. |
| G2 | Tìm kiếm, lọc, phân trang và chi tiết, đã triển khai phần đọc | TC02/03/06/36, tổng bộ lọc khớp API, màn hình theo Figma được xác minh, lỗi và thử lại. Tên/điện thoại phụ thuộc hồ sơ khách. |
| G2 | Quản lý dãy/phòng, QR, danh sách thay thế | Xem trước trùng mã, kiểm tra phiên bản, không xóa phòng tham chiếu. Phụ thuộc quyền đã nghiệm thu. |
| G2 | Hồ sơ khách, cư trú và lịch sử | FR03, TC04–06, cảnh báo trùng không tự gộp, khách cũ còn lịch sử. |
| G3 | Giá, kỳ, giữ phòng, hợp đồng và cọc | FR04/06, TC07–12/24–26/32, chốt D05–07/10 trước tính tiền; không overlap và không thu cọc hai lần. |
| G3 | Gia hạn, chuyển, trả và quyết toán nháp | FR05, TC tương ứng 07–12/24–26, giữ nợ khách cũ; chưa quyết toán thực khi thiếu sổ tài chính G6. |
| G4 | Đồng hồ, chỉ số, ảnh và đối chiếu | FR07, TC13–16/33–34/37, ảnh đúng phòng/kỳ, chỉ số decimal, thiếu/giảm chỉ số cần xử lý; thay đồng hồ và khóa kỳ có lịch sử. |
| G4 | Nháp offline ghi chỉ số | FR16, TC33–34, giữ nháp khi mất mạng, không báo đã chốt khi chưa có phản hồi. |
| G5 | Lõi khoản phải thu, thanh toán và quỹ | FR08/10/11, TC17–20/23/30, ghi nguyên tử, phân bổ không vượt số dư, gửi lại không trùng. |
| G5 | Quán và sổ nợ | FR08, TC17–20/30, trả ngay hoặc một phần, đúng khách/hợp đồng, điều chỉnh có lịch sử. Chốt D08/09/24. |
| G6 | Hóa đơn, thu tiền, cọc và công nợ | FR09/10/11, TC19–29/31–32/38, preview và phát hành không tạo nợ hai lần, kiểm thử đồng thời và đảo giao dịch. |
| G7 | Đối soát, dashboard, báo cáo và đóng kỳ | FR11/13/17, TC28–32/40, số liệu từ sổ đã ghi, tiền cọc và chuyển quỹ tách riêng, kiểm tra sai lệch. |
| G8 | Mobile, offline, khả năng tiếp cận | FR16/18, TC33–38, phục hồi nháp và xung đột, camera/QR và nhập tay trên thiết bị, chữ lớn và UAT. |
| G9 | Nhập liệu, sao lưu và phục hồi | FR15/17, TC39/42–44, dry run và đối chiếu, phục hồi trên môi trường riêng, xác nhận RPO/RTO. |
| G10 | Pilot một dãy | UAT01–06, đối chiếu sổ giấy, không lỗi Sev1/2, PO xác nhận trước khi mở rộng. |
| G11 | Sửa chữa, công việc và tích hợp tùy chọn | FR12/14, TC45–47, ưu tiên P1. OCR, giọng nói, ngân hàng và Zalo chỉ sau xác nhận riêng. |

## Điều kiện còn mở

- Gate 1 cần nghiệm thu nền tảng và Authentication/RBAC. Giữ BLOCKED đối với các thao tác phụ thuộc quyền.
- Figma chính thức là [Onboarding](https://www.figma.com/design/BNA9RsSghgHHMaKXZgmOPX/Onboarding?node-id=154-262). Xác minh từng frame trước khi phát triển. State chưa có thiết kế cần PO duyệt.
- D05–24 còn quyết định chờ xác nhận trong DECISIONS. Không dùng giá demo cho giao dịch thật.
- Không coi kết quả CI là UAT. Không merge, triển khai production hoặc nhập dữ liệu thật.


## Checkpoint tra cứu phòng

- Đã nối mã phòng, dãy, trạng thái thuê và khả dụng với GET /rooms trên W05/A04. Có chọn phòng, sơ đồ thu nhỏ, trang trước/sau, trạng thái rỗng và thử lại.
- Kiểm tra TC02/03/06/36 cho phần đọc. TC06 đầy đủ còn phụ thuộc hồ sơ thuê và lịch sử. QR và luồng ghi chờ các phụ thuộc Gate 1.
- Lần kiểm tra lại Figma MCP trả Unknown tool cho create_session. Chưa xác định được quyền đọc file. Giữ nguyên UI và chờ khôi phục công cụ trước khi đối chiếu W05/A04 và bộ lọc.
- Tìm tên và số điện thoại chờ FR-03. Hồ sơ khách, lịch sử và các thao tác quản trị tiếp tục BLOCKED theo phụ thuộc hiện hành.


## Thứ tự tiếp theo

1. Khôi phục Figma MCP và xác minh quyền đọc file chính thức. Đối chiếu W05/A04, bộ lọc và trạng thái theo từng dãy trước khi nghiệm thu UI.
2. Kiểm thử tra cứu 800 phòng với mọi tổ hợp trạng thái thuê và khả dụng, phân trang, tổng và tìm mã. Bằng chứng nằm trong test_inventory_browse.py và CI.
3. Hồ sơ và lịch sử khách cần điều kiện Gate 1 đã nghiệm thu. Tìm theo tên/điện thoại phụ thuộc hồ sơ khách.
4. QR và thao tác quản trị dãy/phòng tiếp tục BLOCKED theo phụ thuộc Gate 1. Không mở luồng ghi để thay thế.

## Đối chiếu ảnh thiết kế

- BLOCKED phần nghiệm thu thị giác W05/A04. PO đã chỉ định ảnh tại
  `docs/design/web/` và `docs/design/mobile/`, nhưng chưa thấy các thư mục
  trong workspace hoặc nhánh PR #1 khi kiểm tra.
- Sau khi có ảnh, đối chiếu từng màn hình và bộ lọc, ghi nhận sai lệch,
  render lại và xin xác nhận các trạng thái không có trong ảnh. Giữ API và
  nghiệp vụ hiện có. Authentication/RBAC tiếp tục BLOCKED.
