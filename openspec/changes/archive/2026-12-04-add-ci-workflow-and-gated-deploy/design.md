## Context

See `proposal.md` for motivation. This section records what was observed in the repository and on GitHub on 2026-12-03, and what could not be checked.

**GitHub, observed (read-only queries)**

- The repository is **public**. The default workflow token permission is `write`; any action is allowed; SHA pinning is not required.
- Workflows: `copilot-setup-steps.yml` and `deploy-production.yml`. There is no test workflow.
- `deploy-production.yml` triggers on `push` to `main` and on manual dispatch, runs on `ubuntu-latest`, and deploys over SSH with rsync. It has run 8 times since 2026-08-09 (1 failure, 7 successes); the latest success was the merge of PR #37 on 2026-12-03. No self-hosted runner is registered. So the server is reachable from GitHub-hosted runners.
- Environment `production` exists with secrets `DEPLOY_SSH_HOST`, `DEPLOY_SSH_KNOWN_HOSTS` and `DEPLOY_SSH_PRIVATE_KEY`. It has no required reviewers and its branch policy allows **`develop` and `main`**.
- Rulesets `Protect Main` and `Protect Develop` require a pull request with one approval; neither requires a status check.

**The two deploy paths differ**

`prod.sh` is untracked (`.gitignore`: `prod.*`, `*.sh`) and deploys the developer's whole working copy, including untracked files. The workflow deploys a clean checkout.

| Concern | `prod.sh` | Current workflow | Target |
| --- | --- | --- | --- |
| What is synced | working copy, untracked files included | committed tree + built assets | committed tree + built assets |
| `storage/framework/down`, `maintenance.php` | protected | **deleted by the sync** | protected |
| `storage/app/public/**` (uploads) | excluded | **deleted by the sync** | protected |
| `public/storage` link | excluded, then `storage:link` | **deleted**, not recreated | protected, then `storage:link` |
| `public/vendor/canvas` | excluded, then `canvas:publish` | **deleted**, not republished | protected, then `canvas:publish` |
| `public/.well-known`, `public/resumes` | arrive from the working copy | **deleted** | protected |
| `bootstrap/cache/*` | excluded | deleted, rebuilt later | protected |
| `.github` | synced | excluded | excluded |
| Queue worker | `sudo supervisorctl stop` after the sync, start at the end | `supervisorctl stop` before the sync, start at the end | as the current workflow |
| Ownership and permissions | `sudo chown -R`, `sudo chgrp -R`, `sudo chmod -R g+w` | rsync `--chown`; `chgrp`/`chmod` on a narrower set, no sudo | as the current workflow |
| Tests before deploying | none | none | full check set |

The log of the 2026-12-03 run lists 414 deletions in the sync step. Besides stale built assets and files earlier `prod.sh` runs had uploaded from the working copy, they include 18 files under `storage/app/public/canvas/images`, `public/storage`, `public/vendor/canvas`, `public/.well-known/atproto-did`, `public/resumes`, `public/config.json`, `storage/app/papers-backup.sql`, `storage/app/archives/`, and both maintenance-mode files. Nothing was verified on the server.

**Hook and lint, observed**

- `.husky/pre-commit` at `HEAD` runs `npx update-browserslist-db@latest` and `npm run lint`. The working copy adds the PHP syntax check (uncommitted). Husky is active (`core.hooksPath` is `.husky/_`) and runs the hook with `sh -e`. There is no lint-staged configuration.
- `npm run lint` is `eslint resources/js`, without `--fix`. It currently **passes** (exit 0, about 90 seconds locally) and changes no file. It enforces Prettier through `eslint-plugin-prettier` (`prettier/prettier: error`).
- The developer's command, `find . -path ./vendor -prune -o -type f -name '*.php' -print0 | xargs -0 -n1 -P4 php -l -n`, currently **fails** (exit 124). `-n` ignores `php.ini`, so `short_open_tag` takes its built-in default of on, and line 1 of `resources/views/blog/feed.blade.php` (`{!! '<?xml version="1.0" encoding="UTF-8"?>' !!}`) is parsed as PHP. `php -l` exits 255 on a parse error, which makes `xargs` abort, so only the first failure is ever shown. With `-d short_open_tag=0` all 842 tracked PHP files parse.
- Outside `vendor`, the `find` also reaches 365 compiled views in `storage/framework/views` and 3 files in `node_modules`. Neither exists in a fresh checkout before dependencies are installed, but the result should not depend on step order.

