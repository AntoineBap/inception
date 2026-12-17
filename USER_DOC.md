# User documentation

## Provided services

The Inception stack hosts a WordPress website reachable over HTTPS. It contains three services:

- **NGINX**: receives connections on port 443 and encrypts the exchanges with TLS 1.2 or 1.3.
- **WordPress**: generates the site's pages and manages accounts and comments.
- **MariaDB**: stores the site's data.

## Starting and stopping the project

From the project root:

- `make`: starts all services. On first launch, the database is initialized and WordPress is installed.
- `make stop`: pauses the services without removing them.
- `make start`: restarts stopped services.
- `make down`: stops and removes the containers. The data is kept.

## Accessing the site

Open `https://abaptist.42.fr` in your browser. The certificate is self-signed, so the browser shows a warning: you must accept it to continue.

The administration area is at `https://abaptist.42.fr/wp-admin`.

## Managing credentials

There are two WordPress accounts:

- an **administrator**, whose name is set by `WP_ADMIN_USER` in `srcs/.env`;
- a **basic user** with the author role, whose name is set by `WP_USER`.

Passwords are in `secrets/credentials.txt`, under the keys `WP_ADMIN_PASSWORD` and `WP_USER_PASSWORD`. This file must never be shared or versioned.

To change a WordPress password, use the administration interface rather than the file: the file is only used for the initial installation.

## Checking that the services work

- `make ps`: shows the three containers (`mariadb`, `wordpress`, `nginx`). They must all be in the `Up` state.
- `make logs`: shows the logs. Use `Ctrl+C` to exit.
- Open the site in the browser: the home page must load.

## Comments

Comments are saved in the database. They are visible to all visitors once an administrator approves them: a comment awaiting moderation is only visible from the administration area.

## Where the data is stored

Persistent data is in `~/data/mariadb` (database) and `~/data/wordpress` (site files). Do not delete these folders by hand: this erases the site and its comments. The `make fclean` command deletes them too.
