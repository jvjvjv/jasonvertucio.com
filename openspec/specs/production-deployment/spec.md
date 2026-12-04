# production-deployment

## Purpose

Releases the `main` branch to the production server automatically and repeatably, only after the automated checks pass, without removing anything the server owns and with the queue worker restarted on the new code.

## Requirements

### Requirement: Deployment starts only from main

A deployment SHALL start automatically when a commit lands on `main`, which is what merging a pull request into `main` produces, and SHALL be startable by hand for `main`. It SHALL NOT start from a pull request event, and SHALL NOT deploy any branch other than `main` however it is started.

#### Scenario: Pull request merged into main

- **WHEN** a pull request is merged into `main`
- **THEN** a deployment of the resulting commit starts without further action

#### Scenario: Pull request opened against main

- **WHEN** a pull request targeting `main` is opened or updated and not merged
- **THEN** no deployment starts

#### Scenario: Push to develop

- **WHEN** a commit is pushed to `develop` or to a feature branch
- **THEN** no deployment starts

#### Scenario: Manual start on main

- **WHEN** the developer starts a deployment by hand for `main`
- **THEN** the head of `main` is deployed

#### Scenario: Manual start on another branch

- **WHEN** a deployment is started by hand for a branch other than `main`
- **THEN** nothing is deployed and the server is not contacted

### Requirement: Deployment is gated on the checks for the commit being deployed

A deployment SHALL run the full set of automated checks on the exact commit it is about to deploy, and SHALL contact the server only after every check has passed.

#### Scenario: Checks pass

- **WHEN** every check passes for the commit on `main`
- **THEN** the deployment proceeds to the server

#### Scenario: A check fails

- **WHEN** any check fails for the commit on `main`
- **THEN** the deployment is reported as failed, the server is not contacted, and the site stays as it was

### Requirement: One deployment at a time

Two deployments SHALL NOT run against the server at the same time, and a deployment that has started SHALL NOT be cancelled by a newer one.

#### Scenario: Two merges close together

- **WHEN** a second commit lands on `main` while a deployment is running
- **THEN** the running deployment finishes first and the newer commit is deployed afterwards

### Requirement: Only the committed tree and its built assets are deployed

A deployment SHALL place on the server the files committed at the deployed commit and the production assets built from that commit. Files that exist only in someone's working copy SHALL NOT reach the server.

#### Scenario: Untracked local files

- **WHEN** the developer's working copy holds untracked files such as local notes, logs or database dumps
- **THEN** a deployment does not copy them to the server

#### Scenario: Built assets

- **WHEN** a deployment completes
- **THEN** the server's built front-end assets are the ones produced from the deployed commit, and assets from the previous release that are no longer referenced are gone

### Requirement: Server-owned paths are never deleted or overwritten

A deployment SHALL NOT delete or overwrite anything the server owns: files uploaded through the site, generated resumes, targeted resumes and cover letters, temporary and archived application files, logs, session, cache and compiled-view files, environment files, the public links to storage, published package assets, files under the public `.well-known` directory, the protected `btoatob` path, and the maintenance-mode files.

#### Scenario: Uploaded blog images

- **WHEN** a deployment runs and the server holds images uploaded through the blog
- **THEN** the images are present and unchanged afterwards

#### Scenario: Public storage link

- **WHEN** a deployment runs
- **THEN** the public link to storage exists afterwards and uploaded images are still served

#### Scenario: Environment file

- **WHEN** a deployment runs
- **THEN** the server's environment file is neither replaced nor removed

#### Scenario: Maintenance mode during the file sync

- **WHEN** files are being synchronised to the server
- **THEN** the site stays in maintenance mode until the release steps have finished

### Requirement: A deployment that would delete a server-owned path stops before changing anything

Before putting the site into maintenance mode or changing any file, a deployment SHALL work out which server files it would delete. If any of them lies under the storage directory, under the public directory outside the built-asset directory, under the bootstrap cache or is an environment file, the deployment SHALL stop, report those paths, and leave the server exactly as it was. The developer SHALL be able to let a single hand-started deployment proceed past this stop, after reading the reported paths; an automatically started deployment SHALL always stop.

#### Scenario: Nothing protected would be deleted

- **WHEN** the files to be deleted are all release-managed files, such as built assets from the previous release or source files removed from the repository
- **THEN** the deployment continues

#### Scenario: An unexpected server-only file

- **WHEN** the server holds a file under the public directory that is neither in the repository nor covered by a protection rule
- **THEN** the deployment stops before maintenance mode, names the file, and changes nothing on the server

#### Scenario: A public file deliberately removed from the repository

- **WHEN** a tracked file under the public directory was removed from the repository, an automatic deployment stopped because of it, and the developer starts a deployment by hand with the stop overridden
- **THEN** that deployment proceeds and removes the file, and paths covered by a protection rule are still left alone

### Requirement: The release steps bring the server to a working state for the new code

While the site is in maintenance mode, a deployment SHALL install the production PHP dependencies for the deployed commit, apply pending database migrations, rebuild the cached configuration, routes and views, make sure the public link to storage exists, republish Canvas's assets, and make sure the directories the application writes to exist and are writable by the web server's group. It SHALL then take the site out of maintenance mode.

#### Scenario: Pending migration

- **WHEN** the deployed commit includes a migration that has not run on the server
- **THEN** the migration is applied before the site leaves maintenance mode

#### Scenario: Canvas assets

- **WHEN** a deployment completes
- **THEN** the blog admin's published assets are present and match the installed Canvas version

#### Scenario: Site back online

- **WHEN** the release steps finish
- **THEN** the site is out of maintenance mode and serves the new code

### Requirement: The queue worker is restarted on every deployment

A deployment SHALL stop the queue worker before files are synchronised and SHALL start it again after the release steps, so that the worker never runs during the file sync and always runs the newly deployed code afterwards.

#### Scenario: Worker picks up new code

- **WHEN** a deployment completes
- **THEN** the queue worker process was started after the new code and configuration were in place

#### Scenario: Worker idle during the sync

- **WHEN** files are being synchronised
- **THEN** the queue worker is not running

### Requirement: A failed deployment is reported and does not leave the site down

When a step fails after the site entered maintenance mode, the deployment SHALL still take the site out of maintenance mode and start the queue worker, and SHALL be reported as failed.

#### Scenario: A release step fails

- **WHEN** a release step, such as installing dependencies or applying a migration, fails
- **THEN** the site is taken out of maintenance mode, the queue worker is started, and the deployment is reported as failed with the failing step's output

### Requirement: Deployment credentials are confined to the deployment of main

The server address and the deployment key SHALL be available only to the deployment step, only for `main`, and SHALL NOT be written into the repository or shown in a log. The deployment SHALL connect only to a server whose host key matches the stored one.

#### Scenario: Another branch

- **WHEN** a workflow run for a branch other than `main` requests the deployment credentials
- **THEN** it does not receive them

#### Scenario: Host key mismatch

- **WHEN** the server presents a host key that differs from the stored one
- **THEN** the deployment refuses to connect and is reported as failed
