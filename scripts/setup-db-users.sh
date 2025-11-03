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

echo "Checking if PostgreSQL container is running..."
if ! docker compose -f "$PROJECT_DIR/docker-compose.yml" ps postgres | grep -q "Up"; then
    echo "Error: PostgreSQL container is not running"
    echo "Please start the services first: docker compose up -d"
    exit 1
fi

echo "Setting up database user '$DB_USER' for database '$DB_NAME'..."

docker compose -f "$PROJECT_DIR/docker-compose.yml" exec -T postgres psql -U postgres -c "
DO \$\$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '$DB_USER') THEN
        CREATE ROLE \"$DB_USER\" WITH LOGIN PASSWORD '$DB_PASSWORD';
        RAISE NOTICE 'User $DB_USER created successfully';
    ELSE
        ALTER ROLE \"$DB_USER\" WITH PASSWORD '$DB_PASSWORD';
        RAISE NOTICE 'Password updated for existing user $DB_USER';
    END IF;
END
\$\$;

GRANT ALL PRIVILEGES ON DATABASE \"$DB_NAME\" TO \"$DB_USER\";
GRANT ALL ON SCHEMA public TO \"$DB_USER\";
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO \"$DB_USER\";
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO \"$DB_USER\";
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO \"$DB_USER\";
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO \"$DB_USER\";
"

echo ""
echo "Database user setup completed successfully!"
echo ""
echo "User details:"
echo "  Username: $DB_USER"
echo "  Database: $DB_NAME"
echo "  Privileges: Full access to $DB_NAME database"