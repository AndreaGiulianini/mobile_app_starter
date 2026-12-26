import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/config/app_config.dart';
import 'package:mobile_app_starter/data/services/dio_factory.dart';

void main() {
  test('createDio sets the base URL and every timeout', () {
    // Dio has no timeout of its own: a missing one hangs for minutes.
    final BaseOptions options = createDio().options;

    expect(options.baseUrl, AppConfig.apiBaseUrl);
    expect(options.connectTimeout, AppConfig.connectTimeout);
    expect(options.receiveTimeout, AppConfig.receiveTimeout);
    expect(options.sendTimeout, AppConfig.sendTimeout);
  });
}
