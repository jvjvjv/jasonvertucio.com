## Why

Nothing checks a branch before it is merged: the only automated checks are the husky pre-commit hook (ESLint, plus a PHP syntax check added locally) and whatever the developer runs by hand, and the PHPUnit suite has never run anywhere but the developer's machine. Deployment has two paths that have drifted apart. `prod.sh` (untracked, run by hand) is the one that is kept up to date; `.github/workflows/deploy-production.yml` already deploys on every push to `main`, runs no tests first, and is missing the protections `prod.sh` has since gained. Its run on 2026-12-03 (the merge of PR #37) removed server-only files during the file sync: uploaded blog images under `storage/app/public`, the `public/storage` link, Canvas's published assets, `public/.well-known`, and the maintenance-mode files, which ended maintenance mode part-way through the release.

The developer wants tests and deployment to run on GitHub Actions: checks on every branch and on pull requests to `develop` and `main`, deployment from `main` only, the two lint commands moved out of the pre-commit hook, and the deploy workflow taking the place of `prod.sh`.

## What Changes

- **New CI workflow** with three independent checks:
  - a PHP syntax check over every tracked PHP file (the developer's `php -l -n` command, adjusted so it does not fail on `resources/views/blog/feed.blade.php` and so it reports every failing file, not just the first);
  - `npm run lint` (ESLint over `resources/js`, read-only);
  - the PHPUnit suite against a disposable MySQL database.
- **CI triggers**: a push to any branch, a pull request targeting `develop` or `main`, and a manual start.
- **A CI database that needs no existing database**: a committed baseline (table structure and the migration ledger only, no application data) is loaded into an empty MySQL service, then every migration not in the baseline runs. The eight migrations that create reference rows (permissions, built-in system prompts) are left out of the baseline's ledger so they run in CI and produce those rows. The migration chain itself is not repaired; it still cannot build a schema from nothing.
- **The deploy workflow is rebuilt to match `prod.sh`** and is gated on the checks:
  - it starts on a push to `main` (which is what merging a pull request produces) or by hand on `main`, never from a pull request event or another branch;
  - it runs the full check set on the commit first and touches the server only if every check passes;
  - it never deletes or overwrites server-owned paths (uploads, generated documents, links, published package assets, environment files, maintenance-mode files), and a pre-flight dry run stops the deployment before anything changes if the sync would delete such a path;
  - it gains the release steps the current workflow lacks: `storage:link`, `canvas:publish` and the Canvas image directory;
  - it keeps what already works: SSH from a GitHub-hosted runner using the existing `production` environment secrets, maintenance mode around the release, and stopping the queue worker before the sync and starting it after.
- **Workflow hardening**, because the repository is public: read-only token permissions, third-party actions pinned to a commit, deploy credentials reachable only by the deploy job on `main`, no `pull_request_target`.
- **Pre-commit hook**: the PHP syntax check and `npm run lint` are removed from `.husky/pre-commit` once CI is green. Husky itself stays for now (the hook keeps its `update-browserslist-db` line); removing husky is left as a follow-up decision.
- **Documentation**: `README.md` gains a section on CI, the baseline and deployment; the local `CLAUDE.md` is updated to match.
- **Developer-owned steps** (never run by an implementer): GitHub environment and ruleset settings, checking and restoring what the 2026-12-03 run removed from the server, the first deployment, and retiring the local `prod.sh`.

Not part of this change: repairing the migration chain, a staging environment, release directories or automated rollback, Pint or TypeScript checks in CI, a JavaScript test runner, changes to the server's cron or supervisor configuration.

## Capabilities

### New Capabilities

- `continuous-integration`: which automated checks run, when they run, what database the tests use, and what the local commit hook no longer does.
- `production-deployment`: when a deployment starts, what gates it, what it puts on the server, what it must never remove, and how the release steps and the queue worker restart are ordered.

### Modified Capabilities

<!-- None. No existing capability covers CI or deployment. -->

## Impact

- **New files**: `.github/workflows/ci.yml`; `tests/Fixtures/schema/ci-baseline.sql` (generated from the local test database, structure and migration ledger only).
- **Changed files**: `.github/workflows/deploy-production.yml` (rewritten), `.husky/pre-commit`, `README.md`, the local untracked `CLAUDE.md`.
- **Not changed**: application code, migrations, `phpunit.xml`, `package.json` scripts, `composer.json`, `prod.sh` (untracked; the developer keeps or deletes it).
- **GitHub**: the existing `production` environment and its three `DEPLOY_SSH_*` secrets are reused; no new secret is needed. Recommended setting changes are developer-owned: restrict the environment to `main` (it currently also allows `develop`), add the three checks as required status checks on the `Protect Main` and `Protect Develop` rulesets, and set the default workflow token to read-only.
- **Production server**: no new software, key or sudo rule is required by the design. The deploy keeps using the existing SSH identity and supervisor program. The developer needs to check the paths removed by the 2026-12-03 run regardless of this change.
- **Local workflow**: commits are no longer blocked by lint; lint and syntax errors surface on the pushed branch instead. Running `npm run lint` before pushing remains good practice.
- **Runtime cost**: the repository is public, so GitHub-hosted runner minutes are not billed. A branch push with an open pull request runs the checks twice (once per event); a merge to `main` runs them once more before deploying, which delays each deployment by the length of the check run.
