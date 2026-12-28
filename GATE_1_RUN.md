# Gate 1 — Hướng dẫn chạy

## Docker Compose

Mở terminal tại thư mục chứa compose.yaml

```sh
docker compose up --build -d
docker compose exec backend alembic upgrade head
docker compose exec backend python -m app.seed
docker compose exec backend python -m app.seed
docker compose exec -e TEST_POSTGRES=1 backend pytest -q
```

Mở http://localhost:3000 và http://localhost:8000/docs. Seed tạo 8 dãy và 800 phòng mẫu. Dừng bằng `docker compose down` để giữ volume.

## Chạy riêng

Cần PostgreSQL và DATABASE_URL trong môi trường. Ví dụ local có trong .env.example. Từ thư mục dự án

```sh
cd apps/backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
alembic upgrade head
APP_ENV=dev python -m app.seed
uvicorn app.main:app --reload
```

Ở terminal khác

```sh
cd apps/web
npm install
npm run typecheck
npm run build
npm run dev
```

## Mobile

Cần Flutter SDK 3.29.3. Từ apps/mobile tạo runner bằng `flutter create --platforms=android,ios --project-name rental_mobile .` rồi chạy `flutter pub get`, `flutter analyze`, `flutter test`. Sao lưu thay đổi trong thư mục trước khi tạo runner. Android emulator có thể dùng `flutter run --dart-define=API_URL=http://10.0.2.2:8000/api/v1` khi API local đang chạy.

## Lưu ảnh mẫu

Sau migration, cấu hình IMAGE_BUCKET và S3_ENDPOINT nếu dùng dịch vụ S3 tương thích đã có. Từ apps/backend

```sh
python -m app.image_cli import /duong-dan/anh-mau.png
python -m app.image_cli export 1 /duong-dan/anh-xuat.png
```

Lệnh nhập trả ID bản ghi. Nếu ghi database thất bại sau khi tải ảnh, object có thể còn tồn tại. CI dùng Moto để mô phỏng S3. Luồng tải ảnh qua giao diện và kiểm tra S3 thực còn thiếu.

## Kiểm thử và phạm vi

Workflow .github/workflows/gate1.yml chạy Backend với PostgreSQL 17, migration từ 001 lên head, seed hai lần và pytest. Web chạy typecheck và build. Mobile tạo runner tạm để chạy analyze và widget test.

Web dùng bố cục thanh bên theo W01 và danh sách dãy từ API. Mobile tham chiếu A02, có trạng thái tải và thử lại khi mở danh sách dãy. Chưa xác minh đầy đủ token và tài sản hình khu trọ trong Figma.

Gate 1 chưa đạt nghiệm thu. Đăng nhập, phân quyền và luồng tải ảnh qua giao diện còn thiếu. Chỉ sử dụng dữ liệu giả. Kết quả mỗi lượt CI nằm trong mục Actions của PR.
