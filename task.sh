#!/bin/bash

# Читаємо облікові дані зі змінних середовища
DB_USER="${DB_USER}"
DB_PASSWORD="${DB_PASSWORD}"

# Перевірка, що змінні задані
if [ -z "$DB_USER" ] || [ -z "$DB_PASSWORD" ]; then
    echo "Error: DB_USER and DB_PASSWORD environment variables must be set"
    exit 1
fi

# --- 1. Повний бекап ShopDB та відновлення в ShopDBReserve ---
echo "Creating full backup of ShopDB..."
mysqldump -u"$DB_USER" -p"$DB_PASSWORD" ShopDB > /tmp/shopdb_full.sql

if [ $? -ne 0 ]; then
    echo "Error: Failed to create full backup of ShopDB"
    exit 1
fi

echo "Restoring full backup to ShopDBReserve..."
mysql -u"$DB_USER" -p"$DB_PASSWORD" ShopDBReserve < /tmp/shopdb_full.sql

if [ $? -ne 0 ]; then
    echo "Error: Failed to restore backup to ShopDBReserve"
    exit 1
fi

# --- 2. Бекап лише даних ShopDB та відновлення в ShopDBDevelopment ---
echo "Creating data-only backup of ShopDB..."
mysqldump -u"$DB_USER" -p"$DB_PASSWORD" --no-create-info --skip-triggers ShopDB > /tmp/shopdb_data.sql

if [ $? -ne 0 ]; then
    echo "Error: Failed to create data-only backup of ShopDB"
    exit 1
fi

echo "Restoring data-only backup to ShopDBDevelopment..."
mysql -u"$DB_USER" -p"$DB_PASSWORD" ShopDBDevelopment < /tmp/shopdb_data.sql

if [ $? -ne 0 ]; then
    echo "Error: Failed to restore data to ShopDBDevelopment"
    exit 1
fi

# Прибирання тимчасових файлів
rm -f /tmp/shopdb_full.sql /tmp/shopdb_data.sql

echo "Backup and restore procedure completed successfully."

# Cron configuration example (add to crontab to run nightly at 2:00 AM):
# 0 2 * * * /bin/bash /path/to/task.sh
