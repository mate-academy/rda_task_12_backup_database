#! /bin/bash
: "${DB_USER:?DB_USER must be set}"
: "${DB_PASSWORD:?DB_PASSWORD must be set}"

export MYSQL_PWD="$DB_PASSWORD"

mysqldump --user="$DB_USER" --add-drop-table ShopDB |
    mysql --user="$DB_USER" ShopDBReserve

mysqldump --user="$DB_USER" --no-create-info --skip-triggers --insert-ignore ShopDB |
    mysql --user="$DB_USER" ShopDBDevelopment
