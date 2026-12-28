# Decision register — phiên bản 1.0
C = đã xác nhận; P = đề xuất chờ xác nhận; B = phải chốt trước production. Tất cả P/B có thể mô phỏng trong development với seed; không dùng mặc định demo cho giao dịch thật.

| ID | Trạng thái | Quyết định | Đề xuất / câu hỏi cho PO |
|---|---|---|---|
| D01 | C | 8 dãy × 100 phòng | A001–H100 mã dự kiến, xác nhận có mã giấy khác không |
| D02 | C | Nội bộ gia đình, không public | Không signup khách; một chủ sở hữu, nhiều thành viên |
| D03 | C | Phòng không nội thất | Không phân hệ tài sản nội thất/khách sạn/SaaS thương mại |
| D04 | C | Khoản thu | Trọ, điện, nước, rác, quán mua thiếu |
| D05 | P/B | Kỳ thu | Lịch tháng cố định theo dãy hoặc hợp đồng; hỏi thu trước/sau, ngày ghi/đến hạn |
| D06 | P/B | Kỳ đầu/cuối | Theo thỏa thuận: đủ tháng hoặc pro-rata theo số ngày thực tế inclusive/exclusive được thống nhất; xem preview |
| D07 | P/B | Đơn giá | Điện theo meter; nước theo meter/người/phòng; rác theo phòng/người; không xác nhận giá hợp pháp từ demo |
| D08 | P/B | Quán | MVP nhập nội dung và số tiền, có thể nhiều dòng; thu ngay/thiếu/trả riêng hoặc gộp. Tồn kho/giá vốn chỉ khi có nhu cầu |
| D09 | P/B | Phân bổ tiền | Mặc định khoản cũ nhất đến hạn, có thể chọn khoản cụ thể trước xác nhận; khoản dư giữ credit riêng |
| D10 | P/B | Cọc | Giữ phòng có/không; cọc hợp đồng; hoàn/khấu trừ theo thỏa thuận và xác nhận. Không auto phạt |
| D11 | P/B | Ảnh | Điện/nước có ảnh, cho phép ngoại lệ ghi lý do và duyệt; chính sách giữ ảnh và dung lượng cần chốt |
| D12 | P/B | Vai trò | Owner, Manager, Meter Reader, Cashier, Shop Clerk; scope theo dãy; có thể kiêm vai |
| D13 | P/B | Hóa đơn | Phiếu tính tiền nội bộ không giả định hóa đơn thuế điện tử; yêu cầu pháp lý/thuế/cư trú cần chuyên gia xác nhận |
| D14 | P/B | Đối soát | MVP tiền mặt/CK + chứng từ + xác nhận tay; ngân hàng tự động, VietQR, Zalo qua tích hợp được cấp quyền |
| D15 | P/B | Hosting | VPS hoặc server nhà; VPN/private gateway, NAS backup; số thiết bị và internet thực tế |
| D16 | P/B | Dữ liệu giấy | Ngày cutover, mã phòng thật, số dư từng hợp đồng/khoản nợ, chỉ số đầu, cọc, đối chiếu 2 người |
| D17 | P/B | UX | Chế độ đơn giản do tài khoản chọn; test với ba mẹ; chữ lớn 18–20px và vùng bấm 52–60px là mục tiêu |
| D18 | P/B | Đồng bộ | Offline ghi nháp chỉ số/quán; xác nhận payment offline là chờ đồng bộ, không coi đã ghi sổ đến server commit |
| D19 | P/B | Platform | Android ưu tiên nếu gia đình dùng Android; iOS/PWA tùy thiết bị thực tế; không phát hành public |
| D20 | P/B | Lưu trú/CCCD | Thu tối thiểu thông tin, quyền hạn, thời hạn giữ và xuất hồ sơ cần xác minh; không tự gửi cơ quan |
| D21 | P/B | Báo cáo | Phân biệt phải thu, thực thu, tiền cọc, quán, chi phí, chuyển quỹ. Lợi nhuận chỉ khi có quy tắc ghi nhận chi phí/giá vốn |
| D22 | P/B | Targets | RPO ≤24h, RTO ≤4h, 10 concurrent users, p95 API read ≤500ms ở staging; benchmark và xác nhận |
| D23 | C/P | Figma | URL người dùng đã xác nhận, metadata trang 17 đã kiểm tra 58 màn hình. Token, screenshot, interactions và trạng thái thiếu cần xác minh trước code UI |
| D24 | P/B | Điều chỉnh/hạn mức | Ai duyệt điều chỉnh, hoàn tiền, xóa nháp; hạn mức nợ quán cảnh báo mềm hoặc chặn theo cấu hình |

## Quy tắc chốt
PO xác nhận bằng ADR: ID, quyết định, lý do, ngày hiệu lực, phạm vi, migration/test liên quan. Mọi thay đổi hồi tố giá hoặc giao dịch đã posted đều phải qua nghiệp vụ điều chỉnh, không sửa dữ liệu trực tiếp.
