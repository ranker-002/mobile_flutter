import 'dart:convert';
import 'package:http/http.dart' as http;
import 'simple_storage.dart';

class ReminderService {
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

  Future<List<Map<String, dynamic>>> getReminders() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/reminders/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return _getMockReminders();
    } catch (e) {
      print('Get reminders error: $e');
      return _getMockReminders();
    }
  }

  Future<bool> sendReminder(int reminderId, String type) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reminders/$reminderId/send/'),
        headers: headers,
        body: jsonEncode({
          'type': type,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Send reminder error: $e');
      return false;
    }
  }

  Future<bool> sendBulkReminders(String type) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reminders/bulk-send/'),
        headers: headers,
        body: jsonEncode({
          'type': type,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Send bulk reminders error: $e');
      return false;
    }
  }

  Future<bool> scheduleReminder(int appointmentId, String type, DateTime scheduledDate) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reminders/'),
        headers: headers,
        body: jsonEncode({
          'appointment_id': appointmentId,
          'type': type,
          'scheduled_date': scheduledDate.toIso8601String(),
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Schedule reminder error: $e');
      return false;
    }
  }

  List<Map<String, dynamic>> _getMockReminders() {
    return [
      {
        'id': 1,
        'patient_name': 'Jean Dupont',
        'type': 'SMS',
        'status': 'sent',
        'scheduled_date': '2024-01-15',
        'message': 'Rappel de vaccination demain à 14h'
      },
      {
        'id': 2,
        'patient_name': 'Marie Martin',
        'type': 'Voice',
        'status': 'failed',
        'scheduled_date': '2024-01-14',
        'message': 'Rappel vocal de vaccination'
      },
      {
        'id': 3,
        'patient_name': 'Paul Durand',
        'type': 'SMS',
        'status': 'pending',
        'scheduled_date': '2024-01-16',
        'message': 'Rappel de vaccination dans 2 jours'
      },
    ];
  }
}