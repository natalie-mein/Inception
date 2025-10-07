#!/bin/sh

# exit immediately if a command exits with non-zero status/ if a command fails
set -e

echo "[wordpress] Entrypoint starting..."

echo "memory_limit = 512M" >> /etc/php83/php.ini

WP_PATH="/var/www/html"
MARKER="/var/www/html/.initialized"

# check required env variables
export DB_NAME=${DB_NAME:?Missing DB_NAME}
export DB_USER=${DB_USER:?Missing DB_USER}
export DB_HOST=${DB_HOST:?Missing DB_HOST}
export DB_ROOT_USER=${DB_ROOT_USER:?Missing DB_ROOT_USER}

export WP_TITLE=${WP_TITLE:?Missing WP_TITLE}
export WP_ADMIN_USER=${WP_ADMIN_USER:?Missing WP_ADMIN_USER}
export WP_ADMIN_EMAIL=${WP_ADMIN_EMAIL:?Missing WP_ADMIN_EMAIL}

export WP_USER=${WP_USER:?Missing WP_USER}
export WP_USER_EMAIL=${WP_USER_EMAIL:?Missing WP_USER_EMAIL}

# domain name
export DOMAIN_NAME=${DOMAIN_NAME:?Missing DOMAIN_NAME}

# load sensitive info from secrets
export ADMIN_PASS="$(cat /run/secrets/wp_admin_password)"
export USER_PASS="$(cat /run/secrets/wp_user_password)"
export DB_PASS="$(cat /run/secrets/db_password)"

echo "[wordpress] Environment validated, secrets loaded"

echo "[wordpress] Waiting for database..."
if mariadb-admin ping --protocol=tcp --host="$DB_HOST" --user="$DB_USER" --password="$DB_PASS" --wait=300; then
    echo "[wordpress] Database is ready."
else
    echo "[wordpress] Database not reachable after timeout."
    exit 1
fi
echo "[wordpress] Database is ready."

# wordpress setup -> -f  flag means either "force" or "file" depending on context
if [ ! -f "$MARKER" ]; then 
    echo "[wordpress] First-time Wordpress setup"

    if [ ! -f "$WP_PATH/wp-config.php" ]; then
        echo "[wordpress] Downloading wordpress..."
        wp core download --path="$WP_PATH" --locale=en_US --allow-root

        # generate wp-config.php
        wp config create \
            --path="$WP_PATH" \
            --dbname="$DB_NAME" \
            --dbuser="$DB_USER" \
            --dbpass="$DB_PASS" \
            --dbhost="$DB_HOST" \
            --skip-check \
            --allow-root
        
        # install wordpress core
        wp core install \
            --path="$WP_PATH" \
            --url="https://${DOMAIN_NAME}" \
            --title="$WP_TITLE" \
            --admin_user="$WP_ADMIN_USER" \
            --admin_password="$ADMIN_PASS" \
            --admin_email="$WP_ADMIN_EMAIL" \
            --skip-email \
            --allow-root

        # extra user
        if [ -n "$WP_USER" ] && [ -n "$WP_USER_EMAIL" ] && [ -n "$USER_PASS" ]; then
            wp user create \
                "$WP_USER" "$WP_USER_EMAIL" \
                --user_pass="$USER_PASS" \
                --role=subscriber \
                --path="$WP_PATH" \
                --allow-root
        fi
    fi

    touch "$MARKER"
    echo "[wordpress] Wordpress initialized."
else
    echo "[wordpress] Existing wordpress installation detected. Skipping setup."

fi

# fix ownership for www-data
chown -R www-data:www-data "$WP_PATH"

# start from php-fpm
echo "[wordpress] Starting PHP-FPM..."
exec "$@"
