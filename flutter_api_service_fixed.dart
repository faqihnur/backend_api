// // FLUTTER CODE - API SERVICE FIX
// // Version: Final dengan error handling yang complete

// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// // ============================================================================
// // MODEL UNTUK RESPONSE PARSING
// // ============================================================================

// class AuthResponse {
//   final bool success;
//   final String message;
//   final AuthData? data;

//   AuthResponse({
//     required this.success,
//     required this.message,
//     this.data,
//   });

//   factory AuthResponse.fromJson(Map<String, dynamic> json) {
//     print('✅ AuthResponse.fromJson called with: $json');
//     return AuthResponse(
//       success: json['success'] ?? false,
//       message: json['message'] ?? '',
//       data: json['data'] != null ? AuthData.fromJson(json['data']) : null,
//     );
//   }
// }

// class AuthData {
//   final int id;
//   final String name;
//   final String email;
//   final String token;

//   AuthData({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.token,
//   });

//   factory AuthData.fromJson(Map<String, dynamic> json) {
//     print('✅ AuthData.fromJson - token: ${json['token']}');
//     return AuthData(
//       id: json['id'] ?? 0,
//       name: json['name'] ?? '',
//       email: json['email'] ?? '',
//       token: json['token'] ?? '',
//     );
//   }
// }

// class CourseResponse {
//   final bool success;
//   final String message;
//   final Map<String, dynamic> data;

//   CourseResponse({
//     required this.success,
//     required this.message,
//     required this.data,
//   });

//   factory CourseResponse.fromJson(Map<String, dynamic> json) {
//     return CourseResponse(
//       success: json['success'] ?? false,
//       message: json['message'] ?? '',
//       data: json['data'] ?? {},
//     );
//   }
// }

// // ============================================================================
// // API SERVICE
// // ============================================================================

// class ApiService {
//   static const String baseUrl = 'http://127.0.0.1:8000/api';
//   String? _token;

//   String? get token => _token;

//   bool get isLoggedIn => _token != null && _token!.isNotEmpty;

//   // 1. LOGIN
//   Future<AuthResponse> login({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       print('📝 Attempting login with email: $email');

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

//       print('📊 Login response status: ${response.statusCode}');
//       print('📊 Login response body: ${response.body}');

//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//         final authResponse = AuthResponse.fromJson(jsonResponse);

//         // ✅ PERBAIKAN: Ambil token dari data.token
//         if (authResponse.data != null && authResponse.data!.token.isNotEmpty) {
//           _token = authResponse.data!.token;
//           print('✅ Token saved successfully: $_token');
//         } else {
//           print('❌ Token not found in response data');
//         }

//         return authResponse;
//       } else if (response.statusCode == 401) {
//         return AuthResponse(
//           success: false,
//           message: 'Email atau password salah',
//         );
//       } else {
//         return AuthResponse(
//           success: false,
//           message: 'Login failed: ${response.statusCode}',
//         );
//       }
//     } catch (e) {
//       print('❌ Login exception: $e');
//       return AuthResponse(
//         success: false,
//         message: 'Error: $e',
//       );
//     }
//   }

//   // 2. CREATE COURSE
//   Future<CourseResponse> createCourse({
//     required String title,
//     String? description,
//     int? price,
//   }) async {
//     try {
//       // ✅ CEK TOKEN
//       if (_token == null || _token!.isEmpty) {
//         print('❌ Token not found. Please login first.');
//         return CourseResponse(
//           success: false,
//           message: 'No token found. Please login.',
//           data: {},
//         );
//       }

//       print('📝 Creating course with title: $title');
//       print('🔐 Using token: $_token');

//       final response = await http.post(
//         Uri.parse('$baseUrl/courses'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $_token',
//         },
//         body: jsonEncode({
//           'title': title,
//           'description': description,
//           'price': price,
//         }),
//       );

//       print('📊 Create course response status: ${response.statusCode}');
//       print('📊 Create course response body: ${response.body}');

//       if (response.statusCode == 201) {
//         final jsonResponse = jsonDecode(response.body);
//         return CourseResponse.fromJson(jsonResponse);
//       } else if (response.statusCode == 422) {
//         final jsonResponse = jsonDecode(response.body);
//         return CourseResponse(
//           success: false,
//           message: 'Validation error: ${jsonResponse['errors']}',
//           data: {},
//         );
//       } else {
//         return CourseResponse(
//           success: false,
//           message: 'Create course failed: ${response.statusCode}',
//           data: {},
//         );
//       }
//     } catch (e) {
//       print('❌ Create course exception: $e');
//       return CourseResponse(
//         success: false,
//         message: 'Error: $e',
//         data: {},
//       );
//     }
//   }

