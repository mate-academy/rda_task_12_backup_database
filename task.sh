#!/bin/bash
set -euo pipefail

export MYSQL_PWD="$DB_PASSWORD"

# Full backup of ShopDB -> ShopDBReserve
mysqldump -u "$DB_USER" ShopDB > /tmp/shopdb_full.sql
mysql -u "$DB_USER" ShopDBReserve < /tmp/shopdb_full.sql

# Data only ShopDB -> ShopDBDevelopment
mysqldump -u "$DB_USER" --no-create-info --insert-ignore ShopDB > /tmp/shopdb_data.sql
mysql -u "$DB_USER" ShopDBDevelopment < /tmp/shopdb_data.sql

rm /tmp/shopdb_full.sql /tmp/shopdb_data.sql
