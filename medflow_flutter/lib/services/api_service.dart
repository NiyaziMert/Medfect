import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/drug.dart';
import '../models/analysis_response.dart';

class ApiService {
  // Auto-detect platform for base URL
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    // For Android emulator, use 10.0.2.2 to reach host localhost
    // For iOS simulator or real devices on same network, use actual IP
    return 'http://localhost:8080';
  }

  /// Fetch all drugs from the backend catalog
  static Future<List<Drug>> fetchDrugs() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/drugs'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((j) => Drug.fromJson(j)).toList();
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('fetchDrugs error: $e');
      rethrow;
    }
  }

  /// Send ONLY anonymous RxCUI identifiers to the server for analysis
  /// NO personal data (name, age, diseases) is ever sent — KVKK compliance
  static Future<AnalysisResponse> analyzeInteractions(
      List<String> rxcuis) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/analyze'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'drug_rxcuis': rxcuis}),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return AnalysisResponse.fromJson(json.decode(response.body));
      } else {
        throw Exception('Analysis API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('analyzeInteractions error: $e');
      rethrow;
    }
  }
}
