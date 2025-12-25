<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

// Check user admin@test.com
echo "=== CEK USER admin@test.com ===\n";
$user = \App\Models\User::where('email', 'admin@test.com')->first();

if ($user) {
    echo "✅ User FOUND:\n";
    echo "   ID: {$user->id}\n";
    echo "   Name: {$user->name}\n";
    echo "   Email: {$user->email}\n";
    echo "   Password hash exists: " . (!empty($user->password) ? "YES" : "NO") . "\n";
    
    // Test password verification
    echo "\n=== TEST PASSWORD VERIFICATION ===\n";
    $testPassword = 'password123';
    $passwordMatch = \Illuminate\Support\Facades\Hash::check($testPassword, $user->password);
    echo "Password 'password123' matches: " . ($passwordMatch ? "✅ YES" : "❌ NO") . "\n";
    
    if ($passwordMatch) {
        // Generate token
        echo "\n=== GENERATE TOKEN ===\n";
        $token = $user->createToken('auth_token')->plainTextToken;
        
        // Simulate login response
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
        
        echo "Response JSON:\n";
        echo json_encode($response, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . "\n";
    }
} else {
    echo "❌ User NOT FOUND!\n";
    echo "Available users:\n";
    $users = \App\Models\User::all();
    if ($users->count() > 0) {
        foreach ($users as $u) {
            echo "   - {$u->email}\n";
        }
    } else {
        echo "   No users found in database!\n";
    }
}
