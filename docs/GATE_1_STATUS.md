# Gate 1

Authentication và RBAC đang BLOCKED theo quyết định của PO. Các yêu cầu FR-01, FR-17, BR-19 và NFR-01 vẫn có hiệu lực trong Developer Package.

| Hạng mục | Trạng thái |
|---|---|
| PostgreSQL, migration, seed 800 phòng | Có triển khai và kiểm thử CI |
| Web và Mobile | Khung theo W01 và A02, còn thiếu tài sản hình và đối chiếu token |
| Lưu ảnh S3 | Có lớp lưu, metadata và lệnh nhập xuất |
| S3 | CI mô phỏng bằng Moto, có kiểm thử kết hợp PostgreSQL |
| Authentication, RBAC | BLOCKED |
| Tải ảnh qua giao diện | Chưa hoàn tất |
| Gate 1 | Chưa nghiệm thu |

Chỉ dùng dữ liệu demo. Chưa có phê duyệt chuyển Gate 2 hoặc triển khai production.
