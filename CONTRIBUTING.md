# Contributing

Thank you for helping improve these packages. By taking part, you agree to
follow the [code of conduct](CODE_OF_CONDUCT.md).

Code, documentation, commit messages and changelogs are written in English.
Issues and pull request discussions can be in English or French.

## Before you start

- **Bug or small fix:** open a pull request directly, or an issue if you do not
  plan to fix it yourself.
- **New feature, new package or breaking change:** open an issue first, so that
  the approach is agreed before you write the code.
- **Vulnerability:** do not open an issue. Follow the
  [security policy](SECURITY.md).

## Set up your machine

Use **Flutter 3.47.6**, the reference version of this repository. Another version
may format the code differently.

```shell
git clone https://github.com/FlutterFireCamp/ffsc_packages.git
cd ffsc_packages
flutter pub get
git config core.hooksPath .githooks
```

The last command enables a Git hook that rejects a commit message with a
co-author or an AI tool signature.

Run these commands from the root of the repository:

| Command | What it does |
|---|---|
| `dart run melos run check` | Checks formatting, analysis and tests in every package |
| `dart run melos format` | Formats the code |
| `dart run melos test --scope=my_package` | Tests a single package |

Run `dart run melos run check` before you open a pull request. CI runs the same
checks, and also tests your change with the latest Flutter version.

### Create a package

Once the package has been agreed in an issue:

```shell
dart run tool/bin/create_package.dart my_package -d "What the package does, in 60 to 180 characters."
```

Add `--flutter` only if the package needs the Flutter SDK. Then run
`flutter pub get`, and replace the sample code.

### Standards

- [Code and architecture](docs/standards/CODE_AND_ARCHITECTURE.md)
- [Testing and documentation](docs/standards/TESTING_AND_DOCUMENTATION.md)
- [Dependencies and versioning](docs/standards/DEPENDENCIES_AND_VERSIONING.md)

Releases are handled by the Lead and the Maintainer. See the
[release process](docs/release/RELEASE_PROCESS.md).

## Workflow

`main` is the only long-lived branch and must always be releasable.

1. Create a branch from an up-to-date `main`. External contributors work from a
   fork.
2. Make one focused change, with its tests and documentation.
3. Open a pull request to `main`. Use a draft if it is not ready for review.
4. Resolve every review conversation.
5. The pull request is squashed into a single commit on `main`.

### Branch names

Use `<type>/<short-description>`, for example `feat/retry-policy`.

| Type | Use it for |
|---|---|
| `feat` | A new feature |
| `fix` | A bug fix |
| `refactor` | A code change that does not alter behavior |
| `docs` | Documentation only |
| `test` | Tests only |
| `chore` | Tooling, CI, dependencies and other maintenance |

### Commit messages and pull request titles

Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/),
with the types above and the package name as the scope:

```text
feat(my_package): add a retry policy
fix(my_package)!: reject negative timeouts
```

`!` marks a breaking change. The pull request title becomes the commit message
on `main`, and changelogs are built from it, so write it for the people who use
the package.

## Authorship

Every commit has exactly one author: the person who takes responsibility for it.

- `Co-authored-by` trailers are not accepted.
- All commits in a pull request have the same author. To build on someone else's
  work, open a separate pull request.
- Apply review suggestions in your own commit. GitHub's **Commit suggestion**
  button adds the reviewer as a co-author.
- You may use AI assistants, but you must understand, test and answer for
  everything you submit. An AI tool is never an author or co-author, and
  signatures such as "Generated with ..." are not accepted in commits, pull
  requests or changelogs.

Dependabot is the only exception: it authors its own dependency updates.

If a commit on your branch breaks these rules, rewrite it before asking for a
review: `git commit --amend` for the last commit, `git rebase -i main` for older
ones. CI checks these rules on every pull request.

## Pull requests

A pull request is ready for review when:

- it does one thing, and its description explains why the change is needed;
- new behavior is tested, and a bug fix comes with a test that failed before it;
- public API changes are documented;
- breaking changes are marked with `!` and explain how to migrate;
- it contains no secret, credential or personal data.

Reviewers look at correctness, public API design, tests and documentation, in
that order. They say clearly which comments must be addressed before merging and
which are optional.

Who can approve what is described in the
[governance document](docs/governance/GOVERNANCE.md).
