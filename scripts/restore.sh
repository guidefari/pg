#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

if [ ! -f "$PROJECT_DIR/.env" ]; then
    echo "Error: .env file not found at $PROJECT_DIR/.env"
    echo "Please create it from .env.example and configure your database credentials"
    exit 1
fi

source "$PROJECT_DIR/.env"

if [ -z "$DB_NAME" ] || [ -z "$DB_USER" ] || [ -z "$DB_PASSWORD" ]; then
    echo "Error: Missing required environment variables"
    echo "Please ensure DB_NAME, DB_USER, and DB_PASSWORD are set in .env"
    exit 1
fi

if [ $# -ne 1 ]; then
    echo "Usage: $0 <backup_file.sql>"
    echo "Example: $0 ../backups/backup_2023-12-01_123456.sql"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: Backup file '$BACKUP_FILE' does not exist"
    exit 1
fi

echo "Checking if PostgreSQL container is running..."
if ! docker compose -f "$PROJECT_DIR/docker-compose.yml" ps postgres | grep -q "Up"; then
    echo "Error: PostgreSQL container is not running"
    echo "Please start the services first: docker compose up -d"
    exit 1
fi

echo "Restoring database '$DB_NAME' from '$BACKUP_FILE'..."
echo "Database user: $DB_USER"

if [[ "$BACKUP_FILE" == *.gz ]]; then
    echo "Detected compressed backup file, decompressing during restore..."
    gunzip -c "$BACKUP_FILE" | docker compose -f "$PROJECT_DIR/docker-compose.yml" exec -T postgres psql -U "$DB_USER" -d "$DB_NAME"
else
    echo "Restoring uncompressed backup file..."
    docker compose -f "$PROJECT_DIR/docker-compose.yml" exec -T postgres psql -U "$DB_USER" -d "$DB_NAME" < "$BACKUP_FILE"
fi

echo "Database restore completed successfully!"
echo ""
echo "Connection details:"
echo "  Database: $DB_NAME"
echo "  Username: $DB_USER"
echo "  Password: [from .env file]"