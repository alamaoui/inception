#!/bin/bash
set -e

echo "=================================================="
echo "Starting WordPress Setup"
echo "=================================================="

RETRY_COUNT=0
MAX_RETRIES=10

until mysql -h mariadb -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" -e "SELECT 1" >/dev/null 2>&1; do
    RETRY_COUNT=$((RETRY_COUNT + 1))
    if [ $RETRY_COUNT -ge $MAX_RETRIES ]; then
        echo "[ERROR] MariaDB did not become available in time"
        exit 1
    fi
    sleep 2
done

echo "[SUCCESS] MariaDB is up and accepting connections!"

if [ ! -f wp-config.php ]; then
    echo "[INFO] Setting up WordPress for the first time..."
    
    echo "[INFO] Downloading WordPress core..."
    wp core download --allow-root
    
    echo "[INFO] Creating wp-config.php..."
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb" \
        --allow-root
    
    echo "[INFO] Installing WordPress..."
    wp core install \
        --url="${WP_URL}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root
    
    echo "[INFO] Creating additional user..."
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --role=subscriber \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root
    
    echo "[SUCCESS] WordPress setup completed!"
else
    echo "[INFO] WordPress already installed - skipping setup"
fi

echo "[INFO] Setting file permissions..."
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

echo "=================================================="
echo "Starting PHP-FPM"
echo "=================================================="
exec php-fpm8.2 -F
