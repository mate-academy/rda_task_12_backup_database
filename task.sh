#! /bin/bash
mysqldump "-u$DB_USER" "-p$DB_PASSWORD"  ShopDB --result-file=ShopDBReserve.sql
mysql "-u$DB_USER" "-p$DB_PASSWORD" ShopDBReserve < ShopDBReserve.sql
mysqldump "-u$DB_USER" "-p$DB_PASSWORD" ShopDB --no-create-info --insert-ignore --result-file=backup-no-create-mysql.sql
mysql "-u$DB_USER" "-p$DB_PASSWORD" ShopDBDevelopment -e "DELETE FROM Products;"
mysql "-u$DB_USER" "-p$DB_PASSWORD" ShopDBDevelopment < backup-no-create-mysql.sql