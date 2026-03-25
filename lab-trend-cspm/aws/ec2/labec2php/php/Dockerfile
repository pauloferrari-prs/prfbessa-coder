FROM php:8.2-fpm

WORKDIR /var/www/html

RUN docker-php-ext-install pdo pdo_mysql

COPY config.php /var/www/html/config.php
COPY db.php /var/www/html/db.php
COPY index.php /var/www/html/index.php

EXPOSE 9000