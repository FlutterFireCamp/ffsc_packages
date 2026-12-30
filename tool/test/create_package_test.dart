import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:repo_tool/create_package.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const _description =
    'A sample package used to check that the templates produce valid files.';

const _rootPubspec = '''
name: workspace
# This comment must survive.
workspace:
  - tool

dev_dependencies:
  lints: any
''';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('create_package_test');
    File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(_rootPubspec);
    File(p.join(root.path, 'LICENSE')).writeAsStringSync('MIT License\n');
    _copyTemplates(root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  String read(String path) => File(p.join(root.path, path)).readAsStringSync();

  for (final kind in PackageKind.values) {
    test('creates a complete ${kind.name} package', () {
      final package = createPackage(
        root: root,
        name: 'my_package',
        description: _description,
        kind: kind,
      );

      final files = {
        for (final file in package.listSync(recursive: true).whereType<File>())
          p.posix.joinAll(p.split(p.relative(file.path, from: package.path))):
              file.readAsStringSync(),
      };
      expect(
        files.keys,
        containsAll([
          'CHANGELOG.md',
          'LICENSE',
          'README.md',
          'analysis_options.yaml',
          'lib/my_package.dart',
          'pubspec.yaml',
        ]),
      );
      expect(files.keys, contains(startsWith('test/')));
      expect(files.keys, contains(startsWith('example/')));
      expect(files.keys, everyElement(isNot(contains('.tmpl'))));
      expect(files.keys, everyElement(isNot(contains('{{'))));
      expect(files.values, everyElement(isNot(contains('{{'))));

      final pubspec = loadYaml(files['pubspec.yaml']!) as YamlMap;
      expect(pubspec['name'], 'my_package');
      expect(pubspec['description'], _description);
      expect(pubspec['resolution'], 'workspace');
      final dependencies = pubspec['dependencies'] as YamlMap?;
      expect(
        dependencies?.containsKey('flutter') ?? false,
        kind == PackageKind.flutter,
      );
    });
  }

  test('adds the package to the workspace and keeps the rest unchanged', () {
    createPackage(root: root, name: 'my_package', description: _description);

    expect(
      read('pubspec.yaml'),
      _rootPubspec.replaceFirst(
        '  - tool\n',
        '  - tool\n  - packages/my_package\n',
      ),
    );
  });

  test('keeps a description that contains YAML syntax', () {
    const description =
        'Handles "quotes": colons, # hashes and other characters that YAML '
        'gives a meaning to.';
    createPackage(root: root, name: 'my_package', description: description);

    final pubspec =
        loadYaml(read('packages/my_package/pubspec.yaml')) as YamlMap;
    expect(pubspec['description'], description);
  });

  group('rejects without writing anything:', () {
    void expectRejected({
      String name = 'my_package',
      String description = _description,
    }) {
      expect(
        () => createPackage(root: root, name: name, description: description),
        throwsA(isA<CreatePackageException>()),
      );
      expect(read('pubspec.yaml'), _rootPubspec);
      expect(Directory(p.join(root.path, 'packages')).existsSync(), isFalse);
    }

    for (final name in [
      '',
      'MyPackage',
      'my-package',
      '1st',
      'class',
      '../x',
    ]) {
      test('the name "$name"', () => expectRejected(name: name));
    }

    test('a short description', () => expectRejected(description: 'Short.'));

    test('a long description', () => expectRejected(description: 'a' * 181));

    test(
      'a description on several lines',
      () => expectRejected(description: '$_description\n$_description'),
    );
  });

  test('does not overwrite an existing package', () {
    createPackage(root: root, name: 'my_package', description: _description);
    final readme = File(p.join(root.path, 'packages/my_package/README.md'))
      ..writeAsStringSync('Edited.');
    final pubspec = read('pubspec.yaml');

    expect(
      () => createPackage(
        root: root,
        name: 'my_package',
        description: _description,
      ),
      throwsA(isA<CreatePackageException>()),
    );
    expect(readme.readAsStringSync(), 'Edited.');
    expect(read('pubspec.yaml'), pubspec);
  });
}

void _copyTemplates(Directory root) {
  // Tests run from `tool/`, or from the root of the repository.
  final source = [
    Directory('templates'),
    Directory(p.join('..', 'templates')),
  ].firstWhere((directory) => directory.existsSync());
  for (final file in source.listSync(recursive: true).whereType<File>()) {
    final relative = p.relative(file.path, from: source.path);
    final copy = File(p.join(root.path, 'templates', relative));
    copy.parent.createSync(recursive: true);
    file.copySync(copy.path);
  }
}
