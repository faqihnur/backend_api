<?php

/**
 * Test script untuk simulasi Flutter request ke backend API
 * 
 * Scenario:
 * 1. Login ke backend untuk mendapatkan token
 * 2. Gunakan token untuk create course dengan field 'title'
 * 3. Ambil list semua courses
 */

$baseUrl = "http://127.0.0.1:8000/api";

// 1. Login
echo "=== 1. LOGIN ===\n";
$loginData = [
    'email' => 'admin@test.com',
    'password' => 'password123'
];

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, "$baseUrl/login");
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($loginData));
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Accept: application/json'
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
echo "HTTP Status: $httpCode\n";
echo "Response: " . $response . "\n\n";

$loginResponse = json_decode($response, true);
$token = $loginResponse['token'] ?? null;

if (!$token) {
    echo "Login failed! Cannot get token.\n";
    curl_close($ch);
    exit(1);
}

echo "Token: $token\n\n";

// 2. Create Course
echo "=== 2. CREATE COURSE ===\n";
$courseData = [
    'title' => 'Flutter & Laravel Integration',
    'description' => 'Belajar integrasi Flutter dengan Laravel Backend',
    'price' => 150000
];

curl_setopt($ch, CURLOPT_URL, "$baseUrl/courses");
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($courseData));
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Accept: application/json',
    'Authorization: Bearer ' . $token
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
echo "HTTP Status: $httpCode\n";
echo "Response: " . $response . "\n\n";

// 3. Get All Courses
echo "=== 3. GET ALL COURSES ===\n";
curl_setopt($ch, CURLOPT_URL, "$baseUrl/courses");
curl_setopt($ch, CURLOPT_POST, false);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'Accept: application/json'
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
echo "HTTP Status: $httpCode\n";
echo "Response: " . json_encode(json_decode($response, true), JSON_PRETTY_PRINT) . "\n\n";

curl_close($ch);

echo "=== TEST SELESAI ===\n";
