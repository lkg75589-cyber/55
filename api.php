<?php
// PHP: small validation endpoint
header('Content-Type: application/json; charset=utf-8');
$name = trim($_POST['name'] ?? '');
if ($name === '') {
    http_response_code(400);
    echo json_encode(['error' => 'Name is required']);
    exit;
}
echo json_encode(['service' => 'php-validation', 'valid' => true, 'name' => $name]);
