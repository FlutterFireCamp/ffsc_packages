/// Creates new packages from the files in `templates/`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml_edit/yaml_edit.dart';

/// The kinds of package that can be created.
enum PackageKind {
  /// A package that does not depend on the Flutter SDK.
  dart,

  /// A package that depends on the Flutter SDK.
  flutter,
}

/// Thrown when a package cannot be created. Nothing has been written.
class CreatePackageException implements Exception {
  /// Creates an exception with a [message] for the person running the script.
  CreatePackageException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => message;
}

const _templateSuffix = '.tmpl';

final _namePattern = RegExp(r'^[a-z][a-z0-9_]*$');

const _reservedWords = {
  'assert', 'break', 'case', 'catch', 'class', 'const', 'continue', //
  'default', 'do', 'else', 'enum', 'extends', 'false', 'final', 'finally',
  'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', 'return', 'super',
  'switch', 'this', 'throw', 'true', 'try', 'var', 'void', 'while', 'with',
};

/// Creates the package [name] in `packages/` and adds it to the workspace.
///
/// [root] is the root of the repository. Returns the directory of the new
/// package, or throws a [CreatePackageException] if the input is not valid or
/// the package already exists.
Directory createPackage({
  required Directory root,
  required String name,
  required String description,
  PackageKind kind = PackageKind.dart,
}) {
  _checkName(name);
  _checkDescription(description);

  final target = Directory(p.join(root.path, 'packages', name));
  if (target.existsSync()) {
    throw CreatePackageException('packages/$name already exists.');
  }

  final rootPubspec = File(p.join(root.path, 'pubspec.yaml'));
  final license = File(p.join(root.path, 'LICENSE'));
  final templates = [
    Directory(p.join(root.path, 'templates', 'common')),
    Directory(p.join(root.path, 'templates', kind.name)),
  ];
  for (final entity in [rootPubspec, license, ...templates]) {
    if (!entity.existsSync()) {
      throw CreatePackageException(
        '${entity.path} not found. Run this from the root of the repository.',
      );
    }
  }

  String fill(String text) => text
      .replaceAll('{{name}}', name)
      .replaceAll('{{description_yaml}}', jsonEncode(description))
      .replaceAll('{{description}}', description);

  // Read everything before writing, so that a failure leaves nothing behind.
  final files = <String, String>{'LICENSE': license.readAsStringSync()};
  for (final directory in templates) {
    for (final file in directory.listSync(recursive: true).whereType<File>()) {
      final relative = p.relative(file.path, from: directory.path);
      if (!relative.endsWith(_templateSuffix)) {
        throw CreatePackageException(
          '${file.path} must end with $_templateSuffix.',
        );
      }
      final path = relative.substring(
        0,
        relative.length - _templateSuffix.length,
      );
      files[fill(path)] = fill(file.readAsStringSync());
    }
  }
  final workspace = YamlEditor(rootPubspec.readAsStringSync())
    ..appendToList(['workspace'], 'packages/$name');

  for (final MapEntry(key: path, value: content) in files.entries) {
    File(p.join(target.path, path))
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }
  rootPubspec.writeAsStringSync(workspace.toString());
  return target;
}

void _checkName(String name) {
  if (!_namePattern.hasMatch(name) || _reservedWords.contains(name)) {
    throw CreatePackageException(
      '"$name" is not a valid package name. Use lowercase letters, digits and '
      'underscores, start with a letter, and avoid Dart reserved words.',
    );
  }
}

// pub.dev lowers the score of packages whose description is outside this range.
void _checkDescription(String description) {
  final length = description.length;
  if (length < 60 || length > 180 || description.contains('\n')) {
    throw CreatePackageException(
      'The description must be a single line of 60 to 180 characters '
      '(currently $length).',
    );
  }
}
