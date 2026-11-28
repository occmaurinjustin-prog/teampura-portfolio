# ==============================================================================
# High-IQ Self-Contained WordPress + Elementor + Embedded MariaDB Dockerfile
# Specifically engineered for Render Free Tier (512MB RAM, Zero External DB Cost)
# ==============================================================================
FROM php:8.2-apache

# 1. Install System Dependencies, Embedded MariaDB Server, and Required PHP Extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    mariadb-server \
    mariadb-client \
    curl \
    less \
    libpng-dev \
    libjpeg-dev \
    libwebp-dev \
    libfreetype6-dev \
    libzip-dev \
    libicu-dev \
    libonig-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        mysqli \
        pdo_mysql \
        gd \
        zip \
        intl \
        exif \
        opcache \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 2. Install WP-CLI (Used for automatic Elementor serialized URL replacement & CSS regeneration)
RUN curl -sS -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# 3. Enable Apache mod_rewrite & mod_headers for WordPress Clean Permalinks
RUN a2enmod rewrite headers expires \
    && sed -i '/<Directory \/var\/www\/>/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf

# 4. Optimize Apache MPM Prefork for Render Free Tier 512MB RAM Limit
RUN printf "<IfModule mpm_prefork_module>\n\
    StartServers             2\n\
    MinSpareServers          2\n\
    MaxSpareServers          4\n\
    MaxRequestWorkers        12\n\
    MaxConnectionsPerChild   500\n\
</IfModule>\n" > /etc/apache2/mods-available/mpm_prefork.conf

# 5. Optimize PHP & OPcache for Fast Elementor Rendering in 512MB RAM
RUN printf "memory_limit = 256M\n\
upload_max_filesize = 64M\n\
post_max_size = 64M\n\
max_execution_time = 180\n\
max_input_vars = 3000\n\
opcache.enable = 1\n\
opcache.memory_consumption = 64\n\
opcache.interned_strings_buffer = 8\n\
opcache.max_accelerated_files = 10000\n\
opcache.revalidate_freq = 60\n\
opcache.fast_shutdown = 1\n" > /usr/local/etc/php/conf.d/teampura-performance.ini

# 6. Configure Embedded MariaDB for Ultra-Low Memory Footprint (~55MB RAM)
RUN printf "[mysqld]\n\
bind-address = 127.0.0.1\n\
port = 3306\n\
performance_schema = OFF\n\
innodb_buffer_pool_size = 32M\n\
innodb_log_buffer_size = 4M\n\
key_buffer_size = 8M\n\
max_connections = 25\n\
table_open_cache = 200\n\
thread_cache_size = 4\n\
skip-name-resolve\n\
character-set-server = utf8mb4\n\
collation-server = utf8mb4_unicode_520_ci\n" > /etc/mysql/mariadb.conf.d/99-render-low-memory.cnf

# 7. Copy Portfolio Application Files into Container
WORKDIR /var/www/html
COPY . /var/www/html/

# 8. Install Production wp-config.php & Prepare Permissions
RUN cp /var/www/html/wp-config-render.php /var/www/html/wp-config.php \
    && mkdir -p /var/www/html/wp-content/uploads/elementor/css \
    && mkdir -p /var/www/html/wp-content/upgrade \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html/wp-content \
    && sed -i 's/\r$//' /var/www/html/docker-entrypoint.sh \
    && chmod +x /var/www/html/docker-entrypoint.sh

# Render binds to PORT (defaults to 10000 or 80)
EXPOSE 10000

ENTRYPOINT ["/var/www/html/docker-entrypoint.sh"]
