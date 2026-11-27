# syntax=docker/dockerfile:1

# ---------- dependencies ----------
FROM php:8.4.28-cli AS vendor

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY composer.json composer.lock ./
COPY database ./database
RUN composer install \
    --no-dev \
    --no-interaction \
    --no-scripts \
    --prefer-dist \
    --optimize-autoloader

# ---------- runtime ----------
FROM php:8.4.28-apache

RUN a2enmod rewrite \
    && docker-php-ext-install pdo_mysql

# Laravel 10 emits PHP 8.4 deprecation notices that Lumen's error handler
# converts into exceptions; hide them so they cannot turn into HTTP 500s.
RUN printf '%s\n' \
        'error_reporting=E_ALL & ~E_DEPRECATED & ~E_USER_DEPRECATED' \
        'display_errors=Off' \
        > /usr/local/etc/php/conf.d/zz-lumen.ini

# Point Apache at Lumen's public directory and allow the .htaccess rewrite rules.
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
        /etc/apache2/sites-available/*.conf \
        /etc/apache2/apache2.conf \
        /etc/apache2/conf-available/*.conf \
    && printf '%s\n' \
        '<Directory /var/www/html/public>' \
        '    AllowOverride All' \
        '    Require all granted' \
        '</Directory>' > /etc/apache2/conf-available/lumen.conf \
    && a2enconf lumen

WORKDIR /var/www/html

COPY --from=vendor /app/vendor ./vendor
COPY . .

RUN mkdir -p storage/framework/cache storage/framework/sessions \
        storage/framework/views storage/logs bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 80

# Migrations run on container start (idempotent), then Apache serves the API.
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
