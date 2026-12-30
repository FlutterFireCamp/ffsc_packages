# Governance

This document says who does what, who decides, and how `main` is protected. It
is written for a team of four and should stay short.

## Mission

Publish small, reliable and well-documented Dart and Flutter packages that any
developer can use and contribute to.

## Roles and permissions

| Role | People | GitHub role | Responsibilities |
|---|---:|---|---|
| Lead | 1 | Admin | Architecture, standards, final decisions, access management, release approval |
| Maintainer | 1 | Maintain | Repository health, CI, dependencies, code review, package development, releases when authorized by the Lead |
| Developer | 2 | Write | Package development, tests, documentation, bug fixes, code review |

External contributors need no access: they open pull requests from a fork.

Owners of the GitHub organization also have admin access to this repository, so
that it can be recovered if the Lead loses access. They follow the same rules as
everyone else and do not change its settings without the agreement of the Lead.

Access follows the role. It is granted by the Lead, and removed as soon as
someone leaves the team or changes role.

## Decisions

| Decision | Who decides |
|---|---|
| Implementation details inside a package | The author and the reviewer |
| Public API of a package, new dependency | The Maintainer or the Lead |
| New package, breaking change, architecture, standards | The Lead, after discussion in an issue |
| Governance, permissions, release | The Lead |

We look for agreement first. If there is none after a reasonable discussion, the
Lead decides and writes down the reason in the issue or pull request.

Decisions that are costly to reverse are recorded as an Architecture Decision
Record in `docs/decisions/`.

## Sensitive files

Changes to these files need a review from the Lead or the Maintainer:

- `.github/`: workflows, code owners, rulesets and templates
- `docs/governance/`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md` and
  `LICENSE`
- configuration files at the root of the repository

There are two owners on purpose. Nobody can approve their own pull request, so a
single owner could never get their own changes approved.

## Protection of `main`

| Rule | Initial setup | Once the team has validated the setup |
|---|---|---|
| Changes go through a pull request | Yes | Yes |
| Force push and deletion blocked | Yes | Yes |
| Review conversations resolved | Yes | Yes |
| Squash merge only | Yes | Yes |
| CI checks pass | As soon as CI exists | Yes |
| Approvals required | 0 | 1 |
| Code owner review on sensitive files | No | Yes |

During the initial setup the Lead works alone, so requiring an approval would
block every change. The initial setup ends before work on the first package
starts.

The active rules are kept in
[`.github/rulesets/main.json`](../../.github/rulesets/main.json). Any change to
the GitHub settings must be made in that file too.

### Emergency bypass

The ruleset lets only the Lead bypass these rules, and only through a pull
request. A bypass is allowed only to:

- fix a vulnerability or a broken published version;
- repair a CI failure that blocks every pull request.

The pull request explains why the bypass was needed. The Maintainer reviews it
within two working days after the merge, and any problem found is fixed in a new
pull request.

## Communication

- **Work and decisions** are discussed in issues and pull requests, so that they
  can be found later. A decision made in a call or a chat is summarized there.
- **Reviews:** a first review is given within one working day.
- **Blocked work:** if you are stuck for more than half a day, ask the
  Maintainer, then the Lead.
- **Disagreements** are about the code, not the person. If a discussion goes in
  circles, the Lead decides.
- **Behavior problems** follow the [code of conduct](../../CODE_OF_CONDUCT.md),
  and **vulnerabilities** follow the [security policy](../../SECURITY.md).

## Changing this document

Open a pull request. The Lead approves it, or the Maintainer when the Lead is the
author.
