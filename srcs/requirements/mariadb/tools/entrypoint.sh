#!/bin/sh

# exit immediately if a command exits with non-zero status/ if a command fails
set -e

echo "[mariadb] Entrypoint starting..."

# load env variables from docker-compose .env
: "${DB_NAME:?Missing DB_NAME}"
: "${DB_USER:?Missing DB_USER}"
: "${DB_ROOT_USER:?Missing DB_ROOT_USER}"

# load sensitive info from secrets
DB_USER_PWD="$(cat /run/secrets/db_password)"
DB_ROOT_PWD="$(cat /run/secrets/db_root_password)"

DATADIR="/var/lib/mysql"
RUNDIR="/run/mysqld"

# ensure runtime directories exist and are owned by mysql
mkdir -p "$DATADIR" "$RUNDIR"

# fix database ownership
if [ "$(stat -c %U "$DATADIR")" != "mysql" ]; then
    echo "[mariadb] Fixing ownership on $DATADIR..."
    chown -R mysql:mysql "$(DATADIR)"
fi

if [ "$(stat -c %U "$RUNDIR")" != "mysql" ]; then                                  
    echo "[mariadb] Fixing ownership on $RUNDIR..."                                   
    chown -R mysql:mysql "$(RUNDIR)"                                                   
fi

# initialize DB and create users
if [ ! -d "$DATADIR/mysql" ]; then
    echo "[mariadb] First run detected. Initializing..."
    mariadb-install-db --user=mysql --datadir="$DATADIR" >/dev/null

    echo "[mariadb] Setting up database and users..."
    mysqld --user=mysql --datadir="$DATADIR" --bootstrap <<EOF
        USE mysql;
        FLUSH PRIVILEGES;

        -- Create app database
        CREATE DATABASE IF NOT EXISTS ${DB_NAME};

        -- App user
        CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_USER_PWD}';
        CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_USER_PWD}';
        GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%' WITH GRANT OPTION;
        GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost' WITH GRANT OPTION;

        -- Root user
        CREATE USER IF NOT EXISTS '${DB_ROOT_USER}'@'%' IDENTIFIED BY '${DB_ROOT_PWD}';
        CREATE USER IF NOT EXISTS '${DB_ROOT_USER}'@'localhost' IDENTIFIED BY '${DB_ROOT_PWD}';

        ALTER USER '${DB_ROOT_USER}'@'%' IDENTIFIED BY '${DB_ROOT_PWD}';
        ALTER USER '${DB_ROOT_USER}'@'localhost' IDENTIFIED BY '${DB_ROOT_PWD}';

        GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_ROOT_USER}'@'%' WITH GRANT OPTION;
        GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_ROOT_USER}'@'localhost' WITH GRANT OPTION;

        -- Secure built-in root@localhost
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PWD}';

        FLUSH PRIVILEGES;
EOF
else
    echo "[mariadb] Existing installation found. Skipping init."
fi

# ensure that my cnf file is used in the container
sed -i '/^[[:space:]]*skip-networking[[:space:]]*$/d' /etc/my.cnf.d/mariadb-server.cnf
sed -i 's/^[[:space:]]*bind-address[[:space:]]*=.*/bind-address = 0.0.0.0/' /etc/my.cnf.d/mariadb-server.cnf
cat /etc/my.cnf.d/mariadb-server.cnf

# start mariadb in foreground
echo "[mariadb] Starting MariaDB server..."
exec mysqld --defaults-extra-file=/etc/my.cnf.d/zzz-my.cnf --user=mysql --datadir="$DATADIR" --port=3306

