// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Love & Friend';

  @override
  String get navDiscover => 'Khám phá';

  @override
  String get navConnections => 'Kết nối';

  @override
  String get navMessages => 'Tin nhắn';

  @override
  String get navProfile => 'Hồ sơ';

  @override
  String get matchDialogTitle => 'Hai bạn đã tương hợp!';

  @override
  String matchDialogBody(String name) {
    return 'Bạn và $name đã thích nhau.';
  }

  @override
  String get matchDialogKeepExploring => 'Khám phá tiếp';

  @override
  String get matchDialogMessage => 'Nhắn tin';

  @override
  String likeSent(String name) {
    return 'Đã gửi lượt thích cho $name.';
  }

  @override
  String get updateFailed => 'Chưa thể cập nhật. Vui lòng thử lại.';

  @override
  String profileSaved(String name) {
    return 'Đã lưu hồ sơ $name.';
  }

  @override
  String get profileUnsaved => 'Đã bỏ lưu hồ sơ.';

  @override
  String get loadDataFailed => 'Chưa tải được dữ liệu.';

  @override
  String get retry => 'Thử lại';

  @override
  String get myProfileTitle => 'Hồ sơ của tôi';

  @override
  String get editProfile => 'Chỉnh sửa hồ sơ';

  @override
  String get demoModeNotice =>
      'Chế độ trải nghiệm · Hồ sơ mẫu và tin nhắn được lưu trên thiết bị.';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get authInvalidCredentials =>
      'Nhập email hợp lệ và mật khẩu từ 8 ký tự.';

  @override
  String get authConfirmEmailNotice => 'Hãy xác nhận email rồi đăng nhập.';

  @override
  String get authConnectionError => 'Chưa thể kết nối. Hãy thử lại.';

  @override
  String get authCreateAccount => 'Tạo tài khoản';

  @override
  String get authWelcomeBack => 'Chào bạn trở lại';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Mật khẩu';

  @override
  String get authProcessing => 'Đang xử lý…';

  @override
  String get authSignIn => 'Đăng nhập';

  @override
  String get authHaveAccountSignIn => 'Đã có tài khoản? Đăng nhập';

  @override
  String get authNoAccountSignUp => 'Chưa có tài khoản? Đăng ký';

  @override
  String get createProfileTitle => 'Tạo hồ sơ của bạn';

  @override
  String get editProfileTitle => 'Chỉnh sửa hồ sơ';

  @override
  String get pickAvatar => 'Chọn ảnh đại diện';

  @override
  String get fieldName => 'Tên hiển thị';

  @override
  String get fieldAge => 'Tuổi';

  @override
  String get fieldCity => 'Thành phố';

  @override
  String get fieldMode => 'Tôi muốn';

  @override
  String get modeBoth => 'Hẹn hò và kết bạn';

  @override
  String get modeDate => 'Hẹn hò';

  @override
  String get modeFriend => 'Kết bạn';

  @override
  String get fieldJob => 'Nghề nghiệp';

  @override
  String get fieldBio => 'Giới thiệu';

  @override
  String get fieldInterests => 'Sở thích, cách nhau bằng dấu phẩy';

  @override
  String get fieldPrompt => 'Cuộc hẹn lý tưởng';

  @override
  String validationRequired(String field) {
    return 'vui lòng nhập $field';
  }

  @override
  String get validationAgeRange => 'Tuổi từ 18 đến 100';

  @override
  String get validationMaxInterests => 'Chọn tối đa 8 sở thích';

  @override
  String get photoTooLarge => 'Chọn ảnh nhỏ hơn 3 MB.';

  @override
  String get photoOpenError => 'Chưa mở được ảnh. Hãy thử lại.';

  @override
  String get saveProfileError =>
      'Chưa thể lưu hồ sơ. Kiểm tra kết nối và ảnh đã chọn.';

  @override
  String get saving => 'Đang lưu…';

  @override
  String get saveProfile => 'Lưu hồ sơ';

  @override
  String get filtersTitle => 'Bộ lọc khám phá';

  @override
  String filtersAgeRange(int min, int max) {
    return 'Độ tuổi · $min – $max';
  }

  @override
  String get filtersSameCity => 'Cùng thành phố với tôi';

  @override
  String get filtersApply => 'Áp dụng bộ lọc';

  @override
  String get filterButton => 'Bộ lọc';

  @override
  String get discoverEmptyTitle => 'Đã xem hết hồ sơ phù hợp';

  @override
  String get discoverChangeFilters => 'Đổi bộ lọc';

  @override
  String get discoverResetSkipped => 'Xem lại người đã bỏ qua';

  @override
  String get discoverResetError => 'Chưa thể tải lại hồ sơ.';

  @override
  String get badgeFindingFriends => 'Tìm bạn mới';

  @override
  String get badgeLookingToDate => 'Muốn hẹn hò';

  @override
  String get actionPass => 'Bỏ qua';

  @override
  String get actionLike => 'Thích';

  @override
  String get actionSave => 'Lưu';

  @override
  String get actionSaved => 'Đã lưu';

  @override
  String get profileDetailsTooltip => 'Chi tiết hồ sơ';

  @override
  String get sectionAboutLabel => 'GIỚI THIỆU';

  @override
  String aboutPerson(String name) {
    return 'Về $name';
  }

  @override
  String get sectionInterests => 'Sở thích';

  @override
  String get sectionIdealDateLabel => 'CUỘC HẸN LÝ TƯỞNG';

  @override
  String tabSavedCount(int count) {
    return 'Đã lưu ($count)';
  }

  @override
  String tabMatchedCount(int count) {
    return 'Tương hợp ($count)';
  }

  @override
  String get emptyInboxTitle => 'Chưa có cuộc trò chuyện';

  @override
  String get emptySavedTitle => 'Chưa lưu hồ sơ nào';

  @override
  String get emptyMatchedTitle => 'Chưa có tương hợp';

  @override
  String get emptySavedSubtitle => 'Nhấn Lưu trên hồ sơ bạn muốn xem lại.';

  @override
  String get emptyMatchedSubtitle =>
      'Khi hai người cùng thích nhau, bạn có thể bắt đầu trò chuyện.';

  @override
  String get openConversation => 'Mở cuộc trò chuyện';

  @override
  String get unsaveProfile => 'Bỏ lưu hồ sơ';

  @override
  String get chatLoadError => 'Chưa tải được tin nhắn.';

  @override
  String get chatSendError => 'Chưa gửi được tin nhắn. Hãy thử lại.';

  @override
  String chatEmptyPrompt(String name) {
    return 'Gửi lời chào tới $name';
  }

  @override
  String chatRetryLabel(String error) {
    return '$error Thử lại';
  }

  @override
  String get chatInputHint => 'Viết tin nhắn…';

  @override
  String get chatSendTooltip => 'Gửi tin nhắn';

  @override
  String get chatStatusSending => 'Đang gửi…';

  @override
  String get chatStatusFailed => 'Gửi lỗi · Nhấn để gửi lại';

  @override
  String get chatLoadingOlder => 'Đang tải tin nhắn cũ hơn…';

  @override
  String get notMatchedError => 'Chưa có kết nối.';

  @override
  String get rateLimitLikes =>
      'Bạn đã đạt giới hạn 100 lượt thích trong 24 giờ. Hãy quay lại sau nhé.';

  @override
  String get rateLimitMessages =>
      'Bạn gửi tin nhắn quá nhanh (tối đa 30 tin/phút). Vui lòng chờ một lát.';

  @override
  String get safetyActionsTooltip => 'Tùy chọn an toàn';

  @override
  String get safetyBlockUser => 'Chặn người dùng';

  @override
  String get safetyReportUser => 'Báo cáo người dùng';

  @override
  String get safetyUnmatchUser => 'Hủy kết nối';

  @override
  String safetyBlockConfirmTitle(String name) {
    return 'Chặn $name?';
  }

  @override
  String get safetyBlockConfirmBody =>
      'Hai bạn sẽ không còn nhìn thấy nhau, tương hợp hiện tại sẽ bị hủy và không thể nhắn tin.';

  @override
  String safetyUnmatchConfirmTitle(String name) {
    return 'Hủy kết nối với $name?';
  }

  @override
  String get safetyUnmatchConfirmBody =>
      'Cuộc trò chuyện sẽ bị ẩn và hai bạn sẽ không thể tiếp tục nhắn tin cho nhau.';

  @override
  String safetyBlockedNotice(String name) {
    return 'Đã chặn $name.';
  }

  @override
  String safetyReportedNotice(String name) {
    return 'Đã gửi báo cáo và chặn $name.';
  }

  @override
  String safetyUnmatchedNotice(String name) {
    return 'Đã hủy kết nối với $name.';
  }

  @override
  String get safetyActionError => 'Chưa thể thực hiện. Vui lòng thử lại.';

  @override
  String get cancel => 'Hủy';

  @override
  String get confirm => 'Xác nhận';

  @override
  String reportTitle(String name) {
    return 'Báo cáo $name';
  }

  @override
  String get reportSubtitle =>
      'Báo cáo sẽ được ghi nhận để kiểm duyệt và tự động chặn người này.';

  @override
  String get reportReasonSpam => 'Spam hoặc quảng cáo';

  @override
  String get reportReasonFake => 'Hồ sơ giả mạo';

  @override
  String get reportReasonHarassment => 'Quấy rối hoặc xúc phạm';

  @override
  String get reportReasonInappropriatePhoto => 'Ảnh không phù hợp';

  @override
  String get reportReasonUnderage => 'Nghi ngờ dưới 18 tuổi';

  @override
  String get reportReasonOther => 'Lý do khác';

  @override
  String get reportNoteHint => 'Mô tả thêm (không bắt buộc)';

  @override
  String get reportSubmit => 'Gửi báo cáo';

  @override
  String get blockedListTitle => 'Danh sách đã chặn';

  @override
  String get blockedListEmpty => 'Bạn chưa chặn ai.';

  @override
  String get unblockAction => 'Bỏ chặn';

  @override
  String unblockedNotice(String name) {
    return 'Đã bỏ chặn $name.';
  }

  @override
  String get deleteAccountTitle => 'Xóa tài khoản';

  @override
  String get deleteAccountStep1Title => 'Xóa vĩnh viễn tài khoản của bạn?';

  @override
  String get deleteAccountStep1Body =>
      'Toàn bộ hồ sơ, ảnh đại diện, tương hợp, tin nhắn và dữ liệu liên quan sẽ bị xóa vĩnh viễn và không thể khôi phục.';

  @override
  String get deleteAccountContinue => 'Tiếp tục';

  @override
  String get deleteAccountStep2Title => 'Xác nhận lần cuối';

  @override
  String get deleteAccountStep2Check =>
      'Tôi hiểu rằng mọi dữ liệu và ảnh của tôi sẽ bị xóa vĩnh viễn.';

  @override
  String get deleteAccountConfirmButton => 'Xóa tài khoản vĩnh viễn';

  @override
  String get deleteAccountSuccess => 'Tài khoản và dữ liệu đã được xóa.';

  @override
  String get deleteAccountError => 'Chưa thể xóa tài khoản. Vui lòng thử lại.';

  @override
  String get communityGuidelinesTitle => 'Quy tắc cộng đồng';

  @override
  String get termsAndPrivacyTitle => 'Điều khoản & Chính sách quyền riêng tư';

  @override
  String get authAcceptLegalPrefix => 'Tôi đồng ý với ';

  @override
  String get authAcceptLegalAnd => ' và ';

  @override
  String get authMustAcceptLegal =>
      'Vui lòng đồng ý với Quy tắc cộng đồng và Điều khoản trước khi đăng ký.';

  @override
  String get profileSafetySection => 'An toàn & Pháp lý';

  @override
  String get authForgotPassword => 'Quên mật khẩu?';

  @override
  String get forgotPasswordTitle => 'Quên mật khẩu';

  @override
  String get forgotPasswordSubtitle =>
      'Nhập email tài khoản để nhận liên kết đặt lại mật khẩu.';

  @override
  String get forgotPasswordSend => 'Gửi liên kết đặt lại';

  @override
  String get forgotPasswordSent =>
      'Đã gửi email đặt lại mật khẩu. Hãy kiểm tra hộp thư và mở liên kết để tiếp tục.';

  @override
  String get resetPasswordTitle => 'Đặt mật khẩu mới';

  @override
  String get resetPasswordNewLabel => 'Mật khẩu mới (tối thiểu 8 ký tự)';

  @override
  String get resetPasswordConfirmLabel => 'Nhập lại mật khẩu mới';

  @override
  String get resetPasswordMismatch => 'Mật khẩu nhập lại không khớp.';

  @override
  String get resetPasswordSubmit => 'Cập nhật mật khẩu';

  @override
  String get resetPasswordSuccess => 'Đã cập nhật mật khẩu thành công.';

  @override
  String get authOrContinueWith => 'Hoặc tiếp tục với';

  @override
  String get authSignInGoogle => 'Tiếp tục với Google';

  @override
  String get authSignInApple => 'Tiếp tục với Apple';

  @override
  String get authErrorInvalidCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Email chưa được xác nhận. Vui lòng kiểm tra hộp thư.';

  @override
  String get authErrorUserExists => 'Email này đã được đăng ký.';

  @override
  String get authErrorWeakPassword =>
      'Mật khẩu quá yếu. Vui lòng chọn mật khẩu mạnh hơn (tối thiểu 8 ký tự).';

  @override
  String get authErrorRateLimited =>
      'Thao tác quá nhanh. Vui lòng thử lại sau ít phút.';

  @override
  String get authErrorUnknown => 'Xác thực không thành công. Vui lòng thử lại.';

  @override
  String get fieldBirthDate => 'Ngày sinh';

  @override
  String get birthDateSelectHint => 'Chọn ngày sinh (từ 18 tuổi trở lên)';

  @override
  String birthDateAgePreview(String date, int age) {
    return '$date · $age tuổi';
  }

  @override
  String get validationBirthDateRequired =>
      'Vui lòng chọn ngày sinh (từ 18 đến 100 tuổi)';

  @override
  String get notificationSettingsTitle => 'Cài đặt thông báo';

  @override
  String get notifyMatchesTitle => 'Thông báo tương hợp mới';

  @override
  String get notifyMatchesSubtitle => 'Nhận thông báo khi hai bạn thích nhau';

  @override
  String get notifyMessagesTitle => 'Thông báo tin nhắn mới';

  @override
  String get notifyMessagesSubtitle => 'Nhận thông báo khi có tin nhắn đến';

  @override
  String get hidePreviewTitle => 'Ẩn nội dung tin nhắn trên màn hình khóa';

  @override
  String get hidePreviewSubtitle =>
      'Chỉ hiện \"Bạn có tin nhắn mới\" để bảo vệ quyền riêng tư';

  @override
  String get filtersDistanceLimit => 'Bán kính tối đa';

  @override
  String get filtersDistanceUnlimited => 'Không giới hạn';

  @override
  String filtersDistanceKm(int km) {
    return 'Trong vòng $km km';
  }

  @override
  String get updateApproxLocation => 'Cập nhật vị trí xấp xỉ (~1 km)';

  @override
  String get updateApproxLocationSuccess =>
      'Đã cập nhật vị trí xấp xỉ để gợi ý gần bạn.';

  @override
  String get updateApproxLocationDenied =>
      'Chưa được cấp quyền vị trí hoặc dịch vụ vị trí đang tắt.';

  @override
  String get activeNow => 'Đang hoạt động';

  @override
  String activeMinutesAgo(int minutes) {
    return 'Hoạt động $minutes phút trước';
  }

  @override
  String activeHoursAgo(int hours) {
    return 'Hoạt động $hours giờ trước';
  }

  @override
  String activeDaysAgo(int days) {
    return 'Hoạt động $days ngày trước';
  }
}
