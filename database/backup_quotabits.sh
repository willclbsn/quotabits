#!/usr/bin/env bash
# =========================================================================================
# Quotabits: daily database backup
# cron: 0 2 * * * /usr/local/bin/backup_quotabits.sh
# Credentials: /etc/quotabits/backup.cnf (chmod 600), with the password in quotes
# =========================================================================================
set -euo pipefail

BACKUP_DIR=/var/backups/quotabits
OPTIONS_FILE=/etc/quotabits/backup.cnf
BACKUP_FILE="$BACKUP_DIR/quotabits_$(date +%F).sql.gz"

mkdir -p "$BACKUP_DIR"
mysqldump --defaults-extra-file="$OPTIONS_FILE" --single-transaction --no-tablespaces \
  --default-character-set=utf8mb4 --databases quotabits | gzip > "$BACKUP_FILE"

find "$BACKUP_DIR" -name 'quotabits_*.sql.gz' -mtime +30 -delete