import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
// Import model Post untuk memetakan data dari endpoint /posts
import '../models/post.dart';
import '../models/user.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);

  // Membentuk pesan error timeout sesuai durasi yang dikonfigurasi
  String _formatTimeoutMessage(Duration timeout) {
    final String durationText;
    if (timeout.inSeconds >= 1 && timeout.inMilliseconds % 1000 == 0) {
      durationText = '${timeout.inSeconds} detik';
    } else if (timeout.inSeconds >= 1) {
      durationText = '${(timeout.inMilliseconds / 1000).toStringAsFixed(1)} detik';
    } else {
      durationText = '${timeout.inMilliseconds} ms';
    }
    return 'Request timeout setelah $durationText. Periksa koneksi internet Anda.';
  }

  // Helper umum untuk request GET list JSON dengan timeout yang dapat dikonfigurasi
  Future<List<T>> _getList<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJson, {
    Duration timeout = _timeout,
  }) async {
    try {
      print('Request GET: $_baseUrl$endpoint');
      final response = await http
          .get(Uri.parse('$_baseUrl$endpoint'))
          .timeout(timeout);
      // Logging aman: hanya status code
      print('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((json) => fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw HttpException(
          'Gagal memuat data. Status: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      // Lempar pesan error sesuai durasi timeout jika request melebihi batas waktu
      throw Exception(_formatTimeoutMessage(timeout));
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } on FormatException {
      throw Exception('Format data tidak valid.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // Mengambil daftar user dari GET /users dengan parameter timeout opsional (default 10 detik)
  Future<List<User>> getUsers({Duration timeout = _timeout}) {
    return _getList('/users', User.fromJson, timeout: timeout);
  }

  // Mengambil daftar post dari endpoint GET /posts dengan timeout opsional
  Future<List<Post>> getPosts({Duration timeout = _timeout}) {
    return _getList('/posts', Post.fromJson, timeout: timeout);
  }

  // GET /users/{id} dengan dukungan parameter timeout yang dapat dikonfigurasi
  Future<User> getUserById(int id, {Duration timeout = _timeout}) async {
    try {
      print('Request GET: $_baseUrl/users/$id');
      final response = await http
          .get(Uri.parse('$_baseUrl/users/$id'))
          .timeout(timeout);
      print('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw HttpException(
          'Gagal memuat data. Status: ${response.statusCode}',
        );
      }
    } on TimeoutException {
      throw Exception(_formatTimeoutMessage(timeout));
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa jaringan Anda.');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
  // Simulasi login untuk mendapatkan token

  Future<String> login(String email, String password) async {
    try {
      // Simulasi request login
      await Future.delayed(const Duration(seconds: 1));
      if (email.isNotEmpty && password.isNotEmpty) {
        // Token dummy (dalam aplikasi nyata, ini dari server)
        final token = 'dummy_token_${DateTime.now().millisecondsSinceEpoch}';
        // ✅ Logging aman: tidak mencetak token
        print('Login berhasil untuk email: $email');
        return token;
      } else {
        throw Exception('Email dan password tidak boleh kosong');
      }
    } catch (e) {
      throw Exception('Login gagal: $e');
    }
  }
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);
  @override
  String toString() => message;
}
