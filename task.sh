#!/usr/bin/env bash
#
# main: back up ShopDB to ShopDBReserve, copy its data to ShopDBDevelopment.
#
# Built to run unattended from cron.
#
# Required env:
#   DB_USER       MySQL user with backup and restore rights
#   DB_PASSWORD   password of DB_USER

# ====================================================================
# Settings
# ====================================================================

SOURCE_DB="ShopDB"
RESERVE_DB="ShopDBReserve"
DEV_DB="ShopDBDevelopment"

# ====================================================================
# Helpers
# ====================================================================

# ---- logging -------------------------------------------------------

log() {
    printf '%s %s\n' "$(date '+%F %T')" "$*"
}

die() {
    log "ERROR: $*" >&2
    exit 1
}

# ---- client wrappers -----------------------------------------------

# mysql and mysqldump read the password from MYSQL_PWD, so it stays out of
# the process list.
mysql_cli() {
    mysql --user="$DB_USER" "$@"
}

mysqldump_cli() {
    mysqldump --user="$DB_USER" --no-tablespaces --set-gtid-purged=OFF "$@"
}

check_env() {
    [[ -n "${DB_USER:-}" ]] || die "DB_USER is not set"
    [[ -n "${DB_PASSWORD:-}" ]] || die "DB_PASSWORD is not set"
    export MYSQL_PWD="$DB_PASSWORD"
}

# ---- backup steps --------------------------------------------------

# Full copy of ShopDB (tables, data, views, routines, triggers) into 
# ShopDBReserve.
restore_full_backup() {
    log "Full backup: $SOURCE_DB -> $RESERVE_DB"
    mysqldump_cli --single-transaction --routines --triggers \
        "$SOURCE_DB" \
        | mysql_cli "$RESERVE_DB" \
        || die "full backup to $RESERVE_DB failed"
}

# Data only from ShopDB into ShopDBDevelopment, without the schema.
# --insert-ignore skips rows that already exist, so reruns do not fail.
# Rows deleted or changed in ShopDB are not removed or updated here.
copy_data_to_development() {
    log "Data copy: $SOURCE_DB -> $DEV_DB"
    mysqldump_cli --single-transaction --no-create-info --no-create-db \
        --skip-triggers --insert-ignore "$SOURCE_DB" \
        | mysql_cli "$DEV_DB" \
        || die "data copy to $DEV_DB failed"
}

# ====================================================================
# Entry point
# ====================================================================

main() {
    set -euo pipefail
    check_env
    restore_full_backup
    copy_data_to_development
    log "Backup finished"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]
then
    main "$@"
fi
