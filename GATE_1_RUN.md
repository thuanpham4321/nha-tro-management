# Chạy Gate 1 tại máy cá nhân

## Docker
Cài Docker có Compose, sau đó mở thư mục chứa compose.yaml.

```sh
docker compose up --build -d
docker compose exec backend alembic upgrade head
docker compose exec backend python -m app.seed
docker compose exec backend pytest -q
```

Mở http://localhost:3000 và http://localhost:8000/docs. API cung cấp health và ready tại /api/v1. Dữ liệu demo có 8 dãy, 800 phòng trống. Seed chạy lại không nhân đôi phòng. Dừng bằng `docker compose down` để giữ dữ liệu.

## Web và API chạy riêng
Cần PostgreSQL local và đặt DATABASE_URL theo .env.example trong shell. APP_ENV=dev cho phép seed giả.

```sh
cd apps/backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
alembic upgrade head
APP_ENV=dev python -m app.seed
uvicorn app.main:app --reload
```

Ở terminal khác chạy từ thư mục dự án

```sh
cd apps/web
npm install
npm run typecheck
npm run dev
```

## Mobile
Cần Flutter SDK. Khung Dart nằm trong apps/mobile. Sau khi cài SDK, tạo runner nền tảng bằng `flutter create --platforms=android,ios --project-name rental_mobile .` trong apps/mobile, rồi chạy `flutter pub get`, `flutter analyze`, `flutter run`. Runner cần được tạo trên máy có SDK; iOS cần Xcode.

## Kiểm tra
Trong apps/backend đã cài requirements, chạy `pytest -q`. Test seed dùng SQLite cho kiểm tra số lượng cơ bản. Cần xác nhận migration và API trên PostgreSQL bằng Docker theo lệnh trên. Web dùng npm run typecheck và npm run build.

## Phạm vi hiện tại
Khung Web hiển thị danh sách dãy và phòng từ API. Mobile mới có màn hình khởi đầu, chưa đối chiếu đầy đủ Figma. Đăng nhập, phân quyền, object storage, CI và các kiểm tra tích hợp PostgreSQL còn thiếu. Chỉ dùng local với dữ liệu giả. Gate 1 chưa đủ điều kiện nghiệm thu.

## Cập nhật Gate 1

Workflow .github/workflows/gate1.yml chạy khi push, pull request hoặc chạy thủ công trên GitHub Actions. Backend dùng PostgreSQL 17, migration và seed hai lần. Web chạy typecheck và build. Mobile tạo runner tạm, chạy analyze và widget test. Workflow cần được chạy trên GitHub để có kết quả thực tế.

ImageStore là lớp lưu và đọc ảnh qua S3 API, nhận IMAGE_BUCKET và S3_ENDPOINT từ môi trường. Chưa nối vào luồng tải ảnh hay Compose. Chưa xác minh với dịch vụ S3 thực.

## Giới hạn kiểm chứng

Máy hiện không có docker hoặc flutter trong PATH. Cài Python dependencies qua index mặc định và PyPI đều thất bại với thông báo không tìm thấy phiên bản FastAPI. Chỉ kiểm tra cú pháp Python thành công. Chưa có kết quả pytest, PostgreSQL, Web build hoặc Flutter. Chưa chạy GitHub Actions.

## Đối chiếu Figma

Gate 1 hiện có khung Web danh sách dãy và phòng, Mobile có trang khởi đầu. W01/W22 và A01/A02 chưa được triển khai đủ theo thiết kế. Màu sắc và bố cục chưa được xác minh bằng token và ảnh từng frame. Cần hoàn thiện phần đăng nhập và phân quyền theo FR-01/17, tích hợp lưu ảnh, runner và kiểm chứng thực tế trước nghiệm thu Gate 1.

## Cập nhật giao diện và CI

Web hiển thị dãy và số phòng từ API theo bố cục thanh bên của W01. Khi chưa có tài sản hình khu trọ, màn hình dùng danh sách dãy. Mobile dùng bố cục A02 với các thao tác chưa triển khai được vô hiệu hóa. Nút tìm phòng mở danh sách dãy từ API. Dùng `--dart-define=API_URL=http://10.0.2.2:8000/api/v1` cho Android emulator khi chạy API local. Thiết bị khác cần địa chỉ API có thể truy cập.

CI lần đầu có lỗi Flutter do thiếu flutter_lints trong runner được tạo tạm. Đã bổ sung dependency. Cần chờ lần chạy tiếp theo để xác nhận.

## Lưu ảnh mẫu

Sau khi chạy migration, cấu hình IMAGE_BUCKET và tùy chọn S3_ENDPOINT cho ứng dụng sử dụng dịch vụ S3 tương thích đã có. Từ apps/backend chạy

```sh
python -m app.image_cli import /duong-dan/anh-mau.png
python -m app.image_cli export 1 /duong-dan/anh-xuat.png
```

Lệnh import trả ID bản ghi. Metadata được lưu trong PostgreSQL. Test dùng Moto để mô phỏng S3, chưa thay thế kiểm tra với dịch vụ S3 thực. Nếu ghi database thất bại sau khi tải ảnh, object có thể còn tồn tại và cần được đối soát. Luồng tải ảnh qua giao diện và quyền truy cập chưa triển khai.
