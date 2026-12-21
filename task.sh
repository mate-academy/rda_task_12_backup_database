#!/bin/bash

set -euo pipefail

: "${DB_USER:?Environment variable DB_USER is not set}"
: "${DB_PASSWORD:?Environment variable DB_PASSWORD is not set}"

export MYSQL_PWD="$DB_PASSWORD"

mysqldump -u "$DB_USER" ShopDB | mysql -u "$DB_USER" ShopDBReserve

mysqldump -u "$DB_USER" --no-create-info ShopDB | mysql -u "$DB_USER" ShopDBDevelopment
