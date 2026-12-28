
#!/bin/bash

set -e

# Read database credentials from environment variables
DB_USER="${DB_USER:?DB_USER environment variable is not set}"
DB_PASSWORD="${DB_PASSWORD:?DB_PASSWORD environment variable is not set}"

# MySQL connection options
MYSQL_ARGS=(
    --user="$DB_USER"
    --password="$DB_PASSWORD"
    --host=localhost
)
mysqldump "${MYSQL_ARGS[@]}" ShopDB \
    | mysql "${MYSQL_ARGS[@]}" ShopDBReserve

mysqldump "${MYSQL_ARGS[@]}" \
    --no-create-info \
    ShopDB \
    | mysql "${MYSQL_ARGS[@]}" ShopDBDevelopment

echo "Database backup and restoration completed successfully."
