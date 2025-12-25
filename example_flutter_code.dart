// // CONTOH FLUTTER CODE - INTEGRASI DENGAN BACKEND YANG SUDAH DIPERBAIKI
// // File ini adalah contoh lengkap untuk integrasi Flutter dengan Laravel Backend

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class ApiService {
//   // ⚠️ GANTI 'YOUR_BACKEND_IP' dengan IP address server Laravel Anda
//   final String baseUrl = 'http://YOUR_BACKEND_IP:8000/api';
//   String? token;

//   // 1. REGISTER USER
//   Future<Map<String, dynamic>> register({
//     required String name,
//     required String email,
//     required String password,
//     required String passwordConfirmation,
//   }) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/register'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'name': name,
//           'email': email,
//           'password': password,
//           'password_confirmation': passwordConfirmation,
//         }),
//       );

//       if (response.statusCode == 201) {
//         return jsonDecode(response.body);
//       } else {
//         throw 'Register failed: ${response.body}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 2. LOGIN - DAPATKAN TOKEN
//   Future<Map<String, dynamic>> login({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       final response = await http.post(
//         Uri.parse('$baseUrl/login'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'email': email,
//           'password': password,
//         }),
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         // ✅ Token berada di dalam 'data.token', bukan di root level
//         token = data['data']['token'];
//         return data;
//       } else {
//         throw 'Login failed: ${response.body}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 3. CREATE COURSE - ✅ GUNAKAN FIELD 'title' BUKAN 'name'
//   Future<Map<String, dynamic>> createCourse({
//     required String title,
//     String? description,
//     int? price,
//   }) async {
//     try {
//       if (token == null) {
//         throw 'Token tidak ditemukan. Silahkan login terlebih dahulu.';
//       }

//       final response = await http.post(
//         Uri.parse('$baseUrl/courses'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//         body: jsonEncode({
//           'title': title,
//           'description': description,
//           'price': price,
//         }),
//       );

//       if (response.statusCode == 201) {
//         return jsonDecode(response.body);
//       } else if (response.statusCode == 422) {
//         final error = jsonDecode(response.body);
//         throw 'Validation error: ${error['errors']}';
//       } else {
//         throw 'Create course failed: ${response.statusCode}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 4. GET ALL COURSES
//   Future<List<dynamic>> getAllCourses() async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/courses'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       } else {
//         throw 'Get courses failed: ${response.statusCode}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 5. GET SINGLE COURSE
//   Future<Map<String, dynamic>> getCourse(int id) async {
//     try {
//       final response = await http.get(
//         Uri.parse('$baseUrl/courses/$id'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       } else {
//         throw 'Get course failed: ${response.statusCode}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 6. UPDATE COURSE - ✅ GUNAKAN FIELD 'title' BUKAN 'name'
//   Future<Map<String, dynamic>> updateCourse({
//     required int id,
//     String? title,
//     String? description,
//     int? price,
//   }) async {
//     try {
//       if (token == null) {
//         throw 'Token tidak ditemukan. Silahkan login terlebih dahulu.';
//       }

//       final body = <String, dynamic>{};
//       if (title != null) body['title'] = title;
//       if (description != null) body['description'] = description;
//       if (price != null) body['price'] = price;

//       final response = await http.put(
//         Uri.parse('$baseUrl/courses/$id'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//         body: jsonEncode(body),
//       );

//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       } else {
//         throw 'Update course failed: ${response.statusCode}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 7. DELETE COURSE
//   Future<void> deleteCourse(int id) async {
//     try {
//       if (token == null) {
//         throw 'Token tidak ditemukan. Silahkan login terlebih dahulu.';
//       }

//       final response = await http.delete(
//         Uri.parse('$baseUrl/courses/$id'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );

//       if (response.statusCode != 200) {
//         throw 'Delete course failed: ${response.statusCode}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }

//   // 8. LOGOUT
//   Future<void> logout() async {
//     try {
//       if (token == null) {
//         throw 'Token tidak ditemukan.';
//       }

//       final response = await http.post(
//         Uri.parse('$baseUrl/logout'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );

//       if (response.statusCode == 200) {
//         token = null;
//       } else {
//         throw 'Logout failed: ${response.statusCode}';
//       }
//     } catch (e) {
//       rethrow;
//     }
//   }
// }

// // ============================================================================
// // EXAMPLE USAGE - CONTOH CARA MENGGUNAKAN
// // ============================================================================

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatefulWidget {
//   const MyApp({Key? key}) : super(key: key);

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   final apiService = ApiService();
//   List<dynamic> courses = [];
//   bool isLoading = false;

//   void testBackendAPI() async {
//     setState(() => isLoading = true);

//     try {
//       // Step 1: Login
//       await apiService.login(
//         email: 'admin@test.com',
//         password: 'password123',
//       );
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Login berhasil')),
//       );

//       // Step 2: Create Course
//       await apiService.createCourse(
//         title: 'Flutter & Laravel Integration',
//         description: 'Belajar integrasi Flutter dengan Laravel Backend',
//         price: 150000,
//       );
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Course created successfully')),
//       );

//       // Step 3: Get All Courses
//       final result = await apiService.getAllCourses();
//       setState(() => courses = result);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e')),
//       );
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Backend API Test',
//       home: Scaffold(
//         appBar: AppBar(title: const Text('Backend API Test')),
//         body: isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : ListView(
//                 padding: const EdgeInsets.all(16),
//                 children: [
//                   ElevatedButton(
//                     onPressed: testBackendAPI,
//                     child: const Text('Test Backend API'),
//                   ),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'Courses:',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   ...courses.map((course) {
//                     return Card(
//                       child: ListTile(
//                         title: Text(course['title'] ?? 'No title'),
//                         subtitle: Text(course['description'] ?? 'No description'),
//                         trailing: Text('Rp${course['price']}'),
//                       ),
//                     );
//                   }),
//                 ],
//               ),
//       ),
//     );
//   }
// }

// /*
// CHECKLIST SEBELUM TEST:
// ✅ 1. Ganti 'YOUR_BACKEND_IP' dengan IP address server Laravel Anda
// ✅ 2. Pastikan server Laravel sudah running (php artisan serve)
// ✅ 3. User 'admin@test.com' dengan password 'password123' sudah dibuat
// ✅ 4. GUNAKAN FIELD 'title' BUKAN 'name' untuk course
// ✅ 5. Semua request JSON harus include header 'Content-Type: application/json'
// ✅ 6. Request yang butuh auth harus include 'Authorization: Bearer TOKEN'
// ✅ 7. Pastikan pubspec.yaml memiliki dependency 'http: ^1.1.0' atau lebih baru

// PESAN PENTING:
// - Jangan gunakan field 'name' untuk course, gunakan 'title'
// - Token dari login harus disimpan dan digunakan untuk request berikutnya
// - Semua request harus format JSON dengan header yang tepat
// */
