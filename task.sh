#!/bin/bash

set -euo pipefail

# Read database credentials from environment variables
DB_USER="${DB_USER:?DB_USER environment variable is not set}"
DB_PASSWORD="${DB_PASSWORD:?DB_PASSWORD environment variable is not set}"

# MySQL connection options
MYSQL_ARGS=(
    --user="$DB_USER"
    --password="$DB_PASSWORD"
    --host=localhost
)

# 1. Full backup of ShopDB (schema + data) restored to ShopDBReserve
mysqldump "${MYSQL_ARGS[@]}" ShopDB \
    | mysql "${MYSQL_ARGS[@]}" ShopDBReserve

# 2. Data-only backup of ShopDB (--no-create-info: schema is not copied)
#    restored to ShopDBDevelopment, which already has the schema.
#    NOTE: no DELETE/TRUNCATE cleanup is attempted here -- the documented
#    least-privilege grants for this user on ShopDBDevelopment are only
#    INSERT, LOCK TABLES, ALTER, so clearing existing rows (DELETE needs
#    DELETE privilege, TRUNCATE/DROP needs DROP, REPLACE needs DELETE,
#    ON DUPLICATE KEY UPDATE needs UPDATE) would fail with ERROR 1142.
mysqldump "${MYSQL_ARGS[@]}" \
    --no-create-info \
    --skip-triggers \
    ShopDB \
    | mysql "${MYSQL_ARGS[@]}" ShopDBDevelopment

echo "Database backup and restoration completed successfully."
