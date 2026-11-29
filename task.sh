#!/bin/bash

# 1. Credentials from environment variables
DB_USER="${DB_USER}"
DB_PASSWORD="${DB_PASSWORD}"

# 2. Full backup of ShopDB -> restore to ShopDBReserve
mysqldump -u "$DB_USER" -p"$DB_PASSWORD" ShopDB | mysql -u "$DB_USER" -p"$DB_PASSWORD" ShopDBReserve

# 3. Data-only backup of ShopDB -> restore to ShopDBDevelopment
mysqldump -u "$DB_USER" -p"$DB_PASSWORD" --no-create-info ShopDB | mysql -u "$DB_USER" -p"$DB_PASSWORD" ShopDBDevelopment