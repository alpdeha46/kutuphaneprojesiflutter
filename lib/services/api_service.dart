import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator için
  static const String baseUrl = "http://localhost:5215/api/KutuphaneApi";

  // Windows / Chrome için bunu kullan:
  // static const String baseUrl = "http://localhost:5215/api/KutuphaneApi";

  Map<String, String> get _headers => {
        "Content-Type": "application/json; charset=UTF-8",
      };

  Future<List<dynamic>> getList(String endpoint) async {
    final res = await http.get(Uri.parse('$baseUrl/$endpoint'));

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    }

    throw Exception("Liste alınamadı: ${res.statusCode} - ${res.body}");
  }

  Future<bool> post(String endpoint, Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: _headers,
      body: jsonEncode(data),
    );

    return res.statusCode == 200 ||
        res.statusCode == 201 ||
        res.statusCode == 204;
  }

  Future<bool> put(String endpoint, int id, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$endpoint/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );

    return res.statusCode == 200 || res.statusCode == 204;
  }

  Future<bool> delete(String endpoint, int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$endpoint/$id'));
    return res.statusCode == 200 || res.statusCode == 204;
  }

  Future<Map<String, dynamic>> getStats() async {
    final res = await http.get(Uri.parse('$baseUrl/Istatistikler'));

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    }

    throw Exception("İstatistik alınamadı: ${res.statusCode} - ${res.body}");
  }
}