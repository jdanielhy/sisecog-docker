#!/bin/bash
# Entrypoint script for SISECOG-S Docker container
# Handles database initialization and migrations automatically

set -e

echo "=== SISECOG-S Container Starting ==="

# Wait for database to be ready
echo "Waiting for PostgreSQL to be ready..."
until pg_isready -h db -p 5432 -U "${POSTGRES_USER:-postgres}" -d "${POSTGRES_DB:-SIS_SISECOG}"; do
    echo "PostgreSQL is unavailable - sleeping"
    sleep 2
done
echo "PostgreSQL is ready!"

# Run database migrations (no fallar si hay problemas de orden en migraciones existentes)
echo "Running database migrations..."
flask db upgrade || echo "Migraciones omitidas o incompletas - continuando con init_db.py"

# Initialize database with seed data if needed
echo "Initializing database with seed data..."
python init_db.py

echo "=== Database initialization complete ==="

# Start the application
echo "Starting Flask application with Gunicorn..."
exec gunicorn --bind 0.0.0.0:5000 --workers 4 --timeout 120 run:app