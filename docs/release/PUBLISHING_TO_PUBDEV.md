# Publishing to pub.dev

Publishing is manual for now. This page is step 3 of the
[release process](RELEASE_PROCESS.md): do not publish outside of it.

## Who can publish

Packages belong to the verified publisher
[flutterfirecamp.dev](https://pub.dev/publishers/flutterfirecamp.dev). Its members
can publish any of our packages with their own Google account, so:

- only the people who release packages are members, and there are at least two;
- their Google accounts use two-step verification;
- a member who leaves the team is removed the same day.

## Publish a version

Start from the merged release commit, with nothing else in your working copy:

```shell
git switch main
git pull
git status
flutter pub get
dart run melos run check
cd packages/my_package
dart pub publish --dry-run
```

Continue only if there is no warning. Read the list of files: it must not contain
a key, personal data or a file that users do not need.

```shell
dart pub publish
```

Check the name and the version one last time before you confirm. This cannot be
undone.

## Publish a new package

pub.dev cannot create a package directly in a publisher:

1. Check that the name is free: `https://pub.dev/packages/my_package` must not
   exist. A name can never be changed.
2. Publish the first version as described above. The package first belongs to
   your Google account.
3. **Right away**, open the package on pub.dev, go to **Admin**, enter
   `flutterfirecamp.dev` and select **Transfer to Publisher**. You must be an
   admin of the publisher. The transfer cannot be undone.

## Retract a version

Retracting hides a version from new users. It does not delete it, and projects
that already use it keep working.

- It is possible for 7 days after the version was published.
- It can be cancelled for 7 days after that.
- On pub.dev, open the package, then **Admin**, and select the version to
  retract.

Prefer a new version for an ordinary bug. Retract when a version is dangerous, or
when its dependency constraints are wrong.

## Automated publishing

Not enabled. pub.dev can accept versions published by GitHub Actions without a
stored password, through OpenID Connect. It only works for a package that already
exists, so its first version is always published by hand.

Enabling it is a decision for the Lead. It needs, for each package:

- an [ADR](../decisions/) and a publishing workflow started by a release tag;
- a GitHub environment that asks for the approval of the Lead;
- the repository, the tag pattern `my_package-v{{version}}` and this environment
  declared in the **Admin** tab of the package on pub.dev.

See the [pub.dev documentation](https://dart.dev/tools/pub/automated-publishing).
