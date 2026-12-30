# Code and architecture

These rules apply to every package. They add to
[Effective Dart](https://dart.dev/effective-dart) and to the lint rules in
[`analysis_options.yaml`](../../analysis_options.yaml), which are checked
automatically and are not repeated here.

## Choosing the kind of package

| Kind | Use it when |
|---|---|
| Pure Dart | The package has no user interface. This is the default: it also works on servers and in command line tools. |
| Flutter | The package provides widgets or needs a Flutter API. |
| Flutter plugin | The package calls platform code. Record the decision in an [ADR](../decisions/), because plugins need native code and tests on each platform. |

If only part of a package needs Flutter, put that part in a second package that
depends on the pure Dart one.

## Layout

```text
packages/my_package/
├── lib/
│   ├── my_package.dart     public API: documentation and exports only
│   └── src/                implementation
├── test/
├── example/
├── analysis_options.yaml
├── CHANGELOG.md
├── LICENSE
├── pubspec.yaml
└── README.md
```

- Users import `package:my_package/my_package.dart` and nothing else.
- Code in `lib/src/` is private to the package. Another package never imports
  it, even in this repository.
- Packages must not depend on each other in a cycle.

## Public API

Everything exported is a promise: removing or changing it later is a breaking
change.

- Export only what users need. When in doubt, keep it in `src/`.
- Name the exported symbols with `show` when a file also contains private
  helpers.
- Prefer named parameters when there is more than one, or when the meaning is
  not obvious at the call site.
- Do not expose types from a dependency unless users need them. Otherwise, a
  major version of that dependency becomes a breaking change for us.
- Deprecate before removing: add `@Deprecated` with the replacement, and remove
  it in a later breaking release.

## Behavior

- **State:** no mutable global state. Users create objects and pass them where
  they are needed.
- **Outside services:** HTTP clients, clocks and storage can be replaced through
  the constructor, so that users and tests can provide their own.
- **Errors:** throw exception types that the package defines and documents. Do
  not let the exceptions of a dependency escape, and never ignore an error
  silently.
- **Resources:** a class that opens a connection, a stream or a timer has a
  `close` or `dispose` method.
- **Output:** a package never prints. It returns information or lets the user
  provide a logger.

## Secrets

- Never write a key, a token or personal data in code, tests, examples or logs.
- Exception messages and `toString` must not contain credentials.
- If a package takes a secret, its README explains where the secret can be
  stored safely. A key shipped inside a mobile or web app can be extracted.
