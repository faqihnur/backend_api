# FIX: Token Not Found Error di Flutter

## Masalah
```
Create course - Token check: NOT FOUND
Create course error: No token found. Please login.
```

## Penyebab
Response dari endpoint `/api/login` mengembalikan token di dalam nested object:

### Struktur Response Login Backend:
```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "id": 1,
    "name": "Admin Test",
    "email": "admin@test.com",
    "token": "1|5BIc8uwauZ2dsMcVn838pYJj2KlC3cTeq79kAbEH0c0897c4"
  }
}
```

## Solusi

### ❌ SALAH (Cara Lama):
```dart
token = data['token'];  // ❌ Token tidak ada di root level!
```

### ✅ BENAR (Cara Baru):
```dart
token = data['data']['token'];  // ✅ Token berada di dalam 'data' object!
```

## File yang Sudah Diperbaiki
- **File**: `example_flutter_code.dart`
- **Fungsi**: `login()` method di class `ApiService`
- **Perubahan**: Baris yang parsing token sudah diubah dari `data['token']` menjadi `data['data']['token']`

## Testing di Flutter

Sekarang test login di Flutter dengan benar:

```dart
// Step 1: Login
final loginResult = await apiService.login(
  email: 'admin@test.com',
  password: 'password123',
);

// Token seharusnya sudah tersimpan di apiService.token
print('Token: ${apiService.token}');  // Output: Token: 1|5BIc8uwauZ2dsMcVn838pYJj2KlC3cTeq79kAbEH0c0897c4

// Step 2: Sekarang bisa create course
final courseResult = await apiService.createCourse(
  title: 'My Course',
  description: 'Description',
  price: 100000,
);
// ✅ Seharusnya berhasil sekarang
```

## Cara Cepat Verify

Jika masih error, tambahkan print statement untuk debug:

```dart
Future<Map<String, dynamic>> login({
  required String email,
  required String password,
}) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('Login Response: $data');  // ✅ Debug print
      token = data['data']['token'];
      print('Token saved: $token');  // ✅ Debug print
      return data;
    } else {
      throw 'Login failed: ${response.body}';
    }
  } catch (e) {
    print('Login error: $e');  // ✅ Debug print
    rethrow;
  }
}
```

## Checklist Sebelum Test Lagi

✅ 1. Sudah update `example_flutter_code.dart` dari repo
✅ 2. Server Laravel masih running (php artisan serve)
✅ 3. User 'admin@test.com' dengan password 'password123' sudah ada
✅ 4. IP address di baseUrl sudah benar
✅ 5. Token parsing menggunakan `data['data']['token']` bukan `data['token']`

## Struktur Response Lengkap

Untuk referensi, berikut adalah struktur lengkap dari semua endpoint:

### Register Response (201)
```json
{
  "success": true,
  "message": "Register berhasil",
  "data": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  }
}
```

### Login Response (200)
```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "token": "TOKEN_STRING_HERE"
  }
}
```

### Create Course Response (201)
```json
{
  "success": true,
  "message": "Course created successfully",
  "data": {
    "id": 1,
    "title": "Flutter & Laravel Integration",
    "description": "Belajar integrasi...",
    "price": 150000,
    "user_id": 1,
    "created_at": "2025-12-24T...",
    "updated_at": "2025-12-24T..."
  }
}
```

### Get Courses Response (200)
```json
[
  {
    "id": 1,
    "title": "Course 1",
    "description": "...",
    "price": 100000,
    "user_id": 1,
    "created_at": "...",
    "updated_at": "..."
  },
  ...
]
```

## Done!
Token seharusnya sudah bisa di-parse dengan benar sekarang. Test lagi! ✅
