# Chạy local trên MacBook M3 Pro

## Chuẩn bị

1. Cài Docker Desktop cho Apple Silicon và mở ứng dụng.
2. Mở Terminal trong thư mục chứa `compose.yaml`.
3. Kiểm tra máy đang chạy ARM64 bằng `uname -m`. Kết quả mong đợi là `arm64`.
4. Tạo cấu hình local bằng lệnh dưới đây. Nếu đã có `.env`, giữ file hiện có.

```sh
cp -n .env.example .env
docker version
docker compose version
docker compose config --quiet
```

## Khởi động

```sh
docker compose up --build -d
docker compose ps
docker compose logs init
```

Compose dùng Adobe S3Mock cho lưu trữ demo tương thích một phần API S3. Service init tạo bucket, chạy migration và seed 8 dãy A–H với 800 phòng. Chờ init kết thúc với mã 0 và backend báo healthy.

## Địa chỉ

- Web http://localhost:3000
- Backend API http://localhost:8000/docs
- Health http://localhost:8000/api/v1/ready
- S3Mock không có console web
- S3 endpoint http://localhost:9090

Các giá trị trong `.env.example` dành cho demo local. Chỉ sử dụng dữ liệu giả.

## Kiểm tra

```sh
docker compose exec backend python -m app.local_smoke
docker compose exec backend python -m app.seed
docker compose exec backend python -m app.local_smoke
docker compose exec -e TEST_POSTGRES=1 backend pytest -q
```

Smoke test kiểm tra API, số phòng và vòng lưu đọc qua S3. Workflow Local ARM64 Compose chạy trên máy ARM64 của GitHub Actions khi PR thay đổi các file liên quan. Kết quả trên Linux ARM64 giúp kiểm tra image và build. Trên macOS vẫn cần chạy các lệnh trên để xác nhận Docker Desktop và hiệu năng thực tế.

## Dừng và chạy lại

```sh
docker compose down
docker compose up -d
```

Volume PostgreSQL và S3Mock được giữ lại khi dừng. Khi thay source, chạy `docker compose up --build -d`.

## Khi gặp lỗi

- Cổng 3000, 8000, 9090 hoặc 5432 đã có ứng dụng dùng thì kiểm tra bằng `docker compose ps` và xem log.
- Xem `docker compose logs init` nếu backend chưa khởi động.
- Xem `docker compose logs db storage backend web` để tìm lỗi kết nối hoặc build.
- Nếu thay giá trị trong .env sau khi PostgreSQL đã có dữ liệu, tài khoản trong volume vẫn giữ giá trị lúc tạo. Khôi phục cấu hình local tương ứng trước khi chạy lại.

Authentication và RBAC đang BLOCKED. Gate 1 chưa nghiệm thu. Môi trường này dành cho thử nghiệm local với dữ liệu demo.


## Kiểm tra tổng hợp dãy

Sau khi Compose đã chạy, dùng lệnh sau để xem số phòng theo trạng thái của từng dãy.

```sh
curl -fsS http://localhost:8000/api/v1/rows
```

Mở http://localhost:3000 để xem tổng quan từ API. Trong Mobile, vào Phòng trọ
để mở sơ đồ dãy A. Nhãn hỗ trợ đọc màn hình cung cấp số phòng theo API. Các số liệu tài chính trên frame chưa
tích hợp vẫn là mẫu thiết kế, chưa dùng để đối soát.


## Thử tra cứu phòng

Mở Web, chọn một dãy trên sơ đồ. Nhập mã hoặc chọn trạng thái thuê và
khả dụng, sau đó bấm Lọc phòng. Chọn ô phòng hoặc ô trong sơ đồ thu nhỏ
để xem trạng thái. Có thể xóa bộ lọc và chuyển trang.

Trên Mobile, mở Phòng trọ, chọn dãy hoặc Tìm phòng. Dùng nút lọc trên
màn hình dãy để đổi điều kiện. Dùng Phòng trước và Phòng sau để chuyển
trang. Chỉ dùng dữ liệu demo. Chưa có hồ sơ thuê và công nợ thực.
