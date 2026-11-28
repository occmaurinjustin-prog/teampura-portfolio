<?php
/**
 * Lightweight Healthcheck & Anti-Sleep Endpoint for Render Free Tier
 * Does not bootstrap heavy WordPress/Elementor plugins on every ping, keeping RAM usage minimal.
 */
http_response_code(200);
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate');
echo json_encode([
    'status'  => 'ok',
    'service' => 'teampura-portfolio',
    'time'    => gmdate('c'),
]);
