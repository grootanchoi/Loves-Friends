# Love & Friend

Ứng dụng Flutter/Dart bằng tiếng Việt để khám phá hồ sơ, hẹn hò, kết bạn và trò chuyện sau khi tương hợp. Dự án có sẵn Android, iOS và Web.

## Chạy thử

Dự án được phát triển với Flutter 3.50.4 và Dart 3.14.4. Trong thư mục dự án, mở máy ảo Android hoặc kết nối điện thoại rồi chạy:

```sh
flutter pub get
flutter run
```

Để chạy trong Chrome, dùng `flutter run -d chrome`. Để biên dịch iOS, mở dự án trên macOS với Xcode.

Khi chưa cấu hình Supabase, ứng dụng mở thẳng màn hình khám phá với sáu hồ sơ mẫu. Vuốt phải để thích, vuốt trái để bỏ qua hoặc dùng các nút bên dưới ảnh. Nhấn **Thích** trên hồ sơ Minh Anh để thử luồng tương hợp và gửi tin nhắn đầu tiên. Mục **Kết nối** chứa danh sách tương hợp và hồ sơ đã lưu. Chạm ảnh đại diện để chỉnh sửa hồ sơ của bạn.

Chế độ mẫu lưu hồ sơ cá nhân, bộ lọc, lựa chọn và nội dung trò chuyện trên thiết bị. Các nhân vật là hư cấu. Khoảng cách minh họa thuộc dữ liệu mẫu.

## Kết nối các tài khoản thật

1. Tạo một dự án Supabase và bật đăng nhập bằng email/mật khẩu.
2. Trong SQL Editor của dự án mới, chạy toàn bộ [supabase/schema.sql](supabase/schema.sql) một lần. Tập lệnh tạo bảng hồ sơ, lượt chọn, tương hợp, tin nhắn, bucket ảnh và quyền truy cập.
3. Sao chép **Project URL** và **Publishable key** của dự án. Ứng dụng khách chỉ cần khóa công khai.
4. Chạy ứng dụng bằng lệnh sau, thay hai giá trị bằng cấu hình của bạn.

```sh
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Trên hai thiết bị hoặc hai phiên trình duyệt độc lập, tạo hai tài khoản. Nếu dự án bật xác nhận email, mở thư xác nhận rồi quay lại đăng nhập. Hoàn thành hồ sơ, chọn cùng chế độ khám phá và nhấn thích lẫn nhau. Tương hợp xuất hiện ở mục **Kết nối**. Trò chuyện đang mở kiểm tra tin nhắn mới mỗi 4 giây. Danh sách hồ sơ và tương hợp cập nhật mỗi 8 giây. Ảnh đại diện được lưu trong bucket công khai. Bộ lọc khu vực so sánh thành phố người dùng tự nhập.

## Đóng gói và kiểm tra

```sh
flutter analyze
flutter test
flutter build apk --release
```

APK được tạo tại `build/app/outputs/flutter-apk/app-release.apk`. Lệnh đóng gói mặc định tạo bản trải nghiệm. Để đóng gói bản kết nối Supabase, truyền hai tham số `--dart-define` như khi chạy. Cấu hình Android hiện dùng khóa ký phát triển để cài thử. Khi phát hành qua cửa hàng ứng dụng, cấu hình khóa ký của chủ ứng dụng.

## Thành phần chính

| Tệp | Chức năng |
| --- | --- |
| lib/main.dart | Khởi động, điều hướng, tương hợp |
| lib/discovery.dart | Vuốt hồ sơ, bộ lọc, chế độ khám phá |
| lib/account.dart | Đăng ký, đăng nhập, chỉnh sửa hồ sơ và ảnh |
| lib/social.dart | Hồ sơ đã lưu, danh sách kết nối, hội thoại |
| lib/store.dart | Dữ liệu cục bộ và giao tiếp với Supabase |
| lib/models.dart | Kiểu dữ liệu và hồ sơ mẫu |
| lib/design.dart | Kiểu chữ, màu sắc và thành phần giao diện |

Ảnh minh họa từ Pexels. Mã số trong tên tệp ảnh tương ứng với mã ảnh trên Pexels, ví dụ [ảnh chân dung đầu tiên](https://www.pexels.com/photo/1382731/). Phông chữ Lora và DM Sans đi kèm giấy phép trong `assets/fonts/`.
