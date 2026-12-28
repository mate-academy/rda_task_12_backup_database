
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
mysqldump "${MYSQL_ARGS[@]}" ShopDB \
    | mysql "${MYSQL_ARGS[@]}" ShopDBReserve

data_backup=$(mktemp)
trap 'rm -f "$data_backup"' EXIT
mysqldump "${MYSQL_ARGS[@]}" \
    --no-create-info \
    --skip-triggers \
    ShopDB > "$data_backup"

delete_statements=$(
    mysql "${MYSQL_ARGS[@]}" \
        --batch \
        --skip-column-names \
        --execute="
            SELECT CONCAT('DELETE FROM \`', REPLACE(TABLE_NAME, '\`', '\`\`'), '\`;')
            FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = 'ShopDB'
              AND TABLE_TYPE = 'BASE TABLE'
        "
)

{
    printf '%s\n' 'SET FOREIGN_KEY_CHECKS=0;'
    printf '%s\n' "$delete_statements"
    printf '%s\n' 'SET FOREIGN_KEY_CHECKS=1;'
    cat "$data_backup"
} |
    mysql "${MYSQL_ARGS[@]}" ShopDBDevelopment

echo "Database backup and restoration completed successfully."
