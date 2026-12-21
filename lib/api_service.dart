import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://script.google.com/a/macros/astronauts.id/s/AKfycbystjURw6ijFbmsTgFq99fFfc1qKD3kFj_O6v_6PtL733ozfUWW3OaqDWxtuiaLcxYLHw/exec";

  static Future<Map<String, dynamic>> postRequest(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "text/plain;charset=utf-8"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 302 || response.statusCode == 301) {
        final redirectUrl = response.headers['location'];
        if (redirectUrl != null) {
          final redirectedResponse = await http.get(Uri.parse(redirectUrl));
          return jsonDecode(redirectedResponse.body);
        }
      }

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "status": "error",
          "message": "Server error (${response.statusCode})"
        };
      }
    } catch (e) {
      return {
        "status": "error",
        "message": "Koneksi gagal: $e"
      };
    }
  }
}
