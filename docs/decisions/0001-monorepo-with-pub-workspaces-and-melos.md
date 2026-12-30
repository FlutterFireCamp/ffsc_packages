# 0001: Monorepo with Pub Workspaces and Melos

- Status: accepted
- Date: 2026-12-30

## Context

We plan to publish several packages, maintained by the same four people. They
should share the same rules and tools, but each one must be released on its own
schedule.

## Decision

- All packages live in this repository, in `packages/`.
- Dart Pub Workspaces resolve the dependencies of all packages together.
- Melos runs the checks in every package, and calculates versions and
  changelogs. It is configured in the root `pubspec.yaml`.
- Each package has its own version, changelog and tags.
- Packages are listed one by one in the root `pubspec.yaml`. A pattern such as
  `packages/*` makes `pub get` fail while no package exists.
- New packages are generated from `templates/` by a script in `tool/`, so that
  they all start with the same structure.

## Consequences

- One change can update several packages and be tested as a whole.
- All packages must accept the same version of each shared dependency.
- Published packages cannot support Dart versions older than 3.6, which Pub
  Workspaces require.

## Alternatives

- **One repository per package:** the rules, CI and permissions would have to be
  maintained several times.
- **Pub Workspaces without Melos:** enough to resolve dependencies, but we would
  have to write our own versioning and changelog tools.
- **One version for all packages:** simpler, but users would receive releases
  that change nothing for them.
