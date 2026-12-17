# Documentation utilisateur

## Services fournis

La stack Inception héberge un site WordPress accessible en HTTPS. Elle contient trois services :

- **NGINX** : reçoit les connexions sur le port 443 et chiffre les échanges en TLS 1.2 ou 1.3.
- **WordPress** : génère les pages du site et gère les comptes et les commentaires.
- **MariaDB** : stocke les données du site.

## Démarrer et arrêter le projet

Depuis la racine du projet :

- `make` : lance tous les services. Au premier lancement, la base est initialisée et WordPress est installé.
- `make stop` : met les services en pause, sans les supprimer.
- `make start` : relance les services arrêtés.
- `make down` : arrête et supprime les conteneurs. Les données sont conservées.

## Accéder au site

Ouvrir `https://abaptist.42.fr` dans le navigateur. Le certificat étant auto-signé, le navigateur affiche un avertissement : il faut l'accepter pour continuer.

L'administration est accessible à l'adresse `https://abaptist.42.fr/wp-admin`.

## Gérer les identifiants

Il existe deux comptes WordPress :

- un **administrateur**, dont le nom est défini par `WP_ADMIN_USER` dans `srcs/.env` ;
- un **utilisateur simple**, avec le rôle auteur, dont le nom est défini par `WP_USER`.

Les mots de passe sont dans le fichier `secrets/credentials.txt`, sous les clés `WP_ADMIN_PASSWORD` et `WP_USER_PASSWORD`. Ce fichier ne doit jamais être partagé ni versionné.

Pour changer un mot de passe WordPress, utilise l'interface d'administration plutôt que le fichier : le fichier ne sert qu'à l'installation initiale.

## Vérifier que les services fonctionnent

- `make ps` : affiche les trois conteneurs (`mariadb`, `wordpress`, `nginx`). Ils doivent tous être dans l'état `Up`.
- `make logs` : affiche les journaux. Utilise `Ctrl+C` pour quitter.
- Ouvrir le site dans le navigateur : la page d'accueil doit s'afficher.

## Commentaires

Les commentaires sont enregistrés dans la base de données. Ils apparaissent pour tous les visiteurs une fois validés par un administrateur : un commentaire en attente de modération n'est visible que depuis l'administration.

## Où sont stockées les données

Les données persistantes sont dans `~/data/mariadb` (base de données) et `~/data/wordpress` (fichiers du site). Ne supprime pas ces dossiers à la main : cela efface le site et ses commentaires. La commande `make fclean` les supprime aussi.
