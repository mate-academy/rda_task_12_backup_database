#! /bin/bash
set -euo pipefail

: "${DB_USER:?DB_USER is not set}"
: "${DB_PASSWORD:?DB_PASSWORD is not set}"

export MYSQL_PWD="$DB_PASSWORD"

echo "1/2: full backup ShopDB -> ShopDBReserve"
mysqldump -u "$DB_USER" ShopDB | mysql -u "$DB_USER" ShopDBReserve

echo "2/2: data only ShopDB -> ShopDBDevelopment"
mysqldump -u "$DB_USER" --no-create-info --skip-triggers --insert-ignore ShopDB | mysql -u "$DB_USER" ShopDBDevelopment

echo "Done"
