# Documentation développeur

## Prérequis

- Une machine virtuelle Debian 12 (bookworm).
- Docker Engine et le plugin `docker compose`.
- `make`.
- L'utilisateur est dans le groupe `docker`, pour lancer Docker sans `sudo`.
- La ligne `127.0.0.1 abaptist.42.fr` dans `/etc/hosts`.

## Mise en place à partir de zéro

1. Cloner le dépôt dans `~/inception`.
2. Créer le dossier `secrets/` à la racine avec les fichiers `db_root_password.txt`, `db_password.txt` et `credentials.txt`. Le dernier contient les lignes `WP_ADMIN_PASSWORD=...` et `WP_USER_PASSWORD=...`.
3. Créer `srcs/.env` avec les variables `DOMAIN_NAME`, `MYSQL_DATABASE`, `MYSQL_USER`, `WORDPRESS_DB_HOST`, `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER` et `WP_USER_EMAIL`.
4. Vérifier que `secrets/` et `srcs/.env` sont dans `.gitignore`.
5. Lancer `make`.

## Structure du projet

```
inception/
├── Makefile                      cibles de construction et de gestion
├── secrets/                      mots de passe, non versionné
└── srcs/
    ├── .env                      variables d'environnement, non versionné
    ├── docker-compose.yml        services, volumes, réseau et secrets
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

## Fichiers de configuration

- **`docker-compose.yml`** : décrit les trois services, leurs images et conteneurs, leur ordre de démarrage (`depends_on`), leurs secrets et leurs volumes. Il déclare aussi le réseau `inception` (pilote `bridge`).
- **`srcs/.env`** : configuration non sensible, injectée comme variables d'environnement.
- **`secrets/`** : mots de passe, montés dans `/run/secrets/` au démarrage des conteneurs qui en ont besoin.
- **`conf/`** : configuration de chaque service, copiée dans l'image au build.
- **`tools/entrypoint.sh`** : script de démarrage de MariaDB et WordPress. Il vérifie l'état initial, puis lance le service principal avec `exec`, qui devient PID 1.

## Construire et lancer

- `make` : crée `~/data/mariadb` et `~/data/wordpress`, puis exécute `docker compose -f srcs/docker-compose.yml up -d --build`.
- Pour reconstruire un seul service après une modification :

```
docker compose -f srcs/docker-compose.yml build nginx
docker compose -f srcs/docker-compose.yml up -d nginx
```

## Commandes utiles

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

Le projet Compose s'appelle `srcs`, d'où le préfixe `srcs_` sur les volumes et le réseau.

## Gestion des données

- `mariadb_data` est monté sur `/var/lib/mysql` dans le conteneur MariaDB.
- `wordpress_data` est monté sur `/var/www/html` dans WordPress, et en lecture dans NGINX pour servir les fichiers statiques.
- Les données sont stockées dans `~/data/mariadb` et `~/data/wordpress`, grâce à l'option `device` des volumes.
- `make down` garde les données. `make fclean` les supprime, et il faut donc le réserver aux remises à zéro complètes.

## Limites connues

- Le certificat TLS est auto-signé, donc le navigateur affiche un avertissement.
- Les volumes utilisent l'option `o: bind` dans `driver_opts` pour stocker les données dans `~/data`. Docker les considère comme des volumes nommés, mais un bind mount est utilisé en dessous.
- Le mot de passe de la base est passé en argument à certaines commandes (`mariadb-admin`, `wp`). Il peut apparaître brièvement dans la liste des processus.
- `wp-config.php` contient le mot de passe de la base en clair, dans le volume `wordpress_data`.
