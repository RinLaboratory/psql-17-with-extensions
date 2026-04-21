# PostgreSQL 17 with Reusable Extensions

This project spins up a PostgreSQL 17 instance with preinstalled extensions and an initialization designed to be reusable across multiple databases.

## What this implementation does

* Builds an image based on `postgres:17`.
* Installs system extensions (`postgis`, `pg_cron`, `pg_stat_statements`, etc.).
* Compiles and installs `pgvector`.
* Configures `shared_preload_libraries = 'pg_cron,pg_stat_statements'`.
* Initializes extensions in `template1` so new databases inherit them automatically.

## Key files

* `Dockerfile`: installs packages/extensions and configures preload.
* `docker-compose.yml`: defines the service, credentials, and persistent volume.
* `init.sql`: creates extensions in `template1` and `pg_cron` in `postgres`.

## Template and extension inheritance

In PostgreSQL, when you create a new database with `CREATE DATABASE`, it is cloned from `template1` by default.

In this project, `init.sql` connects to `template1` and executes:

* `CREATE EXTENSION ...` for:

  * `pgcrypto`
  * `postgis`
  * `vector`
  * `pg_trgm`
  * `pg_stat_statements`
  * `hstore`
  * `ltree`

Result: any new database created from `template1` inherits these active extensions.

## How `pg_cron` works here

`pg_cron` has an important limitation: it is installed and managed in a single database within the cluster (`cron.database_name`).

In this implementation:

* `postgresql.conf` (sample) includes: `shared_preload_libraries = 'pg_cron,pg_stat_statements'`.
* `docker-compose.yml` starts PostgreSQL with: `-c cron.database_name=postgres`.
* `init.sql` creates `pg_cron` in the `postgres` database.

This means:

* `pg_cron` is operational in `postgres`.
* Other databases will not have the `pg_cron` extension installed locally, but you can orchestrate centralized jobs from `postgres`.

## Default credentials

Defined in `docker-compose.yml`:

* User: `postgres`
* Password: `${POSTGRES_PASSWORD:-admin}`
* Initial database: `postgres` (default from the image, since `POSTGRES_DB` is not defined)

If you don’t define `POSTGRES_PASSWORD`, it defaults to `admin`.

## How to change credentials

### Recommended option: `.env`

Create a `.env` file in the project root with:

```env
POSTGRES_PASSWORD=your_secure_password
```

Then start:

```bash
docker compose up -d --build
```

### You can also edit `docker-compose.yml`

Change directly:

```yaml
POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:-admin}
```

to a fixed value (less recommended for teams/repositories).

## Where persistent data is stored

Persistence is handled by the named Docker volume:

* Volume: `postgres_data` (resolved by Compose as `psql-17_postgres_data`)
* Path inside the container: `/var/lib/postgresql/data`

To see the physical path on the host:

```bash
docker volume inspect psql-17_postgres_data
```

## Useful commands

Start service:

```bash
docker compose up -d --build
```

View logs:

```bash
docker compose logs -f postgres
```

Connect with psql:

```bash
docker compose exec -it postgres psql -U postgres -d postgres
```

Stop service (keeping data):

```bash
docker compose down
```

Stop and remove persistent data:

```bash
docker compose down -v
```

## Important note about `init.sql`

Scripts in `/docker-entrypoint-initdb.d/` are executed only when the data volume is empty (first initialization).

If you modify `init.sql` and want to reapply everything from scratch, you must remove the volume:

```bash
docker compose down -v
docker compose up -d --build
```
