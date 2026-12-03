Groups 1 to 7 are for the implementer and consist of local file edits and read-only checks. The implementer never connects to the production server, never starts or re-runs the deploy workflow, never changes a GitHub setting or secret, and pushes only with the developer's go-ahead. Group 8 is developer-owned.

## 1. Preconditions (read-only)

- [ ] 1.1 Confirm `bootstrap/cache/config.php` is absent, then run `DB_DATABASE=wink php artisan migrate:status --no-interaction`. Verify: the output is for `wink` and lists nothing as Pending. If anything is pending, stop and report the names to the developer; do not migrate `wink` and do not continue to group 2.
- [ ] 1.2 Ask the developer whether another session is using `wink`; when it is free, run `vendor/bin/phpunit` once and note every failing and skipped test. Verify: the list is included in the hand-over notes, so CI failures can later be told apart from failures that already exist locally.
- [ ] 1.3 Look up the commit SHA of the current release of `shivammathur/setup-php` and `webfactory/ssh-agent` with read-only `gh api` calls. Verify: each SHA is 40 hex characters and resolves to the release tag noted beside it.

## 2. Schema baseline

- [ ] 2.1 Generate the baseline with `DB_DATABASE=wink php artisan schema:dump --path=tests/Fixtures/schema/ci-baseline.sql --no-interaction` (design D6). Verify: the file exists, and the number of `INSERT INTO \`migrations\`` lines equals the number of migrations 1.1 reported as Ran.
- [ ] 2.2 Remove the eight replay-list ledger lines named in design D6 from the baseline. Verify: `grep -c` for each of the eight names returns 0, and `git diff --stat` against the 2.1 output shows exactly eight deleted lines and nothing else.
- [ ] 2.3 Inspect the baseline for anything that is not structure. Verify: `grep -n '^INSERT INTO' tests/Fixtures/schema/ci-baseline.sql | grep -v 'migrations'` prints nothing, and `grep -n 'DEFINER=' tests/Fixtures/schema/ci-baseline.sql` prints nothing (or the definers are stripped and the reason noted).
- [ ] 2.4 Hand the baseline to the developer to read before it is committed, because the repository is public. Verify: the developer has confirmed it (task 8.3) before the file appears in any commit.

## 3. CI workflow

- [ ] 3.1 Create `.github/workflows/ci.yml` with the triggers in design D2, `permissions: contents: read`, a concurrency rule that cancels superseded runs except on `main` and whose group differs from `deploy-production`, and `timeout-minutes` on every job. Verify: the file parses as YAML (and passes `actionlint` if it is installed), and the `on:` block matches D2 exactly.
- [ ] 3.2 Add the `PHP syntax` job: PHP 8.4, then the command in design D4. Verify locally: the command exits 0 on the current tree, and exits 123 naming the file when pointed at a scratch directory outside the repository that holds one PHP file with a parse error and one template starting with an XML declaration (which must not be reported).
- [ ] 3.3 Add the `ESLint` job: Node 24, `npm ci`, `npm run lint`. Verify locally: `npm run lint` exits 0 and `git status --short` is unchanged before and after.
- [ ] 3.4 Add the `PHPUnit` job as laid out in design D6 and D7: `mysql:8.0` service with a `wink` database and a health check, PHP 8.4 with the listed extensions, `composer install`, Node 24 with `npm ci` and `npm run build`, `.env` from `.env.example` plus `key:generate`, database settings as job environment variables, `php artisan migrate --force --schema-path=tests/Fixtures/schema/ci-baseline.sql`, then `vendor/bin/phpunit`. Verify: the file still parses, no step uses `php artisan test`, and no secret is referenced anywhere in `ci.yml` (`grep -n 'secrets\.' .github/workflows/ci.yml` prints nothing).
- [ ] 3.5 Pin the third-party action in `ci.yml` to the SHA from 1.3 with the version in a trailing comment. Verify: `grep -n 'uses:' .github/workflows/ci.yml` shows a 40-character SHA for every action not owned by `actions/`.

