*This activity has been created as part of the 42 curriculum by abaptist*

# Inception

## Description

Inception is a system administration project: set up a small web infrastructure inside a virtual machine using Docker Compose. The stack hosts a WordPress website behind an NGINX server over HTTPS, backed by a MariaDB database.

Each service runs in its own container, built from a Dockerfile written by hand on Debian 12 (bookworm):

- **NGINX**: the only entry point; it listens on port 443 with TLS 1.2 and 1.3 only.
- **WordPress + PHP-FPM**: it generates the website's pages. NGINX forwards the PHP requests to it.
- **MariaDB**: it stores WordPress data (posts, users, comments).

The three containers are connected through the `inception` Docker network. Persistent data is stored in two named volumes.

## Instructions

### Prerequisites

- A Debian 12 virtual machine (or an equivalent stable Debian).
- Docker Engine, the `docker compose` plugin, and `make`.
- The following line in `/etc/hosts`:

```
127.0.0.1 abaptist.42.fr
```

### Installation

1. Clone the repository into `~/inception`.
2. Create the `secrets/` folder at the root, with three files: `db_root_password.txt`, `db_password.txt`, and `credentials.txt`. The last one contains `WP_ADMIN_PASSWORD` and `WP_USER_PASSWORD`. These files are never versioned.
3. Create `srcs/.env` with the following variables:

```
DOMAIN_NAME=abaptist.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
WORDPRESS_DB_HOST=mariadb
WP_TITLE=Inception
WP_ADMIN_USER=<administrator name>
WP_ADMIN_EMAIL=<administrator email>
WP_USER=<basic user name>
WP_USER_EMAIL=<basic user email>
```

4. Start the stack from the root folder:

```
make
```

5. Open `https://abaptist.42.fr` in your browser, then accept the warning about the self-signed certificate.

### Makefile commands

| Command | Effect |
|---|---|
| `make` or `make up` | Creates the data folders, builds the images and starts the containers |
| `make down` | Stops and removes the containers and the network, without touching the data |
| `make stop` / `make start` | Pauses or resumes the existing containers |
| `make ps` | Shows the state of the services |
| `make logs` | Shows the logs continuously |
| `make clean` | Stops the stack and removes the images |
| `make fclean` | Removes everything, including the volumes and the data in `~/data` |
| `make re` | Equivalent to `fclean` followed by `make` |

## Resources

Reference documentation:

- Docker: https://docs.docker.com
- Docker Compose: https://docs.docker.com/compose
- MariaDB: https://mariadb.org/documentation
- NGINX: https://nginx.org/en/docs
- PHP-FPM: https://www.php.net/manual/en/install.fpm.php
- WP-CLI: https://wp-cli.org
- WordPress: https://wordpress.org/documentation

### Use of AI

I used Claude to understand the key concepts of Docker (containers, PID 1, volumes, networks), with it acting like a private tutor: guiding me toward the answer without giving it to me directly. The AI's explanations were verified before being applied, across several sources. This README was formatted with the help of AI, but its content was written overwhelmingly by myself.

## Project description

### Architecture

```
Internet ──443──▶ [nginx] ──9000──▶ [wordpress] ──3306──▶ [mariadb]
                                          │                    │
                                 volume wordpress_data  volume mariadb_data
```

The project follows this folder structure:

```
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/               (not versioned)
└── srcs/
    ├── .env               (not versioned)
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        ├── wordpress/
        └── nginx/
```

### Comparisons

#### Virtual machines and Docker

A virtual machine emulates a complete computer, with its own kernel and its own operating system. It is heavy, but the isolation is strong. Docker shares the host machine's kernel and only isolates processes, the file system, and the network. A container starts in a few seconds and uses few resources, but its isolation is weaker than a VM's. Here, Docker already runs inside a VM: the VM isolates the project from the host machine, and Docker isolates the services from one another.

#### Secrets and environment variables

Environment variables are visible through `docker inspect` and `docker exec <container> env`. They suit non-sensitive settings, such as the database name or the domain. Docker secrets are mounted as files in `/run/secrets/` when the container starts. They do not appear in the image or in `docker inspect`. In this project, the passwords are secrets, and the rest of the configuration lives in `.env`.

#### Docker network and host network

With the `host` mode, the container shares the machine's network stack: there is no isolation anymore, and two services cannot use the same port. With a user-defined `bridge` network, such as `inception`, each container gets its own private address, and Docker resolves service names. Only NGINX publishes a port (443) to the outside.

#### Docker volumes and bind mounts

A bind mount directly links a folder on the host to a container. It depends on the exact path on the machine and is not managed by Docker. A volume is an object managed by Docker, which exists independently of any container. In this project, the `mariadb_data` and `wordpress_data` volumes are named volumes whose storage is set to `~/data`. This setup meets the requirement for named volumes, but a bind mount is used underneath: this is a limitation to be aware of.
