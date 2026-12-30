# Love & Friend

Ứng dụng kết bạn và hẹn hò xây dựng bằng **Flutter/Dart** (Android, iOS, Web) và **Supabase** (PostgreSQL + RLS + Realtime + Storage Private + Edge Functions). Ứng dụng dùng Supabase khi chạy với cấu hình môi trường; chế độ demo offline chỉ bật khi được yêu cầu rõ ràng.

## Kiến trúc hệ thống

```mermaid
flowchart LR
  UI["Features UI (auth, discovery, connections, chat, profile, safety)"]
  RP["Riverpod State (SessionNotifier, ChatController)"]
  IF["Repository Interfaces (Auth, Profile, Discovery, Match, Chat, Bookmark, Safety, NotificationSettings)"]
  DEMO["Demo Repositories (SharedPreferences + File ảnh cục bộ)"]
  SUPA["Supabase Repositories (RPC + Realtime + Private Storage)"]
  DB["PostgreSQL + RLS + PostGIS + Edge Functions (delete-account, send-push)"]

  UI --> RP
  RP --> IF
  IF --> DEMO
  IF --> SUPA
  SUPA --> DB
```

- Chọn chế độ **Demo** hoặc **Supabase** tại duy nhất một nơi trong [repository_providers.dart](lib/data/repositories/repository_providers.dart) (`buildRepositoryOverrides`), không có nhánh `if (online)` trong UI.
- Toàn bộ chuỗi giao diện tách ra đa ngôn ngữ tại `lib/l10n/` (`app_vi.arb`, `app_en.arb`).

## 1. Chạy chế độ demo (offline, tùy chọn)

Dự án phát triển trên Flutter 3.50.4 / Dart 3.14.4:

```sh
flutter pub get
flutter gen-l10n
flutter run --dart-define=DEMO_MODE=true
```

Chạy trên Web: `flutter run -d chrome --dart-define=DEMO_MODE=true`. Ứng dụng chạy với 6 hồ sơ mẫu, lưu dữ liệu cục bộ trên thiết bị và mô phỏng phân trang, tương hợp, hộp thư chưa đọc, chặn/báo cáo và xóa tài khoản cục bộ. Nếu không có cấu hình Supabase hoặc cờ demo, ứng dụng dừng với lỗi cấu hình thay vì tự động vào demo.

## 2. Cấu hình môi trường (`--dart-define-from-file`)

Sao chép các tệp mẫu trong `env/` sang tệp thật (đã được thêm vào `.gitignore`):

```sh
cp env/dev.example.json env/dev.json
cp env/staging.example.json env/staging.json
cp env/prod.example.json env/prod.json
```

Chạy theo môi trường:

```sh
flutter run -d emulator-5554 --no-enable-impeller --dart-define-from-file=env/dev.json
```

Các biến hỗ trợ: `APP_ENV`, `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `AUTH_REDIRECT_URL`, `ENABLE_GOOGLE_SIGN_IN`, `ENABLE_APPLE_SIGN_IN`, `SENTRY_DSN` (để trống `SENTRY_DSN` sẽ tắt Sentry).

## 3. Thiết lập Supabase (Local hoặc Cloud)

### Chạy Supabase cục bộ (phục vụ phát triển & kiểm thử)
```sh
supabase start
supabase db reset
```

### Áp dụng chuỗi migration theo thứ tự (`supabase/migrations/`)
1. [001_init.sql](supabase/migrations/001_init.sql): bảng cốt lõi (`lf_profiles`, `lf_decisions`, `lf_matches`, `lf_messages`), RLS và `lf_choose`.
2. [002_realtime_pagination_inbox.sql](supabase/migrations/002_realtime_pagination_inbox.sql): `last_active_at`, `read_at`, index tối ưu, RPC phân trang `lf_discover`, `lf_inbox`, `lf_mark_read` và bật Supabase Realtime.
3. [003_safety_rate_limits.sql](supabase/migrations/003_safety_rate_limits.sql): `lf_blocks`, `lf_reports`, `lf_unmatch` và rate limit ở DB (100 lượt thích/24h, 30 tin/phút).
4. [004_privacy_storage_rls.sql](supabase/migrations/004_privacy_storage_rls.sql): siết RLS `lf_profiles` (chống cào dữ liệu), giới hạn cột `UPDATE`, chuyển bucket `lf-portraits` sang **private** dùng signed URL, thu hồi `lf_snapshot`.
5. [005_birth_date_server_age.sql](supabase/migrations/005_birth_date_server_age.sql): `birth_date` và trigger xác thực tuổi ≥ 18 trên server.
6. [006_push_bookmarks_filters_geo.sql](supabase/migrations/006_push_bookmarks_filters_geo.sql): `lf_devices`, `lf_notification_settings`, `lf_bookmarks`, `lf_user_filters`, PostGIS tọa độ xấp xỉ (~1 km) và lọc bán kính.
7. [007_security_audit_fixes.sql](supabase/migrations/007_security_audit_fixes.sql): xóa overload `lf_discover` 6 tham số, siết `lf_get_profiles_by_ids`, chống giả mạo đường dẫn ảnh chéo user, chặn bookmark người bị chặn, lọc tuổi động từ `birth_date`.
8. [008_deep_security_hardening.sql](supabase/migrations/008_deep_security_hardening.sql): giới hạn cột `INSERT` trên `lf_profiles` (chống giả mạo `last_active_at`/`approx_location`), siết `lf_can_read_portrait`, giới hạn tốc độ `lf_report` (tối đa 10 báo cáo/24h), và giới hạn tối đa 10 token/user trên `lf_devices`.

### Kiểm thử bảo mật RLS bằng SQL
Chạy [supabase/tests/rls_security_test.sql](supabase/tests/rls_security_test.sql) trong SQL Editor (tự động `rollback`, không để lại dữ liệu rác) để kiểm chứng toàn bộ 10 kịch bản tấn công RLS.

### Triển khai Edge Functions
```sh
supabase functions deploy delete-account
supabase functions deploy send-push --no-verify-jwt
```
- `delete-account`: xóa toàn bộ ảnh trong `lf-portraits/<uid>/` và xóa `auth.users` bằng `SUPABASE_SERVICE_ROLE_KEY`.
- `send-push` nhận thông báo từ hai trigger sau khi thêm bản ghi vào `lf_matches` hoặc `lf_messages`. Sau khi áp dụng migrations 001–008, thay `YOUR_PROJECT_REF` và `YOUR_PUBLISHABLE_KEY` trong bản sao của `supabase/deploy/push.sql`, rồi chạy trong SQL Editor. Khóa webhook được sinh trong Vault. Không tạo thêm webhook trùng lặp.
- Lưu JSON của tài khoản dịch vụ chuyên gửi FCM dưới tên `FCM_SERVICE_ACCOUNT_JSON` trong Supabase Edge Function Secrets. Chỉ cấp quyền gửi FCM. Không lưu khóa riêng trong Git, Flutter hoặc SQL Editor. Hàm tự lấy mã OAuth ngắn hạn.

### Auth Redirect URL & OAuth
- Vào **Supabase Dashboard → Authentication → URL Configuration → Redirect URLs**, thêm `vn.loveandfriend://login-callback`.
- *(Nâng cấp tùy chọn App Links / Universal Links)*: host `/.well-known/assetlinks.json` (Android) và `/.well-known/apple-app-site-association` (iOS), cập nhật `AUTH_REDIRECT_URL`.
- *(Google / Apple Sign-In)*: bật nhà cung cấp trong **Authentication → Providers** và bật cờ `ENABLE_GOOGLE_SIGN_IN` / `ENABLE_APPLE_SIGN_IN` (trên iOS bắt buộc bật Apple nếu bật Google theo Apple Guideline 4.8).