## 4. First green run on GitHub

- [ ] 4.1 With the developer's go-ahead, push the feature branch (or ask the developer to push it). Verify: one run of the CI workflow appears for the push and shows the three checks by name. Confirm that no "Deploy to Production" run was started.
- [ ] 4.2 Read the migrate step's log. Verify: it shows the baseline being loaded, then the eight replay migrations and every migration newer than the baseline finishing as DONE. If a replay migration fails, apply the fallback in design D6 (restore its ledger line and let the tests that need its rows create them) and re-check.
- [ ] 4.3 Triage every failing test: an environment gap (missing extension, missing `mysql` client, missing build output) is fixed in the workflow; a test that relied on rows left in the local database is changed to create what it needs; a test that needs an absent binary must skip, as the WeasyPrint tests already do. Do not delete or weaken a test. A failure that also appears in the 1.2 list is reported to the developer, not hidden. After two unsuccessful attempts at the same failure, stop and hand it to the developer. Verify: the three checks are green on the branch head, and the hand-over notes list every test that was changed and why.
- [ ] 4.4 With the developer's go-ahead, open a draft pull request from the branch to `develop`. Verify: the three checks appear on the pull request as well as on the branch commit.

## 5. Deploy workflow

- [ ] 5.1 Restructure `.github/workflows/deploy-production.yml` per design D1 and D3: a `checks` job that calls `ci.yml`, a `deploy` job with `needs: checks` and `environment: production`, `if: github.ref == 'refs/heads/main'` on both, `permissions: contents: read`, the existing `deploy-production` concurrency group, and a manual-start input for the deletion guard's report-only mode. Verify: the file parses, the triggers are `push` to `main` and `workflow_dispatch` only, and no `pull_request` or `pull_request_target` trigger exists.
- [ ] 5.2 Replace the sync step's exclude list with the protect and exclude rules in design D9, defined once and used by both the dry run and the real sync. Verify with two scratch directories outside the repository (a fake checkout and a fake server holding uploads, links, an environment file, maintenance files and a stale source file): after the sync the server-owned paths are intact, the environment file is unchanged, and the stale source file and old built asset are gone.
- [ ] 5.3 Add the deletion guard before the "Enter maintenance mode" step (design D9). Verify with the same scratch directories: an unprotected file under `public/` makes the guard exit non-zero and print the path; with the report-only input it prints the path and exits 0; with no forbidden deletion it exits 0 silently.
- [ ] 5.4 Add `php artisan storage:link`, `php artisan canvas:publish` and `mkdir -p` for `storage/app/public/canvas/images` to the remote steps, in the order shown in design D10, leaving the existing ownership and permission commands as they are. Verify by reading `prod.sh` beside the workflow: every remote command in `prod.sh` is either present in the workflow or named in design D10 as deliberately not carried over.
- [ ] 5.5 Make "Exit maintenance mode" and "Start worker" run after a failure only when "Enter maintenance mode" succeeded (design D11). Verify by reading the step conditions: a run that fails in `checks` or in the guard reaches neither step.
- [ ] 5.6 Harden the file per design D13: pinned SHA for `webfactory/ssh-agent`, secrets passed to shell steps through `env:`, `timeout-minutes` on the deploy job. Verify: `grep -n 'uses:'` shows the pin, and no `run:` block contains `${{ secrets.`.
- [ ] 5.7 Confirm no host address or credential entered a tracked file. Verify: `git grep -nE '([0-9]{1,3}\.){3}[0-9]{1,3}' -- .github openspec/changes/add-ci-workflow-and-gated-deploy README.md` shows no server address, and the workflow reads the host only from `secrets.DEPLOY_SSH_HOST`.

## 6. Pre-commit hook

- [ ] 6.1 After 4.3 is green, remove the PHP syntax check and `npm run lint` from `.husky/pre-commit`, leaving the `update-browserslist-db` line. The working copy already holds an uncommitted edit to this file from the developer; tell the developer before changing it. Verify: the hook contains no `php -l` and no `npm run lint`, and `package.json` still has the `husky` dev dependency and the `prepare` script.

