import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // 10.0.2.2  → emulador Android (apunta al localhost de tu PC)
  // IP local  → celular físico (deben estar en la misma red WiFi)
  static const String _emulatorUrl = 'http://10.0.2.2:8080';
  static const String _deviceUrl   = 'http://10.10.4.184:8080';

  static bool _isEmulator = false; // ← cambia a true si usas emulador

  static String get baseUrl => _isEmulator ? _emulatorUrl : _deviceUrl;

  // Reemplaza localhost por la IP real del servidor para celular físico
  static String fixImageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.replaceFirst('http://localhost:8080', baseUrl)
              .replaceFirst('http://10.0.2.2:8080', baseUrl);
  }

  static String? _token;
  static void setToken(String? token) => _token = token;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<dynamic> get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> postMultipart(
      String endpoint, Map<String, String> fields, File? imagen) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$endpoint'));
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    request.fields.addAll(fields);
    if (imagen != null) {
      request.files.add(await http.MultipartFile.fromPath('imagen', imagen.path));
    }
    final response = await http.Response.fromStream(await request.send());
    return _handleResponse(response);
  }

  static Future<dynamic> putMultipart(
      String endpoint, Map<String, String> fields, File? imagen) async {
    final request = http.MultipartRequest('PUT', Uri.parse('$baseUrl$endpoint'));
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    request.fields.addAll(fields);
    if (imagen != null) {
      request.files.add(await http.MultipartFile.fromPath('imagen', imagen.path));
    }
    final response = await http.Response.fromStream(await request.send());
    return _handleResponse(response);
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      throw Exception('Error ${response.statusCode}: ${response.body}');
    }
  }
}
