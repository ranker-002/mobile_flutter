import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:csv/csv.dart';
import 'simple_storage.dart';

class ImportService {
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

  Future<List<Map<String, dynamic>>> previewFile(String filePath) async {
    try {
      final file = File(filePath);
      final content = await file.readAsString();
      
      if (filePath.endsWith('.csv')) {
        return _parseCsv(content);
      } else {
        // Pour Excel, on pourrait utiliser une librairie comme excel
        // Pour l'instant, on retourne des données mockées
        return _getMockPreview();
      }
    } catch (e) {
      print('Preview file error: $e');
      return _getMockPreview();
    }
  }

  List<Map<String, dynamic>> _parseCsv(String content) {
    final List<List<dynamic>> csvData = const CsvToListConverter().convert(content);
    
    if (csvData.isEmpty) return [];
    
    final headers = csvData.first.map((e) => e.toString()).toList();
    final rows = csvData.skip(1).take(10).toList(); // Prendre seulement 10 lignes pour l'aperçu
    
    return rows.map((row) {
      final Map<String, dynamic> rowMap = {};
      for (int i = 0; i < headers.length && i < row.length; i++) {
        rowMap[headers[i]] = row[i];
      }
      return rowMap;
    }).toList();
  }

  Future<bool> importFile(String filePath, Map<String, String> columnMapping) async {
    try {
      final headers = await _getHeaders();
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/import/'),
      );
      
      request.headers.addAll(headers);
      request.files.add(await http.MultipartFile.fromPath('file', filePath));
      request.fields['column_mapping'] = jsonEncode(columnMapping);
      
      final response = await request.send();
      return response.statusCode == 200;
    } catch (e) {
      print('Import file error: $e');
      return false;
    }
  }

  Future<bool> validateData(List<Map<String, dynamic>> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/import/validate/'),
        headers: headers,
        body: jsonEncode({'data': data}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Validate data error: $e');
      return false;
    }
  }

  List<Map<String, dynamic>> _getMockPreview() {
    return [
      {
        'Nom': 'Jean Dupont',
        'Telephone': '22890123456',
        'Date_RDV': '2024-01-20',
        'Vaccin': 'COVID-19'
      },
      {
        'Nom': 'Marie Martin',
        'Telephone': '22890654321',
        'Date_RDV': '2024-01-21',
        'Vaccin': 'Grippe'
      },
      {
        'Nom': 'Paul Durand',
        'Telephone': '22890987654',
        'Date_RDV': '2024-01-22',
        'Vaccin': 'Hépatite B'
      },
    ];
  }
}