**Test database, observed**

- `phpunit.xml` forces `DB_DATABASE=wink` through `<server>`; 131 of 170 test files use `DatabaseTransactions`, none uses `RefreshDatabase`.
- `php artisan test` is unavailable (`nunomaduro/collision` is not installed); `vendor/bin/phpunit` is the runner.
- A `0001_01_01_000000_create_users_table` migration exists and creates `users.id` as a UUID, so the older note that no such migration exists is out of date. The chain still cannot build a schema from nothing: the vendor Canvas migration `2020_09_21_000000_create_canvas_tables` declares `user_id` as an unsigned big integer with a foreign key to `users.id` (`char(36)`), and `2026_09_08_160001_create_canvas_v7_tables` then creates `canvas_media` and `canvas_settings`, which the vendor migration already created and the rename step does not move. This was established by reading the migrations, not by running them.
- Some tests rely on rows that migrations left in the test database: `ReserveBuiltinPromptIdsTest` reads the built-in prompts with ids 1 to 5 and asserts the raised auto-increment. Most tests create their own permissions (97 `Permission::firstOrCreate` calls).
- Laravel can load a schema file before migrating: `php artisan migrate --schema-path=<file>` loads it with the `mysql` client when no migration has run yet, then runs whatever the file's ledger does not list. `php artisan schema:dump --path=<file>` writes structure plus the rows of the `migrations` table, and strips `AUTO_INCREMENT` values. The file contains `DROP TABLE IF EXISTS` statements.

**Not verified**

- Whether the suite is green locally today (it was not run; it shares the `wink` database with another session). Notes from October list `PdfFidelityTest` and one `AdminNavigationServiceTest` case as failing on the host.
- Whether `wink`'s migration ledger has pending entries. An October note says three vendor Canvas migrations were pending there with their tables already present.
- The production database engine and version, and what sudo rights the deploy user has.

## Goals / Non-Goals

**Goals:**

- One CI definition, used both for branches and pull requests and as the gate in front of a deployment.
- A CI database built from committed files only, exercising every migration added after the baseline.
- A deploy workflow that is a superset of `prod.sh`'s behaviour for committed files, and that cannot repeat the 2026-12-03 deletions.
- No new secret, server software or sudo rule.

**Non-Goals:**

- Making `php artisan migrate` work from an empty database without the baseline.
- Atomic releases, release directories, automated rollback, a staging environment.
- Managing the server's cron entry for `schedule:run` or its supervisor configuration. Both stay as they are; the deployment only stops and starts the existing supervisor program.
- Pint, `tsc` or a JavaScript test runner in CI.
- Changing `phpunit.xml`, test traits or the rule that tests use `DatabaseTransactions`.

## Decisions

### Assumptions to confirm

The request left five points open. Each has a default below; the specs and tasks follow the defaults.

1. "Deploy via PR to main" means **when the pull request is merged**, that is on a push to `main`. Deploying an unmerged pull request would put unreviewed code on the server. (D3)
2. **No manual approval** before a deployment. Merging to `main` is the approval, as it is today. A required reviewer on the `production` environment can be added later without changing any file. (D3)
3. "Test in any branch" means **automatically on every push to every branch**, plus a manual start. (D2)
4. Husky: **remove the two lint commands now, keep husky**. Removing husky is a follow-up. (D11)
5. The deploy job reaches the server **over SSH from a GitHub-hosted runner**, as the existing workflow already does. (D7)

### D1. Two workflow files; the deploy workflow calls CI as a reusable workflow

`ci.yml` holds the three checks and also declares `workflow_call`. `deploy-production.yml` has a `checks` job that calls `ci.yml` and a `deploy` job with `needs: checks`.

```
push to any branch but main ---+
pull request to develop/main --+--> ci.yml: PHP syntax | ESLint | PHPUnit
manual start ------------------+

push to main ----------+
manual start (main) ---+--> deploy-production.yml
                              checks (calls ci.yml)
                                 | all pass          any fail --> stop, server untouched
                                 v
                              deploy (environment: production)
```

