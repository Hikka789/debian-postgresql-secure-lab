#!/bin/bash

set -Eeuo pipefail
umask 077

DB="company_db"
BACKUP_DIR="/var/backups/company-db"
CONFIG_DIR="/etc/postgresql/17"
DATA_DIR="/data/pgdata"
RETENTION_DAYS=14

DATE=$(date +"%Y%m%d_%H%M%S")

DB_BACKUP="$BACKUP_DIR/company_db_${DATE}.dump"
GLOBALS_BACKUP="$BACKUP_DIR/postgres_globals_${DATE}.sql"
CONFIG_BACKUP="$BACKUP_DIR/postgresql_config_${DATE}.tar.gz"
CHECKSUMS="$BACKUP_DIR/backup_${DATE}.sha256"

TMP_DB="${DB_BACKUP}.tmp"
TMP_GLOBALS="${GLOBALS_BACKUP}.tmp"
TMP_CONFIG="${CONFIG_BACKUP}.tmp"
TMP_CHECKSUMS="${CHECKSUMS}.tmp"

cleanup() {
    rm -f "$TMP_DB" "$TMP_GLOBALS" \
          "$TMP_CONFIG" "$TMP_CHECKSUMS"
}

trap cleanup EXIT

echo "=== PostgreSQL backup started: $(date) ==="

# 1. Резервное копирование базы данных
runuser -u postgres -- pg_dump \
    --format=custom \
    --dbname="$DB" \
    --file="$TMP_DB"

# 2. Резервное копирование ролей PostgreSQL
runuser -u postgres -- pg_dumpall --globals-only \
    > "$TMP_GLOBALS"

# 3. Копирование конфигурационных файлов
tar -czf "$TMP_CONFIG" \
    -C "$CONFIG_DIR" main

# 4. Проверка резервных копий
test -s "$TMP_DB"
test -s "$TMP_GLOBALS"
test -s "$TMP_CONFIG"

pg_restore --list "$TMP_DB" >/dev/null
tar -tzf "$TMP_CONFIG" >/dev/null

# 5. Сохранение файлов
mv "$TMP_DB" "$DB_BACKUP"
mv "$TMP_GLOBALS" "$GLOBALS_BACKUP"
mv "$TMP_CONFIG" "$CONFIG_BACKUP"

# 6. Проверка контрольных сумм SHA-256
(
    cd "$BACKUP_DIR"

    sha256sum \
        "$(basename "$DB_BACKUP")" \
        "$(basename "$GLOBALS_BACKUP")" \
        "$(basename "$CONFIG_BACKUP")" \
        > "$(basename "$TMP_CHECKSUMS")"

    sha256sum -c "$(basename "$TMP_CHECKSUMS")"
)

mv "$TMP_CHECKSUMS" "$CHECKSUMS"

chown root:postgres \
    "$DB_BACKUP" "$GLOBALS_BACKUP" \
    "$CONFIG_BACKUP" "$CHECKSUMS"

chmod 640 \
    "$DB_BACKUP" "$GLOBALS_BACKUP" \
    "$CONFIG_BACKUP" "$CHECKSUMS"

# 7. Удаление копий старше 14 дней
find "$BACKUP_DIR" -maxdepth 1 -type f \
    \( -name 'company_db_*.dump' \
    -o -name 'postgres_globals_*.sql' \
    -o -name 'postgresql_config_*.tar.gz' \
    -o -name 'backup_*.sha256' \) \
    -mtime +"$RETENTION_DAYS" -delete

echo "=== Backup completed successfully: $(date) ==="
echo "Backup directory: $BACKUP_DIR"