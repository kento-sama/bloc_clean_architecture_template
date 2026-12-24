import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The rules in docs/architecture.md. Without a test, one wrong import is
/// quickly made and rarely noticed.
void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.replaceAll(r'\', '/'))
      .where((path) => path.endsWith('.dart'))
      .toList();

  /// Every import: a package, or the path of a file from `lib/` on.
  Iterable<(String, String)> imports(bool Function(String file) where) sync* {
    for (final file in files.where(where)) {
      final lines = File(file).readAsLinesSync();
      for (final line in lines) {
        final target = RegExp("^(?:import|export) '([^']+)'").firstMatch(line);
        if (target == null) continue;
        final uri = target[1]!;
        yield (
          file,
          uri.contains(':') ? uri : Uri.parse(file).resolve(uri).path,
        );
      }
    }
  }

  void expectNone(
    Iterable<(String, String)> found,
    bool Function(String target) forbidden,
  ) => expect([
    for (final (file, target) in found)
      if (forbidden(target)) '$file imports $target',
  ], isEmpty);

  bool isLayer(String path, String layer) =>
      RegExp('^lib/features/[^/]+/$layer/').hasMatch(path);

  test('the rules see the code', () {
    for (final layer in ['domain', 'data', 'presentation']) {
      expect(imports((file) => isLayer(file, layer)), isNotEmpty);
    }
  });

  test('domain knows no Flutter, no HTTP and no other layer', () {
    expectNone(
      imports((file) => isLayer(file, 'domain')),
      (target) => target.contains(':')
          ? target != 'package:equatable/equatable.dart'
          : !isLayer(target, 'domain') &&
                !target.startsWith('lib/core/access/') &&
                !target.startsWith('lib/core/error/'),
    );
  });

  test('data knows no screens', () {
    expectNone(
      imports((file) => isLayer(file, 'data')),
      (target) =>
          isLayer(target, 'presentation') ||
          target.startsWith('lib/app/') ||
          target.startsWith('package:flutter_bloc/') ||
          target.startsWith('package:material_ui/'),
    );
  });

  test('presentation reaches the server only through use cases', () {
    expectNone(
      imports((file) => isLayer(file, 'presentation')),
      (target) =>
          isLayer(target, 'data') ||
          target.contains('/domain/repositories/') ||
          target.startsWith('lib/core/network/') ||
          target.startsWith('lib/core/storage/') ||
          target.startsWith('lib/app/'),
    );
  });

  test('blocs know no widgets', () {
    expectNone(
      imports((file) => file.endsWith('_bloc.dart')),
      (target) =>
          target.startsWith('package:material_ui/') ||
          target.startsWith('package:flutter/') ||
          target.startsWith('lib/core/widgets/') ||
          target.contains('/presentation/widgets/') ||
          target.contains('/presentation/screens/') ||
          target == 'lib/core/di.dart',
    );
  });

  test('core knows no feature', () {
    expectNone(
      imports((file) => file.startsWith('lib/core/')),
      (target) =>
          target.startsWith('lib/features/') || target.startsWith('lib/app/'),
    );
  });
}
