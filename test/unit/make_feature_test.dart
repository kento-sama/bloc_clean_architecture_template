import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/make_feature.dart';

/// The files that the command changes. The tests use copies of the real ones,
/// so they also notice when a comment that the command looks for is gone.
const _connected = [
  'pubspec.yaml',
  'lib/app/injection.dart',
  'lib/app/more_screen.dart',
  'lib/app/route_access.dart',
  'lib/app/router.dart',
  'lib/app/shell.dart',
  'lib/core/access/permissions.dart',
];

void main() {
  late Directory root;
  String read(String path) => File('${root.path}/$path').readAsStringSync();
  Map<String, String> snapshot() => {
    for (final file in root.listSync(recursive: true).whereType<File>())
      file.path: file.readAsStringSync(),
  };

  setUp(() {
    root = Directory.systemTemp.createTempSync('make_feature_');
    for (final path in _connected) {
      File('${root.path}/$path')
        ..createSync(recursive: true)
        ..writeAsBytesSync(File(path).readAsBytesSync());
    }
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('names are understood in every spelling', () {
    for (final name in [
      'purchase_orders',
      'purchase-orders',
      'PurchaseOrders',
    ]) {
      final names = FeatureNames(name);
      expect(
        [names.snake, names.path, names.camel, names.label, names.permission],
        [
          'purchase_orders',
          'purchase-orders',
          'purchaseOrders',
          'Purchase orders',
          'purchase_orders.view',
        ],
      );
      expect(
        [names.snakeOne, names.model],
        ['purchase_order', 'PurchaseOrder'],
      );
    }
    for (final (name, model) in [
      ('categories', 'Category'),
      ('addresses', 'Address'),
      ('houses', 'House'),
      ('status', 'Status'),
      ('inventory', 'Inventory'),
    ]) {
      expect(FeatureNames(name).model, model);
    }
    expect(FeatureNames('people', singular: 'person').model, 'Person');
  });

  test('names that cannot work are refused', () {
    for (final name in [
      '',
      '2fast',
      'a/b',
      '../x',
      'switch',
      'session',
      'maps',
    ]) {
      expect(
        () => FeatureNames(name),
        throwsA(isA<MakeFeatureException>()),
        reason: name,
      );
    }
  });

  test('a new tab is connected everywhere', () {
    final branches = 'StatefulShellBranch('
        .allMatches(read('lib/app/router.dart'))
        .length;
    final files = makeFeature(root, FeatureNames('sample_things'));

    for (final file in files) {
      expect(File('${root.path}/$file').existsSync(), isTrue, reason: file);
    }
    expect(
      read('lib/core/access/permissions.dart'),
      contains("sampleThingsView = 'sample_things.view';"),
    );
    expect(
      read('lib/app/route_access.dart'),
      contains(
        "('/sample-things', AccessRule([Permissions.sampleThingsView])),",
      ),
    );
    expect(read('lib/app/router.dart'), contains('const SampleThingsScreen()'));
    expect(
      read('lib/app/injection.dart'),
      stringContainsInOrder([
        "import '../features/sample_things/sample_things_injection.dart';",
        'registerSampleThings(di);',
      ]),
    );
    expect(
      read('lib/app/shell.dart'),
      contains("(branch: $branches, path: '/sample-things', "),
    );
  });

  test('an entry of More comes before the rule for /more itself', () {
    makeFeature(root, FeatureNames('sample_things'), onMore: true);

    final rules = read('lib/app/route_access.dart');
    expect(rules.indexOf("('/more/sample-things'"), greaterThan(0));
    expect(
      rules.indexOf("('/more/sample-things'"),
      lessThan(rules.indexOf("('/more',")),
    );
    expect(
      read('lib/app/router.dart'),
      contains("('sample-things', SampleThingsScreen())"),
    );
    expect(
      read('lib/app/more_screen.dart'),
      contains("('/more/sample-things', "),
    );
    expect(read('lib/app/shell.dart'), isNot(contains('sample-things')));
  });

  test('nothing changes when the feature exists or a line is missing', () {
    makeFeature(root, FeatureNames('sample_things'));
    final before = snapshot();
    for (final (name, onMore) in [
      ('sample_things', false),
      ('sample_things', true),
      ('members', true),
      ('home', false),
    ]) {
      expect(
        () => makeFeature(root, FeatureNames(name), onMore: onMore),
        throwsA(isA<MakeFeatureException>()),
        reason: name,
      );
    }
    expect(snapshot(), before);

    final shell = File('${root.path}/lib/app/shell.dart');
    shell.writeAsStringSync(
      shell.readAsStringSync().replaceAll('make_feature adds tabs', 'removed'),
    );
    final withoutLine = snapshot();
    expect(
      () => makeFeature(root, FeatureNames('other_samples')),
      throwsA(isA<MakeFeatureException>()),
    );
    expect(snapshot(), withoutLine);
  });
}
