#!/bin/bash
set -e
set -u


# Get password for database $1 from string $2 in format "name:password,name:password,..."
# If no match is found, use the database name as password (fallback)
get_password() {
    local db_name="$1"
    local db_passwords="$2"
    IFS=',' read -ra PAIRS <<< "$db_passwords"
    for pair in "${PAIRS[@]}"; do
        IFS=':' read -r name pass <<< "$pair"
        if [[ "$name" == "$db_name" ]]; then
            echo "$pass"
            return 0
        fi
    done
    # If it cannot be found, use the database name as password (fallback)
    echo "$db_name"
}

# This function is for creating multiple databases and users
function create() {
    local database=$1
    local password
    password=$(get_password "$database" "$POSTGRES_DB_PASSWORDS")

    echo "Checking database existence '$database'..."

    
    if psql -U "$POSTGRES_USER" -lqt | cut -d \| -f 1 | grep -qw "$database"; then
        echo "Database '$database' already exists, skipping creation."
    else
        echo "Creating database and user for '$database' with password: [HIDDEN]"
        psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "postgres" <<-EOSQL
            CREATE USER $database WITH PASSWORD '$password';
            CREATE DATABASE $database OWNER $database;
            GRANT ALL PRIVILEGES ON DATABASE $database TO $database;
            GRANT ALL ON SCHEMA public TO $database;
            ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO $database;
            ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO $database;
            ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO $database;
EOSQL
    fi
}

if [ -n "$POSTGRES_MULTIPLE_DATABASES" ]; then
    echo "Creating databases: $POSTGRES_MULTIPLE_DATABASES"
    IFS=',' read -ra DBS <<< "$POSTGRES_MULTIPLE_DATABASES"
    for db in "${DBS[@]}"; do
        create "$db"
    done
    echo "Databases created: $POSTGRES_MULTIPLE_DATABASES"
fi