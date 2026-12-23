#! /bin/bash
mysqldump -u "$DB_USER" -p"$DB_PASSWORD" ShopDB | mysql -u "$DB_USER" -p"$DB_PASSWORD" ShopDBReserve

mysqldump -u "$DB_USER" -p"$DB_PASSWORD" ShopDB --no-create-info --skip-triggers --insert-ignore | mysql -u "$DB_USER" -p"$DB_PASSWORD" ShopDBDevelopment