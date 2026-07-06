import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ApiService {
   static const String baseUrl = 'https://welcoming-passion-production-a389.up.railway.app/api/humanize';
  // static const String baseUrl = 'http://localhost:3000/api/humanize';
  static Future<String?> humanizeRawText(String text) async {
    try {
      final response = await http.post(
        Uri.parse(ApiService.baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'textInput': text}),
      );

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);

          if (data['result'] != null) return data['result'].toString();
          if (data['humanizedText'] != null) return data['humanizedText'].toString();

          return response.body;
        } on FormatException catch (e) {
          throw FormatException('Invalid JSON: ${response.body}');
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(errorData['error'] ?? 'Server error occurred');
        } on FormatException catch (e) {
          throw Exception('Invalid JSON: ${response.body}');
        }
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error occurred: $e');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  static Future<String?> humanizeFile(Uint8List fileBytes, String fileName) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(ApiService.baseUrl));

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: fileName,
        ),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        if (!response.body.startsWith('{')) {
          return response.body.trim();
        }

        try {
          final data = jsonDecode(response.body);

          if (data['result'] != null) return data['result'].toString().trim();
          if (data['humanizedText'] != null) return data['humanizedText'].toString().trim();
          if (data['text'] != null) return data['text'].toString().trim();

          return 'JSON parsed but expected key not found. Data: ${response.body}';
        } on FormatException catch (e) {
          throw FormatException('Invalid JSON: ${response.body}');
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(errorData['error'] ?? 'Server error processing file');
        } on FormatException catch (e) {
          throw Exception('Invalid JSON: ${response.body}');
        }
      }
    } on http.ClientException catch (e) {
      throw Exception('Network error occurred: $e');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }
}