## 7. Documentation

- [ ] 7.1 Add a "Continuous integration and deployment" section to `README.md`: when the checks run and what they are, how the CI database is built, how to regenerate the baseline (the two commands and the replay list from design D6), when a deployment starts, the protected server paths, what to do when the deletion guard stops a run, that the queue worker is stopped and started by the deployment, and that the `schedule:run` cron entry is not managed by it. Verify: every command in the section matches the workflow files, and the section contains no server address.
- [ ] 7.2 Update the local, untracked `CLAUDE.md`: the Testing and Deployment sections describe the two workflows; the hook no longer lints, so `npm run lint` is run before pushing; `php artisan test` is not available and `vendor/bin/phpunit` is the runner; the Queues section notes that the deploy workflow restarts the worker. Verify by reading the changed sections against the delivered workflow files.
- [ ] 7.3 Run `openspec validate add-ci-workflow-and-gated-deploy --strict`. Verify: it reports the change as valid.

## 8. GitHub settings, server and first deployment (developer-owned)

Every task in this group is done by the developer, not by an agent: they change GitHub settings, touch the production server, or start a deployment. They are listed so the order is explicit and the change is not considered done until they are. An agent implementing this change stops after group 7 and hands these over.

- [ ] 8.1 Check the server for what the 2026-12-03 deploy run removed (the run's "Sync files" log lists every path): uploaded images under `storage/app/public/canvas/images`, the `public/storage` and `public/resumes` links, `public/vendor/canvas`, `public/.well-known/atproto-did`, `storage/app/archives` and `storage/app/papers-backup.sql`. Restore what is needed from backup, and recreate the links and Canvas assets. Verify: blog post images load, the blog admin loads with its styles and scripts, and the `.well-known` file is served.
- [ ] 8.2 Until 8.6, either do not merge anything to `main` or disable the workflow (`gh workflow disable deploy-production.yml`) and enable it again just before 8.6. Verify: no "Deploy to Production" run starts from the old workflow file in the meantime.
- [ ] 8.3 Read `tests/Fixtures/schema/ci-baseline.sql` before it is committed to the public repository. Verify: it holds table structure and migration names only, and nothing you would not publish.
- [ ] 8.4 Give the go-ahead for, or perform, the pushes and pull requests in 4.1 and 4.4.
- [ ] 8.5 In the `production` environment settings, restrict deployment branches to `main` only (it currently also allows `develop`), and decide whether to add yourself as a required reviewer. Verify: the environment's branch list shows only `main`.
- [ ] 8.6 Merge to `main` and watch the first run of the rewritten workflow. If the deletion guard stops it, nothing on the server has changed: for each listed path, either add a protect rule or accept its removal by starting the deployment by hand with the guard in report-only mode. Files a recent `prod.sh` run uploaded into `public/` from the working copy are the likely cause. Verify after the run: the site is out of maintenance mode, blog images and the blog admin work, `supervisorctl status` shows the worker running with a fresh start time, a queued job (for example a comment notification) is processed, and the `schedule:run` cron entry is still present.
- [ ] 8.7 After the first pull request run has made the check names selectable, add `PHP syntax`, `ESLint` and `PHPUnit` as required status checks on the `Protect Main` and `Protect Develop` rulesets. Verify: a pull request with a failing check cannot be merged without the bypass.
- [ ] 8.8 Set the repository's default workflow token permission to read-only. Verify: the Actions settings page shows "Read repository contents and packages permissions".
- [ ] 8.9 If a step added in 5.4 fails on the server for lack of permission, fix it on the server and re-run. Verify: `storage:link` and `canvas:publish` both complete in the deploy log.
- [ ] 8.10 After a few clean deployments, delete the local `prod.sh`, or keep it deliberately as a fallback. Verify: the choice is recorded in `CLAUDE.md`.
