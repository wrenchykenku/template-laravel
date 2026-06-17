#!/bin/bash
set -e

# On first run the volume-mounted src/ directory will be empty.
# Copy the pre-built Laravel template into it.
if [ ! -f /var/www/html/artisan ]; then
    echo "Initializing Laravel project..."
    cp -r /laravel-template/. /var/www/html
fi

# Configure .env for PostgreSQL if not already done
if ! grep -q "DB_CONNECTION=pgsql" /var/www/html/.env 2>/dev/null; then
    cp /var/www/html/.env.example /var/www/html/.env
    sed -i 's/DB_CONNECTION=.*/DB_CONNECTION=pgsql/' /var/www/html/.env
    sed -i 's/DB_HOST=.*/DB_HOST=db/' /var/www/html/.env
    sed -i 's/DB_PORT=.*/DB_PORT=5432/' /var/www/html/.env
    sed -i 's/DB_DATABASE=.*/DB_DATABASE=laravel/' /var/www/html/.env
    sed -i 's/DB_USERNAME=.*/DB_USERNAME=laravel/' /var/www/html/.env
    sed -i 's/DB_PASSWORD=.*/DB_PASSWORD=secret/' /var/www/html/.env
fi

# Generate app key if not set
if grep -q "APP_KEY=$" /var/www/html/.env; then
    php artisan key:generate
fi

# Wait for PostgreSQL to be ready
echo "Waiting for database..."
until php artisan db:monitor --databases=pgsql 2>/dev/null; do
    sleep 1
done

php artisan migrate --force

chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

echo "Ready. Laravel is running at http://localhost:8080"
exec apache2-foreground
