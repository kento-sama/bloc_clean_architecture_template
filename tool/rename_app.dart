import 'dart:convert';
import 'dart:io';

const _usage = '''
Turns a copy of the starter into your own project: it replaces the name of the
starter in the code, the Android, iOS and Windows projects and the docs.
It works once and then removes itself.

  dart run tool/rename_app.dart "Booking Desk" --org=com.mycompany

  <name>          What people see. Letters, digits, spaces and hyphens.
  --org=<domain>  Your domain backwards. The app stores know the app by it, so
                  it cannot change after the release. Default: com.example,
                  a placeholder that Google Play refuses.
  --check         Only check the names. Change nothing.
  --skip-install  Do not run flutter pub get and dart format afterwards.
  --help          Show this text.
''';

const _starterPackage = 'starter_app';
const _starterOrg = 'com.example';

Future<void> main(List<String> arguments) async {
  if (arguments.contains('--help') || arguments.contains('-h')) {
    stdout.write(_usage);
    return;
  }
  try {
    var org = _starterOrg;
    final flags = <String>{};
    final names = <String>[];
    for (final argument in arguments) {
      if (argument.startsWith('--org=')) {
        org = argument.substring('--org='.length);
      } else if (argument == '--check' || argument == '--skip-install') {
        flags.add(argument);
      } else if (argument.startsWith('-')) {
        throw RenameAppException('Unknown option $argument.\n\n$_usage');
      } else {
        names.add(argument);
      }
    }
    if (names.length != 1) {
      throw RenameAppException(
        'Give one name, in quotes if it has spaces.\n\n$_usage',
      );
    }

    final root = File.fromUri(Platform.script).parent.parent;
    final app = AppNames(names.single, org: org, takenPackages: packages(root));
    if (flags.contains('--check')) return;

    final changed = renameApp(root, app);
    stdout.writeln('Changed $changed files. The app is now "${app.title}".');
    stdout.writeln('  Dart package  ${app.snake}');
    stdout.writeln('  Android       ${app.org}.${app.snake}');
    stdout.writeln('  iOS           ${app.org}.${app.camel}');

    if (!flags.contains('--skip-install')) {
      // A longer or shorter name can change where lines break.
      for (final command in [
        ['flutter', 'pub', 'get'],
        ['dart', 'format', 'lib', 'test', 'tool'],
      ]) {
        final result = await Process.run(
          command.first,
          command.sublist(1),
          workingDirectory: root.path,
          runInShell: true,
        );
        if (result.exitCode != 0) {
          stderr.writeln('This step failed. Run it yourself:');
          stderr.writeln('  ${command.join(' ')}');
          stderr.writeln(result.stderr);
          exitCode = 1;
          return;
        }
      }
    }
    if (Directory('${root.path}/build').existsSync()) {
      stdout.writeln('Run "flutter clean" once, to remove the old builds.');
    }
  } on RenameAppException catch (exception) {
    stderr.writeln(exception.message);
    exitCode = 1;
  }
}

class RenameAppException implements Exception {
  const RenameAppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The name of the app in every form that the projects need.
class AppNames {
  AppNames(
    String name, {
    this.org = _starterOrg,
    Set<String> takenPackages = const {},
  }) : title = name.trim().replaceAll(RegExp(r'\s+'), ' ') {
    if (!RegExp(r'^[A-Za-z][A-Za-z0-9 -]*$').hasMatch(title)) {
      throw const RenameAppException(
        'The name must start with a letter and may contain letters, digits, '
        'spaces and hyphens.',
      );
    }
    final orgParts = org.split('.');
    if (orgParts.length < 2 ||
        !orgParts.every(RegExp(r'^[a-z][a-z0-9]*$').hasMatch)) {
      throw const RenameAppException(
        'The organization must look like com.mycompany: lower case letters and '
        'digits, with at least one dot.',
      );
    }
    if (snake == _starterPackage) {
      throw const RenameAppException(
        'This is the name of the starter. Choose your own.',
      );
    }
    if (_reservedWords.contains(snake) || takenPackages.contains(snake)) {
      throw RenameAppException(
        'Dart already uses the name "$snake". Choose a longer name, for '
        'example "$title App".',
      );
    }
    // Java and Kotlin do not accept their own words in the name of a package.
    final javaWord = [...orgParts, snake].where(_javaWords.contains);
    if (javaWord.isNotEmpty) {
      throw RenameAppException(
        'Android does not accept "${javaWord.first}" in the application ID. '
        'Choose another name or organization.',
      );
    }
  }

  /// Booking Desk
  final String title;

  /// com.mycompany
  final String org;

  late final List<String> _words = title
      .toLowerCase()
      .split(RegExp('[ -]+'))
      .where((word) => word.isNotEmpty)
      .toList();

  /// booking_desk: the Dart package and the Android application.
  String get snake => _words.join('_');

  /// booking-desk: the address of the API.
  String get kebab => _words.join('-');

  /// bookingDesk: the iOS application.
  String get camel =>
      _words.first +
      _words
          .skip(1)
          .map((word) => word[0].toUpperCase() + word.substring(1))
          .join();

