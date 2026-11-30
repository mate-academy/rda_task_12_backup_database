#!/bin/bash

# Schedule (cron): run every night at 02:00.
# Add these lines with "crontab -e":
#   DB_USER=backup
#   DB_PASSWORD=<db-password>
#   0 2 * * * /home/<user>/rda_task_12_backup_database/task.sh >> /home/<user>/backup.log 2>&1

set -euo pipefail

: "${DB_USER:?Environment variable DB_USER is not set}"
: "${DB_PASSWORD:?Environment variable DB_PASSWORD is not set}"

export MYSQL_PWD="$DB_PASSWORD"

mysqldump -u "$DB_USER" ShopDB | mysql -u "$DB_USER" ShopDBReserve

mysqldump -u "$DB_USER" --no-create-info --skip-triggers ShopDB | mysql -u "$DB_USER" ShopDBDevelopment