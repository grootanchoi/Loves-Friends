import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

enum LegalDocumentType { communityGuidelines, termsAndPrivacy }

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({super.key, required this.type});

  final LegalDocumentType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isGuidelines = type == LegalDocumentType.communityGuidelines;
    final title = isGuidelines
        ? l10n.communityGuidelinesTitle
        : l10n.termsAndPrivacyTitle;

    final sections = isGuidelines
        ? const [
            (
              '1. Tôn trọng lẫn nhau',
              'Love & Friend là không gian kết bạn và hẹn hò văn minh. Mọi hành vi quấy rối, đe dọa, phân biệt đối xử hoặc ngôn từ thù ghét đều bị nghiêm cấm.',
            ),
            (
              '2. Trung thực và đủ 18 tuổi',
              'Chỉ người dùng từ 18 tuổi trở lên mới được tham gia. Không sử dụng ảnh hoặc danh tính giả mạo để lừa đảo người khác.',
            ),
            (
              '3. Nội dung phù hợp',
              'Không đăng ảnh nhạy cảm, bạo lực, quảng cáo spam hoặc nội dung vi phạm pháp luật.',
            ),
            (
              '4. An toàn khi gặp mặt',
              'Hãy trò chuyện trong ứng dụng trước, gặp gỡ ở nơi công cộng và báo cáo ngay khi thấy dấu hiệu đáng ngờ.',
            ),
          ]
        : const [
            (
              '1. Điều khoản sử dụng',
              'Bằng việc tạo tài khoản, bạn xác nhận mình đủ 18 tuổi và đồng ý tuân thủ Quy tắc cộng đồng. Tài khoản vi phạm có thể bị tạm khóa hoặc xóa vĩnh viễn.',
            ),
            (
              '2. Dữ liệu chúng tôi thu thập',
              'Ứng dụng chỉ lưu thông tin hồ sơ bạn tự cung cấp (tên, tuổi, thành phố, ảnh đại diện, sở thích), lượt tương tác và tin nhắn để cung cấp dịch vụ kết nối.',
            ),
            (
              '3. Quyền kiểm soát của bạn',
              'Bạn có thể chỉnh sửa hồ sơ, chặn/báo cáo người dùng, hủy kết nối hoặc xóa vĩnh viễn toàn bộ tài khoản và ảnh đại diện ngay trong mục Hồ sơ bất cứ lúc nào.',
            ),
            (
              '4. Bảo mật dữ liệu',
              'Dữ liệu cá nhân được bảo vệ bằng cơ chế phân quyền theo từng hàng (Row Level Security) và không chia sẻ cho bên thứ ba vì mục đích quảng cáo.',
            ),
          ];

    return Scaffold(
      appBar: AppBar(title: Text(title, style: serif(20))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final section in sections)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: panel(),
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(section.$1, style: serif(18)),
                            const SizedBox(height: 8),
                            Text(
                              section.$2,
                              style: const TextStyle(
                                color: muted,
                                height: 1.55,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
