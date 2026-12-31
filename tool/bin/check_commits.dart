import 'dart:convert';
import 'dart:io';

// A `package:` import would require `pub get` before every check.
// ignore: avoid_relative_lib_imports
import '../lib/commit_policy.dart';

const _usage = '''
Checks commits against the rules in CONTRIBUTING.md.

Usage:
  dart tool/bin/check_commits.dart message <file>
      Checks a message before it is committed. Used by the Git hook.
  dart tool/bin/check_commits.dart pull-request <base>..<head>
      Checks a pull request. Reads PR_TITLE, PR_BODY and PR_AUTHOR from the
      environment.
  dart tool/bin/check_commits.dart main <before>..<after>
      Checks commits that are already on main.
''';

void main(List<String> arguments) {
  if (arguments.length != 2) {
    stderr.writeln(_usage);
    exitCode = 64;
    return;
  }

  final [mode, target] = arguments;
  final List<String> problems;
  switch (mode) {
    case 'message':
      problems = checkText(cleanMessageFile(File(target).readAsStringSync()));
    case 'pull-request':
      final environment = Platform.environment;
      final commits = _readCommits(target);
      problems = [
        ...checkTitle(environment['PR_TITLE'] ?? ''),
        // Dependabot quotes release notes that we do not control.
        if (environment['PR_AUTHOR'] != 'dependabot[bot]')
          ...checkText(environment['PR_BODY'] ?? '')
              .map((problem) => 'Description: $problem'),
        ..._checkEach(commits, checkCommit),
        ...checkSingleAuthor(commits),
      ];
    case 'main':
      problems = _checkEach(
        _readCommits(target),
        (commit) => [...checkTitle(commit.subject), ...checkCommit(commit)],
      );
    default:
      stderr.writeln(_usage);
      exitCode = 64;
      return;
  }

  if (problems.isEmpty) {
    return;
  }
  // Never print the text that was checked: in CI, it could contain commands for
  // the runner.
  stderr.writeln('This does not follow the rules in CONTRIBUTING.md:');
  for (final problem in problems) {
    stderr.writeln('- $problem');
  }
  exitCode = 1;
}

List<String> _checkEach(
  List<Commit> commits,
  List<String> Function(Commit) check,
) => [
  for (final commit in commits)
    for (final problem in check(commit))
      '${commit.hash.substring(0, 7)}: $problem',
];

List<Commit> _readCommits(String range) {
  const format = '%H%x1f%an%x1f%ae%x1f%ce%x1f%B%x1e';
  final result = Process.runSync(
    'git',
    ['log', '--format=$format', '--end-of-options', range, '--'],
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (result.exitCode != 0) {
    stderr.writeln('Cannot read the commits in this range.');
    exit(2);
  }
  final commits = [
    for (final record in (result.stdout as String).split('\x1e'))
      if (record.trim().isNotEmpty)
        switch (record.trimLeft().split('\x1f')) {
          [
            final hash,
            final authorName,
            final authorEmail,
            final committerEmail,
            final message,
          ] =>
            Commit(
              hash: hash,
              authorName: authorName,
              authorEmail: authorEmail,
              committerEmail: committerEmail,
              message: message,
            ),
          _ => throw const FormatException('Unexpected output from git log.'),
        },
  ];
  if (commits.isEmpty) {
    stderr.writeln('There is no commit in this range.');
    exit(2);
  }
  return commits;
}
