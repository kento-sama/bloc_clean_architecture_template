import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/rename_app.dart';

final _starterName = RegExp(
  r'com[./\\]example|Starter App|starter[-_]api|starter_app|starterApp|starter only',
);
const _icon = 'windows/runner/resources/app_icon.ico';

/// The command removes this test together with itself.
void main() {
  late Directory parent;
  late Directory root;
  String read(String path) => File('${root.path}/$path').readAsStringSync();

  /// Names and contents, so a test can tell whether anything changed.
  Map<String, List<int>> snapshot() => {
    for (final file in root.listSync(recursive: true).whereType<File>())
      file.path: file.readAsBytesSync(),
  };

  setUp(() {
    parent = Directory.systemTemp.createTempSync('rename_app_');
    root = Directory('${parent.path}/copy')..createSync();
    for (final part in [
      'pubspec.yaml', 'pubspec.lock', 'README.md', 'docs', 'lib', 'test', //
      'tool', 'android/app/build.gradle.kts', 'android/app/src/main', //
      'ios/Runner', 'ios/Runner.xcodeproj/project.pbxproj', //
      'windows/CMakeLists.txt', 'windows/runner',
    ]) {
      final files = FileSystemEntity.isDirectorySync(part)
          ? Directory(part).listSync(recursive: true).whereType<File>()
          : [File(part)];
      for (final file in files) {
        File('${root.path}/${file.path}')
          ..createSync(recursive: true)
          ..writeAsBytesSync(file.readAsBytesSync());
      }
    }
  });
  tearDown(() => parent.deleteSync(recursive: true));

  test('the name changes everywhere, and nothing of the starter is left', () {
    final icon = File(_icon).readAsBytesSync();
    renameApp(root, AppNames('  Booking  Desk-Pro ', org: 'org.example.team'));

    expect(
      read('pubspec.yaml'),
      matches(RegExp(r'^name: booking_desk_pro\r?\n')),
    );
    expect(
      read('lib/core/brand/brand.dart'),
      contains("name = 'Booking Desk-Pro'"),
    );
    expect(
      read('android/app/build.gradle.kts'),
      contains('applicationId = "org.example.team.booking_desk_pro"'),
    );
    expect(
      read('ios/Runner.xcodeproj/project.pbxproj'),
      contains('= org.example.team.bookingDeskPro;'),
    );
    expect(
      read(
        'android/app/src/main/kotlin/org/example/team/booking_desk_pro/'
        'MainActivity.kt',
      ),
      contains('package org.example.team.booking_desk_pro'),
    );
    expect(File('${root.path}/$_icon').readAsBytesSync(), icon);

    for (final entity in root.listSync(recursive: true)) {
      final path = entity.path.substring(root.path.length);
      expect(path, isNot(matches(_starterName)));
      expect(path, isNot(contains('rename_app')));
      if (entity is File && !path.endsWith('.png') && !path.endsWith('.ico')) {
        final text = String.fromCharCodes(entity.readAsBytesSync());
        expect(_starterName.hasMatch(text), isFalse, reason: path);
        expect(text.contains('rename_app'), isFalse, reason: path);
      }
    }
  });

  test('keeping the organization keeps its folder', () {
    renameApp(root, AppNames('Clinic'));
    expect(
      read('android/app/src/main/kotlin/com/example/clinic/MainActivity.kt'),
      contains('package com.example.clinic'),
    );
  });

  test('names that cannot work are refused', () {
    final taken = packages(root);
    for (final (name, org) in [
      ('', 'com.example'),
      ('2 Fast', 'com.example'),
      ("Ana's Shop", 'com.example'),
      ('Starter App', 'com.example'),
      ('Switch', 'com.example'),
      ('Dio', 'com.example'),
      ('Booking Desk', 'example'),
      ('Booking Desk', 'Com.Example'),
      ('Booking Desk', 'com.new'),
    ]) {
      expect(
        () => AppNames(name, org: org, takenPackages: taken),
        throwsA(isA<RenameAppException>()),
        reason: '$name $org',
      );
    }
  });

  test('the template itself and a renamed app are left alone', () {
    final guard = File('${parent.path}/new-project.ps1')..createSync();
    final before = snapshot();
    expect(
      () => renameApp(root, AppNames('Clinic')),
      throwsA(isA<RenameAppException>()),
    );
    expect(snapshot(), before);

    guard.deleteSync();
    renameApp(root, AppNames('Clinic'));
    final renamed = snapshot();
    expect(
      () => renameApp(root, AppNames('Hospital')),
      throwsA(isA<RenameAppException>()),
    );
    expect(snapshot(), renamed);
  });
}