Alternatives considered:

- *One file with a deploy job behind `if: github.ref == 'refs/heads/main'`.* Fewer files, but "Deploy to Production" loses its own run history and manual start button, and every branch run shows a skipped deploy job.
- *`workflow_run` after CI succeeds on `main`.* It runs the workflow file from the default branch rather than from the tested commit, hides the link between the test run and the deploy run, and is the trigger most often involved in privilege mistakes on public repositories.

### D2. CI triggers

```yaml
on:
  push:
    branches-ignore: [main]
  pull_request:
    branches: [develop, main]
  workflow_dispatch:
  workflow_call:
```

A push to `main` is tested inside the deploy workflow, so `ci.yml` ignores it to avoid testing the same commit twice in parallel. A branch with an open pull request gets two runs per push (the branch head and the merge result). That is accepted: the repository is public, so the minutes are free, and the two runs answer different questions. Restricting `push` to long-lived branches was rejected because the developer asked for every branch.

A superseded run on the same branch or pull request is cancelled; a run on `main` is never cancelled. The concurrency group for CI must differ from the deploy workflow's `deploy-production` group, otherwise the called workflow would wait on its own caller.

### D3. Deploy triggers and gating

`push` to `main` and `workflow_dispatch`. Both jobs carry `if: github.ref == 'refs/heads/main'`, so a manual start on another branch does nothing. The `production` environment's branch policy is the second, server-side lock; narrowing it to `main` only is a developer-owned setting.

A manual deployment also runs the checks first. There is no "skip tests" input: the only way to deploy without the checks is the developer's own fallback outside GitHub.

Workflow-level `concurrency: { group: deploy-production, cancel-in-progress: false }` is kept from the current workflow.

### D4. PHP syntax check

```bash
git ls-files -z -- '*.php' \
  | xargs -0 -n1 -P4 sh -c 'php -l -n -d short_open_tag=0 "$1" >/dev/null 2>&1 || { php -l -n -d short_open_tag=0 "$1"; exit 1; }' _
```

- `git ls-files` instead of `find`: the set of files is the repository's own PHP and does not change with what happens to be installed or compiled. It needs no prune list.
- `-d short_open_tag=0` restores the setting every real environment uses, which `-n` discards.
- The wrapper prints only failures and turns PHP's exit 255 into 1, so `xargs` keeps going and exits 123 after listing every failing file.
- Runs on PHP 8.4, the version `composer.json` requires. It needs no Composer install and takes about 3 seconds locally.

Tried locally: exit 0 on the current tree; exit 123 with the parse error printed on a scratch file with a syntax error.

Raw Blade templates are in the list but `php -l` sees almost all of their content as inline text. Checking the compiled views (`view:cache`, then lint `storage/framework/views`) would catch Blade compile errors; it is not included here.

### D5. ESLint check

