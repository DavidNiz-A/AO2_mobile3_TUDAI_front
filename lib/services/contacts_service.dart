import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/contact.dart';
import 'api_client.dart';

class ContactsService {
  ContactsService({required ApiClient apiClient}) : _dio = apiClient.dio;

  final Dio _dio;

  Future<List<Contact>> getAll() async {
    final response = await _dio.get(ApiConfig.contactsPath);
    final payload = response.data;
    if (payload is List) {
      return payload
          .whereType<Map>()
          .map((item) => Contact.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    }
    if (payload is Map<String, dynamic>) {
      final data = payload['data'];
      if (data is List) {
        return data
            .whereType<Map>()
            .map((item) => Contact.fromJson(Map<String, dynamic>.from(item)))
            .toList(growable: false);
      }
    }
    return const [];
  }

  Future<Contact?> getById(String id) async {
    final response = await _dio.get('${ApiConfig.contactsPath}/$id');
    return _decodeContact(response.data);
  }

  Future<void> create(Contact contact) async {
    await _dio.post(ApiConfig.contactsPath, data: contact.toJson(includeId: false));
  }

  Future<void> update(Contact contact) async {
    if (contact.id == null || contact.id!.isEmpty) {
      throw ArgumentError('El contacto no tiene id');
    }
    await _dio.put('${ApiConfig.contactsPath}/${contact.id}', data: contact.toJson());
  }

  Future<void> delete(String id) async {
    await _dio.delete('${ApiConfig.contactsPath}/$id');
  }

  Contact? _decodeContact(dynamic data) {
    if (data is Map<String, dynamic>) {
      final nested = data['data'];
      if (nested is Map<String, dynamic>) {
        return Contact.fromJson(nested);
      }
      return Contact.fromJson(data);
    }
    return null;
  }
}