<?php

/**
 * Test script untuk verifikasi token dari response login
 */

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

// Test login dengan user yang sudah ada
$user = \App\Models\User::where('email', 'admin@test.com')->first();

if (!$user) {
    echo "User tidak ditemukan!\n";
    exit(1);
}

// Generate token
$token = $user->createToken('auth_token')->plainTextToken;

// Simulasi response login
$response = [
    'success' => true,
    'message' => 'Login berhasil',
    'data' => [
        'id' => $user->id,
        'name' => $user->name,
        'email' => $user->email,
        'token' => $token,
    ]
];

echo "=== LOGIN RESPONSE STRUCTURE ===\n";
echo json_encode($response, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . "\n\n";

echo "=== HOW TO ACCESS TOKEN ===\n";
echo "Token location: \$response['data']['token']\n";
echo "Token value: " . $response['data']['token'] . "\n\n";

echo "=== TEST PARSING ===\n";
$jsonString = json_encode($response);
$parsed = json_decode($jsonString, true);
echo "Parsed token: " . $parsed['data']['token'] . "\n";
