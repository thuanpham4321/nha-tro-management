# Tiến độ đối chiếu Developer Package

Phạm vi kiểm kê là source hiện tại trên nhánh feature. Trạng thái hoàn thành từng phần chỉ phản ánh code và kiểm thử có trong repo, chưa phải nghiệm thu nghiệp vụ hoặc phê duyệt production.

| Yêu cầu | Trạng thái | Bằng chứng / phần còn thiếu |
|---|---|---|
| FR-01 đăng nhập, RBAC | BLOCKED | Chưa có đăng nhập và scope đầy đủ. Giữ nguyên yêu cầu bảo mật, chưa mở luồng ghi quản trị. |
| FR-02 dãy/phòng | Đang làm | Có seed 8×100 và danh sách cơ bản. API đã bổ sung tìm mã, lọc và chi tiết. Có logic nội bộ preview/tạo hàng loạt và đổi khả dụng theo phiên bản. UI mới, API ghi, lưu trữ, QR và scope chưa hoàn tất. |
| FR-03 khách và cư trú | Chưa làm | Chưa có hồ sơ, lịch sử và thành viên. |
| FR-04 nhận phòng, giữ phòng, cọc | Chưa làm | Chưa có hợp đồng và giao dịch nhận phòng. |
| FR-05 gia hạn, chuyển, trả | Chưa làm | Phụ thuộc hợp đồng và quyết toán. |
| FR-06 giá, kỳ thu | Chưa làm | Chờ xác nhận quy tắc giá/kỳ. |
| FR-07 điện nước | Đang làm | Có ảnh demo Web/Mobile và lưu S3, đối chiếu ảnh; chưa có vòng đời chỉ số/chốt kỳ. |
| FR-08 quán | Chưa làm | Chưa có giao dịch và sổ nợ quán. |
| FR-09 khoản thu, hóa đơn | Chưa làm | Chưa có charge/invoice. |
| FR-10 thu tiền, công nợ | Chưa làm | Chưa có payment/allocation. |
| FR-11 thu chi, đối soát | Chưa làm | Chưa có sổ quỹ và đối soát. |
| FR-12 sửa chữa | Chưa làm | Có trường khả dụng phòng, chưa có phiếu sửa chữa. |
| FR-13 dashboard, báo cáo | Chưa làm | Có tổng số dãy/phòng, chưa có báo cáo nghiệp vụ. |
| FR-14 công việc, nhắc | Chưa làm | Chưa có tác vụ hoặc thông báo. |
| FR-15 nhập liệu, sao lưu | Chưa làm | Có seed demo, chưa có import đối soát hoặc diễn tập restore. |
| FR-16 offline | Chưa làm | Chưa có outbox và xử lý xung đột. |
| FR-17 quản trị, audit | BLOCKED | Yêu cầu quyền/audit chưa hoàn thành. |
| FR-18 trải nghiệm dễ dùng | Đang làm | Có giao diện cơ bản và nhãn trạng thái; chưa đối chiếu đầy đủ Figma hoặc UAT. |
| Local Compose, migration, seed | Hoàn thành nền tảng demo | Có PostgreSQL, Web, Backend, S3Mock và workflow ARM64. Kết quả trên macOS do người dùng xác nhận. |

## Dãy và phòng

- BR-01: occupancy EMPTY/RESERVED/OCCUPIED độc lập với availability READY/REPAIR/INACTIVE. Phòng có khách vẫn có thể đang sửa.
- API GET /api/v1/rooms hỗ trợ row, q (mã phòng), occupancy, availability, page và page_size tối đa 100. Tổng và thống kê dùng cùng bộ lọc. GET /api/v1/rooms/{id} trả chi tiết.
- Tìm theo tên/điện thoại, QR, bulk preview/create, đổi trạng thái và lưu trữ phòng chưa hoàn tất. Chỉ số thuê sẽ do hợp đồng/giữ phòng xác định khi các module đó có mặt. Không tự thay đổi trạng thái thuê.
- Logic tạo hàng loạt và đổi khả dụng mới chỉ dùng nội bộ, chưa được mở qua API. Thay đổi quản trị và kiểm thử scope BLOCKED cho đến khi Authentication/RBAC được hoàn thiện. Không mở API ghi không có quyền để thay thế.
- Migration 004 thêm ràng buộc trạng thái, chỉ mục và version mặc định 1. Không đổi trạng thái phòng hiện có. Kiểm tra dữ liệu và sao lưu trước khi nâng cấp nếu có dữ liệu ngoài demo.
- Đã mở [Figma chính thức mới](https://www.figma.com/design/BNA9RsSghgHHMaKXZgmOPX/Onboarding?node-id=154-262). Đã xem W01, W05, A03 và [A04](https://www.figma.com/design/BNA9RsSghgHHMaKXZgmOPX/Onboarding?node-id=158-552). A03/A04 là khung 393×852 với minh họa và nút trên hình. A04 có thông tin khách/công nợ phụ thuộc module chưa có. Chưa trích xuất và xác minh đầy đủ tài sản gốc, token, icon, typography, spacing và mọi trạng thái. Chưa đưa UI mới vào khi chưa thể đối chiếu 100%. UI hiện có vẫn là bản nền. Không sửa Figma.
- TC02: kiểm tra 800 mã và seed lặp; test_room_inventory.py kiểm tra lọc, phân trang, trạng thái độc lập, chi tiết, đầu vào, trùng mã và xung đột version. TC03/06 và kiểm thử quyền, QR, chuyển trạng thái đầy đủ còn thiếu.

Chỉ dùng dữ liệu demo. Gate 1 chưa nghiệm thu và chưa chuyển sang production.
