# Jason Vertucio's Personal Website & Blog

Jason Vertucio's personal website, blog, and portfolio built with **Laravel 13** and **Canvas**. This project serves as a modern web application featuring a CMS-powered blog, resume/portfolio section, and AI conversation tracking. As the site is designed to showcase Jason's work it may contain some competing frameworks especially in the history. I used to use Vue and Tailwind for the frontend, but I have been slowly migrating to Inertia.js with MUI Material and React. The public site is still Blade components where the auth tier leverages Inertia and React for a modern SPA-like experience within the Laravel ecosystem.

The blog is powered by Canvas, which provides a user-friendly interface for managing posts, categories, and tags. The resume/portfolio section is built with custom Laravel models and views, allowing for easy updates and maintenance. Additionally, the site includes AI conversation tracking to monitor token usage and costs for any AI interactions.

## Features

- **Laravel 13** - Latest PHP framework features
- **Canvas 6.x** - Blog and content management system (successor to Wink)
- **Inertia.js 2.x** - SPA-like experience with server-side rendering
- **React 19** - Modern frontend library
- **Vite** - Fast build tooling and hot module replacement
- **Docker support** - Consistent development environment
- **Role-based access control** - bspdx/keystone package
- **AI Conversation Tracking** - Token usage and cost tracking for AI interactions

## Requirements

