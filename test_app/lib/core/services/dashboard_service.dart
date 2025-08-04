import 'dart:convert';
import 'package:http/http.dart' as http;
import 'simple_storage.dart';

class DashboardService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  final storage = SimpleStorage();

  Future<String?> _getAuthToken() async {
    return await storage.read(key: 'access_token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getAuthToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> getStats() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/stats/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return _getMockStats();
    } catch (e) {
      print('Get stats error: $e');
      return _getMockStats();
    }
  }

  Map<String, dynamic> _getMockStats() {
    return {
      'planned_vaccinations': 45,
      'completed_vaccinations': 32,
      'response_rate': 85,
      'unreachable_patients': 3,
      'recent_reminders': [
        {
          'patient_name': 'Jean Dupont',
          'type': 'SMS',
          'date': '2024-01-15',
          'status': 'sent'
        },
        {
          'patient_name': 'Marie Martin',
          'type': 'Voix',
          'date': '2024-01-14',
          'status': 'failed'
        },
        {
          'patient_name': 'Paul Durand',
          'type': 'SMS',
          'date': '2024-01-14',
          'status': 'sent'
        },
      ]
    };
  }
}