## 4. Cấu hình Firebase Cloud Messaging (tùy chọn)
Ứng dụng vẫn build và chạy demo bình thường khi chưa có tệp cấu hình Firebase. Khi phát hành thật:
- **Android**: đặt `google-services.json` vào `android/app/` cho ứng dụng `vn.loveandfriend.love_and_friend`, sau đó build lại. Gradle tự bật plugin khi tìm thấy tệp.
- **iOS**: đặt `GoogleService-Info.plist` vào `ios/Runner/`, bật Push Notifications + Background Modes (Remote notifications) trong Xcode, và tải **APNs Auth Key (.p8)** lên Firebase Console.

## 5. Kiểm thử & CI

```sh
flutter analyze
flutter test --coverage
flutter test integration_test/app_test.dart
```

GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml)) tự động chạy `flutter analyze`, `flutter test --coverage` và `flutter build apk --debug` cho mọi push/PR.

## 6. Đóng gói phát hành (Android & iOS)

### Android (App Bundle ký bằng khóa release + R8)
1. Tạo keystore phát hành:
```sh
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
2. Tạo tệp `android/key.properties` (đã nằm trong `.gitignore`):
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```
3. Build App Bundle phát hành (R8 minify + shrinkResources đã bật sẵn):
```sh
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

### iOS
- Đã khai báo đầy đủ mô tả quyền tiếng Việt trong [ios/Runner/Info.plist](ios/Runner/Info.plist) (thư viện ảnh, camera, vị trí xấp xỉ) và Privacy Manifest tại [ios/Runner/PrivacyInfo.xcprivacy](ios/Runner/PrivacyInfo.xcprivacy).

## 7. Checklist trước khi nộp App Store / Google Play
- [ ] Đã áp đủ migration `001` → `007` và chạy xanh [rls_security_test.sql](supabase/tests/rls_security_test.sql).
- [ ] Đã deploy `delete-account` & `send-push`, cấu hình `FCM_SERVICE_ACCOUNT_JSON` và chạy `supabase/deploy/push.sql`.
- [ ] Đã cấu hình `Redirect URLs` (`vn.loveandfriend://login-callback` hoặc App Links/Universal Links) trên Supabase.
- [ ] Đã cung cấp tài khoản test cho đội kiểm duyệt Apple/Google và kiểm tra luồng chặn, báo cáo, hủy kết nối, xóa tài khoản.
- [ ] Nếu bật Google Sign-In trên iOS, đã bật kèm Sign in with Apple.
- [ ] Đã tạo `android/key.properties` bằng khóa release thật (không dùng khóa debug) và cấu hình `SENTRY_DSN` cho `prod`.
- [ ] Đã cập nhật URL thật cho Điều khoản sử dụng & Chính sách quyền riêng tư trên trang cửa hàng ứng dụng.

Ảnh minh họa từ Pexels. Phông chữ Lora và DM Sans đi kèm giấy phép trong `assets/fonts/`.