- [Composer](https://getcomposer.org) - PHP dependency manager
- [Node.js & NPM](https://nodejs.org) - JavaScript runtime (v22+ recommended)
- [PHP 8.4+](https://php.net) - Required by Laravel 13
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) - Optional but recommended

## Quick Start with Docker (Recommended)

### Prerequisites

- Docker Desktop installed and running
- Git cloned locally

### Setup

```bash
# Clone the repository
git clone https://github.com/jvjvjv/jasonvertucio.com.git
cd jasonvertucio.com

# Build and run containers
docker compose up --build
```

The application will be available at **http://localhost:8003**.

### Database Configuration Options

By default, the app connects to your **host machine's MySQL** via `host.docker.internal`. This is useful for using an existing database. The containerized MariaDB service is currently disabled in `docker-compose.yml`.

To use the containerized MariaDB instead, uncomment the `db` service and its related volume and dependency in `docker-compose.yml`, then update the app's `DB_HOST` environment value to `db`.

```bash
# Rebuild and start after updating docker-compose.yml
docker compose up --build
```

Or create a `.env` file with these settings:

```env
DB_HOST=db
DB_DATABASE=jasonvertucio
DB_USERNAME=jasonvertucio
DB_PASSWORD=jvsecret
```

### Initial Setup (First Run)

After starting the containers for the first time, run migrations and seed the database:

```bash
# Run database migrations
docker compose exec app php artisan migrate

# Seed initial data
docker compose exec app php artisan db:seed

# Sign in once with bspdx.com to create your user, then grant it a role
docker compose exec app php artisan user:add-role you@example.com admin
```

### Available Services

| Service | Host Port | Container Port | Description                                   |
| ------- | --------- | -------------- | --------------------------------------------- |
| app     | 8003      | 80             | Laravel application with PHP-FPM, Nginx, Vite |
| redis   | 7000      | 6379           | Redis 7 Alpine for caching and queues         |

### Useful Docker Commands

```bash
# Run artisan commands inside the container
docker compose exec app php artisan migrate
docker compose exec app php artisan db:seed
docker compose exec app php artisan cache:clear

# Access the application shell
docker compose exec app bash

# View logs
docker compose logs -f app

# Stop all services
docker compose down

# Restart with fresh database (removes volumes)
docker compose down -v && docker compose up --build

# Sync active AI conversation usage data
docker compose exec app php artisan ai:sync-conversation-usage --minutes=10
```

## Local Development Setup

If you prefer to run the application locally without Docker:

### Installation

1. **Clone the repository**

    ```bash
    git clone https://github.com/jvjvjv/jasonvertucio.com.git
    cd jasonvertucio.com
    ```

2. **Install PHP dependencies**

    ```bash
    composer install
    ```

3. **Install JavaScript dependencies**

    ```bash
    npm install
    ```

4. **Set up environment**

    ```bash
    cp .env.example .env
    php artisan key:generate
    ```

5. **Configure database and run migrations**

    ```bash
    # Update .env with your database credentials
    php artisan migrate
    php artisan db:seed
    ```

6. **Create a CMS admin user**

    Users are created by signing in with bspdx.com (set the `BSPDX_*` variables in `.env`). Sign in once, then grant the new user a role, or link an existing account to its bspdx.com identity:

    ```bash
    php artisan user:add-role you@example.com admin

    # Link an account that predates bspdx.com sign-in
    php artisan user:link-bspdx you@example.com <bspdx-user-uuid>
    ```

7. **Start the development environment**

    ```bash
    npm run dev
    ```

    This starts Vite, the local HTTPS proxy, and Laravel. The Laravel server listens on port 8001, the proxy on port 8000, and Vite on port 5173.

## Available Artisan Commands

### User Management Commands

| Command            | Description                       | Example                                                        |
| ------------------ | --------------------------------- | -------------------------------------------------------------- |
| `user:list`        | List all users with roles         | `php artisan user:list`                                        |
| `user:list-roles`  | Show system roles or user's roles | `php artisan user:list-roles <email>`                          |
| `user:info`        | Display detailed user information | `php artisan user:info <email>`                                |
| `user:link-bspdx`  | Link a user to a bspdx.com identity | `php artisan user:link-bspdx <email> <bspdx-user-uuid>`      |
| `user:add-role`    | Assign a role to a user           | `php artisan user:add-role <email> <role>`                     |
| `user:remove-role` | Remove a role from a user         | `php artisan user:remove-role <email> <role>`                  |
| `user:sync-roles`  | Replace all roles on a user       | `php artisan user:sync-roles <email> admin editor`             |
| `user:delete`      | Delete a user account             | `php artisan user:delete <email> --force`                      |

### AI Conversation Commands

| Command                      | Description                     | Example                                               |
| ---------------------------- | ------------------------------- | ----------------------------------------------------- |
| `ai:sync-conversation-usage` | Sync token usage and costs      | `php artisan ai:sync-conversation-usage --minutes=10` |
| `paper:harvest`              | Harvest paper editions from API | `php artisan paper:harvest --limit=5`                 |

### Resume Commands

| Command                | Description                        | Example                                    |
| ---------------------- | ---------------------------------- | ------------------------------------------ |
| `resume:migrate-to-db` | Migrate resume content to database | `php artisan resume:migrate-to-db --force` |

### Database Commands

```bash
# Run migrations
php artisan migrate

# Seed the database with initial data
php artisan db:seed

# View all available commands
php artisan list
```

## Project Structure

```
├── app/                    # Application logic
│   ├── Actions/           # Action classes for complex operations
│   ├── Console/Commands/  # Custom artisan commands
│   ├── Contracts/         # Interface definitions
│   ├── Enums/             # Enum value objects
│   ├── Models/            # Eloquent models (User, Paper, AiConversation)
│   └── Services/          # Business logic services
├── bootstrap/              # Framework bootstrapping files
├── config/                 # Configuration files
├── database/               # Migrations and seeders
├── docker/                 # Docker configuration files
├── docs/                   # Additional documentation
├── resources/              # Views, assets, templates
│   ├── js/                # React components (Inertia)
│   └── views/             # Blade templates
├── routes/                 # Application route definitions
├── storage/                # Logs, cache, uploaded files
│   ├── app/               # Publicly accessible files
│   ├── framework/         # Cache, sessions, views
│   └── logs/              # Application logs
└── tests/                  # Unit and feature tests
```

## Technologies Used

| Technology                                          | Version | Purpose                                        |
| --------------------------------------------------- | ------- | ---------------------------------------------- |
| [Laravel](https://laravel.com)                      | 13.x    | PHP Framework                                  |
| [Canvas](https://trycanvas.app/)                    | 6.x     | Blog/CMS system                                |
| [Inertia.js](https://inertiajs.com)                 | 2.x     | Server-side SPA rendering                      |
| [React](https://react.dev)                          | 19.x    | Frontend library                               |
| [Vite](https://vitejs.dev)                          | 7.x     | Build tooling and asset bundling               |
| [MariaDB](https://mariadb.org)                      | 11.x    | Optional database (disabled in Docker Compose) |
| [MySQL](https://mysql.com)                          | 8.0+    | Database (host connection)                     |
| [Redis](https://redis.io)                           | 7.x     | Caching and queues                             |
| [bspdx/keystone](https://github.com/bspdx/keystone) | 0.10.x  | Role-based access control                      |

## Continuous Integration and Deployment

### Checks

`.github/workflows/ci.yml` runs on a push to any branch except `main`, on a pull request targeting `develop` or `main`, and by hand. A push to `main` is checked by the deployment instead. It reports four separate checks:

| Check        | What it runs                                       |
| ------------ | -------------------------------------------------- |
| `PHP syntax` | `php -l` over every tracked PHP file, with PHP 8.4 |
| `Package audit` | `composer audit --locked` and `npm audit`; any advisory fails it |
| `ESLint`     | `npm run lint`                                     |
| `PHPUnit`    | `vendor/bin/phpunit` against a MySQL 8.0 database  |

The checks use no secret.

To clear a `Package audit` failure, update the package (`composer update <package> --with-dependencies` or `npm audit fix`) and commit the lock file. To accept a Composer advisory on purpose, list it in `composer.json` under `config.audit.ignore` with the reason.

### The CI database

The migrations cannot build the schema from an empty database, so `PHPUnit` starts from a committed baseline, `tests/Fixtures/schema/ci-baseline.sql`, and runs:

```bash
php artisan migrate --force --schema-path=tests/Fixtures/schema/ci-baseline.sql
```

That loads the baseline and then runs every migration its ledger does not list, so a new migration needs no change to the baseline. The baseline holds table definitions and migration names only. It contains `DROP TABLE` statements, so do not load it into a database you want to keep.

To regenerate it from the local test database (`wink`):

```bash
DB_DATABASE=wink php artisan migrate:status --no-interaction     # nothing may be Pending
DB_DATABASE=wink php artisan schema:dump --path=tests/Fixtures/schema/ci-baseline.sql --no-interaction
```

`bootstrap/cache/config.php` must not exist, or `DB_DATABASE` is ignored and the development database is dumped.

Remove the leftover `canvas_v6_backup_*` tables, which CI does not need:

```bash
awk '/^DROP TABLE IF EXISTS `canvas_v6_backup_/{skip=1} !skip{print} /SET character_set_client = @saved_cs_client/{skip=0}' \
  tests/Fixtures/schema/ci-baseline.sql > ci-baseline.tmp && mv ci-baseline.tmp tests/Fixtures/schema/ci-baseline.sql
```

Then delete these lines from the `INSERT INTO migrations` block, so CI runs the migrations and gets the rows they create, and read the file before committing it (the repository is public):

- `2026_01_24_140731_add_resume_permissions`
- `2026_03_11_223744_add_ai_tools_permission`
- `2026_05_27_150002_seed_default_ai_system_prompts`
- `2026_10_10_114029_add_manage_comments_permission`
- `2026_10_24_115900_reserve_builtin_ai_system_prompt_ids`
- `2026_10_24_115901_seed_company_intel_prompt`
- `2026_10_24_120000_add_use_voice_permission`
- `2026_11_17_201303_seed_application_follow_up_prompt`

### Deployment

`.github/workflows/deploy-production.yml` runs when a commit lands on `main`, or by hand on `main`. It runs the four checks on that commit first and contacts the server only if all pass. It then syncs the committed files and built assets over SSH, with the site in maintenance mode, and runs the release steps.

The queue worker is stopped before the sync and started after the release steps, so it always runs the new code. The `schedule:run` cron entry is not managed by the deployment.

### Server-owned paths

The sync rules are in `.github/deploy.rsync-filter`. These server paths are never deleted:

- `storage/` (also never written to)
- `bootstrap/cache/`
- `public/storage`, `public/resumes`, `public/vendor`, `public/.well-known`, `public/btoatob`
- `.env*`

### When the deletion guard stops a deployment

Before changing anything, the deployment does a dry run. It stops if the sync would delete a file under `storage/`, `bootstrap/cache/`, `public/` (outside `public/build/`) or an `.env` file, and lists the paths. The server is untouched. For each listed path:

- if the server owns it, add a `P` rule to `.github/deploy.rsync-filter`;
- if it should go (for example, a file removed from the repository, including one the build copies from `resources/img`, `resources/wp-admin` or `resources/wp-includes`), start the deployment by hand with the guard in report-only mode:

```bash
gh workflow run deploy-production.yml --ref main -f guard_report_only=true
```

Protect rules still apply to that run.

## Development Notes

### Port Configuration

- **Application (Docker)**: 8003 (Nginx)
- **Application (Local)**: 8001 (Laravel), 8000 (HTTPS proxy)
- **Vite Dev Server (Docker)**: Host 5175 → Container 5173
- **Vite Dev Server (Local)**: 5173
- **Redis (Docker)**: Host 7000 → Container 6379

### Environment Variables

Key environment variables to configure:

```env
# Database
DB_CONNECTION=mysql
DB_HOST=host.docker.internal  # or 'db' for internal MariaDB
DB_PORT=3306
DB_DATABASE=jasonvertucio
DB_USERNAME=root
DB_PASSWORD=

# Redis (for caching and queues)
REDIS_HOST=127.0.0.1
REDIS_PASSWORD=null
REDIS_PORT=6379

# Paper.li integration
PAPER_ID=your_paper_id

# Twilio (for SMS features if enabled)
TWILIO_ACCOUNT_SID=your_sid
TWILIO_AUTH_TOKEN=your_token
TWILIO_FROM_NUMBER=+1234567890

# Jellyfin webhook shared secret (see below)
JELLYFIN_WEBHOOK_SECRET=
```

### Jellyfin Webhook Secret

`POST /api/event/@2028` refuses (401) any request that does not send the shared
secret in an `X-Webhook-Secret` header, and refuses everything when
`JELLYFIN_WEBHOOK_SECRET` is empty. Set the same value on both sides **before
deploying**:

1. Add `JELLYFIN_WEBHOOK_SECRET=<long random value>` to the server's `.env`.
2. In Jellyfin: Dashboard → Plugins → Webhook → your Generic destination →
   **Add Request Header**, key `X-Webhook-Secret`, value the same secret. Save,
   then reopen the destination to confirm the header persisted.
3. After deploying, play something and check the homepage updates;
   `curl -X POST https://<host>/api/event/@2028` with no header should return 401.

### Troubleshooting

#### Storage Permissions (Linux/CentOS/RHEL)

If you encounter permission issues with the storage directory:

```bash
# Set appropriate SELinux context
chcon -R -t httpd_sys_rw_content_t storage

# Or reset permissions
chmod -R 775 storage
chown -R www-data:www-data storage
```

#### PDF Rendering (WeasyPrint) Installation (Linux/CentOS/RHEL)

Resume and cover letter PDFs are rendered with WeasyPrint, invoked as a
subprocess by `PdfRenderer`. Install it with `dnf` on the production host:

```bash
sudo dnf install -y weasyprint          # or python3-weasyprint, depending on repo
```

If neither package is in the host's enabled repositories, install into a
dedicated virtualenv instead and point `RESUME_WEASYPRINT_BINARY` (see
`config/resume.php`) at its binary:

```bash
sudo dnf install -y python3 python3-pip pango
sudo python3 -m venv /opt/weasyprint
sudo /opt/weasyprint/bin/pip install weasyprint
```

`pango` is the only non-Python native dependency. The binary is executed by
`apache`, so under SELinux a venv install (outside the package manager's
control) needs an explicit executable context — a distro package is already
labeled and needs neither command:

```bash
sudo semanage fcontext -a -t bin_t "/opt/weasyprint/bin(/.*)?"
sudo restorecon -Rv /opt/weasyprint
```

WeasyPrint's text layer (Pango/FontConfig) needs *some* system font merely to
initialize — none of the documents' own text uses one, since every face comes
from the app's own `@font-face` rules, but FontConfig will segfault on startup
with zero faces to fall back to. Install any small font package alongside it
(e.g. `sudo dnf install -y dejavu-sans-fonts`).

After installing, verify as the web-server user:

```bash
sudo -u apache /path/to/weasyprint --version
php artisan resume:check-pdf-renderer   # resolves the binary, reports its version, renders a fixture PDF
```

#### Docker Issues

If experiencing container connection issues:

```bash
# Restart containers
docker compose restart

# Check container status
docker compose ps

# View error logs
docker compose logs app

# Rebuild with fresh state
docker compose down -v && docker compose build --no-cache && docker compose up --build
```

#### Database Connection Issues

If unable to connect to host MySQL from Docker:

```bash
# Check if host MySQL is running
mysql -h 127.0.0.1 -u root -p

# Use internal MariaDB instead after enabling the db service in docker-compose.yml
docker compose up --build
```

## License & Credits

This project is the personal website of **Jason Vertucio**. Built with Laravel, Canvas, and modern web technologies.

**Copyright © 2026 Jason Vertucio. All rights reserved.**

---

_Last updated: September 2026_
