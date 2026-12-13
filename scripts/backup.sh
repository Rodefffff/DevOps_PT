#!/bin/bash
set -e

BACKUP_DIR="/home/devops/backups"
CONTAINER_NAME="postgres_db"
# Загружаем переменные из .env
source /home/devops/DevOps_PT/.env

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

# Делаем дамп базы внутри контейнера и сжимаем на лету
docker exec "$CONTAINER_NAME" pg_dump -U "$DB_USER" "$DB_NAME" | gzip > "$BACKUP_FILE"

# Удаляем бэкапы старше 7 дней
find "$BACKUP_DIR" -type f -name "*.sql.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_FILE"