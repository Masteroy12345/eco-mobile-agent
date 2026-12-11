import 'dart:convert';
import 'package:http/http.dart' as http;

class AppwriteConfig {
  static const String endpoint = 'https://appwrite.kernelforge.codes/v1';
  static const String projectId = '6b0e8422001e741bee56';
  static const String databaseId = 'eco_db';

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'X-Appwrite-Project': projectId,
      };

  static Future<List<dynamic>> listDocuments(String collectionId) async {
    final uri = Uri.parse('$endpoint/databases/$databaseId/collections/$collectionId/documents');
    final res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 8));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return (data['documents'] as List<dynamic>?) ?? [];
    }
    return [];
  }
}
