#!/bin/bash
set -e

git config --global --add safe.directory /var/www/html/laravel

if [ "$IS_PRIMARY" = "true" ]; then
    composer install --no-interaction --optimize-autoloader
    grep -q '^APP_KEY=base64:' .env || php artisan key:generate --force
    npm ci && npm run build
    php artisan migrate:fresh --seed --force
fi

echo "Starting PHP-FPM..."
exec "$@"
