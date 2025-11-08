#!/bin/bash
set -e

echo "=================================================="
echo "Starting MariaDB Initialization"
echo "=================================================="

mkdir -p /var/run/mysqld /var/log/mysql
chown -R mysql:mysql /var/run/mysqld /var/log/mysql /var/lib/mysql
chmod 755 /var/run/mysqld

if [ ! -f "/var/lib/mysql/.setup_complete" ]; then
    echo "[INFO] Initializing database files if needed..."
    if [ ! -d "/var/lib/mysql/mysql" ]; then
        echo "[INFO] Fresh installation - running mysql_install_db..."
        mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null
    fi

    echo "[INFO] Starting temporary MariaDB server..."
    mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &

    echo "[INFO] Waiting for MariaDB server to start..."
    until mysqladmin ping &>/dev/null; do
        sleep 1
    done

    echo "[INFO] Running initial setup..."
    mysql -uroot <<MYSQL_SCRIPT
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
MYSQL_SCRIPT

    echo "[INFO] Stopping temporary MariaDB server..."
    mysqladmin -uroot -p"${MYSQL_ROOT_PASSWORD}" shutdown

    touch /var/lib/mysql/.setup_complete
    chown mysql:mysql /var/lib/mysql/.setup_complete
    echo "[SUCCESS] Database and user configured successfully!"
else
    echo "[INFO] Setup already complete, skipping initialization."
fi

echo "=================================================="
echo "Starting MariaDB Server (production mode)"
echo "=================================================="
exec mysqld --user=mysql
