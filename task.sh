#!/bin/bash
set -euo pipefail

export MYSQL_PWD="$DB_PASSWORD"

# Full backup of ShopDB -> ShopDBReserve
mysqldump -u "$DB_USER" ShopDB > /tmp/shopdb_full.sql
mysql -u "$DB_USER" ShopDBReserve < /tmp/shopdb_full.sql

# Data only ShopDB -> ShopDBDevelopment (old data is replaced, schema is kept)
mysqldump -u "$DB_USER" --no-create-info --skip-add-locks --skip-disable-keys ShopDB > /tmp/shopdb_data.sql
tables=$(mysql -u "$DB_USER" -N -e "SHOW TABLES" ShopDBDevelopment)

{
    echo "SET FOREIGN_KEY_CHECKS=0;"
    echo "START TRANSACTION;"
    for table in $tables; do
        echo "DELETE FROM \`$table\`;"
    done
    cat /tmp/shopdb_data.sql
    echo "COMMIT;"
} | mysql -u "$DB_USER" ShopDBDevelopment

rm /tmp/shopdb_full.sql /tmp/shopdb_data.sql
