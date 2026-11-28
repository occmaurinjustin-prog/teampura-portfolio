#!/usr/bin/env bash
set -e

echo "=================================================================="
echo "🚀 Starting Teampura Portfolio (WordPress + Elementor) on Render"
echo "=================================================================="

# 1. Configure Apache to listen on Render's dynamic $PORT (default 10000)
LISTEN_PORT="${PORT:-10000}"
echo "🔧 Configuring Apache to listen on port ${LISTEN_PORT}..."
sed -i "s/Listen 80/Listen ${LISTEN_PORT}/g" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${LISTEN_PORT}>/g" /etc/apache2/sites-available/000-default.conf
echo "ServerName localhost" > /etc/apache2/conf-available/servername.conf
a2enconf servername >/dev/null 2>&1 || true

# 2. Check if using Embedded MariaDB (default) or External Cloud MySQL
DB_HOST_VAL="${DB_HOST:-127.0.0.1}"
DB_NAME_VAL="${DB_NAME:-PROFESSIONAL-PORTFOLIO}"
DB_USER_VAL="${DB_USER:-root}"
DB_PASS_VAL="${DB_PASSWORD:-}"

if [ "$DB_HOST_VAL" = "127.0.0.1" ] || [ "$DB_HOST_VAL" = "localhost" ]; then
    echo "🗄️ Starting Embedded Low-Memory MariaDB Server..."
    mkdir -p /run/mysqld
    chown -R mysql:mysql /run/mysqld /var/lib/mysql

    mysqld_safe --nowatch --skip-syslog &

    # Wait for MariaDB to accept connections
    echo "⏳ Waiting for MariaDB to become ready..."
    for i in {1..30}; do
        if mysqladmin ping -h 127.0.0.1 --silent; then
            echo "✅ MariaDB is online!"
            break
        fi
        sleep 1
    done

    # Configure root user & create portfolio database
    mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME_VAL}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_520_ci;
ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('${DB_PASS_VAL}');
CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED BY '${DB_PASS_VAL}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON *.* TO 'root'@'localhost' WITH GRANT OPTION;
FLUSH PRIVILEGES;
EOF

    # Import portfolio database snapshot if tables are not yet loaded
    TABLE_COUNT=$(mysql -h 127.0.0.1 -u "${DB_USER_VAL}" ${DB_PASS_VAL:+-p"$DB_PASS_VAL"} -D "${DB_NAME_VAL}" -N -B -e "SHOW TABLES LIKE 'wp_options';" 2>/dev/null | wc -l)
    if [ "$TABLE_COUNT" -eq 0 ] && [ -f "/var/www/html/database/professional-portfolio.sql" ]; then
        echo "📥 Importing database/professional-portfolio.sql into MariaDB..."
        mysql -h 127.0.0.1 -u "${DB_USER_VAL}" ${DB_PASS_VAL:+-p"$DB_PASS_VAL"} "${DB_NAME_VAL}" < /var/www/html/database/professional-portfolio.sql
        echo "✅ Database snapshot imported successfully!"
    fi
else
    echo "🌐 Using External MySQL Database at ${DB_HOST_VAL}..."
fi

# 3. Clear Stale Elementor HTML Element Cache from Hostinger Snapshot
echo "🧹 Clearing stale Elementor element cache (_elementor_element_cache)..."
mysql -h "${DB_HOST_VAL}" -u "${DB_USER_VAL}" ${DB_PASS_VAL:+-p"$DB_PASS_VAL"} "${DB_NAME_VAL}" -e "DELETE FROM wp_postmeta WHERE meta_key = '_elementor_element_cache';" || true

# 4. Determine Target Public URL for WordPress & Elementor Serialized/JSON Data Replacement
TARGET_URL="${PUBLIC_SITE_URL:-${RENDER_EXTERNAL_URL:-}}"
if [ -n "$TARGET_URL" ]; then
    # Strip trailing slash
    TARGET_URL="${TARGET_URL%/}"
    # JSON-escaped version (e.g. https:\/\/teampura-portfolio.onrender.com) for Elementor _elementor_data JSON
    TARGET_URL_ESCAPED="${TARGET_URL//\//\\/}"
    echo "🔄 Replacing hardcoded Hostinger URLs with: ${TARGET_URL}"

    # Replace normal URLs across all tables
    wp search-replace 'https://dts-logistics.tech/portfolio' "${TARGET_URL}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true
    wp search-replace 'http://dts-logistics.tech/portfolio' "${TARGET_URL}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true
    wp search-replace 'http://professional-portfolio.test' "${TARGET_URL}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true
    wp search-replace 'http://localhost/PROFESSIONAL-PORTFOLIO' "${TARGET_URL}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true

    # Replace JSON-escaped Elementor URLs (https:\/\/dts-logistics.tech\/portfolio)
    wp search-replace 'https:\/\/dts-logistics.tech\/portfolio' "${TARGET_URL_ESCAPED}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true
    wp search-replace 'http:\/\/dts-logistics.tech\/portfolio' "${TARGET_URL_ESCAPED}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true
    wp search-replace 'http:\/\/professional-portfolio.test' "${TARGET_URL_ESCAPED}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true
    wp search-replace 'http:\/\/localhost\/PROFESSIONAL-PORTFOLIO' "${TARGET_URL_ESCAPED}" --all-tables --precise --report-changed-only --allow-root --path=/var/www/html || true

    # Run native Elementor replace_urls command
    wp elementor replace_urls 'https://dts-logistics.tech/portfolio' "${TARGET_URL}" --allow-root --path=/var/www/html 2>/dev/null || true

    wp option update home "${TARGET_URL}" --allow-root --path=/var/www/html || true
    wp option update siteurl "${TARGET_URL}" --allow-root --path=/var/www/html || true
fi

# 5. Flush Elementor CSS & WordPress Rewrite Rules so styles and permalinks work immediately
echo "🎨 Regenerating Elementor CSS & flushing permalinks..."
wp option update permalink_structure '/%postname%/' --allow-root --path=/var/www/html 2>/dev/null || true
wp elementor flush_css --allow-root --path=/var/www/html 2>/dev/null || true
wp rewrite flush --hard --allow-root --path=/var/www/html 2>/dev/null || true

# Ensure www-data owns generated cache files
chown -R www-data:www-data /var/www/html/wp-content/uploads

echo "✅ Teampura Portfolio is ready! Launching Apache Web Server on port ${LISTEN_PORT}..."
exec apache2-foreground
