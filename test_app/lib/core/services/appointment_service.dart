import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/logger.dart';
import 'simple_storage.dart';

class AppointmentService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const bool useMockMode = false; // Mode mock désactivé - utilise le vrai backend
  final storage = SimpleStorage();
  
  // Données mock pour les tests
  static List<Map<String, dynamic>> _mockAppointments = [
    {
      'id': 1,
      'patient_name': 'Jean Dupont',
      'appointment_date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      'status': 'scheduled'
    },
    {
      'id': 2,
      'patient_name': 'Marie Martin',
      'appointment_date': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
      'status': 'scheduled'
    },
  ];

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

  Future<List<Map<String, dynamic>>> getAppointments() async {
    if (useMockMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      return List.from(_mockAppointments);
    }

    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/appointments/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      Logger.error('Get appointments error: $e', error: e);
      return List.from(_mockAppointments); // Fallback vers mock
    }
  }

  Future<bool> createAppointment(String patientName, DateTime date) async {
    if (useMockMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final newId = _mockAppointments.length + 1;
      _mockAppointments.add({
        'id': newId,
        'patient_name': patientName,
        'appointment_date': date.toIso8601String(),
        'status': 'scheduled'
      });
      Logger.log('Mock appointment created for: $patientName');
      return true;
    }

    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/appointments/'),
        headers: headers,
        body: jsonEncode({
          'patient_name': patientName,
          'appointment_date': date.toIso8601String(),
          'status': 'scheduled',
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      Logger.error('Create appointment error: $e', error: e);
      // Fallback vers mock
      final newId = _mockAppointments.length + 1;
      _mockAppointments.add({
        'id': newId,
        'patient_name': patientName,
        'appointment_date': date.toIso8601String(),
        'status': 'scheduled'
      });
      return true;
    }
  }

  Future<bool> deleteAppointment(int appointmentId) async {
    if (useMockMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockAppointments.removeWhere((appt) => appt['id'] == appointmentId);
      Logger.log('Mock appointment deleted: $appointmentId');
      return true;
    }

    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/appointments/$appointmentId/'),
        headers: headers,
      );
      return response.statusCode == 204;
    } catch (e) {
      Logger.error('Delete appointment error: $e', error: e);
      // Fallback vers mock
      _mockAppointments.removeWhere((appt) => appt['id'] == appointmentId);
      return true;
    }
  }

  Future<bool> updateAppointment(int appointmentId, String patientName, DateTime date) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/appointments/$appointmentId/'),
        headers: headers,
        body: jsonEncode({
          'patient_name': patientName,
          'appointment_date': date.toIso8601String(),
          'status': 'scheduled',
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Update appointment error: $e', error: e);
      return false;
    }
  }
}