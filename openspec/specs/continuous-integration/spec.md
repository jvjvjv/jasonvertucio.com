# continuous-integration

## Purpose

Runs the project's automated checks (PHP syntax, front-end lint and the PHPUnit suite) on GitHub for every branch and pull request, so a problem is reported before the code is merged or deployed and without depending on the developer's machine.

## Requirements

### Requirement: Checks start automatically for every branch and for pull requests to the long-lived branches

The checks SHALL start without anyone asking when a commit is pushed to any branch of the repository, and when a pull request targeting `develop` or `main` is opened or updated. It SHALL also be possible to start them by hand for a chosen branch. A pull request event for any other target branch SHALL NOT start them.

#### Scenario: Push to a feature branch

- **WHEN** a commit is pushed to a feature branch
- **THEN** the checks run against that commit and their result is shown on the commit

#### Scenario: Pull request to develop

- **WHEN** a pull request targeting `develop` is opened or receives a new commit
- **THEN** the checks run for the pull request and their result is shown on it

#### Scenario: Pull request to main

- **WHEN** a pull request targeting `main` is opened or receives a new commit
- **THEN** the checks run for the pull request and their result is shown on it

#### Scenario: Pull request to another branch

- **WHEN** a pull request targets a branch other than `develop` or `main`
- **THEN** no check run is started for the pull request event, and the push to its source branch still starts one

#### Scenario: Manual start

- **WHEN** the developer starts the checks by hand and picks a branch
- **THEN** the checks run against the head of that branch

### Requirement: Three checks report separately and any failure fails the run

A check run SHALL consist of a PHP syntax check, the front-end lint and the PHPUnit test suite. Each SHALL report its own pass or fail result, one check failing SHALL NOT stop the others from running, and the run as a whole SHALL be reported as failed when any of them fails.

#### Scenario: All checks pass

- **WHEN** the commit has no syntax error, no lint error and no failing test
- **THEN** all three checks report success

#### Scenario: One check fails

- **WHEN** a test fails and the commit is otherwise clean
- **THEN** the test check reports failure, the syntax check and the lint report success, and the run is reported as failed

### Requirement: The PHP syntax check covers the repository's own PHP files

The PHP syntax check SHALL examine every PHP file tracked in the repository, with the PHP version the application requires, and SHALL fail when any of them does not parse. It SHALL NOT examine dependencies, compiled views or any other file that is not tracked. It SHALL name every file that fails, not only the first. Template text that is not PHP, such as an XML declaration, SHALL NOT be reported as a syntax error.

#### Scenario: A file with a syntax error

- **WHEN** a tracked PHP file does not parse
- **THEN** the syntax check fails and its output names that file and the parse error

#### Scenario: Several files with syntax errors

- **WHEN** two tracked PHP files do not parse
- **THEN** the syntax check fails and its output names both files

#### Scenario: A template that begins with an XML declaration

- **WHEN** the blog feed template, whose first line outputs `<?xml version="1.0" encoding="UTF-8"?>`, is checked
- **THEN** it is not reported as a syntax error

#### Scenario: Third-party PHP

- **WHEN** an installed dependency contains a PHP file that does not parse
- **THEN** the syntax check does not examine it and is not failed by it

### Requirement: The front-end lint runs unchanged and changes no file

The lint check SHALL run the project's existing lint command over the front-end sources and SHALL fail when it reports an error. It SHALL NOT modify any file.

#### Scenario: A lint error

- **WHEN** a front-end source file breaks a lint rule that is configured as an error
- **THEN** the lint check fails and its output names the file and the rule

#### Scenario: Nothing is fixed automatically

- **WHEN** the lint check runs on a commit with a fixable formatting error
- **THEN** the check fails and the file is left as committed

### Requirement: Tests run against a disposable database built for the run

The test check SHALL run the PHPUnit suite against a MySQL database that is created empty for that run and discarded afterwards. The database SHALL be given the committed schema baseline and then every migration the baseline does not record as already run, before any test starts. The check SHALL NOT connect to, and SHALL NOT hold credentials for, any development, test or production database that outlives the run.

#### Scenario: A new migration on the branch

- **WHEN** a branch adds a migration that is not in the baseline
- **THEN** the migration is applied to the run's database before the tests start, and tests that depend on it can pass

#### Scenario: A migration that fails

- **WHEN** a migration on the branch fails against the run's database
- **THEN** the test check fails and reports the migration error, and no test is run

#### Scenario: Reference rows created by migrations

- **WHEN** the tests start
- **THEN** the rows that the project's migrations create, such as permissions and the built-in system prompts with their reserved identifiers, are present in the run's database

#### Scenario: No lasting database is involved

- **WHEN** a check run finishes
- **THEN** the database it used no longer exists, and no development, test or production database was read or written

### Requirement: The committed schema baseline holds no application data

The schema baseline SHALL contain table definitions and the record of which migrations have run, and SHALL NOT contain rows from any other table.

#### Scenario: Inspecting the baseline

- **WHEN** the baseline file is inspected
- **THEN** the only rows it inserts are into the migration record

### Requirement: Checks use no secret and cannot reach deployment credentials

The checks SHALL need no secret to run. Code from a pull request, including one from a fork, SHALL NOT be able to read the deployment credentials, and the token given to a check run SHALL be limited to reading the repository.

#### Scenario: Pull request from a fork

- **WHEN** a pull request from a fork targets `develop` or `main`
- **THEN** the checks run, subject to GitHub's approval rule for outside contributors, with no access to any deployment secret

#### Scenario: Token scope

- **WHEN** a check run executes code from the branch
- **THEN** the repository token available to it cannot write to the repository

### Requirement: The local commit hook does not run the syntax check or the lint

Committing locally SHALL NOT run the PHP syntax check or the front-end lint. These checks SHALL be reported by the check run for the pushed branch instead.

#### Scenario: Committing with a lint error

- **WHEN** the developer commits a change that contains a lint error
- **THEN** the commit is not blocked by a lint or syntax check, and the check run for the pushed branch reports the error
