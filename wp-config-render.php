<?php
/**
 * Production & Local Hybrid Configuration for Teampura Portfolio (WordPress + Elementor)
 * Supports:
 * - Render Free Tier Docker Container (Embedded MariaDB or External Cloud MySQL)
 * - Local Laragon / XAMPP Development
 * - Automatic Reverse Proxy HTTPS / SSL Detection (prevents ERR_TOO_MANY_REDIRECTS on Render)
 */

// 1. Reverse Proxy HTTPS Detection (Critical for Render / Cloudflare Load Balancers)
if (
    (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && strpos(strtolower($_SERVER['HTTP_X_FORWARDED_PROTO']), 'https') !== false) ||
    (isset($_SERVER['HTTP_X_FORWARDED_SSL']) && strtolower($_SERVER['HTTP_X_FORWARDED_SSL']) === 'on')
) {
    $_SERVER['HTTPS'] = 'on';
    $_SERVER['SERVER_PORT'] = 443;
}

if (isset($_SERVER['HTTP_X_FORWARDED_HOST']) && !empty($_SERVER['HTTP_X_FORWARDED_HOST'])) {
    $forwarded_hosts = explode(',', $_SERVER['HTTP_X_FORWARDED_HOST']);
    $_SERVER['HTTP_HOST'] = trim($forwarded_hosts[0]);
}

// 2. Database Settings (Reads from Environment Variables with Local/Embedded Fallback)
$env_db_name = getenv('DB_NAME');
$env_db_user = getenv('DB_USER');
$env_db_pass = getenv('DB_PASSWORD');
$env_db_host = getenv('DB_HOST');

define( 'DB_NAME',     $env_db_name !== false && $env_db_name !== '' ? $env_db_name : 'PROFESSIONAL-PORTFOLIO' );
define( 'DB_USER',     $env_db_user !== false && $env_db_user !== '' ? $env_db_user : 'root' );
define( 'DB_PASSWORD', $env_db_pass !== false ? $env_db_pass : '' );
define( 'DB_HOST',     $env_db_host !== false && $env_db_host !== '' ? $env_db_host : '127.0.0.1' );
define( 'DB_CHARSET',  'utf8mb4' );
define( 'DB_COLLATE',  '' );

// 3. Dynamic Site URL & Home URL Detection
if ( ! defined( 'WP_CLI' ) && isset( $_SERVER['HTTP_HOST'] ) ) {
    $scheme = ( ! empty( $_SERVER['HTTPS'] ) && $_SERVER['HTTPS'] !== 'off' ) ? 'https' : 'http';
    $dynamic_url = $scheme . '://' . $_SERVER['HTTP_HOST'];

    // Support subdirectory installations when running under /portfolio locally or behind a path proxy
    if ( ! empty( $_SERVER['SCRIPT_NAME'] ) ) {
        $script_dir = str_replace( '\\', '/', dirname( $_SERVER['SCRIPT_NAME'] ) );
        $script_dir = preg_replace( '#/wp-(admin|includes|content).*$#', '', $script_dir );
        if ( $script_dir !== '/' && $script_dir !== '.' ) {
            $dynamic_url .= rtrim( $script_dir, '/' );
        }
    }

    define( 'WP_SITEURL', $dynamic_url );
    define( 'WP_HOME',    $dynamic_url );
} elseif ( getenv( 'RENDER_EXTERNAL_URL' ) ) {
    define( 'WP_SITEURL', rtrim( getenv( 'RENDER_EXTERNAL_URL' ), '/' ) );
    define( 'WP_HOME',    rtrim( getenv( 'RENDER_EXTERNAL_URL' ), '/' ) );
}

// 4. Performance & Memory Tuning for Elementor on Render Free Tier (512MB RAM)
define( 'WP_MEMORY_LIMIT', '128M' );
define( 'WP_MAX_MEMORY_LIMIT', '256M' );
define( 'FS_METHOD', 'direct' );
define( 'AUTOMATIC_UPDATER_DISABLED', true );
define( 'WP_AUTO_UPDATE_CORE', false );

/**#@+
 * Authentication unique keys and salts.
 */
define( 'AUTH_KEY',         getenv('AUTH_KEY')         ?: 'nJ6JEzojhVPwHUv54jSFBVh5qUZNXt6cvpXRSWZWAXKvsM7dvNzRuO6yrJ9DYfAz' );
define( 'SECURE_AUTH_KEY',  getenv('SECURE_AUTH_KEY')  ?: 'qpVyna7FiBcz104trPmRzxJEYCC5X6glqDNZQip70lW3dSfbtVuKDo2gE1wqpUxW' );
define( 'LOGGED_IN_KEY',    getenv('LOGGED_IN_KEY')    ?: 'sHv4VoY5yCCXUbThXVAQHjK11Pvf12pAHQU5LEtiCXXJeItbu11XH1eiL3t0dIIz' );
define( 'NONCE_KEY',        getenv('NONCE_KEY')        ?: 'BjrQ6ddj2gBJS5GzhE2jpA9MIAvJRKdIEZQdgLjX6Y3HTCcFgu85o6cKSMU2KpsI' );
define( 'AUTH_SALT',        getenv('AUTH_SALT')        ?: 'agKNa0p3UrgjwPYXTGmqIaZ5VuEh8C5taZVAy9P5G6zmkXmyebpz9t092ZdsbEA9' );
define( 'SECURE_AUTH_SALT', getenv('SECURE_AUTH_SALT') ?: 'TOQQvCP5lTjOmFXujJKy5aYfDIHc9ZTExSw2b09Ucy3CvCRcSXbef5vXxvNy5mgA' );
define( 'LOGGED_IN_SALT',   getenv('LOGGED_IN_SALT')   ?: 'jTRgfgFdirQWgxQpH7al7iDJQHJT5yIjcohPeIHFINOJVptL669CapFAQ0NyNzun' );
define( 'NONCE_SALT',       getenv('NONCE_SALT')       ?: 'ap7mrqpi5xa29fblbPTs7FtvfzQHqdh1SPfRoFjAtZn7MzBovNMMsgTQTVkFkzOF' );
/**#@-*/

$table_prefix = 'wp_';

define( 'WP_DEBUG', false );

/* That's all, stop editing! Happy publishing. */

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
