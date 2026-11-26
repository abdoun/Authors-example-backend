# Authors-example

REST API built with Laravel Lumen 10 and PHP 8.4.27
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
