import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/absensi.dart';

class AbsensiService {
  static const String _baseUrl = 'https://absensi-mobile.primakarauniversity.ac.id/api/absensi';

  static Future<Map<String, dynamic>> submitAbsensi(Absensi absensi) async {
    try {
      print('Submitting absensi to: $_baseUrl');
      print('Data: ${json.encode(absensi.toJson())}');

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'User-Agent': 'Flutter Absensi App/1.0',
        },
        body: json.encode(absensi.toJson()),
      ).timeout(
        const Duration(seconds: 30),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 401) {
        return {
          'status': 'error',
          'message': 'Akses tidak diizinkan (401). API mungkin memerlukan otentikasi atau ada masalah dengan konfigurasi server.'
        };
      } else if (response.statusCode == 400) {
        final responseData = json.decode(response.body);
        return {
          'status': 'error',
          'message': responseData['message'] ?? 'Bad Request (400). Data yang dikirim tidak valid.'
        };
      } else if (response.statusCode == 500) {
        return {
          'status': 'error',
          'message': 'Server error (500). Terjadi kesalahan pada server internal.'
        };
      } else {
        try {
          final responseData = json.decode(response.body);
          return {
            'status': 'error',
            'message': responseData['message'] ?? 'Server error: ${response.statusCode}'
          };
        } catch (e) {
          return {
            'status': 'error',
            'message': 'Server error: ${response.statusCode} - ${response.body}'
          };
        }
      }
    } on http.ClientException catch (e) {
      print('ClientException: $e');
      return {
        'status': 'error',
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.'
      };
    } catch (e) {
      print('General exception: $e');
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan tidak terduga: $e'
      };
    }
  }
}