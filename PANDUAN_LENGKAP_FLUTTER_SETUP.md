# 📱 PANDUAN LENGKAP: SETUP FLUTTER + LARAVEL BACKEND

## ⚠️ SEBELUM MULAI
- ✅ Pastikan Flutter sudah install
- ✅ Pastikan Laravel server sudah running
- ✅ IP address komputer sudah diketahui

---

## 🚀 STEP 1: SIAPKAN LARAVEL BACKEND

### 1a. Buka Terminal Backend
```bash
cd "d:\KULIAH\MOBILE WEB SERVICE PRAKTIKUM\Kelompok_4_Project_UTS\backend_api"
```

### 1b. Jalankan Migration (jika belum)
```bash
php artisan migrate:fresh
```

### 1c. Jalankan Server Laravel
```bash
php artisan serve
```

✅ **Output yang benar:**
```
   INFO  Server running on [http://127.0.0.1:8000].

  Press Ctrl+C to stop the server
```

### 1d. Cek User Sudah Ada
Buka terminal baru dan jalankan:
```bash
php debug_login.php
```

✅ **Harus keluar:**
```
=== CEK USER admin@test.com ===
✅ User FOUND:
   ID: 1
   Name: Admin Test
   Email: admin@test.com
```

**⚠️ Jika user tidak ada, jalankan:**
```bash
php artisan tinker
```

Kemudian di dalam tinker:
```php
> $user = App\Models\User::create(['name' => 'Admin Test', 'email' => 'admin@test.com', 'password' => bcrypt('password123')]);
> $user->createToken('test')->plainTextToken;
> exit
```

---

## 📱 STEP 2: SETUP FLUTTER PROJECT

### 2a. Navigasi ke Flutter Project
```bash
cd "D:\PATH\TO\YOUR\FLUTTER\PROJECT"
# Contoh: cd "D:\Projects\my_flutter_app"
```

### 2b. Edit `pubspec.yaml`

**BUKA FILE**: `pubspec.yaml` di root Flutter project

**CARI BAGIAN:**
```yaml
dependencies:
  flutter:
    sdk: flutter
```

**TAMBAHKAN SETELAH FLUTTER:**
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0              # ← TAMBAHKAN BARIS INI
```

**SIMPAN FILE** (Ctrl+S)

### 2c. Download Dependency
```bash
flutter pub get
```

✅ **Output yang benar:**
```
Running "flutter pub get" in my_flutter_app...
Running "pub get"...
```

---

## 📂 STEP 3: BUAT FILE STRUKTUR

### 3a. Buat Folder `services`

**Di VS Code:**
1. Buka Explorer (View → Explorer)
2. Klik kanan pada folder `lib/`
3. Pilih "New Folder"
4. Ketik nama: `services`
5. Tekan Enter

**Hasil akhir:**
```
lib/
├── main.dart
├── services/          ← FOLDER BARU
│   └── (akan diisi di langkah 3b)
```

### 3b. Buat File `api_service.dart`

**Di VS Code:**
1. Klik kanan pada folder `lib/services/`
2. Pilih "New File"
3. Ketik nama: `api_service.dart`
4. Tekan Enter

**Copy SEMUA kode ini ke file `api_service.dart`:**

```dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ============================================================================
// MODEL UNTUK RESPONSE PARSING
// ============================================================================

class AuthResponse {
  final bool success;
  final String message;
  final AuthData? data;

  AuthResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    print('✅ AuthResponse.fromJson called with: $json');
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? AuthData.fromJson(json['data']) : null,
    );
  }
}

class AuthData {
  final int id;
  final String name;
  final String email;
  final String token;

  AuthData({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
  });

  factory AuthData.fromJson(Map<String, dynamic> json) {
    print('✅ AuthData.fromJson - token: ${json['token']}');
    return AuthData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      token: json['token'] ?? '',
    );
  }
}

class CourseResponse {
  final bool success;
  final String message;
  final Map<String, dynamic> data;

  CourseResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CourseResponse.fromJson(Map<String, dynamic> json) {
    return CourseResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] ?? {},
    );
  }
}

