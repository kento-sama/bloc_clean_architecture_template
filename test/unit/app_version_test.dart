import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_app/core/config/app_config.dart';

import '../support/harness.dart';

void main() {
  test('the version sent to the server is the one of this build', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((line) => line.startsWith('version:'));
    expect(line.split(':')[1].trim().split('+').first, AppConfig.version);
  });

  test('every request names the version', () async {
    final api = FakeApi((_, _, _, _) => null);
    await api.client().get('/me');
    expect(api.lastHeaders['X-App-Version'], AppConfig.version);
  });

  test(
    'the client notices that the app is too old, and when that ends',
    () async {
      final api = FakeApi(
        (_, _, _, _) => throw const ApiError(426, 'app_outdated'),
      )..updateRequired = true;
      final client = api.client();
      await expectLater(client.get('/me'), failsWith('app_outdated'));
      expect(client.updateRequired.value, isTrue);

      // An update, or a lower minimum on the server, ends it.
      api
        ..updateRequired = false
        ..respond = (_, _, _, _) => null;
      await client.get('/me');
      expect(client.updateRequired.value, isFalse);
    },
  );
}
