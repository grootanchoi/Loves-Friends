import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'Love & Friend'**
  String get appTitle;

  /// No description provided for @navDiscover.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get navDiscover;

  /// No description provided for @navConnections.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get navConnections;

  /// No description provided for @navMessages.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get navProfile;

  /// No description provided for @matchDialogTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn đã tương hợp!'**
  String get matchDialogTitle;

  /// No description provided for @matchDialogBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn và {name} đã thích nhau.'**
  String matchDialogBody(String name);

  /// No description provided for @matchDialogKeepExploring.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá tiếp'**
  String get matchDialogKeepExploring;

  /// No description provided for @matchDialogMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin'**
  String get matchDialogMessage;

  /// No description provided for @likeSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lượt thích cho {name}.'**
  String likeSent(String name);

  /// No description provided for @updateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể cập nhật. Vui lòng thử lại.'**
  String get updateFailed;

  /// No description provided for @profileSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hồ sơ {name}.'**
  String profileSaved(String name);

  /// No description provided for @profileUnsaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ lưu hồ sơ.'**
  String get profileUnsaved;

  /// No description provided for @loadDataFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được dữ liệu.'**
  String get loadDataFailed;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @myProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của tôi'**
  String get myProfileTitle;

  /// No description provided for @editProfile.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get editProfile;

  /// No description provided for @demoModeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ trải nghiệm · Hồ sơ mẫu và tin nhắn được lưu trên thiết bị.'**
  String get demoModeNotice;

  /// No description provided for @signOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get signOut;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email hợp lệ và mật khẩu từ 8 ký tự.'**
  String get authInvalidCredentials;

  /// No description provided for @authConfirmEmailNotice.
  ///
  /// In vi, this message translates to:
  /// **'Hãy xác nhận email rồi đăng nhập.'**
  String get authConfirmEmailNotice;

  /// No description provided for @authConnectionError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể kết nối. Hãy thử lại.'**
  String get authConnectionError;

  /// No description provided for @authCreateAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authCreateAccount;

  /// No description provided for @authWelcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn trở lại'**
  String get authWelcomeBack;

  /// No description provided for @authEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authPasswordLabel;

  /// No description provided for @authProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý…'**
  String get authProcessing;

  /// No description provided for @authSignIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSignIn;

  /// No description provided for @authHaveAccountSignIn.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get authHaveAccountSignIn;

  /// No description provided for @authNoAccountSignUp.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Đăng ký'**
  String get authNoAccountSignUp;

  /// No description provided for @createProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ của bạn'**
  String get createProfileTitle;

  /// No description provided for @editProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get editProfileTitle;

  /// No description provided for @pickAvatar.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh đại diện'**
  String get pickAvatar;

  /// No description provided for @fieldName.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get fieldName;

  /// No description provided for @fieldAge.
  ///
  /// In vi, this message translates to:
  /// **'Tuổi'**
  String get fieldAge;

  /// No description provided for @fieldCity.
  ///
  /// In vi, this message translates to:
  /// **'Thành phố'**
  String get fieldCity;

  /// No description provided for @fieldMode.
  ///
  /// In vi, this message translates to:
  /// **'Tôi muốn'**
  String get fieldMode;

  /// No description provided for @modeBoth.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn hò và kết bạn'**
  String get modeBoth;

  /// No description provided for @modeDate.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn hò'**
  String get modeDate;

  /// No description provided for @modeFriend.
  ///
  /// In vi, this message translates to:
  /// **'Kết bạn'**
  String get modeFriend;

  /// No description provided for @fieldJob.
  ///
  /// In vi, this message translates to:
  /// **'Nghề nghiệp'**
  String get fieldJob;

  /// No description provided for @fieldBio.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu'**
  String get fieldBio;

  /// No description provided for @fieldInterests.
  ///
  /// In vi, this message translates to:
  /// **'Sở thích, cách nhau bằng dấu phẩy'**
  String get fieldInterests;

  /// No description provided for @fieldPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc hẹn lý tưởng'**
  String get fieldPrompt;

  /// No description provided for @validationRequired.
  ///
  /// In vi, this message translates to:
  /// **'vui lòng nhập {field}'**
  String validationRequired(String field);

  /// No description provided for @validationAgeRange.
  ///
  /// In vi, this message translates to:
  /// **'Tuổi từ 18 đến 100'**
  String get validationAgeRange;

  /// No description provided for @validationMaxInterests.
  ///
  /// In vi, this message translates to:
  /// **'Chọn tối đa 8 sở thích'**
  String get validationMaxInterests;

  /// No description provided for @photoTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh nhỏ hơn 3 MB.'**
  String get photoTooLarge;

  /// No description provided for @photoOpenError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa mở được ảnh. Hãy thử lại.'**
  String get photoOpenError;

  /// No description provided for @saveProfileError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể lưu hồ sơ. Kiểm tra kết nối và ảnh đã chọn.'**
  String get saveProfileError;

  /// No description provided for @saving.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu…'**
  String get saving;

  /// No description provided for @saveProfile.
  ///
  /// In vi, this message translates to:
  /// **'Lưu hồ sơ'**
  String get saveProfile;

  /// No description provided for @filtersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc khám phá'**
  String get filtersTitle;

  /// No description provided for @filtersAgeRange.
  ///
  /// In vi, this message translates to:
  /// **'Độ tuổi · {min} – {max}'**
  String filtersAgeRange(int min, int max);

  /// No description provided for @filtersSameCity.
  ///
  /// In vi, this message translates to:
  /// **'Cùng thành phố với tôi'**
  String get filtersSameCity;

  /// No description provided for @filtersApply.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng bộ lọc'**
  String get filtersApply;

  /// No description provided for @filterButton.
  ///
  /// In vi, this message translates to:
  /// **'Bộ lọc'**
  String get filterButton;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã xem hết hồ sơ phù hợp'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverChangeFilters.
  ///
  /// In vi, this message translates to:
  /// **'Đổi bộ lọc'**
  String get discoverChangeFilters;

  /// No description provided for @discoverResetSkipped.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại người đã bỏ qua'**
  String get discoverResetSkipped;

  /// No description provided for @discoverResetError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải lại hồ sơ.'**
  String get discoverResetError;

  /// No description provided for @badgeFindingFriends.
  ///
  /// In vi, this message translates to:
  /// **'Tìm bạn mới'**
  String get badgeFindingFriends;

  /// No description provided for @badgeLookingToDate.
  ///
  /// In vi, this message translates to:
  /// **'Muốn hẹn hò'**
  String get badgeLookingToDate;

  /// No description provided for @actionPass.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get actionPass;

  /// No description provided for @actionLike.
  ///
  /// In vi, this message translates to:
  /// **'Thích'**
  String get actionLike;

  /// No description provided for @actionSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get actionSave;

  /// No description provided for @actionSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu'**
  String get actionSaved;

  /// No description provided for @profileDetailsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết hồ sơ'**
  String get profileDetailsTooltip;

  /// No description provided for @sectionAboutLabel.
  ///
  /// In vi, this message translates to:
  /// **'GIỚI THIỆU'**
  String get sectionAboutLabel;

  /// No description provided for @aboutPerson.
  ///
  /// In vi, this message translates to:
  /// **'Về {name}'**
  String aboutPerson(String name);

  /// No description provided for @sectionInterests.
  ///
  /// In vi, this message translates to:
  /// **'Sở thích'**
  String get sectionInterests;

  /// No description provided for @sectionIdealDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'CUỘC HẸN LÝ TƯỞNG'**
  String get sectionIdealDateLabel;

  /// No description provided for @tabSavedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu ({count})'**
  String tabSavedCount(int count);

  /// No description provided for @tabMatchedCount.
  ///
  /// In vi, this message translates to:
  /// **'Tương hợp ({count})'**
  String tabMatchedCount(int count);

  /// No description provided for @emptyInboxTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cuộc trò chuyện'**
  String get emptyInboxTitle;

  /// No description provided for @emptySavedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu hồ sơ nào'**
  String get emptySavedTitle;

  /// No description provided for @emptyMatchedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tương hợp'**
  String get emptyMatchedTitle;

  /// No description provided for @emptySavedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn Lưu trên hồ sơ bạn muốn xem lại.'**
  String get emptySavedSubtitle;

  /// No description provided for @emptyMatchedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khi hai người cùng thích nhau, bạn có thể bắt đầu trò chuyện.'**
  String get emptyMatchedSubtitle;

  /// No description provided for @openConversation.
  ///
  /// In vi, this message translates to:
  /// **'Mở cuộc trò chuyện'**
  String get openConversation;

  /// No description provided for @unsaveProfile.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lưu hồ sơ'**
  String get unsaveProfile;

  /// No description provided for @chatLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được tin nhắn.'**
  String get chatLoadError;

  /// No description provided for @chatSendError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi được tin nhắn. Hãy thử lại.'**
  String get chatSendError;

  /// No description provided for @chatEmptyPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lời chào tới {name}'**
  String chatEmptyPrompt(String name);

  /// No description provided for @chatRetryLabel.
  ///
  /// In vi, this message translates to:
  /// **'{error} Thử lại'**
  String chatRetryLabel(String error);

  /// No description provided for @chatInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Viết tin nhắn…'**
  String get chatInputHint;

  /// No description provided for @chatSendTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Gửi tin nhắn'**
  String get chatSendTooltip;

  /// No description provided for @chatStatusSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi…'**
  String get chatStatusSending;

  /// No description provided for @chatStatusFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lỗi · Nhấn để gửi lại'**
  String get chatStatusFailed;

  /// No description provided for @chatLoadingOlder.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải tin nhắn cũ hơn…'**
  String get chatLoadingOlder;

  /// No description provided for @notMatchedError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có kết nối.'**
  String get notMatchedError;

  /// No description provided for @rateLimitLikes.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đạt giới hạn 100 lượt thích trong 24 giờ. Hãy quay lại sau nhé.'**
  String get rateLimitLikes;

  /// No description provided for @rateLimitMessages.
  ///
  /// In vi, this message translates to:
  /// **'Bạn gửi tin nhắn quá nhanh (tối đa 30 tin/phút). Vui lòng chờ một lát.'**
  String get rateLimitMessages;

  /// No description provided for @safetyActionsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn an toàn'**
  String get safetyActionsTooltip;

  /// No description provided for @safetyBlockUser.
  ///
  /// In vi, this message translates to:
  /// **'Chặn người dùng'**
  String get safetyBlockUser;

  /// No description provided for @safetyReportUser.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo người dùng'**
  String get safetyReportUser;

  /// No description provided for @safetyUnmatchUser.
  ///
  /// In vi, this message translates to:
  /// **'Hủy kết nối'**
  String get safetyUnmatchUser;

  /// No description provided for @safetyBlockConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chặn {name}?'**
  String safetyBlockConfirmTitle(String name);

  /// No description provided for @safetyBlockConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Hai bạn sẽ không còn nhìn thấy nhau, tương hợp hiện tại sẽ bị hủy và không thể nhắn tin.'**
  String get safetyBlockConfirmBody;

  /// No description provided for @safetyUnmatchConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hủy kết nối với {name}?'**
  String safetyUnmatchConfirmTitle(String name);

  /// No description provided for @safetyUnmatchConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện sẽ bị ẩn và hai bạn sẽ không thể tiếp tục nhắn tin cho nhau.'**
  String get safetyUnmatchConfirmBody;

  /// No description provided for @safetyBlockedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã chặn {name}.'**
  String safetyBlockedNotice(String name);

  /// No description provided for @safetyReportedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi báo cáo và chặn {name}.'**
  String safetyReportedNotice(String name);

  /// No description provided for @safetyUnmatchedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy kết nối với {name}.'**
  String safetyUnmatchedNotice(String name);

  /// No description provided for @safetyActionError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể thực hiện. Vui lòng thử lại.'**
  String get safetyActionError;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get confirm;

  /// No description provided for @reportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo {name}'**
  String reportTitle(String name);

  /// No description provided for @reportSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sẽ được ghi nhận để kiểm duyệt và tự động chặn người này.'**
  String get reportSubtitle;

  /// No description provided for @reportReasonSpam.
  ///
  /// In vi, this message translates to:
  /// **'Spam hoặc quảng cáo'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonFake.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ giả mạo'**
  String get reportReasonFake;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In vi, this message translates to:
  /// **'Quấy rối hoặc xúc phạm'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonInappropriatePhoto.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh không phù hợp'**
  String get reportReasonInappropriatePhoto;

  /// No description provided for @reportReasonUnderage.
  ///
  /// In vi, this message translates to:
  /// **'Nghi ngờ dưới 18 tuổi'**
  String get reportReasonUnderage;

  /// No description provided for @reportReasonOther.
  ///
  /// In vi, this message translates to:
  /// **'Lý do khác'**
  String get reportReasonOther;

  /// No description provided for @reportNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả thêm (không bắt buộc)'**
  String get reportNoteHint;

  /// No description provided for @reportSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi báo cáo'**
  String get reportSubmit;

  /// No description provided for @blockedListTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách đã chặn'**
  String get blockedListTitle;

  /// No description provided for @blockedListEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa chặn ai.'**
  String get blockedListEmpty;

  /// No description provided for @unblockAction.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ chặn'**
  String get unblockAction;

  /// No description provided for @unblockedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ chặn {name}.'**
  String unblockedNotice(String name);

  /// No description provided for @deleteAccountTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountStep1Title.
  ///
  /// In vi, this message translates to:
  /// **'Xóa vĩnh viễn tài khoản của bạn?'**
  String get deleteAccountStep1Title;

  /// No description provided for @deleteAccountStep1Body.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ hồ sơ, ảnh đại diện, tương hợp, tin nhắn và dữ liệu liên quan sẽ bị xóa vĩnh viễn và không thể khôi phục.'**
  String get deleteAccountStep1Body;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get deleteAccountContinue;

  /// No description provided for @deleteAccountStep2Title.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lần cuối'**
  String get deleteAccountStep2Title;

  /// No description provided for @deleteAccountStep2Check.
  ///
  /// In vi, this message translates to:
  /// **'Tôi hiểu rằng mọi dữ liệu và ảnh của tôi sẽ bị xóa vĩnh viễn.'**
  String get deleteAccountStep2Check;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản vĩnh viễn'**
  String get deleteAccountConfirmButton;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản và dữ liệu đã được xóa.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountError.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xóa tài khoản. Vui lòng thử lại.'**
  String get deleteAccountError;

  /// No description provided for @communityGuidelinesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quy tắc cộng đồng'**
  String get communityGuidelinesTitle;

  /// No description provided for @termsAndPrivacyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản & Chính sách quyền riêng tư'**
  String get termsAndPrivacyTitle;

  /// No description provided for @authAcceptLegalPrefix.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý với '**
  String get authAcceptLegalPrefix;

  /// No description provided for @authAcceptLegalAnd.
  ///
  /// In vi, this message translates to:
  /// **' và '**
  String get authAcceptLegalAnd;

  /// No description provided for @authMustAcceptLegal.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đồng ý với Quy tắc cộng đồng và Điều khoản trước khi đăng ký.'**
  String get authMustAcceptLegal;

  /// No description provided for @profileSafetySection.
  ///
  /// In vi, this message translates to:
  /// **'An toàn & Pháp lý'**
  String get profileSafetySection;

  /// No description provided for @authForgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authForgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email tài khoản để nhận liên kết đặt lại mật khẩu.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết đặt lại'**
  String get forgotPasswordSend;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi email đặt lại mật khẩu. Hãy kiểm tra hộp thư và mở liên kết để tiếp tục.'**
  String get forgotPasswordSent;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt mật khẩu mới'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordNewLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới (tối thiểu 8 ký tự)'**
  String get resetPasswordNewLabel;

  /// No description provided for @resetPasswordConfirmLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get resetPasswordConfirmLabel;

  /// No description provided for @resetPasswordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu nhập lại không khớp.'**
  String get resetPasswordMismatch;

  /// No description provided for @resetPasswordSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mật khẩu'**
  String get resetPasswordSubmit;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật mật khẩu thành công.'**
  String get resetPasswordSuccess;

  /// No description provided for @authOrContinueWith.
  ///
  /// In vi, this message translates to:
  /// **'Hoặc tiếp tục với'**
  String get authOrContinueWith;

  /// No description provided for @authSignInGoogle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Google'**
  String get authSignInGoogle;

  /// No description provided for @authSignInApple.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục với Apple'**
  String get authSignInApple;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu không đúng.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Email chưa được xác nhận. Vui lòng kiểm tra hộp thư.'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorUserExists.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã được đăng ký.'**
  String get authErrorUserExists;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu quá yếu. Vui lòng chọn mật khẩu mạnh hơn (tối thiểu 8 ký tự).'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorRateLimited.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác quá nhanh. Vui lòng thử lại sau ít phút.'**
  String get authErrorRateLimited;

  /// No description provided for @authErrorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực không thành công. Vui lòng thử lại.'**
  String get authErrorUnknown;

  /// No description provided for @fieldBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get fieldBirthDate;

  /// No description provided for @birthDateSelectHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày sinh (từ 18 tuổi trở lên)'**
  String get birthDateSelectHint;

  /// No description provided for @birthDateAgePreview.
  ///
  /// In vi, this message translates to:
  /// **'{date} · {age} tuổi'**
  String birthDateAgePreview(String date, int age);

  /// No description provided for @validationBirthDateRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn ngày sinh (từ 18 đến 100 tuổi)'**
  String get validationBirthDateRequired;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt thông báo'**
  String get notificationSettingsTitle;

  /// No description provided for @notifyMatchesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo tương hợp mới'**
  String get notifyMatchesTitle;

  /// No description provided for @notifyMatchesSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông báo khi hai bạn thích nhau'**
  String get notifyMatchesSubtitle;

  /// No description provided for @notifyMessagesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo tin nhắn mới'**
  String get notifyMessagesTitle;

  /// No description provided for @notifyMessagesSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông báo khi có tin nhắn đến'**
  String get notifyMessagesSubtitle;

  /// No description provided for @hidePreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn nội dung tin nhắn trên màn hình khóa'**
  String get hidePreviewTitle;

  /// No description provided for @hidePreviewSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ hiện \"Bạn có tin nhắn mới\" để bảo vệ quyền riêng tư'**
  String get hidePreviewSubtitle;

  /// No description provided for @filtersDistanceLimit.
  ///
  /// In vi, this message translates to:
  /// **'Bán kính tối đa'**
  String get filtersDistanceLimit;

  /// No description provided for @filtersDistanceUnlimited.
  ///
  /// In vi, this message translates to:
  /// **'Không giới hạn'**
  String get filtersDistanceUnlimited;

  /// No description provided for @filtersDistanceKm.
  ///
  /// In vi, this message translates to:
  /// **'Trong vòng {km} km'**
  String filtersDistanceKm(int km);

  /// No description provided for @updateApproxLocation.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật vị trí xấp xỉ (~1 km)'**
  String get updateApproxLocation;

  /// No description provided for @updateApproxLocationSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật vị trí xấp xỉ để gợi ý gần bạn.'**
  String get updateApproxLocationSuccess;

  /// No description provided for @updateApproxLocationDenied.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được cấp quyền vị trí hoặc dịch vụ vị trí đang tắt.'**
  String get updateApproxLocationDenied;

  /// No description provided for @activeNow.
  ///
  /// In vi, this message translates to:
  /// **'Đang hoạt động'**
  String get activeNow;

  /// No description provided for @activeMinutesAgo.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động {minutes} phút trước'**
  String activeMinutesAgo(int minutes);

  /// No description provided for @activeHoursAgo.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động {hours} giờ trước'**
  String activeHoursAgo(int hours);

  /// No description provided for @activeDaysAgo.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động {days} ngày trước'**
  String activeDaysAgo(int days);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
