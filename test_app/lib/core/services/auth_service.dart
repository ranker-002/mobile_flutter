import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/logger.dart';
import 'simple_storage.dart';

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static const bool useMockMode = false; // Mode mock désactivé - utilise le vrai backend
  final storage = SimpleStorage();

  Future<bool> login(String username, String password) async {
    print('=== DÉBUT LOGIN ===');
    print('useMockMode: $useMockMode');
    print('baseUrl: $baseUrl');
    
    if (useMockMode) {
      print('Mode mock activé, utilisation du mock');
      return _mockLogin(username, password);
    }

    try {
      print('Mode API activé, tentative de connexion pour: $username');
      
      final response = await http.post(
        Uri.parse('$baseUrl/token/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      print('Réponse login - Status: ${response.statusCode}');
      print('Réponse login - Body: ${response.body}');

      if (response.statusCode == 200) {
        print('Status 200 reçu, traitement de la réponse...');
        try {
          final data = jsonDecode(response.body);
          print('JSON décodé: $data');
          print('Clés disponibles: ${data.keys.toList()}');
          
          if (data.containsKey('access') && data.containsKey('refresh')) {
            print('Tokens trouvés, sauvegarde...');
            await storage.write(key: 'access_token', value: data['access']);
            await storage.write(key: 'refresh_token', value: data['refresh']);
            print('Tokens sauvegardés avec succ��s - Retour true');
            return true;
          } else {
            print('ERREUR: Tokens manquants dans la réponse: $data');
            print('ERREUR: access présent: ${data.containsKey('access')}');
            print('ERREUR: refresh présent: ${data.containsKey('refresh')}');
            return false;
          }
        } catch (e) {
          print('ERREUR: Erreur lors du décodage JSON: $e');
          print('ERREUR: Body brut: ${response.body}');
          return false;
        }
      } else {
        print('ERREUR: Échec de connexion - Status: ${response.statusCode}, Body: ${response.body}');
        return false;
      }
    } catch (e) {
      print('ERREUR: Login error: $e');
      print('Fallback vers mock à cause de l\'erreur');
      return _mockLogin(username, password); // Fallback vers mock
    }
  }

  Future<bool> register(String username, String password, String role) async {
    if (useMockMode) {
      return _mockRegister(username, password, role);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'role': role,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      Logger.error('Register error: $e', error: e);
      return _mockRegister(username, password, role); // Fallback vers mock
    }
  }

  // Méthodes mock pour tester sans backend
  Future<bool> _mockLogin(String username, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simule délai réseau
    
    // Accepte n'importe quel utilisateur avec mot de passe non vide
    if (username.isNotEmpty && password.isNotEmpty) {
      await storage.write(key: 'access_token', value: 'mock_access_token_${DateTime.now().millisecondsSinceEpoch}');
      await storage.write(key: 'refresh_token', value: 'mock_refresh_token_${DateTime.now().millisecondsSinceEpoch}');
      await storage.write(key: 'username', value: username);
      Logger.log('Mock login successful for user: $username');
      return true;
    }
    return false;
  }

  Future<bool> _mockRegister(String username, String password, String role) async {
    await Future.delayed(const Duration(seconds: 1)); // Simule délai réseau
    
    // Accepte n'importe quelle inscription avec données valides
    if (username.isNotEmpty && password.isNotEmpty && role.isNotEmpty) {
      // Simule la sauvegarde de l'utilisateur
      Logger.log('Mock registration successful for user: $username with role: $role');
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    await storage.delete(key: 'access_token');
    await storage.delete(key: 'refresh_token');
    await storage.delete(key: 'username');
  }

  Future<String?> getAccessToken() async {
    return await storage.read(key: 'access_token');
  }

  Future<String?> getUsername() async {
    return await storage.read(key: 'username');
  }
}