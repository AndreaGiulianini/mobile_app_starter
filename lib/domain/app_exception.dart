import 'package:equatable/equatable.dart';

/// Base class for the app's own exceptions.
///
/// [message] is for logs and never reaches the screen: the widgets show
/// `localizedMessage`, chosen by type. Sealed, so a new subclass does not
/// compile until it has one. See ARCHITECTURE.md, "Errors".
/// [cause] and [stackTrace] carry the originating error (usually the
/// DioException) so a crash reporter still sees the request context; they are
/// excluded from equality.
///
/// Everything except [message] is a **named** parameter on every subclass:
/// positional `cause`/`statusCode` used to occupy different slots in different
/// subclasses, so two constructions four lines apart meant different things.
sealed class AppException extends Equatable implements Exception {
  const AppException(this.message, {this.cause, this.stackTrace});

  /// [error] itself when it is already one of ours, wrapped otherwise, so a
  /// failure state always has an [AppException] to carry.
  factory AppException.from(Object error, StackTrace stackTrace) =>
      error is AppException
      ? error
      : UnknownException(
          error.toString(),
          cause: error,
          stackTrace: stackTrace,
        );

  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  /// The HTTP status this maps to, where it maps to a fixed one. Subclasses
  /// tied to a single code override it with that code; [ServerException],
  /// where it varies, shadows it with a field.
  int? get statusCode => null;

  @override
  List<Object?> get props => <Object?>[message, statusCode];

  @override
  // The subclass name is what makes the log line useful. The lint allows it in
  // an abstract class, but does not see that a sealed one is abstract too.
  // ignore: no_runtimetype_tostring
  String toString() => '$runtimeType(${statusCode ?? '-'}): $message';
}

final class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause, super.stackTrace});
}

final class ServerException extends AppException {
  const ServerException(
    super.message, {
    this.statusCode,
    super.cause,
    super.stackTrace,
  });

  @override
  final int? statusCode;
}

/// Not `TimeoutException`: that name would shadow `dart:async`'s, making
/// `on TimeoutException` catch the wrong type wherever both are imported.
final class RequestTimeoutException extends AppException {
  const RequestTimeoutException(super.message, {super.cause, super.stackTrace});
}

// The next three are each tied to one status code, stated as an override
// rather than threaded through the constructor: an UnauthorizedException
// *is* a 401, it does not merely happen to carry one.
final class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message, {super.cause, super.stackTrace});

  @override
  int? get statusCode => 401;
}

final class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.cause, super.stackTrace});

  @override
  int? get statusCode => 404;
}

final class BadRequestException extends AppException {
  const BadRequestException(super.message, {super.cause, super.stackTrace});

  @override
  int? get statusCode => 400;
}

final class UnknownException extends AppException {
  const UnknownException(super.message, {super.cause, super.stackTrace});
}

/// Raised when a `CancelToken` fires. Flow control, not a failure: callers
/// catch it and return rather than rendering an error.
///
/// Carries no cause: there is no failure to report, so the message has a
/// default and nothing else to pass.
final class RequestCancelledException extends AppException {
  const RequestCancelledException([super.message = 'Request was cancelled']);
}

/// The response arrived but did not have the shape the parser expects —
/// a proxy error page, an empty body, a content-type mismatch.
final class ParsingException extends AppException {
  const ParsingException({super.cause, super.stackTrace})
    : super('Malformed response payload');
}
