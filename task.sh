#! /bin/bash
set -euo pipefail

: "${DB_USER:?DB_USER is required}"
: "${DB_PASSWORD:?DB_PASSWORD is required}"

HOST="127.0.0.1"
MYSQL_OPTS=(-h "$HOST" -u "$DB_USER" -p"$DB_PASSWORD")

mysqldump "${MYSQL_OPTS[@]}" --routines --triggers --single-transaction=FALSE --lock-tables=TRUE ShopDB \
  | mysql "${MYSQL_OPTS[@]}" ShopDBReserve

mysqldump "${MYSQL_OPTS[@]}" --no-create-info --skip-triggers --single-transaction=FALSE --lock-tables=TRUE ShopDB \
  | mysql "${MYSQL_OPTS[@]}" ShopDBDevelopment
