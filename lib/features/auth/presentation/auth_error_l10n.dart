import '../../../data/repositories/auth_repository.dart';
import '../../../l10n/app_localizations.dart';

String localizeAuthFailure(AppLocalizations l10n, AuthFailure failure) =>
    switch (failure.code) {
      AuthErrorCode.invalidCredentials => l10n.authErrorInvalidCredentials,
      AuthErrorCode.emailNotConfirmed => l10n.authErrorEmailNotConfirmed,
      AuthErrorCode.userAlreadyExists => l10n.authErrorUserExists,
      AuthErrorCode.weakPassword => l10n.authErrorWeakPassword,
      AuthErrorCode.rateLimited => l10n.authErrorRateLimited,
      AuthErrorCode.unknown => l10n.authErrorUnknown,
    };
