import 'dart:io';

const _usage = '''
Creates a feature in lib/features with its domain, data and presentation, and
connects it to the router, the menu, the access rules and the injection.

  dart run tool/make_feature.dart <name> [options]

  <name>             What the feature lists, usually a plural: invoices,
                     purchase_orders or PurchaseOrders.
  --more             Put it on the More screen instead of making it a tab.
  --singular=<name>  One of them, if removing the "s" does not give the right
                     word: people --singular=person.
  --help             Show this text.
''';

Future<void> main(List<String> arguments) async {
  if (arguments.contains('--help') || arguments.contains('-h')) {
    stdout.write(_usage);
    return;
  }
  try {
    final options = arguments.where((argument) => argument.startsWith('-'));
    final names = arguments.where((argument) => !argument.startsWith('-'));
    String? singular;
    for (final option in options) {
      if (option.startsWith('--singular=')) {
        singular = option.substring('--singular='.length);
      } else if (option != '--more') {
        throw MakeFeatureException('Unknown option $option.\n\n$_usage');
      }
    }
    if (names.length != 1) {
      throw MakeFeatureException('Give one name.\n\n$_usage');
    }

    final root = File.fromUri(Platform.script).parent.parent;
    final feature = FeatureNames(names.single, singular: singular);
    final onMore = options.contains('--more');
    final files = makeFeature(root, feature, onMore: onMore);

    // Longer and shorter names break lines in other places.
    final format = await Process.run(
      'dart',
      ['format', ...files],
      workingDirectory: root.path,
      runInShell: true,
    );
    if (format.exitCode != 0) {
      stderr.writeln('The files were written, but not formatted. Run:');
      stderr.writeln('  dart format lib test');
    }

    stdout.writeln('Created or changed:');
    for (final file in files) {
      stdout.writeln('  $file');
    }
    stdout.writeln(
      '''

Next:
  1. In the API, add the permission "${feature.permission}" and GET /${feature.path},
     which answers a list with "id" and "name". Until then only a superadmin
     sees the screen, with an error.
  2. Give the entity in lib/features/${feature.snake}/domain/entities its real
     fields, and read them in data/models.
  3. Choose an icon in ${onMore ? 'lib/app/more_screen.dart' : 'lib/app/shell.dart'}.''',
    );
  } on MakeFeatureException catch (exception) {
    stderr.writeln(exception.message);
    exitCode = 1;
  }
}

class MakeFeatureException implements Exception {
  const MakeFeatureException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The name of a feature in every form that the code needs.
class FeatureNames {
  FeatureNames(String name, {String? singular})
    : this._(_words(name), singular == null ? null : _words(singular));

  FeatureNames._(this._plural, List<String>? singular)
    : _singular =
          singular ??
          [..._plural.take(_plural.length - 1), _withoutPlural(_plural.last)] {
    if (_reservedWords.contains(camel) || _usedNames.contains(camel)) {
      throw MakeFeatureException(
        'The code already uses the name "$camel". Choose another one.',
      );
    }
    if (_usedClasses.contains(model)) {
      throw MakeFeatureException(
        'The code already uses the class "$model". '
        'Choose another one with --singular=<name>.',
      );
    }
  }

  final List<String> _plural;
  final List<String> _singular;

  /// purchase_orders: folder, file and permission.
  String get snake => _plural.join('_');

  /// purchase_order: files about one of them.
  String get snakeOne => _singular.join('_');

  /// purchase-orders: path of the screen and of the API.
  String get path => _plural.join('-');

  /// purchaseOrders: variables.
  String get camel => _camel(_plural);

  /// PurchaseOrders: the screen and its bloc.
  String get pascal => _plural.map(_capital).join();

  /// PurchaseOrder: the entity.
  String get model => _singular.map(_capital).join();

  /// Purchase orders: what people read.
  String get label => _capital(_plural.join(' '));

  String get permission => '$snake.view';
  String get permissionName => '${camel}View';

  static List<String> _words(String name) {
    final words = name
        .replaceAllMapped(
          RegExp('([a-z0-9])([A-Z])'),
          (match) => '${match[1]}_${match[2]}',
        )
        .toLowerCase()
        .split(RegExp('[-_ ]+'));
    final isValid =
        words.first.startsWith(RegExp('[a-z]')) &&
        words.every(RegExp(r'^[a-z0-9]+$').hasMatch);
    return isValid
        ? words
        : throw MakeFeatureException(
            '"$name" is not a name. Use letters, digits and underscores, '
            'and start with a letter.',
          );
  }