Node 24 (the version the deploy workflow and the developer's machine use), `npm ci`, `npm run lint`. The script is not changed and `--fix` is never passed. The project guidance "do not run Prettier" applies to working sessions; in CI, Prettier violations fail the lint check exactly as they fail the hook today.

`npm ci` runs the `prepare` script (`husky`), which is harmless on a runner.

### D6. CI database: a committed baseline, loaded by Laravel, with reference migrations replayed

**Service.** A `mysql:8.0` service container with one database named `wink`, because `phpunit.xml` forces that name. The credentials are throwaway values written in the workflow.

**Baseline file.** `tests/Fixtures/schema/ci-baseline.sql`, produced from the local `wink` database:

```bash
DB_DATABASE=wink php artisan migrate:status --no-interaction     # must list nothing as Pending
DB_DATABASE=wink php artisan schema:dump --path=tests/Fixtures/schema/ci-baseline.sql --no-interaction
```

`schema:dump` only reads the database. `bootstrap/cache/config.php` must be absent when it runs, otherwise the `DB_DATABASE` override is ignored and the development database would be dumped instead.

`wink` is the source because it is the schema the suite runs against today. It may differ from production in ways nobody has recorded; CI then has the same fidelity local runs have, no less.

**Backup tables.** The eight `canvas_v6_backup_*` tables are removed from the dump. They are leftovers of the Canvas v6 move, only migrations the baseline records as run read them, and no other table references them. A later migration that drops one must use `dropIfExists`.

```bash
awk '/^DROP TABLE IF EXISTS `canvas_v6_backup_/{skip=1} !skip{print} /SET character_set_client = @saved_cs_client/{skip=0}' \
  tests/Fixtures/schema/ci-baseline.sql > ci-baseline.tmp && mv ci-baseline.tmp tests/Fixtures/schema/ci-baseline.sql
```

**Replay list.** These eight migrations only create reference rows. Their lines are removed from the baseline's `INSERT INTO migrations` block (one line each), so CI runs them on top of the loaded structure:

- `2026_01_24_140731_add_resume_permissions`
- `2026_03_11_223744_add_ai_tools_permission`
- `2026_05_27_150002_seed_default_ai_system_prompts`
- `2026_10_10_114029_add_manage_comments_permission`
- `2026_10_24_115900_reserve_builtin_ai_system_prompt_ids`
- `2026_10_24_115901_seed_company_intel_prompt`
- `2026_10_24_120000_add_use_voice_permission`
- `2026_11_17_201303_seed_application_follow_up_prompt`

They insert into tables that exist in the final schema, and the reservation migration restores the auto-increment that the dump strips. If one of them cannot run on an empty database, put its ledger line back and make the tests that need its rows create them; do not export rows from a local database.

**Loading in CI.**

```bash
php artisan migrate --force --schema-path=tests/Fixtures/schema/ci-baseline.sql
```

This loads the baseline (the ledger is empty in a new database), then runs the replay list and every migration added since the baseline, in timestamp order. The baseline never has to be regenerated for a new migration.

**Why the file is not at `database/schema/mysql-schema.sql`.** At that path every `php artisan migrate` on a database with an empty ledger would load it, drop statements included, and `migrate:fresh` would start to succeed. Keeping it under `tests/Fixtures` and passing the path explicitly means nothing changes outside CI.

Alternatives considered:

- *Repair the chain so it migrates from nothing.* This is the cleanest end state, but it means editing or overriding historical migrations around the Canvas v6 to v7 move, and each attempt can only be validated by a full run from empty. The depth is unknown. It can be done later; the baseline does not get in its way.
- *Load a plain SQL file with `mysql` and skip `migrate`.* New migrations would then not run in CI, and the file would need regenerating for every schema change.
- *Export reference rows from `wink` into a second SQL file.* The repository is public, `wink` has a history of leftover rows, and the auto-increment would have to be maintained by hand.
- *SQLite in memory.* The schema uses MySQL-only features (full-text indexes, raw `ALTER TABLE`, `SHOW COLUMNS`).

### D7. PHPUnit check environment

In order: PHP 8.4 with the extensions the Dockerfile installs (`bcmath`, `exif`, `gd`, `gmp`, `intl`, `mbstring`, `pdo_mysql`, `sodium`, `zip`), coverage off; `composer install` with dev packages; Node 24, `npm ci`, `npm run build` (feature tests that render pages need the Vite manifest); `.env` copied from `.env.example` with `php artisan key:generate`; database settings supplied as environment variables; the migrate command from D6; `vendor/bin/phpunit`.

WeasyPrint is not installed on the runner. The tests that need the binary already skip themselves when it is missing.

All Composer packages come from Packagist (`composer.json` declares no private repository), so no token is needed.

### D8. Deploy transport

SSH and rsync from `ubuntu-latest`, with the existing environment secrets. A self-hosted runner on the server was rejected: on a public repository a runner that executes workflow code is a standing risk, and it would be new software on the host for no gain.

The server's address stays in `DEPLOY_SSH_HOST`. It is not written into any tracked file. The user, directory and group keep their current `vars.*` lookups with defaults.

### D9. Server-owned paths: protect rules plus a deletion guard

The sync keeps `--delete-after` so stale code and old built assets go away, and adds protect filters so the receiver never deletes server-owned paths:

```
--filter='P /storage/**'
--filter='P /bootstrap/cache/**'
--filter='P /public/storage'
--filter='P /public/resumes'
--filter='P /public/vendor/**'
--filter='P /public/.well-known/**'
--filter='P /public/btoatob/**'
--filter='P /public/btoatob'      --filter='P /public/vendor'
--filter='P /public/.well-known'
--filter='P /.env*'
--exclude='/storage'
--exclude='/.env*'  --exclude='/public/hot'
--exclude='/node_modules'  --exclude='/vendor'  --exclude='/.git'  --exclude='/.github'
```

`P /storage/**` covers the maintenance-mode files, uploads, generated documents, logs, sessions, caches and compiled views in one rule, instead of the growing list of per-directory excludes that drifted between the two deploy paths. The rules live in `.github/deploy.rsync-filter`, read by both the dry run and the real sync.

Two points were found while implementing, by running the rules between scratch directories:

- `/storage` is also excluded from the sync. Sending the tracked placeholder files would make `rsync -a` copy the runner's directory modes (755) onto `storage/`, `storage/logs` and `storage/framework/*`. The release steps only restore group write under `storage/app`, so the web server could no longer write logs, sessions or compiled views. The current workflow excludes `/storage/` for the same effect.
- A `dir/**` rule does not protect `dir` itself, so `btoatob`, `public/vendor` and `.well-known` also have bare rules. Without them a `btoatob` link or an empty directory is deleted.

**Guard.** Before `artisan down`, the same rsync command runs with `--dry-run --itemize-changes`. Its `*deleting` lines are filtered for paths starting with `storage/`, `bootstrap/cache/`, `.env`, or `public/` other than `public/build/`. If any remain, the job prints them and fails. With the protect rules in place the list is normally empty; the guard exists so that a later edit to the rules, or a new server-only file nobody has protected, stops the deployment instead of deleting data.

A manual start has an input that turns the guard from "fail" to "report", for the case where a tracked file under `public/` was deliberately removed. Protect rules still apply.

Both the rules and the guard were exercised between two scratch directories: protected files, links and the environment file survived, stale code and old assets were deleted, and an unprotected file under `public/` tripped the guard.

Alternative considered: dropping `--delete` altogether. Old hashed assets and removed source files would then accumulate on the server, and removed routes or classes could keep working by accident.

### D10. Release steps

The remote script keeps the current workflow's proven steps and adds what `prod.sh` has and the workflow lacks.

```
on the runner                           on the server
-------------                           -------------
checkout, npm ci, vite build
dry-run sync + deletion guard
                                        artisan down
                                        supervisorctl stop jv-resume-worker:*
rsync (D9 rules)  -------------------->
                                        composer install --no-dev --optimize-autoloader
                                        npm ci --omit=dev
                                        artisan migrate --force
                                        artisan optimize:clear; config:cache; route:cache; view:cache
                                        artisan storage:link          (added)
                                        artisan canvas:publish        (added)
                                        mkdir -p writable dirs        (adds storage/app/public/canvas/images)
                                        chgrp / chmod g+w             (as the current workflow)
                                        artisan up
                                        supervisorctl start jv-resume-worker:*
```

- Stop then start is the worker restart that `queue:work` needs after a deployment; it uses `supervisorctl`, not `queue:restart`, for the reasons in the project's queue notes.
- The ownership and permission commands stay as the current workflow has them (no sudo, narrower paths), because that form has succeeded on the server; `prod.sh`'s `sudo chown -R` over the whole tree is not carried over.
- `npm ci --omit=dev` on the server is kept for parity even though nothing in `app/` or `config/` appears to call Node.
- Secrets reach shell steps through `env:`, not by interpolating `${{ secrets.* }}` into the script text.

### D11. Failure behaviour

"Exit maintenance mode" and "Start worker" run when an earlier step failed, but only if the "Enter maintenance mode" step succeeded. A run stopped by the checks or by the deletion guard therefore never contacts the server for those steps. The run is reported as failed either way.

This keeps today's behaviour (`if: always()`), minus the pointless calls. The alternative, staying in maintenance mode after a failed release step, gives visitors a clean 503 instead of possibly half-working code, but leaves the site down until the developer notices. For a personal site with one maintainer the current choice is kept.

### D12. Pre-commit hook

Remove the PHP syntax check and `npm run lint` from `.husky/pre-commit`, leaving `npx update-browserslist-db@latest`. Keep the `husky` dev dependency and the `prepare` script. This is done only after CI has gone green on GitHub, so there is no gap with neither check.

Removing husky completely (the hook, the dev dependency and `prepare`) is a small follow-up once the developer has decided what should happen to the browserslist update.

### D13. Workflow hardening

- `permissions: contents: read` at the top of both workflows.
- Third-party actions (`shivammathur/setup-php`, `webfactory/ssh-agent`) pinned to a full commit SHA with the version in a comment; GitHub's own actions by major version.
- No `pull_request_target`. The deploy job is the only job that names the `production` environment.
- `timeout-minutes` on every job.

### D14. `prod.sh`

It is untracked, so nothing about it is committed. The developer keeps it as a fallback until a few deployments have gone through the workflow, then deletes it. While it exists it remains able to upload untracked working-copy files, which the workflow's next run will delete again (they fall outside the protected paths) or, if they land under `public/`, will trip the guard.

## Risks / Trade-offs

- **Any merge to `main` before the rewritten workflow is part of it runs the current workflow and repeats the deletions** → Migration Plan step 1; the developer can disable the workflow in the meantime.
- **CI is red on its first run for reasons unrelated to this change** (tests that only pass on the developer's machine, known failing tests, a missing binary or extension) → task group 4 triages each failure: fix the environment, or make the test create or skip what it needs. No test is deleted. Failures that also occur locally are reported to the developer rather than hidden.
- **`wink`'s ledger is inconsistent**, so the baseline would make CI try to re-run a migration whose tables exist → the generation task checks `migrate:status` first and stops if anything is pending.
- **A replayed migration fails on an empty database** → fallback in D6.
- **The baseline describes `wink`, not production** → accepted; same fidelity as today. A production-derived baseline is possible later and is developer-owned.
- **The baseline contains drop statements** → it is loaded only through an explicit `--schema-path` in CI and is not at Laravel's automatic location.
- **The guard stops the first deployment** because the server holds a file nobody listed → that is the intended fail-safe; the developer adds a protect rule or removes the file, then re-runs.
- **A deployment now waits for the checks** (several minutes) → accepted; that is the gate.
- **Site is brought back up after a failed release step** → D11.
- **Without the hook, lint errors reach the remote** → CI reports them; running `npm run lint` before pushing stays recommended and is written into the docs.
- **Public repository** → fork pull requests run with a read-only token and no secrets; environment secrets are limited by branch policy; third-party actions are pinned.
- **`mysql` client missing or incompatible on the runner image**, which the schema load needs → verified in task group 4; installing the client is a one-line fix.

## Migration Plan

1. **Developer, before anything else and independent of this change:** check the server for what the 2026-12-03 run removed, restore what is needed, and either avoid merging to `main` or disable the "Deploy to Production" workflow until step 4.
2. Build the CI workflow and the baseline on a feature branch. Pushing the branch runs CI; iterate there until it is green. Nothing in this step can deploy.
3. Rewrite the deploy workflow on the same branch. Remove the lint commands from the hook. Update the docs.
4. The branch reaches `develop`, then `main`, through pull requests. The push to `main` runs the **new** deploy workflow, because a push event uses the workflow file of the pushed commit. The developer watches this first run; if the guard stops it, nothing has changed on the server.
5. Developer-owned settings: environment branch policy, required status checks, default token permission.
6. After a few clean deployments the developer retires `prod.sh`.

**Rollback.** Revert the workflow commit to return to the previous deploy workflow (with its known deletion problem), or disable the workflow and deploy with `prod.sh`. Restoring the two hook lines is a one-file revert. The baseline file is inert outside CI.

## Open Questions

- Install WeasyPrint on the runner so the PDF tests run instead of skipping?
- Drop `npm ci --omit=dev` from the server steps, if the developer confirms nothing on the server uses `node_modules`?
- Remove husky entirely, and if so what happens to the browserslist update?
- Track `public/.well-known/atproto-did` in git instead of relying on a protect rule?
- Stop syncing development-only directories (`tests`, `openspec`, `docker`, `.husky`) to the server?
- Add a required reviewer to the `production` environment?
