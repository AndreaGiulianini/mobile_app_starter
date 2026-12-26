import 'package:dio/dio.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';

/// Runs a request, parsing included, and turns whatever goes wrong into an
/// [AppException]: nothing above `data/services/` ever sees a [DioException].
Future<T> withAppExceptions<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (exception) {
    throw _fromDio(exception);
  } catch (error, stackTrace) {
    // Dio did its part, so this comes from reading the payload: an empty body,
    // a field that is missing or of another type.
    throw ParsingException(cause: error, stackTrace: stackTrace);
  }
}

/// Exhaustive with no `default:` on purpose, so a dio release that adds a type
/// fails the build here. See ARCHITECTURE.md, "Errors".
AppException _fromDio(DioException exception) {
  // The originating exception rides along as `cause`, so a crash reporter
  // still sees the request context after the mapping.
  final StackTrace trace = exception.stackTrace;
  return switch (exception.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => RequestTimeoutException(
      'Request timed out',
      cause: exception,
      stackTrace: trace,
    ),
    DioExceptionType.badResponse => _fromStatusCode(exception),
    DioExceptionType.cancel => const RequestCancelledException(),
    DioExceptionType.connectionError => NetworkException(
      'No connection',
      cause: exception,
      stackTrace: trace,
    ),
    DioExceptionType.badCertificate => NetworkException(
      'Bad certificate',
      cause: exception,
      stackTrace: trace,
    ),
    // Dio decodes and casts the body itself, and calls it unknown when the body
    // is broken JSON, or anything but the type the caller asked for.
    DioExceptionType.unknown
        when exception.error is FormatException ||
            exception.error is TypeError =>
      ParsingException(cause: exception, stackTrace: trace),
    DioExceptionType.unknown => UnknownException(
      exception.message ?? 'Unknown error',
      cause: exception,
      stackTrace: trace,
    ),
  };
}

AppException _fromStatusCode(DioException exception) {
  final StackTrace trace = exception.stackTrace;
  final int? statusCode = exception.response?.statusCode;
  // Matched, not cast: `message` may be absent, null, or a list of validation
  // errors, and a TypeError thrown here would escape the hierarchy.
  final String message = switch (exception.response?.data) {
    {'message': final String message} => message,
    _ => exception.message ?? 'Unknown error',
  };

  return switch (statusCode) {
    400 => BadRequestException(message, cause: exception, stackTrace: trace),
    401 => UnauthorizedException(message, cause: exception, stackTrace: trace),
    404 => NotFoundException(message, cause: exception, stackTrace: trace),
    _ => ServerException(
      message,
      statusCode: statusCode,
      cause: exception,
      stackTrace: trace,
    ),
  };
}
