import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../dtos/login_request.dart';
import '../dtos/register_request.dart';
import 'api_client.dart';

class AuthService {
  AuthService({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  Future<String> login(LoginRequest request) async {
    final response = await _dio.post(
      '${ApiConfig.authPath}/login',
      data: request.toJson(),
    );
    final token = _extractToken(response.data);
    if (token == null || token.isEmpty) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'El backend no devolvió un token JWT.',
        type: DioExceptionType.badResponse,
      );
    }
    return token;
  }

  Future<String?> register(RegisterRequest request) async {
    final response = await _dio.post(
      '${ApiConfig.authPath}/register',
      data: request.toJson(),
    );
    return _extractToken(response.data);
  }

  String? _extractToken(dynamic data) {
    if (data is String) {
      return data.isEmpty ? null : data;
    }
    if (data is Map<String, dynamic>) {
      for (final key in const ['token', 'jwt', 'accessToken', 'access_token', 'value']) {
        final value = data[key];
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
      final nested = data['data'];
      if (nested is Map<String, dynamic>) {
        return _extractToken(nested);
      }
    }
    return null;
  }
}