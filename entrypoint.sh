#!/bin/sh
set -e

if [ "$RAILS_ENV" != "production" ]; then
  echo "Waiting for MySQL (local dev)..."

  until mysqladmin ping -h db -u root -psecret --silent; do
    sleep 1
  done

  echo "MySQL is ready ✅"

  bin/rails db:create || true
  bin/rails db:migrate
  bin/rails db:seed || true
else
  echo "Production mode – skipping DB setup"
fi

echo "Starting Rails in $RAILS_ENV mode 🚀"
exec "$@"
