import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class UploadService {
  const UploadService();

  static String baseUrl() {
    return Platform.isAndroid ? 'http://10.0.2.2:5235' : 'http://localhost:5235';
  }

  static Uri uploadsUri() {
    return Uri.parse('${baseUrl()}/api/uploads');
  }

  static String uploadedFileUrl(String relativePath) {
    return '${baseUrl()}/uploads/$relativePath';
  }

  static Future<List<String>> listUserImages() async {
    final uri = Uri.parse('${baseUrl()}/api/uploads/users');
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      return [];
    }
    final body = response.body.trim();
    if (body.isEmpty || body == '[]') {
      return [];
    }
    return body
        .replaceAll('[', '')
        .replaceAll(']', '')
        .split(',')
        .map((e) => e.trim().replaceAll('"', ''))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static Future<http.Response> uploadImage(File file) async {
    final request = http.MultipartRequest('POST', uploadsUri());
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final streamed = await request.send();
    return http.Response.fromStream(streamed);
  }

  static Uri bodyRequestUri() {
    return Uri.parse('${baseUrl()}/api/body-request');
  }

  static Future<http.Response> submitBodyRequest(Map<String, dynamic> payload) {
    return http.post(
      bodyRequestUri(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
  }

  static Uri turntableUri() {
    return Uri.parse('${baseUrl()}/api/turntable');
  }

  static Future<http.Response> submitTurntableRequest(Map<String, dynamic> payload) {
    return http.post(
      turntableUri(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
  }

  static Uri bodyModelsUri() {
    return Uri.parse('${baseUrl()}/api/body-models');
  }

  static Future<http.Response> submitBodyModelRequest(Map<String, dynamic> payload) {
    return http.post(
      bodyModelsUri(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
  }
}
