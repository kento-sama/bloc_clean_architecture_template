import 'package:flutter_test/flutter_test.dart';

import '../../tool/module_name.dart';

void main() {
  group('module name singularization', () {
    test('handles ordinary plural suffixes', () {
      expect(singularSnakeCase('audit_logs'), 'audit_log');
      expect(singularSnakeCase('categories'), 'category');
      expect(singularSnakeCase('status_updates'), 'status_update');
    });

    test('preserves irregular and uncountable names', () {
      expect(singularSnakeCase('people'), 'person');
      expect(singularSnakeCase('data'), 'data');
      expect(singularSnakeCase('news'), 'news');
    });
  });
}
