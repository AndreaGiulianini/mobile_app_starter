import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_app_starter/core/config/app_config.dart';
import 'package:mobile_app_starter/utils/curl_logger.dart';

/// The one [Dio] of the app, fully configured.
///
/// Configured where it is created: `ClientAPI` must not mutate a dependency it
/// was handed, and the timeouts and base URL belong to the instance itself.
Dio createDio() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
    ),
  );
  // Compiled out of release builds by the dead-code eliminator.
  if (!kReleaseMode) {
    dio.interceptors.add(CurlLogger(printOnSuccess: true));
  }
  return dio;
}
