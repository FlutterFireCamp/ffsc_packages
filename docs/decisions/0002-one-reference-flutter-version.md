# 0002: One reference Flutter version

- Status: accepted
- Date: 2026-12-30

## Context

The formatter and the analyzer can give different results from one Flutter
version to another. Without a common version, a change accepted on one machine
can be rejected on another.

## Decision

- Flutter 3.47.6 is the reference version for formatting, analysis and
  `pubspec.lock`, on our machines and in CI.
- CI also runs the tests with the latest stable version, currently 3.50.4.
- We do not use a Flutter version manager.

## Consequences

- Everyone gets the same result as CI.
- Problems with a newer Flutter version are found before we adopt it.
- Changing the reference version is done in its own pull request, which also
  contains any formatting changes.

## Alternatives

- **The latest stable version everywhere:** each Flutter release could break CI
  without any change on our side.
- **FVM:** useful when projects on one machine need different versions. Nobody
  needs it today, and it can be added later without changing the repository
  structure.
