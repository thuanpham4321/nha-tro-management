# Tiến độ đối chiếu Developer Package

Nguồn kiểm kê là nhánh feature hiện tại. Trạng thái phản ánh code và bằng chứng hiện có, chưa phải nghiệm thu của PO. Xem [BACKLOG.md](BACKLOG.md) cho thứ tự, phụ thuộc và tiêu chí từng gate.

| Yêu cầu | Trạng thái | Bằng chứng và phần còn thiếu |
|---|---|---|
| FR-01 đăng nhập, RBAC | BLOCKED | Giữ nguyên yêu cầu Gate 1. Chưa nghiệm thu đăng nhập và phân quyền. |
| FR-02 dãy, phòng | Đang làm | Seed 8×100, migration trạng thái, API đọc, lọc và phân trang. Có logic nội bộ tạo hàng loạt và đổi khả dụng. Thiếu UI dữ liệu phòng đầy đủ, QR và các luồng ghi đã được phê duyệt quyền. |
| FR-03 khách, cư trú | Chưa làm | Thiếu hồ sơ, thành viên và lịch sử. |
| FR-04 nhận, giữ phòng, cọc | Chưa làm | Thiếu hợp đồng và giao dịch nhận phòng. |
| FR-05 gia hạn, chuyển, trả | Chưa làm | Phụ thuộc hợp đồng, quyết toán và cọc. |
| FR-06 giá, kỳ thu | Chưa làm | D05–07 cần xác nhận trước khi chốt nghiệp vụ. |
| FR-07 điện nước | Đang làm | Có lưu, xem và đối chiếu ảnh demo. Thiếu vòng đời chỉ số, xác minh và chốt kỳ. |
| FR-08 quán | Chưa làm | Thiếu giao dịch và sổ nợ. |
| FR-09 khoản thu, hóa đơn | Chưa làm | Thiếu charge và invoice. |
| FR-10 thu tiền, công nợ | Chưa làm | Thiếu payment và allocation. |
| FR-11 thu chi, đối soát | Chưa làm | Thiếu sổ quỹ, đối soát và đóng kỳ. |
| FR-12 sửa chữa | Chưa làm | Chỉ có trạng thái khả dụng, chưa có phiếu sửa. |
| FR-13 dashboard, báo cáo | Chưa làm | Có tổng dãy/phòng, chưa có báo cáo từ sổ nghiệp vụ. |
| FR-14 công việc, nhắc | Chưa làm | Thiếu tác vụ và thông báo. |
| FR-15 nhập liệu, sao lưu | Chưa làm | Có seed, chưa có import đối chiếu hoặc diễn tập restore. |
| FR-16 offline | Chưa làm | Chưa có outbox và xử lý xung đột. |
| FR-17 quản trị, audit | BLOCKED | Phụ thuộc nền tảng và nghiệm thu quyền/audit. |
| FR-18 trải nghiệm | Đang làm | Có lớp dựng W01/W05/A03/A04 từ thiết kế. Nhiều số liệu và thao tác vẫn chỉ là mẫu; chưa đủ trạng thái và UAT. |
| Local Compose | Có triển khai | PostgreSQL, Web, Backend, S3Mock, seed và workflow ARM64. Không thay thế nghiệm thu trên thiết bị. |

## Slice đọc tổng hợp dãy

- FR-02, BR-01, UF04, TC02/TC03/TC36. API GET /rows trả số phòng theo trạng thái thuê và số phòng EMPTY + READY. Tổng đếm lấy từ database, gồm cả dãy chưa có phòng.
- Web W01 hiển thị tổng số dãy, phòng có người và phòng trống từ API. Mobile A03 cung cấp nhãn số phòng theo API cho trình đọc màn hình. Ô tiền trọ còn thiếu chưa có nguồn dữ liệu nên hiển thị chưa có dữ liệu khi chạy thực.
- Không cần migration mới vì chỉ tổng hợp các cột hiện có. Không thay đổi quy tắc trạng thái.
- Các trường tài chính chưa có nguồn nghiệp vụ. Phần đọc phòng W05/A04 đã nối API, còn tìm tên/điện thoại, QR và xác minh UI theo Figma. Slice này chưa được nghiệm thu trọn vẹn.
- Chỉ dùng dữ liệu demo. Authentication và RBAC vẫn BLOCKED. Không mở luồng ghi quản trị để thay thế. Gate 1 và Gate 2 chưa hoàn thành.


## Checkpoint tra cứu phòng

- W05/A04 lấy danh sách, trạng thái thuê và khả dụng từ API demo. Có tra mã, chọn dãy, lọc độc lập, chọn phòng, chuyển trang và sơ đồ thu nhỏ. Web dùng biểu mẫu lọc, Mobile dùng hộp thoại và nút lọc.
- Không thay đổi schema hoặc migration. GET /rooms dùng hợp đồng hiện có. Số liệu tài chính và hồ sơ thuê chưa có nguồn sẽ không được coi là dữ liệu thực.
- CI bổ sung kiểm thử Web và Flutter, cùng ảnh render từ dữ liệu demo. Đã xem ảnh CI W05/A04 và sửa lỗi font của Flutter test. Font động dùng Be Vietnam Pro theo metadata thiết kế. Xác nhận thị giác Figma vẫn BLOCKED do phiên MCP không có quyền đọc file. Bộ lọc và state mới cần đối chiếu khi quyền được cấp.
- Còn thiếu tìm tên/điện thoại, QR, hồ sơ và lịch sử khách, các luồng ghi quản trị. Authentication/RBAC và Gate 1 vẫn BLOCKED. Chưa nghiệm thu Gate 2.


## Kiểm tra lại Figma MCP

- create_session trả lỗi Unknown tool. Chưa xác minh được quyền đọc file bằng MCP trong phiên này. Không thay đổi W05/A04 hoặc API.
- Bổ sung kiểm thử hợp đồng đọc 800 phòng, 8 dãy, mọi tổ hợp trạng thái thuê và khả dụng, tổng lọc, tìm mã và phân trang. Kiểm thử dùng SQLite và dữ liệu tổng hợp, không thay thế nghiệm thu PostgreSQL hoặc UAT.
- Gate 2 chưa nghiệm thu. Authentication và RBAC giữ BLOCKED.

## Checkpoint tham chiếu ảnh thiết kế

- Chưa thấy `docs/design/web/` và `docs/design/mobile/` trong workspace hoặc
  nhánh PR #1. Chưa đối chiếu được ảnh gốc và chưa nghiệm thu giao diện.
- Bổ sung kiểm tra thao tác chọn phòng, phân trang, lọc và trạng thái rỗng
  cho Web, cùng kiểm tra chọn và xem chi tiết trên Mobile. Kết quả chạy CI
  cần được xác minh trên commit tương ứng.
- Font chính xác, token, component, icon gốc, responsive và các trạng thái
  tương tác chưa thể xác minh. Xem DESIGN_HANDOFF.md để biết phần cần xác nhận.
- Không đổi API, database hoặc nghiệp vụ. Authentication/RBAC vẫn BLOCKED.
