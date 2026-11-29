# Authors-example

REST API built with Laravel Lumen 10 and PHP 8.4.28
- authentication by JWT issued by the separate auth backend
- crud function for authors

# usage

```bash
$ composer install
```

## Configuration

Set `JWT_SECRET` in `.env` (see `.env.example`). It must have the same value as
`JWT_SECRET` in the auth backend (`user-auth-node-mysql`); tokens are verified
locally, so this API does not call the auth backend at request time.

## Generate data

```bash
$ php artisan migrate:fresh
$ php artisan migrate
$ php artisan db:seed
```

## Run

Run by apache and mysql or by:
```bash
$ php -S localhost:8000 -t public
```

## Docker (Debian 13 Trixie)

The Compose stack builds the API image and starts a private MySQL 8 container.
All settings live in a gitignored `.env` file, so no secrets are baked into the
image or committed. Compose loads `.env` automatically, so a plain
`docker compose up -d` is enough (no `--env-file` flag) — this also works for
Git-driven rebuilds that just run `docker compose up -d`.

```bash
cp .env.example .env
# edit .env: set MYSQL_ROOT_PASSWORD and the shared JWT_SECRET
chmod 600 .env
docker compose up -d --build
```

Keep `.env` in the project directory on the server: git updates leave it alone,
but a fresh clone will not contain it (it is deliberately gitignored). Recreate
it from `.env.example` before the first `up` on a new machine.

- API: `http://<server-ip>:8087` (host port controlled by `APP_PORT`)
- MySQL is internal to the Compose network only (`db:3306`); it is not published on the host.
- Migrations run automatically inside the API container: its entrypoint waits
  for MySQL (Compose healthcheck), runs `php artisan migrate --force`, then
  starts Apache. It is idempotent, so redeploying keeps existing data.
- Seed data is not loaded: the repository's seeders still call the removed
  legacy `factory()` helper, so `db:seed` fails (unrelated to the container).
- Logs: `docker compose logs -f app`
- Stop: `docker compose down` (add `-v` to also drop the database volume)

`JWT_SECRET` in `.env` must be the same long random value used by the Node auth
backend and the employee API; otherwise their tokens will be rejected with
`401`. Only port `8087` needs to be opened in the Debian firewall.

# Authentication

There is no login endpoint in this API. Log in at the auth backend
(`POST http://localhost:3000/login` with `email` and `password`) to obtain a
JWT, then send it on every request to this API:

```
Authorization: Bearer <jwt>
```

Requests with a missing, invalid or expired token return `401 Unauthorized`.

# Endpoints

All endpoints below require the Bearer token:

- Get all authors - GET /api/authors
- Get one author - GET /api/authors/23
- Create an author - POST /api/authors
- Edit an author - PUT /api/authors/23
- Delete an author - DELETE /api/authors/23
