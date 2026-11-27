#!/bin/sh
set -e

cd /var/www/html

echo "Applying database migrations..."
php artisan migrate --force --no-interaction

echo "Starting Apache..."
exec apache2-foreground
