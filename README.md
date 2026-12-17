*This activity has been created as part of the 42 curriculum by abaptist*

# Inception

## Description

Inception est un projet d'administration système : mettre en place, avec Docker Compose, une petite infrastructure web dans une machine virtuelle. La stack héberge un site WordPress derrière un serveur NGINX en HTTPS, avec une base de données MariaDB.

Chaque service tourne dans son propre conteneur, construit à partir d'un Dockerfile écrit à la main sur Debian 12 (bookworm) :

- **NGINX** : seul point d'entrée, il écoute sur le port 443 en TLS 1.2 et 1.3 uniquement.
- **WordPress + PHP-FPM** : il génère les pages du site. NGINX lui transmet les requêtes PHP.
- **MariaDB** : il stocke les données de WordPress (articles, utilisateurs, commentaires).

Les trois conteneurs sont reliés par le réseau Docker `inception`. Les données persistantes sont stockées dans deux volumes nommés.

## Instructions

### Prérequis

- Une machine virtuelle Debian 12 (ou une Debian stable équivalente).
- Docker Engine, le plugin `docker compose`, et `make`.
- La ligne suivante dans `/etc/hosts` :

```
127.0.0.1 abaptist.42.fr
```

### Installation

1. Cloner le dépôt dans `~/inception`.
2. Créer le dossier `secrets/` à la racine, avec trois fichiers : `db_root_password.txt`, `db_password.txt` et `credentials.txt`. Ce dernier contient `WP_ADMIN_PASSWORD` et `WP_USER_PASSWORD`. Ces fichiers ne sont jamais versionnés.
3. Créer `srcs/.env` avec les variables suivantes :

```
DOMAIN_NAME=abaptist.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
WORDPRESS_DB_HOST=mariadb
WP_TITLE=Inception
WP_ADMIN_USER=<nom de l'administrateur>
WP_ADMIN_EMAIL=<e-mail de l'administrateur>
WP_USER=<nom de l'utilisateur simple>
WP_USER_EMAIL=<e-mail de l'utilisateur simple>
```

4. Lancer la stack depuis la racine :

```
make
```

5. Ouvrir `https://abaptist.42.fr` dans le navigateur, puis accepter l'avertissement lié au certificat auto-signé.

### Commandes du Makefile

| Commande | Effet |
|---|---|
| `make` ou `make up` | Crée les dossiers de données, construit les images et lance les conteneurs |
| `make down` | Arrête et supprime les conteneurs et le réseau, sans toucher aux données |
| `make stop` / `make start` | Met en pause ou relance les conteneurs existants |
| `make ps` | Affiche l'état des services |
| `make logs` | Affiche les journaux en continu |
| `make clean` | Arrête la stack et supprime les images |
| `make fclean` | Supprime tout, y compris les volumes et les données dans `~/data` |
| `make re` | Équivaut à `fclean` puis `make` |

## Resources

Documentation de référence :

- Docker : https://docs.docker.com
- Docker Compose : https://docs.docker.com/compose
- MariaDB : https://mariadb.org/documentation
- NGINX : https://nginx.org/en/docs
- PHP-FPM : https://www.php.net/manual/en/install.fpm.php
- WP-CLI : https://wp-cli.org
- WordPress : https://wordpress.org/documentation

### Usage de l'IA

J'ai utilisé Claude (Anthropic) pour comprendre les concepts (conteneurs, PID 1, volumes, réseaux), pour relire des configurations et pour déboguer des erreurs de build et de démarrage. Les fichiers ont été écrits, testés et compris par l'auteur. Les explications de l'IA ont été vérifiées avant d'être appliquées.

## Project description

### Architecture

```
Internet ──443──▶ [nginx] ──9000──▶ [wordpress] ──3306──▶ [mariadb]
                                          │                    │
                                 volume wordpress_data  volume mariadb_data
```

Le projet suit l'arborescence suivante :

```
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/               (non versionné)
└── srcs/
    ├── .env               (non versionné)
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        ├── wordpress/
        └── nginx/
```

### Comparaisons

#### Machines virtuelles et Docker

Une machine virtuelle émule un ordinateur complet, avec son propre noyau et son propre système d'exploitation. Elle est lourde, mais l'isolation est forte. Docker partage le noyau de la machine hôte et isole seulement les processus, le système de fichiers et le réseau. Un conteneur démarre en quelques secondes et consomme peu de ressources, mais son isolation est plus faible qu'une VM. Ici, Docker tourne déjà dans une VM : la VM isole le projet de la machine hôte, et Docker isole les services entre eux.

#### Secrets et variables d'environnement

Les variables d'environnement sont visibles avec `docker inspect` et `docker exec <conteneur> env`. Elles conviennent aux réglages non sensibles, comme le nom de la base ou le domaine. Les secrets Docker sont montés comme fichiers dans `/run/secrets/` au démarrage du conteneur. Ils n'apparaissent pas dans l'image ni dans `docker inspect`. Dans ce projet, les mots de passe sont des secrets, et le reste de la configuration est dans `.env`.

#### Réseau Docker et réseau host

Avec le mode `host`, le conteneur partage la pile réseau de la machine : il n'y a plus d'isolation, et deux services ne peuvent pas utiliser le même port. Avec un réseau `bridge` défini par l'utilisateur, comme `inception`, chaque conteneur reçoit sa propre adresse privée, et Docker résout les noms de services. Seul NGINX publie un port (443) vers l'extérieur.

#### Volumes Docker et bind mounts

Un bind mount relie directement un dossier de l'hôte à un conteneur. Il dépend du chemin exact sur la machine et n'est pas géré par Docker. Un volume est un objet géré par Docker, qui existe indépendamment du conteneur. Dans ce projet, les volumes `mariadb_data` et `wordpress_data` sont des volumes nommés dont le stockage est fixé dans `~/data`. Cette configuration répond à l'exigence de volumes nommés, mais un bind mount est utilisé en dessous : c'est une limite à connaître.