  /// The order matters: the organization is part of longer names.
  late final List<(String, String)> _replacements = [
    (_starterOrg, org),
    ('Starter App', title),
    ('starter-api', '$kebab-api'),
    ('starter_api', '${snake}_api'),
    (_starterPackage, snake),
    ('starterApp', camel),
  ];

  String replaceIn(String text) => _replacements.fold(
    text,
    (text, pair) => text.replaceAll(pair.$1, pair.$2),
  );
}

/// The packages that the app uses. Its own must have another name.
Set<String> packages(Directory root) {
  final lock = File('${root.path}/pubspec.lock');
  if (!lock.existsSync()) return const {};
  return {
    for (final match in RegExp(
      r'^  ([a-z0-9_]+):\s*$',
      multiLine: true,
    ).allMatches(lock.readAsStringSync()))
      match[1]!,
  };
}

/// Renames the app at [root] and returns the number of changed files. It
/// checks everything first, so a refusal changes nothing.
int renameApp(Directory root, AppNames app) {
  final pubspec = File('${root.path}/pubspec.yaml').readAsStringSync();
  if (!RegExp(
    '^name: $_starterPackage\\s*\$',
    multiLine: true,
  ).hasMatch(pubspec)) {
    throw const RenameAppException(
      'This app already has its own name. Nothing was changed.',
    );
  }
  if (File('${root.parent.path}/new-project.ps1').existsSync()) {
    throw const RenameAppException(
      'This is the template itself. Copy this folder to another place and run '
      'the command there, or run new-project.ps1, which also creates the API. '
      'Nothing was changed.',
    );
  }

  final kotlin = '${root.path}/android/app/src/main/kotlin';
  String activity(String org, String package) =>
      '$kotlin/${org.replaceAll('.', '/')}/$package/MainActivity.kt';
  final oldActivity = File(activity(_starterOrg, _starterPackage));
  if (!oldActivity.existsSync()) {
    throw RenameAppException(
      '${oldActivity.path} is missing. Nothing was changed.',
    );
  }

  // These belong to the starter only.
  final own = [
    File('${root.path}/tool/rename_app.dart'),
    File('${root.path}/test/unit/rename_app_test.dart'),
  ];
  final ownPaths = {for (final file in own) _path(file)};

  final changes = <File, String>{};
  for (final file in _files(root)) {
    if (ownPaths.contains(_path(file))) continue;
    // Latin-1 keeps every byte as it is, whatever the encoding of the file.
    final before = latin1.decode(file.readAsBytesSync());
    if (before.contains('\u0000')) continue; // A picture.
    var after = app.replaceIn(before);
    if (file.path.endsWith('.md')) after = after.replaceAll(_starterOnly, '');
    if (after != before) changes[file] = after;
  }

  changes.forEach((file, text) => file.writeAsBytesSync(latin1.encode(text)));

  // Kotlin expects MainActivity in a folder with the name of its package.
  final newActivity = File(activity(app.org, app.snake));
  newActivity.parent.createSync(recursive: true);
  oldActivity.renameSync(newActivity.path);
  var folder = oldActivity.parent;
  while (_path(folder) != _path(Directory(kotlin)) &&
      folder.listSync().isEmpty) {
    folder.deleteSync();
    folder = folder.parent;
  }

  for (final file in own) {
    if (file.existsSync()) file.deleteSync();
  }
  return changes.length;
}

/// Parts of the docs that make no sense any more after renaming.
final _starterOnly = RegExp(
  r'<!-- starter only -->\r?\n[\s\S]*?<!-- /starter only -->\r?\n(\r?\n)?',
);

String _path(FileSystemEntity entity) =>
    entity.absolute.path.replaceAll(r'\', '/');

/// All files except what tools create and Git ignores.
Iterable<File> _files(Directory folder) sync* {
  const skipped = {
    '.git', '.dart_tool', '.fvm', '.gradle', '.idea', 'build', 'ephemeral', //
    'Pods',
  };
  for (final entity in folder.listSync(followLinks: false)) {
    if (entity is File) {
      yield entity;
    } else if (entity is Directory &&
        !skipped.contains(_path(entity).split('/').last)) {
      yield* _files(entity);
    }
  }
}

const _reservedWords = {
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', //
  'default', 'do', 'else', 'enum', 'extends', 'false', 'final', 'finally', //
  'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', 'return', 'super', //
  'switch', 'this', 'throw', 'true', 'try', 'var', 'void', 'while', 'with', //
  'flutter', 'test',
};

const _javaWords = {
  'abstract', 'boolean', 'byte', 'char', 'double', 'final', 'float', 'fun', //
  'goto', 'implements', 'import', 'instanceof', 'int', 'interface', 'long', //
  'native', 'object', 'package', 'private', 'protected', 'public', 'short', //
  'static', 'strictfp', 'synchronized', 'throws', 'transient', 'typealias', //
  'typeof', 'val', 'volatile', 'when', 'default', 'class', 'new', 'return', //
};
