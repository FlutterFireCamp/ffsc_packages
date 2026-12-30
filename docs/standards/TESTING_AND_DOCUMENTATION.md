# Testing and documentation

## Tests

`dart run melos run check` runs the tests of every package. Pure Dart packages
use `package:test`, and Flutter packages use `package:flutter_test`.

- Test behavior through the public API. Test a file in `lib/src/` directly only
  when its logic is hard to reach from outside.
- Every public feature has a test for its normal use and for its main failures.
- A bug fix starts with a test that fails without the fix.
- Tests do not use the network, real credentials or the current time. Replace
  them with fakes.
- A test that sometimes fails is a bug. Fix it or remove it: do not rerun it
  until it passes.
- Do not skip a test without a link to an issue.

There is no minimum coverage. Reviewers look for behavior that is not tested,
which a percentage does not show.

## Documentation

### API reference

Every public symbol has a `///` comment. The analyzer reports missing ones, and
the reviewer checks that they are useful:

- the first sentence says what the symbol does and stands on its own;
- exceptions, default values, units and accepted ranges are documented;
- a comment does not repeat the name: `/// The timeout.` on `timeout` is useless,
  `/// How long to wait for a response before failing.` is useful.

### README

The README is the page users see on pub.dev. It contains, in this order:

1. what the package does, and who it is for;
2. how to install it;
3. the shortest useful example, which must compile;
4. what the package does not do, and the platforms it supports;
5. where to ask for help.

No `TODO` may remain when a package is published.

### Example

Each package has a runnable example in `example/`. A single file is enough for
most packages. Create a complete Flutter app only when the package cannot be
understood without one.

### Changelog

`CHANGELOG.md` is generated from the pull request titles. See
[dependencies and versioning](DEPENDENCIES_AND_VERSIONING.md).
