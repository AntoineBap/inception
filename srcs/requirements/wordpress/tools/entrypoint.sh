#!/bin/bash

set -eu

DB_PASSWORD=$(cat /run/secrets/db_password)
. /run/secrets/credentials

echo "Attente de MariaDB..."
tries=0
until mariadb-admin ping -h "$WORDPRESS_DB_HOST" -u "$MYSQL_USER" -p"$DB_PASSWORD" --silent; do
    tries=$((tries + 1))
    if [ "$tries" -ge 30 ]; then
        echo "MariaDB ne répond pas, abandon."
        exit 1
    fi
    sleep 1
done
echo "MariaDB est prêt."

if [ ! -f /var/www/html/wp-config.php ]; then
    echo "Premier démarrage : installation de WordPress"

    wp core download --allow-root

    wp config create \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$MYSQL_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="$WORDPRESS_DB_HOST" \
        --allow-root

    wp core install \
        --url="https://$DOMAIN_NAME" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --allow-root

    wp user create "$WP_USER" "$WP_USER_EMAIL" \
        --role=author \
        --user_pass="$WP_USER_PASSWORD" \
        --allow-root
fi

chown -R www-data:www-data /var/www/html

exec php-fpm8.2 -F
