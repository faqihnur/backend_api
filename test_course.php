<?php

// Get token
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, "http://127.0.0.1:8000/api/login");
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
    'email' => 'test@example.com',
    'password' => 'password'
]));
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json'
]);

$response = curl_exec($ch);
$loginData = json_decode($response, true);

echo "Login Response: " . json_encode($loginData, JSON_PRETTY_PRINT) . "\n\n";

if (isset($loginData['token'])) {
    $token = $loginData['token'];
    
    // Create course
    curl_setopt($ch, CURLOPT_URL, "http://127.0.0.1:8000/api/courses");
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
        'title' => 'Laravel Basics',
        'description' => 'Learn Laravel',
        'price' => 99000
    ]));
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Content-Type: application/json',
        'Authorization: Bearer ' . $token
    ]);
    
    $response = curl_exec($ch);
    echo "Create Course Response: " . $response . "\n";
}

curl_close($ch);
