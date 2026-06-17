# Laravel Sandbox

A minimal Docker-based Laravel **development** environment. On first start, a fresh Laravel project is automatically bootstrapped into `src/` and connected to a PostgreSQL database.

> **This setup is for local development only.** It uses debug mode, a plaintext dev password, and an Apache config that is not hardened for production. See [Deploying to production](#deploying-to-production) before shipping anything.

## Requirements

- Docker
- Docker Compose

## Getting started

```bash
git clone <this-repo>
cd laravel-sandbox
docker compose up --build
```

Open [http://localhost:8080](http://localhost:8080). That's it.

On first run the container will:
1. Copy a fresh Laravel install into `src/`
2. Generate an `APP_KEY`
3. Configure `.env` for PostgreSQL
4. Wait for the database, then run migrations

## Project structure

```
laravel-sandbox/
├── Dockerfile          # PHP 8.3 + Apache + Composer image (dev only)
├── docker-compose.yml  # App + PostgreSQL services (dev only)
├── entrypoint.sh       # Bootstrap script (runs on container start)
├── deploy/
│   └── Dockerfile.prod # Production-ready Dockerfile starting point
└── src/                # Laravel app root (bind-mounted, populated on first run)
```

After first run, your Laravel app lives in `src/` and is editable live — no container restart needed.

## Services

| Service | Host | Notes |
|---------|------|-------|
| Laravel | http://localhost:8080 | Apache on port 80 inside container |
| PostgreSQL | localhost:5432 | User: `laravel`, Password: `secret`, DB: `laravel` |

## Common artisan commands

Run via `docker compose exec app php artisan <command>`.

```bash
# Generate boilerplate
php artisan make:controller FooController
php artisan make:model Foo
php artisan make:migration create_foos_table

# Database
php artisan migrate
php artisan db:seed

# Debugging
php artisan route:list
php artisan tinker
```

---

## Deploying to production

Your application code lives in `src/`. That's what gets deployed — the Docker harness in this repo is just a local wrapper around it.

### Option 1: Docker (recommended starting point)

A production Dockerfile is included at `deploy/Dockerfile.prod`. It copies your app into the image, installs only production dependencies, and enables Laravel's config/route caching for performance.

```bash
cd src/
docker build -f ../deploy/Dockerfile.prod -t my-app:latest .
```

You'll need to supply production environment variables (see `src/.env.example`) — either via a secrets manager, your platform's env config, or a `.env` file that is **not** committed to git.

Good platforms for running this image:
- **[Fly.io](https://fly.io)** — simple `fly launch`, low overhead
- **AWS ECS / App Runner** — managed container hosting
- **Any VPS** (DigitalOcean, Hetzner, etc.) running Docker

After deploying, run migrations once against your production database:
```bash
php artisan migrate --force
```

### Option 2: Laravel Forge + VPS

[Laravel Forge](https://forge.laravel.com) provisions and manages a VPS (DigitalOcean, AWS, Hetzner, etc.) for you. It installs Nginx, PHP, Postgres, SSL, and sets up zero-downtime deploys from your git repo. The closest thing to a "managed" Laravel hosting experience without going fully serverless.

### Option 3: Laravel Cloud / Vapor

- **[Laravel Cloud](https://cloud.laravel.com)** — Laravel's own PaaS, purpose-built for Laravel apps
- **[Laravel Vapor](https://vapor.laravel.com)** — runs Laravel on AWS Lambda (serverless); good for variable or spiky traffic

### Before going live checklist

- [ ] Set `APP_ENV=production` and `APP_DEBUG=false` in `.env`
- [ ] Generate a fresh `APP_KEY` (`php artisan key:generate`)
- [ ] Use a strong, unique `DB_PASSWORD`
- [ ] Enable HTTPS (Forge handles this; for Docker use a reverse proxy like Caddy or Nginx)
- [ ] Run `php artisan config:cache` and `php artisan route:cache`
- [ ] Set `LOG_CHANNEL=stderr` or configure a log aggregator