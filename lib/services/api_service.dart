
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://dailynote-api-707012400111-o6ag-two.vercel.app/api';

  // Mengambil seluruh catatan
  static Future<List<dynamic>> getCatatan() async {
    final response = await http
        .get(Uri.parse('$baseUrl/catatan'))
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        return decoded;
      }

      if (decoded is Map && decoded['data'] is List) {
        return decoded['data'];
      }

      throw Exception('Format data catatan tidak sesuai');
    } else {
      throw Exception(
        'Gagal mengambil catatan: ${response.statusCode}',
      );
    }
  }

  // Mengambil detail catatan berdasarkan ID
  static Future<Map<String, dynamic>> getDetailCatatan(
    int id,
  ) async {
    final response = await http
        .get(Uri.parse('$baseUrl/catatan/$id'))
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map && decoded['data'] is Map) {
        return Map<String, dynamic>.from(decoded['data']);
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      throw Exception('Format detail catatan tidak sesuai');
    } else {
      throw Exception(
        'Gagal mengambil detail: ${response.statusCode}',
      );
    }
  }

  // Menambahkan catatan baru
  static Future<bool> tambahCatatan({
    required String judul,
    required String isi,
    required String tanggal,
    required String kategori,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/catatan'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'judul': judul,
        'isi': isi,
        'tanggal': tanggal,
        'kategori': kategori,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return true;
    }

    throw Exception(
      'Gagal menyimpan catatan: ${response.statusCode} - ${response.body}',
    );
  }

  // Memperbarui catatan
  static Future<bool> updateCatatan({
    required int id,
    required String judul,
    required String isi,
    required String tanggal,
    required String kategori,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/catatan/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'judul': judul,
        'isi': isi,
        'tanggal': tanggal,
        'kategori': kategori,
      }),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return true;
    }

    throw Exception(
      'Gagal memperbarui catatan: ${response.statusCode} - ${response.body}',
    );
  }

  // Menghapus catatan
  static Future<bool> hapusCatatan(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/catatan/$id'),
      headers: {
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return true;
    }

    throw Exception(
      'Gagal menghapus catatan: ${response.statusCode} - ${response.body}',
    );
  }


}
