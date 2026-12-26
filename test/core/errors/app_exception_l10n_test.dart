import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/core/errors/app_exception.dart';
import 'package:mobile_app_starter/core/errors/app_exception_l10n.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';

void main() {
  String messageOf(AppException error, String languageCode) =>
      error.localizedMessage(lookupAppLocalizations(Locale(languageCode)));

  test('the user reads their own language, not the text of the exception', () {
    // This one comes from the server, in whatever language it speaks.
    const AppException error = ServerException(
      'Internal error',
      statusCode: 500,
    );

    expect(
      messageOf(error, 'en'),
      'The server has a problem. Try again later.',
    );
    expect(
      messageOf(error, 'it'),
      'Il server ha un problema. Riprova più tardi.',
    );
  });

  test('a lost connection and a slow server read differently', () {
    expect(
      messageOf(const NetworkException(''), 'en'),
      isNot(messageOf(const RequestTimeoutException(''), 'en')),
    );
  });

  test('from() keeps an AppException and wraps anything else', () {
    const AppException known = NetworkException('offline');
    final StateError unknown = StateError('boom');

    expect(AppException.from(known, StackTrace.empty), same(known));
    expect(
      AppException.from(unknown, StackTrace.empty),
      isA<UnknownException>().having(
        (UnknownException e) => e.cause,
        'cause',
        same(unknown),
      ),
    );
  });
}