//   // 3. GET ALL COURSES
//   Future<List<dynamic>> getCourses() async {
//     try {
//       print('📝 Fetching all courses');

//       final response = await http.get(
//         Uri.parse('$baseUrl/courses'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//       );

//       print('📊 Get courses response status: ${response.statusCode}');
//       print('📊 Get courses response body: ${response.body}');

//       if (response.statusCode == 200) {
//         final List<dynamic> courses = jsonDecode(response.body);
//         return courses;
//       } else {
//         throw Exception('Failed to load courses: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Get courses exception: $e');
//       rethrow;
//     }
//   }

//   // 4. LOGOUT
//   Future<void> logout() async {
//     try {
//       if (_token == null || _token!.isEmpty) {
//         throw Exception('No token found');
//       }

//       final response = await http.post(
//         Uri.parse('$baseUrl/logout'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//           'Authorization': 'Bearer $_token',
//         },
//       );

//       if (response.statusCode == 200) {
//         _token = null;
//         print('✅ Logged out successfully');
//       } else {
//         throw Exception('Logout failed: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Logout exception: $e');
//       rethrow;
//     }
//   }
// }

// // ============================================================================
// // MAIN APP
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
//   bool isLoading = false;
//   List<dynamic> courses = [];
//   String message = 'Ready to test';

//   void testFlow() async {
//     setState(() => isLoading = true);

//     try {
//       // Step 1: Login
//       setState(() => message = '1️⃣ Attempting login...');
//       final loginResult = await apiService.login(
//         email: 'admin@test.com',
//         password: 'password123',
//       );

//       if (!loginResult.success) {
//         setState(() => message = '❌ Login failed: ${loginResult.message}');
//         return;
//       }

//       setState(() => message = '✅ Login successful! Token saved.');

//       // Step 2: Create Course
//       setState(() => message = '2️⃣ Creating course...');
//       final courseResult = await apiService.createCourse(
//         title: 'Flutter & Laravel Integration',
//         description: 'Belajar integrasi Flutter dengan Laravel Backend',
//         price: 150000,
//       );

//       if (!courseResult.success) {
//         setState(
//           () => message = '❌ Create course failed: ${courseResult.message}',
//         );
//         return;
//       }

//       setState(() => message = '✅ Course created successfully!');

//       // Step 3: Get All Courses
//       setState(() => message = '3️⃣ Fetching all courses...');
//       final coursesList = await apiService.getCourses();

//       setState(() {
//         message = '✅ Courses loaded: ${coursesList.length} courses found';
//         courses = coursesList;
//       });
//     } catch (e) {
//       setState(() => message = '❌ Error: $e');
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
//             : SingleChildScrollView(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Status message
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.blue.shade50,
//                         border: Border.all(color: Colors.blue),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         message,
//                         style: const TextStyle(fontSize: 14),
//                       ),
//                     ),
//                     const SizedBox(height: 16),

//                     // Test button
//                     ElevatedButton(
//                       onPressed: testFlow,
//                       child: const Text('Test Full Flow'),
//                     ),
//                     const SizedBox(height: 24),

//                     // Courses list
//                     if (courses.isNotEmpty) ...[
//                       const Text(
//                         'Courses:',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       ...courses.map((course) {
//                         return Card(
//                           child: ListTile(
//                             title: Text(course['title'] ?? 'No title'),
//                             subtitle: Text(
//                               course['description'] ?? 'No description',
//                             ),
//                             trailing: Text(
//                               'Rp${course['price'] ?? '0'}',
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         );
//                       }),
//                     ]
//                   ],
//                 ),
//               ),
//       ),
//     );
//   }
// }

// /*
// SETUP PUBSPEC.YAML:
// dependencies:
//   flutter:
//     sdk: flutter
//   http: ^1.1.0

// CHECKLIST:
// ✅ Server running: php artisan serve
// ✅ User exists: admin@test.com / password123
// ✅ Base URL correct: http://127.0.0.1:8000/api (ganti IP jika perlu)
// ✅ Token parsing: dari data['data']['token']
// ✅ Headers include: Content-Type dan Authorization
// ✅ Print statements untuk debug
// */
