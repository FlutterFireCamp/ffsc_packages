# Dependencies and versioning

## Dependencies

Every dependency of a package is also imposed on its users. Before adding one,
check that:

- the need cannot be met with a small amount of our own code;
- it is maintained, and preferably comes from a verified publisher;
- its license allows its use in an MIT project;
- it supports the same platforms as the package;
- it does not bring many other dependencies with it.

The Maintainer or the Lead approves new dependencies. The pull request explains
the choice.

- Use caret constraints, such as `^1.2.0`. The lower bound is the oldest version
  that has what we use.
- Do not publish a package with a Git or path dependency, or with a dependency
  override.
- Tools go in `dev_dependencies`. Those shared by every package go in the
  `pubspec.yaml` at the root.

All packages share one resolution and one `pubspec.lock`, which is committed. It
is not published, so users are not affected by it. Update it only with the
reference Flutter version given in the
[contributing guide](../../CONTRIBUTING.md#set-up-your-machine).

## Supported SDK versions

A package supports the last two stable Flutter lines, and the Dart versions they
contain. Today these are Flutter 3.47 and 3.50, so packages require Dart 3.13 or
later.

Dropping an old SDK is not a breaking change: users who stay on it keep getting
the last compatible version. Do it in a minor release, or in a patch release
before 1.0.0.

## Versions

Packages follow [Semantic Versioning](https://semver.org), and each package has
its own version. Melos calculates the next version from the commits on `main`
that changed the package:

| Commit | From 1.0.0 | Before 1.0.0 |
|---|---|---|
| Breaking change (`!`) | 1.4.2 → 2.0.0 | 0.4.2 → 0.5.0 |
| `feat` | 1.4.2 → 1.5.0 | 0.4.2 → 0.4.3 |
| `fix`, `refactor` | 1.4.2 → 1.4.3 | 0.4.2 → 0.4.3 |
| `docs`, `test`, `chore` | No release | No release |

A package starts at 0.1.0. It moves to 1.0.0 when it is used in a real
application and no breaking change is planned. The Lead decides.

A published version can never be replaced. If it is broken, publish a fix.

## Changelogs and tags

- Melos writes the changelog of each package from the commits. Edit it before
  the release if an entry is not clear to users.
- A release is tagged `<package>-v<version>`, for example `my_package-v1.2.0`.
- Never create a release tag outside the
  [release process](../release/RELEASE_PROCESS.md).
