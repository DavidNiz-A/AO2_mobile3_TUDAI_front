import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../dtos/login_request.dart';
import '../dtos/register_request.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService authService, required TokenStorage tokenStorage})
      : _authService = authService,
        _tokenStorage = tokenStorage;

  final AuthService _authService;
  final TokenStorage _tokenStorage;
  bool _isAuth = false;
  bool _loading = false;
  String? _errorMessage;
  int? _currentUserId;
  bool get isAuth => _isAuth;
  bool get isLoading => _loading;
  String? get errorMessage => _errorMessage;
  int? get currentUserId => _currentUserId;

  Future<void> restoreSession() async {
    final token = await _tokenStorage.readToken();
    _isAuth = token != null;
    _currentUserId = token == null ? null : _extractUserId(token);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _authService.login(
        LoginRequest(email: email.trim(), password: password),
      );
      await _tokenStorage.saveToken(token);
      _isAuth = true;
      _currentUserId = _extractUserId(token);
      return true;
    } catch (error) {
      _errorMessage = _friendlyMessage(error);
      _isAuth = false;
      _currentUserId = null;
      await _tokenStorage.clearToken();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String email, String password) async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await _authService.register(
        RegisterRequest(email: email.trim(), password: password),
      );
      if (token != null && token.isNotEmpty) {
        await _tokenStorage.saveToken(token);
        _isAuth = true;
        _currentUserId = _extractUserId(token);
      }
      return true;
    } catch (error) {
      _errorMessage = _friendlyMessage(error);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isAuth = false;
    _currentUserId = null;
    _errorMessage = null;
    await _tokenStorage.clearToken();
    notifyListeners();
  }

  String _friendlyMessage(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Connection refused') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection timed out') ||
        text.contains('Network is unreachable')) {
      return 'No se pudo conectar con la API. Revisá la URL y el puerto del backend.';
    }
    if (text.contains('401')) return 'Credenciales inválidas';
    if (text.contains('409')) return 'El email ya está registrado';
    if (text.contains('500')) return 'El backend devolvió un error interno';
    return 'No se pudo completar la operación';
  }

  int? _extractUserId(String token) {
    final parts = token.split('.');
    if (parts.length < 2) return null;
    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final jsonText = utf8.decode(base64Url.decode(normalized));
    final map = json.decode(jsonText);
    if (map is! Map) return null;
    final claims = map.map((key, value) => MapEntry(key.toString(), value));
    const keys = [
      'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier',
      'nameid',
      'sub',
      'nameidentifier',
      'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameid',
    ];
    for (final key in keys) {
      final value = claims[key];
      if (value == null) continue;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }
    return null;
  }
}
