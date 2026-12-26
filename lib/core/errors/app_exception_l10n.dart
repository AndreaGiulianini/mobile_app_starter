import 'package:mobile_app_starter/core/errors/app_exception.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';

/// What the user reads when something fails.
///
/// In the widget layer because it needs [AppLocalizations]; the blocs only
/// carry the [AppException].
extension AppExceptionL10n on AppException {
  String localizedMessage(AppLocalizations l10n) => switch (this) {
    NetworkException() => l10n.errorNetwork,
    RequestTimeoutException() => l10n.errorTimeout,
    NotFoundException() => l10n.errorNotFound,
    UnauthorizedException() => l10n.errorUnauthorized,
    ServerException() => l10n.errorServer,
    BadRequestException() ||
    ParsingException() ||
    RequestCancelledException() ||
    UnknownException() => l10n.errorUnexpected,
  };
}
