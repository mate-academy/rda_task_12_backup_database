#! /bin/bash
set -euo pipefail

: "${DB_USER:?DB_USER is not set}"
: "${DB_PASSWORD:?DB_PASSWORD is not set}"

# Pass the password via the environment to keep it out of the process list
export MYSQL_PWD="$DB_PASSWORD"

# Dump to files first, so a failed dump never reaches the target databases
backup_dir=$(mktemp -d)
trap 'rm -rf "$backup_dir"' EXIT

# Full backup (schema and data): ShopDB -> ShopDBReserve
mysqldump --user="$DB_USER" ShopDB > "$backup_dir/full.sql"
mysql --user="$DB_USER" ShopDBReserve < "$backup_dir/full.sql"

# Data only: ShopDB -> ShopDBDevelopment
# Old rows are deleted and current ones inserted in a single transaction: development
# mirrors production, keeps its own schema, and stays unchanged if the import fails.
# LOCK TABLES and ALTER TABLE would commit implicitly, so they are left out of the dump.
mysqldump --user="$DB_USER" --no-create-info --skip-triggers --complete-insert \
  --skip-add-locks --skip-disable-keys ShopDB > "$backup_dir/data.sql"

mysql --user="$DB_USER" --batch --skip-column-names --execute="
  SELECT CONCAT('DELETE FROM \`', table_name, '\`;')
  FROM information_schema.tables
  WHERE table_schema = 'ShopDB' AND table_type = 'BASE TABLE'" > "$backup_dir/delete.sql"

{
  echo "SET FOREIGN_KEY_CHECKS = 0;"
  echo "START TRANSACTION;"
  cat "$backup_dir/delete.sql" "$backup_dir/data.sql"
  echo "COMMIT;"
} > "$backup_dir/refresh.sql"
mysql --user="$DB_USER" ShopDBDevelopment < "$backup_dir/refresh.sql"

echo "Backup and restore completed"