  static String _withoutPlural(String word) {
    if (word.length > 4 && word.endsWith('ies')) {
      return '${word.substring(0, word.length - 3)}y';
    }
    if (RegExp(r'(ss|sh|ch|x)es$').hasMatch(word)) {
      return word.substring(0, word.length - 2);
    }
    final isPlural = word.length > 2 && RegExp('[^sui]s\$').hasMatch(word);
    return isPlural ? word.substring(0, word.length - 1) : word;
  }

  static String _camel(List<String> words) =>
      words.first + words.skip(1).map(_capital).join();

  static String _capital(String word) =>
      word[0].toUpperCase() + word.substring(1);
}

/// Writes the feature into the project at [root] and returns the paths of all
/// files that it created or changed. It checks everything first, so a failure
/// changes nothing.
List<String> makeFeature(
  Directory root,
  FeatureNames feature, {
  bool onMore = false,
}) {
  final package = RegExp(
    r'^name: (\S+)',
    multiLine: true,
  ).firstMatch(File('${root.path}/pubspec.yaml').readAsStringSync())![1]!;
  final created = _newFiles(feature, package, onMore ? '/more/' : '/');

  final folder = 'lib/features/${feature.snake}';
  if (Directory('${root.path}/$folder').existsSync()) {
    throw MakeFeatureException('$folder already exists. Nothing was changed.');
  }
  for (final path in created.keys) {
    if (File('${root.path}/$path').existsSync()) {
      throw MakeFeatureException('$path already exists. Nothing was changed.');
    }
  }

  final permissions = _Source(root, 'lib/core/access/permissions.dart');
  final rules = _Source(root, 'lib/app/route_access.dart');
  final router = _Source(root, 'lib/app/router.dart');
  final injection = _Source(root, 'lib/app/injection.dart');
  final menu = _Source(
    root,
    onMore ? 'lib/app/more_screen.dart' : 'lib/app/shell.dart',
  );

  final path = '${onMore ? '/more/' : '/'}${feature.path}';
  if (permissions.contains(' ${feature.permissionName} =') ||
      rules.contains("'$path'") ||
      router.contains("'$path'")) {
    throw MakeFeatureException(
      'The app already has a permission ${feature.permission} or a screen '
      '$path. Nothing was changed.',
    );
  }

  permissions.insert(
    '// make_feature adds permissions here.',
    "static const ${feature.permissionName} = '${feature.permission}';",
  );
  rules.insert(
    '// make_feature adds rules here.',
    "('$path', AccessRule([Permissions.${feature.permissionName}])),",
  );
  router.addImport(
    "import '../features/${feature.snake}/presentation/screens/"
    "${feature.snake}_screen.dart';",
  );
  injection
    ..addImport(
      "import '../features/${feature.snake}/${feature.snake}_injection.dart';",
    )
    ..insert(
      '// make_feature adds features here.',
      'register${feature.pascal}(di);',
    );
  if (onMore) {
    router.insert(
      '// make_feature adds entries here.',
      "('${feature.path}', ${feature.pascal}Screen()),",
    );
    menu.insert(
      '// make_feature adds entries here.',
      "('$path', '${feature.label}', Icons.folder),",
    );
  } else {
    // A new branch comes last, so the numbers of the others stay right.
    final branch = router.count('StatefulShellBranch(');
    router.insert('// make_feature adds tabs here.', '''
StatefulShellBranch(
  routes: [
    GoRoute(path: '$path', builder: (_, _) => const ${feature.pascal}Screen()),
  ],
),''');
    menu.insert(
      '// make_feature adds tabs here.',
      "(branch: $branch, path: '$path', label: '${feature.label}', "
          'icon: Icons.folder),',
    );
  }

  final changed = [permissions, rules, router, menu, injection];
  created.forEach((path, content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  });
  for (final source in changed) {
    source.save();
  }
  return [...created.keys, for (final source in changed) source.path];
}

/// An existing file that gets a few more lines.
class _Source {
  _Source(Directory root, this.path) : _file = File('${root.path}/$path') {
    final text = _file.readAsStringSync();
    _lineEnd = text.contains('\r\n') ? '\r\n' : '\n';
    _lines = text.split(_lineEnd);
  }

