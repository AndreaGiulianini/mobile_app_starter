import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/config/app_config.dart';

void main() {
  for (final String path in <String>['.env.dev', '.env.staging', '.env.prod']) {
    test('$path sets exactly what AppConfig reads', () {
      // A misspelled key is no error for the compiler: the app would quietly
      // use the default, and staging would talk to another server.
      final Map<String, String> values = <String, String>{
        for (final String line in File(path).readAsLinesSync())
          if (line.split('=') case [
            final String key,
            final String first,
            ...final List<String> rest,
          ])
            key: <String>[first, ...rest].join('='),
      };

      expect(
        values.keys,
        unorderedEquals(<String>['API_BASE_URL', 'ENVIRONMENT']),
      );
      expect(Uri.parse(values['API_BASE_URL']!).isAbsolute, isTrue);
      expect(Environment.values.asNameMap(), contains(values['ENVIRONMENT']));
    });
  }
}
