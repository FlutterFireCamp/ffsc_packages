import 'dart:io';

import 'package:args/args.dart';
import 'package:repo_tool/create_package.dart';

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(
      'description',
      abbr: 'd',
      help: 'What the package does, in 60 to 180 characters.',
    )
    ..addFlag(
      'flutter',
      negatable: false,
      help: 'Create a Flutter package instead of a pure Dart package.',
    )
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help.');
  final usage =
      'Usage: dart run tool/bin/create_package.dart <name> -d "<description>" '
      '[--flutter]\n\n${parser.usage}';

  try {
    final options = parser.parse(arguments);
    if (options.flag('help')) {
      stdout.writeln(usage);
      return;
    }
    final description = options.option('description');
    if (options.rest.length != 1 || description == null) {
      throw const FormatException('A name and a description are required.');
    }
    final name = options.rest.single;
    createPackage(
      root: Directory.current,
      name: name,
      description: description,
      kind: options.flag('flutter') ? PackageKind.flutter : PackageKind.dart,
    );
    stdout.writeln(
      'Created packages/$name.\n\n'
      'Next steps:\n'
      '  1. flutter pub get\n'
      '  2. dart run melos run check\n'
      '  3. Replace the sample code and the TODOs in README.md.',
    );
  } on FormatException catch (error) {
    stderr.writeln('${error.message}\n\n$usage');
    exitCode = 64;
  } on CreatePackageException catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}
