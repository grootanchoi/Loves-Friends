// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Love & Friend';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navConnections => 'Connections';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get matchDialogTitle => 'It\'s a match!';

  @override
  String matchDialogBody(String name) {
    return 'You and $name liked each other.';
  }

  @override
  String get matchDialogKeepExploring => 'Keep exploring';

  @override
  String get matchDialogMessage => 'Message';

  @override
  String likeSent(String name) {
    return 'Sent a like to $name.';
  }

  @override
  String get updateFailed => 'Could not update. Please try again.';

  @override
  String profileSaved(String name) {
    return 'Saved $name\'s profile.';
  }

  @override
  String get profileUnsaved => 'Removed saved profile.';

  @override
  String get loadDataFailed => 'Could not load data.';

  @override
  String get retry => 'Retry';

  @override
  String get myProfileTitle => 'My Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get demoModeNotice =>
      'Demo mode · Sample profiles and messages are stored on this device.';

  @override
  String get signOut => 'Sign out';

  @override
  String get authInvalidCredentials =>
      'Enter a valid email and a password of at least 8 characters.';

  @override
  String get authConfirmEmailNotice =>
      'Please confirm your email, then sign in.';

  @override
  String get authConnectionError => 'Could not connect. Please try again.';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authProcessing => 'Processing…';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authHaveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get authNoAccountSignUp => 'Don\'t have an account? Sign up';

  @override
  String get createProfileTitle => 'Create your profile';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get pickAvatar => 'Choose profile photo';

  @override
  String get fieldName => 'Display name';

  @override
  String get fieldAge => 'Age';

  @override
  String get fieldCity => 'City';

  @override
  String get fieldMode => 'I\'m looking for';

  @override
  String get modeBoth => 'Dating and friends';

  @override
  String get modeDate => 'Dating';

  @override
  String get modeFriend => 'Friends';

  @override
  String get fieldJob => 'Occupation';

  @override
  String get fieldBio => 'Bio';

  @override
  String get fieldInterests => 'Interests, separated by commas';

  @override
  String get fieldPrompt => 'Ideal date';

  @override
  String validationRequired(String field) {
    return 'please enter $field';
  }

  @override
  String get validationAgeRange => 'Age must be between 18 and 100';

  @override
  String get validationMaxInterests => 'Choose up to 8 interests';

  @override
  String get photoTooLarge => 'Please choose a photo smaller than 3 MB.';

  @override
  String get photoOpenError => 'Could not open photo. Please try again.';

  @override
  String get saveProfileError =>
      'Could not save profile. Check your connection and selected photo.';

  @override
  String get saving => 'Saving…';

  @override
  String get saveProfile => 'Save profile';

  @override
  String get filtersTitle => 'Discovery filters';

  @override
  String filtersAgeRange(int min, int max) {
    return 'Age · $min – $max';
  }

  @override
  String get filtersSameCity => 'Same city as me';

  @override
  String get filtersApply => 'Apply filters';

  @override
  String get filterButton => 'Filters';

  @override
  String get discoverEmptyTitle => 'No more matching profiles';

  @override
  String get discoverChangeFilters => 'Change filters';

  @override
  String get discoverResetSkipped => 'Review skipped profiles';

  @override
  String get discoverResetError => 'Could not reload profiles.';

  @override
  String get badgeFindingFriends => 'Making friends';

  @override
  String get badgeLookingToDate => 'Dating';

  @override
  String get actionPass => 'Pass';

  @override
  String get actionLike => 'Like';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSaved => 'Saved';

  @override
  String get profileDetailsTooltip => 'Profile details';

  @override
  String get sectionAboutLabel => 'ABOUT';

  @override
  String aboutPerson(String name) {
    return 'About $name';
  }

  @override
  String get sectionInterests => 'Interests';

  @override
  String get sectionIdealDateLabel => 'IDEAL DATE';

  @override
  String tabSavedCount(int count) {
    return 'Saved ($count)';
  }

  @override
  String tabMatchedCount(int count) {
    return 'Matches ($count)';
  }

  @override
  String get emptyInboxTitle => 'No conversations yet';

  @override
  String get emptySavedTitle => 'No saved profiles yet';

  @override
  String get emptyMatchedTitle => 'No matches yet';

  @override
  String get emptySavedSubtitle =>
      'Tap Save on any profile you want to revisit.';

  @override
  String get emptyMatchedSubtitle =>
      'When two people like each other, you can start chatting.';

  @override
  String get openConversation => 'Open conversation';

  @override
  String get unsaveProfile => 'Remove saved profile';

  @override
  String get chatLoadError => 'Could not load messages.';

  @override
  String get chatSendError => 'Could not send message. Please try again.';

  @override
  String chatEmptyPrompt(String name) {
    return 'Say hello to $name';
  }

  @override
  String chatRetryLabel(String error) {
    return '$error Retry';
  }

  @override
  String get chatInputHint => 'Write a message…';

  @override
  String get chatSendTooltip => 'Send message';

  @override
  String get chatStatusSending => 'Sending…';

  @override
  String get chatStatusFailed => 'Failed · Tap to retry';

  @override
  String get chatLoadingOlder => 'Loading older messages…';

  @override
  String get notMatchedError => 'Not connected yet.';

  @override
  String get rateLimitLikes =>
      'You reached the daily limit of 100 likes. Please come back later.';

  @override
  String get rateLimitMessages =>
      'You are sending messages too fast (max 30/min). Please wait a moment.';

  @override
  String get safetyActionsTooltip => 'Safety options';

  @override
  String get safetyBlockUser => 'Block user';

  @override
  String get safetyReportUser => 'Report user';

  @override
  String get safetyUnmatchUser => 'Unmatch';

  @override
  String safetyBlockConfirmTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get safetyBlockConfirmBody =>
      'You will no longer see each other, any active match will be removed, and messaging will be disabled.';

  @override
  String safetyUnmatchConfirmTitle(String name) {
    return 'Unmatch $name?';
  }

  @override
  String get safetyUnmatchConfirmBody =>
      'The conversation will be hidden and you will no longer be able to message each other.';

  @override
  String safetyBlockedNotice(String name) {
    return 'Blocked $name.';
  }

  @override
  String safetyReportedNotice(String name) {
    return 'Reported and blocked $name.';
  }

  @override
  String safetyUnmatchedNotice(String name) {
    return 'Unmatched $name.';
  }

  @override
  String get safetyActionError =>
      'Could not complete action. Please try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String reportTitle(String name) {
    return 'Report $name';
  }

  @override
  String get reportSubtitle =>
      'Your report will be submitted for review and this user will be blocked automatically.';

  @override
  String get reportReasonSpam => 'Spam or advertising';

  @override
  String get reportReasonFake => 'Fake profile';

  @override
  String get reportReasonHarassment => 'Harassment or abuse';

  @override
  String get reportReasonInappropriatePhoto => 'Inappropriate photo';

  @override
  String get reportReasonUnderage => 'Suspected underage (<18)';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportNoteHint => 'Additional details (optional)';

  @override
  String get reportSubmit => 'Submit report';

  @override
  String get blockedListTitle => 'Blocked users';

  @override
  String get blockedListEmpty => 'You haven\'t blocked anyone.';

  @override
  String get unblockAction => 'Unblock';

  @override
  String unblockedNotice(String name) {
    return 'Unblocked $name.';
  }

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountStep1Title => 'Permanently delete your account?';

  @override
  String get deleteAccountStep1Body =>
      'All of your profile data, photos, matches, and messages will be permanently deleted and cannot be recovered.';

  @override
  String get deleteAccountContinue => 'Continue';

  @override
  String get deleteAccountStep2Title => 'Final confirmation';

  @override
  String get deleteAccountStep2Check =>
      'I understand that all of my data and photos will be permanently deleted.';

  @override
  String get deleteAccountConfirmButton => 'Permanently delete account';

  @override
  String get deleteAccountSuccess => 'Your account and data have been deleted.';

  @override
  String get deleteAccountError =>
      'Could not delete account. Please try again.';

  @override
  String get communityGuidelinesTitle => 'Community Guidelines';

  @override
  String get termsAndPrivacyTitle => 'Terms & Privacy Policy';

  @override
  String get authAcceptLegalPrefix => 'I agree to the ';

  @override
  String get authAcceptLegalAnd => ' and ';

  @override
  String get authMustAcceptLegal =>
      'Please agree to the Community Guidelines and Terms before signing up.';

  @override
  String get profileSafetySection => 'Safety & Legal';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your account email to receive a password reset link.';

  @override
  String get forgotPasswordSend => 'Send reset link';

  @override
  String get forgotPasswordSent =>
      'Password reset email sent. Check your inbox and open the link to continue.';

  @override
  String get resetPasswordTitle => 'Set new password';

  @override
  String get resetPasswordNewLabel => 'New password (at least 8 characters)';

  @override
  String get resetPasswordConfirmLabel => 'Confirm new password';

  @override
  String get resetPasswordMismatch => 'Passwords do not match.';

  @override
  String get resetPasswordSubmit => 'Update password';

  @override
  String get resetPasswordSuccess => 'Password updated successfully.';

  @override
  String get authOrContinueWith => 'Or continue with';

  @override
  String get authSignInGoogle => 'Continue with Google';

  @override
  String get authSignInApple => 'Continue with Apple';

  @override
  String get authErrorInvalidCredentials => 'Invalid email or password.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Email not confirmed yet. Please check your inbox.';

  @override
  String get authErrorUserExists => 'This email is already registered.';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak. Use at least 8 characters.';

  @override
  String get authErrorRateLimited =>
      'Too many attempts. Please try again in a few minutes.';

  @override
  String get authErrorUnknown => 'Authentication failed. Please try again.';

  @override
  String get fieldBirthDate => 'Date of birth';

  @override
  String get birthDateSelectHint => 'Select date of birth (18+)';

  @override
  String birthDateAgePreview(String date, int age) {
    return '$date · $age yrs';
  }

  @override
  String get validationBirthDateRequired =>
      'Please select a valid date of birth (ages 18 to 100)';

  @override
  String get notificationSettingsTitle => 'Notification settings';

  @override
  String get notifyMatchesTitle => 'New matches';

  @override
  String get notifyMatchesSubtitle => 'Notify me when we match';

  @override
  String get notifyMessagesTitle => 'New messages';

  @override
  String get notifyMessagesSubtitle => 'Notify me when I receive a message';

  @override
  String get hidePreviewTitle => 'Hide message preview on lock screen';

  @override
  String get hidePreviewSubtitle =>
      'Show \"You have a new message\" to protect privacy';

  @override
  String get filtersDistanceLimit => 'Maximum distance';

  @override
  String get filtersDistanceUnlimited => 'Any distance';

  @override
  String filtersDistanceKm(int km) {
    return 'Within $km km';
  }

  @override
  String get updateApproxLocation => 'Update approximate location (~1 km)';

  @override
  String get updateApproxLocationSuccess =>
      'Updated approximate location for nearby suggestions.';

  @override
  String get updateApproxLocationDenied =>
      'Location permission denied or location services are off.';

  @override
  String get activeNow => 'Active now';

  @override
  String activeMinutesAgo(int minutes) {
    return 'Active ${minutes}m ago';
  }

  @override
  String activeHoursAgo(int hours) {
    return 'Active ${hours}h ago';
  }

  @override
  String activeDaysAgo(int days) {
    return 'Active ${days}d ago';
  }
}
