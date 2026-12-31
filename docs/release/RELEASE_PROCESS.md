# Release process

Each package is released on its own. The Lead approves every release, and the
Lead or the Maintainer carries it out.

The commands below use `my_package` and version `1.2.0` as examples.

## Before you start

- [ ] CI is green on `main`.
- [ ] No open issue or pull request must be part of this release.
- [ ] The README, the example and the API documentation match the code.
- [ ] `git grep -n TODO packages/my_package` finds nothing.
- [ ] For a breaking change, the changelog or the README explains how to migrate.

## 1. Prepare the version

```shell
git switch main
git pull
git fetch --tags
git switch -c chore/release-my_package
dart run melos version --scope=my_package --no-git-commit-version
```

Melos calculates the version from the commits since the last release, and
updates `pubspec.yaml` and `CHANGELOG.md`. It does not commit or tag anything.
If it finds nothing to release, stop here.

Read the new changelog entries as a user would, and rewrite those that are not
clear. Then commit:

```shell
git commit --all --message "chore(my_package): release 1.2.0"
```

If other packages of this repository depend on this one, Melos can update them
too. Release them after it.

## 2. Get it approved

Open a pull request with the same title. CI checks that the package can be
published. The Lead approves the pull request, or the Maintainer when the Lead is
the author. Merge it.

## 3. Publish

Follow [Publishing to pub.dev](PUBLISHING_TO_PUBDEV.md).

## 4. Tag the release

Tag the commit that was published, without changing anything in between:

```shell
git tag --annotate my_package-v1.2.0 --message "my_package 1.2.0"
git push origin my_package-v1.2.0
```

Melos uses this tag to find the start of the next release, so do not skip it.
Only the Lead and the Maintainer can create release tags, and nobody can move or
delete them.

## 5. Check the result

- [ ] The new version is on pub.dev, with the right README and changelog.
- [ ] The publisher is `flutterfirecamp.dev`.
- [ ] The score has not dropped. The **Scores** tab explains any lost point.
- [ ] The package can be added to a new project with `dart pub add my_package`.

## The first release of a package

The package already has version 0.1.0 and a changelog, so skip step 1. Check its
content in a pull request, then continue from step 3.

## When something goes wrong

A published version cannot be changed or deleted.

| Problem | What to do |
|---|---|
| Publishing fails | Fix the cause in a pull request, then start again from step 3. Do not create the tag. |
| The new version has a bug | Release a fix with a new patch version. |
| The new version is unusable or dangerous | [Retract it](PUBLISHING_TO_PUBDEV.md#retract-a-version), then release a fix. |
| The version contains a vulnerability | Follow the [security policy](../../SECURITY.md): prepare the fix privately, release it, then publish the advisory. |
| The version contains a secret | Revoke the secret first. Then retract the version and release a new one without it. |

For any problem that reached users, open an issue that explains the cause and how
to prevent it. For a vulnerability, wait until the advisory is published.