// ============================================================================
// API SERVICE
// ============================================================================

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  // ⚠️ GANTI 127.0.0.1 dengan IP address komputer Anda!
  // Contoh: static const String baseUrl = 'http://192.168.1.100:8000/api';
  
  String? _token;

  String? get token => _token;

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  // 1. LOGIN
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      print('📝 Attempting login with email: $email');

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

      print('📊 Login response status: ${response.statusCode}');
      print('📊 Login response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final authResponse = AuthResponse.fromJson(jsonResponse);

        if (authResponse.data != null && authResponse.data!.token.isNotEmpty) {
          _token = authResponse.data!.token;
          print('✅ Token saved successfully: $_token');
        } else {
          print('❌ Token not found in response data');
        }

        return authResponse;
      } else if (response.statusCode == 401) {
        return AuthResponse(
          success: false,
          message: 'Email atau password salah',
        );
      } else {
        return AuthResponse(
          success: false,
          message: 'Login failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Login exception: $e');
      return AuthResponse(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  // 2. CREATE COURSE
  Future<CourseResponse> createCourse({
    required String title,
    String? description,
    int? price,
  }) async {
    try {
      if (_token == null || _token!.isEmpty) {
        print('❌ Token not found. Please login first.');
        return CourseResponse(
          success: false,
          message: 'No token found. Please login.',
          data: {},
        );
      }

      print('📝 Creating course with title: $title');
      print('🔐 Using token: $_token');

      final response = await http.post(
        Uri.parse('$baseUrl/courses'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: jsonEncode({
          'title': title,
          'description': description,
          'price': price,
        }),
      );

      print('📊 Create course response status: ${response.statusCode}');
      print('📊 Create course response body: ${response.body}');

      if (response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);
        return CourseResponse.fromJson(jsonResponse);
      } else if (response.statusCode == 422) {
        final jsonResponse = jsonDecode(response.body);
        return CourseResponse(
          success: false,
          message: 'Validation error: ${jsonResponse['errors']}',
          data: {},
        );
      } else {
        return CourseResponse(
          success: false,
          message: 'Create course failed: ${response.statusCode}',
          data: {},
        );
      }
    } catch (e) {
      print('❌ Create course exception: $e');
      return CourseResponse(
        success: false,
        message: 'Error: $e',
        data: {},
      );
    }
  }

  // 3. GET ALL COURSES
  Future<List<dynamic>> getCourses() async {
    try {
      print('📝 Fetching all courses');

      final response = await http.get(
        Uri.parse('$baseUrl/courses'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📊 Get courses response status: ${response.statusCode}');
      print('📊 Get courses response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> courses = jsonDecode(response.body);
        return courses;
      } else {
        throw Exception('Failed to load courses: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Get courses exception: $e');
      rethrow;
    }
  }

  // 4. LOGOUT
  Future<void> logout() async {
    try {
      if (_token == null || _token!.isEmpty) {
        throw Exception('No token found');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        _token = null;
        print('✅ Logged out successfully');
      } else {
        throw Exception('Logout failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Logout exception: $e');
      rethrow;
    }
  }
}
```

**SIMPAN FILE** (Ctrl+S)

### 3c. Edit `main.dart`

**BUKA FILE**: `lib/main.dart`

**HAPUS SEMUA ISI** dan ganti dengan kode ini:

```dart
import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final apiService = ApiService();
  bool isLoading = false;
  List<dynamic> courses = [];
  String message = 'Ready to test';

  void testFlow() async {
    setState(() => isLoading = true);

    try {
      // Step 1: Login
      setState(() => message = '1️⃣ Attempting login...');
      final loginResult = await apiService.login(
        email: 'admin@test.com',
        password: 'password123',
      );

      if (!loginResult.success) {
        setState(() => message = '❌ Login failed: ${loginResult.message}');
        return;
      }

      setState(() => message = '✅ Login successful! Token saved.');

      // Step 2: Create Course
      setState(() => message = '2️⃣ Creating course...');
      final courseResult = await apiService.createCourse(
        title: 'Flutter & Laravel Integration',
        description: 'Belajar integrasi Flutter dengan Laravel Backend',
        price: 150000,
      );

      if (!courseResult.success) {
        setState(
          () => message = '❌ Create course failed: ${courseResult.message}',
        );
        return;
      }

      setState(() => message = '✅ Course created successfully!');

      // Step 3: Get All Courses
      setState(() => message = '3️⃣ Fetching all courses...');
      final coursesList = await apiService.getCourses();

      setState(() {
        message = '✅ Courses loaded: ${coursesList.length} courses found';
        courses = coursesList;
      });
    } catch (e) {
      setState(() => message = '❌ Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Backend API Test',
      home: Scaffold(
        appBar: AppBar(title: const Text('Backend API Test')),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status message
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        border: Border.all(color: Colors.blue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        message,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Test button
                    ElevatedButton(
                      onPressed: testFlow,
                      child: const Text('Test Full Flow'),
                    ),
                    const SizedBox(height: 24),

                    // Courses list
                    if (courses.isNotEmpty) ...[
                      const Text(
                        'Courses:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...courses.map((course) {
                        return Card(
                          child: ListTile(
                            title: Text(course['title'] ?? 'No title'),
                            subtitle: Text(
                              course['description'] ?? 'No description',
                            ),
                            trailing: Text(
                              'Rp${course['price'] ?? '0'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }),
                    ]
                  ],
                ),
              ),
      ),
    );
  }
}
```

**SIMPAN FILE** (Ctrl+S)

---

## ⚙️ STEP 4: KONFIGURASI IP ADDRESS

### 4a. Cari IP Address Komputer

**Di Windows, buka Command Prompt:**
```bash
ipconfig
```

**Cari bagian:**
```
IPv4 Address . . . . . . . . . . : 192.168.1.100
```

**IP Address Anda adalah: `192.168.1.100`** (sesuaikan dengan hasil Anda)

### 4b. Update IP di `lib/services/api_service.dart`

**BUKA**: `lib/services/api_service.dart`

**CARI BARIS:**
```dart
static const String baseUrl = 'http://127.0.0.1:8000/api';
```

**GANTI DENGAN:**
```dart
static const String baseUrl = 'http://192.168.1.100:8000/api';
// ⚠️ GANTI 192.168.1.100 dengan IP address Anda!
```

**SIMPAN FILE** (Ctrl+S)

---

## ▶️ STEP 5: JALANKAN APLIKASI

### 5a. Terminal 1: Pastikan Laravel Server Running

```bash
cd "d:\KULIAH\MOBILE WEB SERVICE PRAKTIKUM\Kelompok_4_Project_UTS\backend_api"
php artisan serve
```

✅ Harus keluar:
```
   INFO  Server running on [http://127.0.0.1:8000].
  Press Ctrl+C to stop the server
```

### 5b. Terminal 2: Jalankan Flutter

**Di folder project Flutter:**
```bash
flutter run
```

✅ **Output yang benar:**
```
Launching lib/main.dart on emulator/device
```

---

## 🧪 STEP 6: TEST APLIKASI

### 6a. Di Emulator/Device Flutter:

1. **Lihat layar aplikasi**
2. **Tombol: "Test Full Flow"** akan muncul
3. **TEKAN TOMBOL ITU**

### 6b. Lihat Output di Console

**Di Terminal 2 (Flutter), akan keluar print statements:**
```
📝 Attempting login with email: admin@test.com
📊 Login response status: 200
📊 Login response body: {...}
✅ AuthResponse.fromJson called with: {...}
✅ AuthData.fromJson - token: 1|7EkwSfJqbmn519pYJhnhsygd2hVXqvS02...
✅ Token saved successfully: 1|7EkwSfJqbmn519pYJhnhsygd2hVXqvS02...

📝 Creating course with title: Flutter & Laravel Integration
🔐 Using token: 1|7EkwSfJqbmn519pYJhnhsygd2hVXqvS02...
📊 Create course response status: 201
📊 Create course response body: {...}
✅ Course created successfully!
```

### 6c. Di Layar Aplikasi:

**Akan menampilkan:**
```
1️⃣ Attempting login...
✅ Login successful! Token saved.
2️⃣ Creating course...
✅ Course created successfully!
3️⃣ Fetching all courses...
✅ Courses loaded: 1 courses found

[Courses ditampilkan di bawah]
- Title: Flutter & Laravel Integration
  Description: Belajar integrasi Flutter dengan Laravel Backend
  Price: Rp150000
```

---

## ❌ TROUBLESHOOTING

### Error: "Connection refused"
- ✅ Pastikan Laravel server masih running di terminal pertama
- ✅ Pastikan IP address sudah benar di `api_service.dart`

### Error: "Email atau password salah"
- ✅ Pastikan user `admin@test.com` ada di database
- ✅ Jalankan `php debug_login.php` untuk cek

### Error: "No token found"
- ✅ Pastikan login berhasil terlebih dahulu
- ✅ Cek print output di console

### Error: "Failed to load courses"
- ✅ Pastikan token sudah tersimpan setelah login
- ✅ Lihat error di console Laravel server

---

## ✅ CHECKLIST FINAL

- ✅ Laravel server running (`php artisan serve`)
- ✅ User `admin@test.com` ada di database
- ✅ `pubspec.yaml` sudah ditambah dependency `http`
- ✅ Folder `lib/services/` sudah dibuat
- ✅ File `lib/services/api_service.dart` sudah dibuat dengan kode yang benar
- ✅ File `lib/main.dart` sudah diganti dengan kode yang benar
- ✅ IP address di `api_service.dart` sudah diupdate
- ✅ Flutter run berjalan tanpa error
- ✅ Tombol "Test Full Flow" bisa diklik
- ✅ Course berhasil dibuat

---

## 🎉 SELESAI!

Jika semua berjalan dengan benar, berarti integrasi Flutter + Laravel Backend sudah **BERHASIL** ✅

Setiap kali ingin test, cukup tekan tombol "Test Full Flow" di aplikasi Flutter!
