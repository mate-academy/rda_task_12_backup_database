#! /bin/bash
set -euo pipefail

: "${DB_USER:?DB_USER is not set}"
: "${DB_PASSWORD:?DB_PASSWORD is not set}"

export MYSQL_PWD="$DB_PASSWORD"

echo "1/2: full backup ShopDB -> ShopDBReserve"
mysqldump -u "$DB_USER" ShopDB | mysql -u "$DB_USER" ShopDBReserve

echo "2/2: data only ShopDB -> ShopDBDevelopment"
tables=$(mysql -u "$DB_USER" -N -e "SHOW FULL TABLES WHERE Table_type = 'BASE TABLE'" ShopDB | cut -f1)

{
    echo "SET FOREIGN_KEY_CHECKS=0;"
    echo "START TRANSACTION;"
    for table in $tables; do
        echo "DELETE FROM \`$table\`;"
    done
    mysqldump -u "$DB_USER" --no-create-info --skip-triggers --skip-add-locks --skip-disable-keys ShopDB
    echo "COMMIT;"
} | mysql -u "$DB_USER" ShopDBDevelopment

echo "Done"
