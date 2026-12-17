# Developer documentation

## Prerequisites

- A Debian 12 (bookworm) virtual machine.
- Docker Engine and the `docker compose` plugin.
- `make`.
- The user is in the `docker` group, so Docker can run without `sudo`.
- The line `127.0.0.1 abaptist.42.fr` in `/etc/hosts`.

## Setup from scratch

1. Clone the repository into `~/inception`.
2. Create the `secrets/` folder at the root with the files `db_root_password.txt`, `db_password.txt`, and `credentials.txt`. The last one contains the lines `WP_ADMIN_PASSWORD=...` and `WP_USER_PASSWORD=...`.
3. Create `srcs/.env` with the variables `DOMAIN_NAME`, `MYSQL_DATABASE`, `MYSQL_USER`, `WORDPRESS_DB_HOST`, `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`, and `WP_USER_EMAIL`.
4. Check that `secrets/` and `srcs/.env` are listed in `.gitignore`.
5. Run `make`.

## Project structure

```
inception/
├── Makefile                      build and management targets
├── secrets/                      passwords, not versioned
└── srcs/
    ├── .env                      environment variables, not versioned
    ├── docker-compose.yml        services, volumes, network and secrets
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/50-server.cnf
        │   └── tools/entrypoint.sh
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/www.conf
        │   └── tools/entrypoint.sh
        └── nginx/
            ├── Dockerfile
            └── conf/nginx.conf
```

## Configuration files

- **`docker-compose.yml`**: describes the three services, their images and containers, their startup order (`depends_on`), their secrets, and their volumes. It also declares the `inception` network (`bridge` driver).
- **`srcs/.env`**: non-sensitive configuration, injected as environment variables.
- **`secrets/`**: passwords, mounted in `/run/secrets/` when the containers that need them start.
- **`conf/`**: configuration of each service, copied into the image at build time.
- **`tools/entrypoint.sh`**: startup script for MariaDB and WordPress. It checks the initial state, then starts the main service with `exec`, which makes it PID 1.

## Building and starting

- `make`: creates `~/data/mariadb` and `~/data/wordpress`, then runs `docker compose -f srcs/docker-compose.yml up -d --build`.
- To rebuild a single service after a change:

```
docker compose -f srcs/docker-compose.yml build nginx
docker compose -f srcs/docker-compose.yml up -d nginx
```

## Useful commands

```
docker ps
docker images
docker logs mariadb
docker exec -it mariadb mysql -u root -p
docker volume ls
docker network ls
docker volume inspect srcs_mariadb_data
docker network inspect srcs_inception
```

The Compose project is named `srcs`, hence the `srcs_` prefix on volumes and the network.

## Data management

- `mariadb_data` is mounted on `/var/lib/mysql` in the MariaDB container.
- `wordpress_data` is mounted on `/var/www/html` in the WordPress container, and read-only in NGINX to serve static files.
- The data is stored in `~/data/mariadb` and `~/data/wordpress`, through the `device` option of the volumes.
- `make down` keeps the data. `make fclean` deletes it, so reserve it for a complete reset.

## Known limitations

- The TLS certificate is self-signed, so the browser shows a warning.
- The volumes use the `o: bind` option in `driver_opts` to store the data in `~/data`. Docker treats them as named volumes, but a bind mount is used underneath.
- The database password is passed as an argument to some commands (`mariadb-admin`, `wp`). It may briefly appear in the process list.
- `wp-config.php` contains the database password in plain text, inside the `wordpress_data` volume.
