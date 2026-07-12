import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://reqres.in/api',
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
  ));
  
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static final Map<String, String> _webSession = {};

  // Fetch User Profile from https://reqres.in/api/users/2
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final response = await _dio.get('/users/2');
      if (response.statusCode == 200) {
        return response.data['data'];
      }
    } catch (e) {
      debugPrint('Profile fetch error: $e');
    }
    return null;
  }

  Future<String?> login(String email, String password) async {
    try {
      final response = await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });
      
      if (response.statusCode == 200) {
        final token = response.data['token'];
        if (kIsWeb) {
          _webSession['auth_token'] = token;
        } else {
          await _storage.write(key: 'auth_token', value: token);
        }
        return token;
      }
    } on DioException catch (e) {
      final msg = e.response?.data['error'] ?? e.message;
      throw Exception(msg);
    }
    return null;
  }

  // Pure Simulation - No API Key required
  Future<(String?, String?)> loginWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    final profile = await getUserProfile();
    final name = profile != null ? '${profile['first_name']} ${profile['last_name']}' : "Janet Weaver";
    final avatar = profile?['avatar'];
    const token = "simulated_google_token";
    
    if (kIsWeb) {
      _webSession['auth_token'] = token;
      _webSession['user_name'] = name;
      if (avatar != null) _webSession['user_avatar'] = avatar;
    } else {
      await _storage.write(key: 'auth_token', value: token);
      await _storage.write(key: 'user_name', value: name);
      if (avatar != null) await _storage.write(key: 'user_avatar', value: avatar);
    }
    return (token, name);
  }

  Future<bool> register(String email, String password) async {
    try {
      final response = await _dio.post('/register', data: {
        'email': email,
        'password': password,
      });
      return response.statusCode == 200;
    } on DioException catch (e) {
      final msg = e.response?.data['error'] ?? e.message;
      throw Exception(msg);
    }
  }

  Future<bool> authenticateBiometric() async {
    if (kIsWeb) return false;
    try {
      return await _auth.authenticate(
        localizedReason: 'Authenticate to access counter',
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (_) {
      return false;
    }
  }

  Future<String?> getToken() async => kIsWeb ? _webSession['auth_token'] : await _storage.read(key: 'auth_token');
  Future<String?> getUserName() async => kIsWeb ? _webSession['user_name'] : await _storage.read(key: 'user_name');
  Future<String?> getUserAvatar() async => kIsWeb ? _webSession['user_avatar'] : await _storage.read(key: 'user_avatar');
  
  Future<void> logout() async {
    _webSession.clear();
    if (!kIsWeb) await _storage.deleteAll();
  }
}