  final String path;
  final File _file;
  late final String _lineEnd;
  late final List<String> _lines;

  bool contains(String text) => _lines.any((line) => line.contains(text));

  int count(String text) => _lines.where((line) => line.contains(text)).length;

  /// Puts [code] above the comment that starts with [marker].
  void insert(String marker, String code) {
    final index = _lines.indexWhere(
      (line) => line.trimLeft().startsWith(marker),
    );
    if (index < 0) {
      throw MakeFeatureException(
        '$path has no line "$marker". Put it back where the new lines '
        'belong. Nothing was changed.',
      );
    }
    final line = _lines[index];
    final indent = line.substring(0, line.length - line.trimLeft().length);
    _lines.insertAll(index, code.split('\n').map((line) => '$indent$line'));
  }

  void addImport(String line) {
    bool isImport(String line) => line.startsWith('import ');
    final next = _lines.indexWhere(
      (other) => other.startsWith("import '../") && other.compareTo(line) > 0,
    );
    _lines.insert(next < 0 ? _lines.lastIndexWhere(isImport) + 1 : next, line);
  }

  void save() => _file.writeAsStringSync(_lines.join(_lineEnd));
}

Map<String, String> _newFiles(FeatureNames f, String package, String parent) {
  final folder = 'lib/features/${f.snake}';
  return {
    '$folder/domain/entities/${f.snakeOne}.dart':
        '''
import 'package:equatable/equatable.dart';

class ${f.model} extends Equatable {
  const ${f.model}({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
''',
    '$folder/domain/repositories/${f.snakeOne}_repository.dart':
        '''
import '../entities/${f.snakeOne}.dart';

abstract interface class ${f.model}Repository {
  Future<List<${f.model}>> ${f.camel}();
}
''',
    '$folder/domain/usecases/${f.snakeOne}_use_cases.dart':
        '''
import '../entities/${f.snakeOne}.dart';
import '../repositories/${f.snakeOne}_repository.dart';

class Get${f.pascal} {
  const Get${f.pascal}(this._repository);

  final ${f.model}Repository _repository;

  Future<List<${f.model}>> call() => _repository.${f.camel}();
}
''',
    '$folder/data/models/${f.snakeOne}_model.dart':
        '''
import '../../domain/entities/${f.snakeOne}.dart';

class ${f.model}Model extends ${f.model} {
  ${f.model}Model.fromJson(Map<String, dynamic> json)
    : super(id: json['id'] as String, name: json['name'] as String);
}
''',
    '$folder/data/datasources/${f.snakeOne}_remote_data_source.dart':
        '''
import '../../../../core/network/api_client.dart';
import '../models/${f.snakeOne}_model.dart';

class ${f.model}RemoteDataSource {
  const ${f.model}RemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<${f.model}Model>> ${f.camel}() async => [
    for (final json in await _api.getAllPages('/${f.path}')) ${f.model}Model.fromJson(json),
  ];
}
''',
    '$folder/data/repositories/${f.snakeOne}_repository_impl.dart':
        '''
import '../../domain/entities/${f.snakeOne}.dart';
import '../../domain/repositories/${f.snakeOne}_repository.dart';
import '../datasources/${f.snakeOne}_remote_data_source.dart';

class ${f.model}RepositoryImpl implements ${f.model}Repository {
  const ${f.model}RepositoryImpl(this._remote);

  final ${f.model}RemoteDataSource _remote;

  @override
  Future<List<${f.model}>> ${f.camel}() => _remote.${f.camel}();
}
''',
    '$folder/presentation/bloc/${f.snake}_bloc.dart':
        '''
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_state.dart';
import '../../domain/entities/${f.snakeOne}.dart';
import '../../domain/usecases/${f.snakeOne}_use_cases.dart';

sealed class ${f.pascal}Event {
  const ${f.pascal}Event();
}

class ${f.pascal}Requested extends ${f.pascal}Event {
  const ${f.pascal}Requested();
}

class ${f.pascal}Bloc extends LoadBloc<${f.pascal}Event, List<${f.model}>> {
  ${f.pascal}Bloc(Get${f.pascal} get${f.pascal}) {
    on<${f.pascal}Requested>(
      (event, emit) => load(emit, get${f.pascal}.call),
      transformer: restartable(),
    );
  }
}
''',
    '$folder/presentation/screens/${f.snake}_screen.dart':
        '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/load_view.dart';
import '../../../auth/presentation/widgets/rights_listener.dart';
import '../bloc/${f.snake}_bloc.dart';

class ${f.pascal}Screen extends StatelessWidget {
  const ${f.pascal}Screen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => di<${f.pascal}Bloc>()..add(const ${f.pascal}Requested()),
    child: const _${f.pascal}View(),
  );
}

class _${f.pascal}View extends StatelessWidget {
  const _${f.pascal}View();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<${f.pascal}Bloc>();
    return RightsListener(
      // Other rights may mean another list.
      onChanged: () => bloc.add(const ${f.pascal}Requested()),
      child: Scaffold(
        appBar: AppBar(title: const Text('${f.label}')),
        body: LoadView(
          bloc: bloc,
          reload: const ${f.pascal}Requested(),
          builder: (items) => items.isEmpty
              ? const EmptyView(icon: Icons.folder, message: 'There is nothing here yet.')
              : RefreshIndicator(
                  onRefresh: () => bloc.reload(const ${f.pascal}Requested()),
                  child: PageWidth(
                    builder: (padding) => ListView.builder(
                      padding: padding,
                      itemCount: items.length,
                      itemBuilder: (context, index) =>
                          ListTile(title: Text(items[index].name)),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
''',
    '$folder/${f.snake}_injection.dart':
        '''
import 'package:get_it/get_it.dart';

import 'data/datasources/${f.snakeOne}_remote_data_source.dart';
import 'data/repositories/${f.snakeOne}_repository_impl.dart';
import 'domain/repositories/${f.snakeOne}_repository.dart';
import 'domain/usecases/${f.snakeOne}_use_cases.dart';
import 'presentation/bloc/${f.snake}_bloc.dart';

void register${f.pascal}(GetIt di) {
  di
    ..registerLazySingleton<${f.model}Repository>(
      () => ${f.model}RepositoryImpl(${f.model}RemoteDataSource(di())),
    )
    ..registerFactory(() => ${f.pascal}Bloc(Get${f.pascal}(di())));
}
''',
    'test/widget/${f.snake}_test.dart':
        '''
import 'package:flutter_test/flutter_test.dart';
import 'package:$package/app/route_access.dart';
import 'package:$package/core/access/permissions.dart';
import 'package:$package/features/auth/data/models/session_model.dart';

import '../support/app.dart';
import '../support/harness.dart';

Object? _server(String method, String path, _, Uri uri) =>
    switch ((method, path)) {
      ('GET', '/${f.path}') => [
        {'id': 'id-1', 'name': 'The first one'},
      ],
      _ => throw const ConnectionLost(),
    };

SessionModel _session(List<String> permissions) => SessionModel(
  token: 'token',
  context: contextJson(role: 'custom', permissions: permissions),
);

void main() {
  testWidgets('somebody with the permission sees the list', (tester) async {
    final app = TestApp(tester, api: _server);
    await app.start(session: _session([Permissions.${f.permissionName}]));
    await app.open('$parent${f.path}');
    expect(find.text('The first one'), findsOneWidget);
    await app.stop();
  });

  testWidgets('without the permission the screen stays closed', (tester) async {
    final app = TestApp(tester, api: _server);
    await app.start(session: _session([]));
    await app.open('$parent${f.path}');
    expect(app.path, homePath);
    await app.stop();
  });
}
''',
  };
}

const _reservedWords = {
  'assert', 'await', 'break', 'case', 'catch', 'class', 'const', 'continue', //
  'default', 'do', 'else', 'enum', 'extends', 'false', 'final', 'finally', //
  'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', 'return', 'super', //
  'switch', 'this', 'throw', 'true', 'try', 'var', 'void', 'while', 'with', //
  'yield',
};

/// Names that would mean two things in the app.
const _usedNames = {'session', 'access', 'apiClient', 'more'};

/// Classes that the new files use.
const _usedClasses = {
  'ApiClient', 'Equatable', 'Future', 'GetIt', 'List', 'LoadBloc', 'Map', //
  'Object', 'String',
};
