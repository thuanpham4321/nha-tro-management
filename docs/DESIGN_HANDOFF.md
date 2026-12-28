# Design handoff — Figma Onboarding

## Liên kết thiết kế mới do PO gửi

[Onboarding](https://www.figma.com/design/BNA9RsSghgHHMaKXZgmOPX/Onboarding?node-id=154-262) là file tham chiếu mới. Đã mở được canvas trang 17 và thấy tổng quan Web/Mobile. Figma yêu cầu đăng nhập để inspect. Chưa xác minh token và từng frame của file này. Các ID và liên kết bên dưới thuộc file bàn giao cũ, cần xác minh lại trước khi dùng cho UI.

Nguồn: [Onboarding / trang 17](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=154-262&t=m67IiBmZsJ4yhSaE-1). Page 154:262 — “17. Bấm trên hình, app cho ba mẹ”. Đọc metadata thực tế 28/12/2026, 36 A + 22 W top-level frames; component frame 154:300, quy tắc/đối chiếu 164:2865; các artwork hình gốc 154:409–414. Không sửa Figma. Metadata xác nhận tên/kích thước/ID, chưa kiểm tra screenshot từng frame, interactions, token và màu/font; khi code từng frame cần đọc design context + screenshot, trích assets hợp lệ, xác minh text và state. Không tự suy đoán visual chính xác. Các screen khác ngoài page chưa được audit.

## Mapping node trực tiếp
Mobile frames 393×852; Desktop 1440×1024 (kích thước canvas, không phải giới hạn responsive).
| ID | Tên màn hình thực tế | Figma node |
|---|---|---|
| A01 | Mở khóa bằng mã PIN | [158:327](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-327) |
| A02 | Trang chủ | [158:392](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-392) |
| A03 | Phòng trọ, chọn dãy trên hình | [159:531](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-531) |
| A04 | Chọn phòng trên hình dãy A | [158:552](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-552) |
| A05 | Phòng A012, bấm lên vật | [158:758](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-758) |
| A06 | Tìm phòng trọ | [158:816](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-816) |
| A07 | Ghi nợ, bước 1 chọn phòng | [158:876](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-876) |
| A08 | Ghi nợ, bước 2 bấm món trên kệ | [158:944](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-944) |
| A09 | Ghi nợ, bước 3 xem lại | [158:1030](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1030) |
| A10 | Đã lưu ghi nợ | [158:1095](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1095) |
| A11 | Nói để ghi nợ | [158:1146](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1146) |
| A12 | Xác nhận lời nói | [158:1229](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1229) |
| A13 | Ghi điện nước, chọn dãy | [159:611](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-611) |
| A14 | Điện nước phòng A012 | [158:1341](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1341) |
| A15 | Chụp công tơ điện | [158:1407](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1407) |
| A16 | Kiểm tra số máy đọc | [158:1441](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1441) |
| A17 | Số lạ, hỏi lại | [158:1485](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1485) |
| A18 | Đã lưu, sang phòng kế | [158:1548](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=158-1548) |
| A19 | Thu tiền, chọn phòng | [160:792](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=160-792) |
| A20 | Thu tiền phòng A012 | [160:859](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=160-859) |
| A21 | Thu tiền mặt | [159:805](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-805) |
| A22 | Thu bằng chuyển khoản | [159:869](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-869) |
| A23 | Phiếu thu | [159:921](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-921) |
| A24 | Quét mã phòng | [160:923](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=160-923) |
| A25 | Không quét được mã | [159:1010](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1010) |
| A26 | Sổ ghi chép phòng A012 | [159:1068](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1068) |
| A27 | Lịch sử theo ngày | [159:1137](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1137) |
| A28 | Sửa ghi nhầm | [159:1216](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1216) |
| A29 | Nhận khách, chọn phòng trống | [159:1272](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1272) |
| A30 | Nhận khách, thông tin | [159:1355](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1355) |
| A31 | Nhận khách, tiền cọc và chỉ số | [159:1414](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1414) |
| A32 | Đã nhận khách | [159:1477](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1477) |
| A33 | Tài khoản | [159:1525](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1525) |
| A34 | Chờ gửi khi mất mạng | [159:1595](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1595) |
| A35 | Chưa lưu, cần xem lại | [159:1663](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1663) |
| A36 | Nhắc ghi trùng | [159:1710](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=159-1710) |
| W01 | Khu trọ, bấm dãy trên hình | [160:958](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=160-958) |
| W02 | Dãy A, tiền trọ | [161:1199](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=161-1199) |
| W03 | Dãy A, tiền quán | [161:1552](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=161-1552) |
| W04 | Dãy A, điện nước | [161:1898](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=161-1898) |
| W05 | Dãy A, phòng trống | [161:2237](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=161-2237) |
| W06 | Phòng A012, bấm lên vật | [160:2548](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=160-2548) |
| W07 | Đối chiếu ảnh công tơ | [161:2572](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=161-2572) |
| W08 | Đối soát cuối ngày | [163:2258](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-2258) |
| W09 | Cảnh báo bất thường | [163:2542](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-2542) |
| W10 | Nhật ký thao tác | [162:2162](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-2162) |
| W11 | Sao lưu và đồng bộ | [161:3543](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=161-3543) |
| W12 | Phân quyền | [162:2448](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-2448) |
| W13 | Lộ trình chuyển sổ giấy | [163:8248](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-8248) |
| W14 | Nhập nợ từ trang sổ | [162:2717](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-2717) |
| W15 | Hóa đơn tháng 12 | [163:2716](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-2716) |
| W16 | Còn thiếu, bấm dãy để lọc | [163:3015](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-3015) |
| W17 | Báo cáo tháng | [162:3521](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-3521) |
| W18 | In mã phòng | [163:3307](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-3307) |
| W19 | Cài đặt app cho ba mẹ | [163:3521](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=163-3521) |
| W20 | Thu tiền phòng A012 | [162:4092](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-4092) |
| W21 | Tìm phòng hoặc khách | [162:4262](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-4262) |
| W22 | Đăng nhập | [162:4464](https://www.figma.com/design/yBBlQk0r0F172sOeM1PrHu/Onboarding?node-id=162-4464) |

## Mapping nghiệp vụ và thiết kế
- FR-01 / UF01: A01/A33, W22/W12/W19. PIN 4 số trong Figma chỉ là local device unlock sau auth mạnh; không dùng làm mật khẩu server; Apple/Android biometric via platform; timeout/retry/lockout, không dùng chung mã. “Không phải Má Tư” đổi account, yêu cầu sign-in thật.
- FR-02 / UF02 / UF04: A03–A06 và A24–25, W01–06/W18/W21. Visual-first: sơ đồ khu/dãy/phòng trên hình, tap vật thể vào nghiệp vụ; hiển thị mã và label lớn, trạng thái text, hỗ trợ danh sách/tìm kiếm thay thế; ảnh theo file thiết kế, schematic không giả định hình ảnh khu thực tế chính xác. QR/mã phòng có fallback nhập tay. Hình ảnh không phải bằng chứng trạng thái.
- FR-08 / UF08–09: A07–12, W03/W14. Chọn phòng → bấm món trên kệ hoặc nhập nhanh số tiền → xem lại → lưu. Kệ món dùng danh mục đơn giản, không ép quản lý tồn kho. Nhập giọng nói A11–12 tùy tích hợp, nút fallback nhập tay. Không ghi nợ tự động chỉ từ nhận diện lời nói.
- FR-07 / UF07: A13–18, W04/W07/W09: chọn dãy, chỉ số phòng, chụp ảnh, OCR candidate (nếu có), xác nhận số lạ, lưu & phòng kế; proof private; trạng thái ảnh pending. OCR thật P2 hoặc kích hoạt có adapter/test; nếu chưa có hiển thị manual rõ ràng.
- FR-09/10/11: A19–23, A26, W02/W08/W15/W16/W20: Thu tiền, chọn khoản, cash/bank, receipt, nợ cũ; không xác nhận bank chỉ vì có ảnh. W15 batch + lỗi/preview cần phát triển theo rule; W08 đối soát thực thu, tiền cọc, expense và chuyển quỹ.
- FR-03/04/05: A29–32, W05/W06/W21: nhận khách và chỉ số; các flow gia hạn/chuyển/trả và quyết toán chưa có frame tên rõ trong page này, bổ sung bằng pattern hiện có để PO duyệt, không tuyên bố đã có thiết kế.
- FR-15/16/17: A27–28, A34–36, W10–14/W19: sổ ghi chép, sửa ghi nhầm qua correction, chờ gửi, chưa lưu, trùng, audit, backup, phân quyền, chuyển sổ giấy. W11 không chỉ nút giả backup: status phải từ job thực.
- FR-13: W01/W17; FR-12/14: sự cố, task/notification cần thêm state/screens nếu chưa thấy trong file. Báo cáo và KPI phải từ API. Các menu đề xuất trong PRD không thay thế navigation Figma: W component Menu 17 có 9 trạng thái (Khu trọ, Dãy phòng, Điện nước, Đối soát, Còn thiếu, Cảnh báo, Nhật ký, Báo cáo, Cài đặt); Mobile Thanh tab 17 có Trang chủ, Phòng trọ, Lịch sử, Tài khoản. Ưu tiên này thay cho navigation gợi ý PRD; module còn lại điều hướng qua contextual actions/tabs, xin PO nếu cần thêm menu.

## UX specification
- Giữ phong cách/tokens của page 17; derive màu/font/spacing từ inspect thực tế, không ép palette mặc định trước khi đọc. Metadata: Nút app cao 58px, web 42px, tab bar app 393×95, icon chuẩn 24px; home quick action 96px; ưu tiên tái sử dụng component 154:300.
- Simple Mode: rõ “Ghi nợ tiền quán”, “Thu tiền trọ”, “Ghi điện nước”, “Tìm phòng trọ”, “Nhận khách mới”, “Xem sổ ghi chép”. Text 18–20px/dp mục tiêu, heading 24–28, số tiền 28–36, touch ≥48dp mục tiêu 52–60. Hỗ trợ font scale 200%, safe area, numeric keypad; không chỉ dùng màu/icon. Điều hướng theo ngữ cảnh, xác nhận có tên phòng/khách/số tiền. Buttons không dùng placeholder giả.
- Trạng thái offline: “Đã lưu trên máy, chờ gửi”, “Đã lưu lên hệ thống”, “Chưa lưu, cần xem lại”; không in phiếu thu chính thức khi chưa server commit. Lỗi giữ dữ liệu nhập; quay lại không mất draft; warning nếu room/tenant đổi.
- Web: filter dãy và kỳ dùng chung, danh sách phân trang 20–50, sticky table headers, filter count cùng API, drill-down theo scope. Dữ liệu tài chính show VND và kỳ rõ; không dùng demo numbers làm actual. Print receipt, export CSV/XLSX đúng quyền.
- Accessibility: contrast, keyboard focus, label form, screen reader, logical navigation, responsive text wrapping; scan camera permissions, denied fallback.
- UI chưa thấy: empty/loading/error/permission/retry/batch partial/adjustment/refund/transfer/opening import detail; tạo bằng pattern Figma rồi PO signoff. Thiết kế thật lấy từng node get_design_context trước coding, chụp đối chiếu Web/Mobile, ghi link/FR/TC vào PR. Không nhúng toàn bộ screenshot làm UI.


## Nguồn ảnh tham chiếu mới

Theo xác nhận của PO, dùng ảnh gốc trong `docs/design/web/` và
`docs/design/mobile/` cùng tài liệu này để đối chiếu. Tại lần kiểm tra này,
chưa tìm thấy hai thư mục trong workspace hoặc nhánh PR #1. Chưa thể xác minh
W05/A04 theo ảnh gốc. Cần bổ sung ảnh vào nhánh PR hoặc cung cấp đường dẫn
đến bộ ảnh. Không gọi Figma MCP khi công cụ không khả dụng.

Ngay cả khi có ảnh raster, cần xác nhận thêm font và weight chính xác, token
màu, kích thước và spacing theo đơn vị thiết kế, nguồn icon/ảnh gốc, biến thể
component, breakpoint, trạng thái focus/disabled/loading/error và luồng tương
tác không xuất hiện trong ảnh. Không dùng ảnh chụp làm giao diện ứng dụng.
