import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../services/contacts_service.dart';

class ContactsProvider extends ChangeNotifier {
  ContactsProvider({required ContactsService contactsService})
      : _contactsService = contactsService;

  final ContactsService _contactsService;
  List<Contact> _contacts = [];
  bool _loading = false;
  String? _errorMessage;

  List<Contact> get items => List.unmodifiable(_contacts);
  bool get isLoading => _loading;
  String? get errorMessage => _errorMessage;

  Future<void> loadContacts() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _contacts = await _contactsService.getAll();
    } catch (error) {
      _errorMessage = error.toString();
      _contacts = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> add(Contact c) async {
    try {
      await _contactsService.create(c);
      await loadContacts();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> update(Contact c) async {
    try {
      await _contactsService.update(c);
      await loadContacts();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _contactsService.delete(id);
      await loadContacts();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Contact?> getById(String id) {
    return _contactsService.getById(id);
  }

  List<Contact> searchBy(String query) {
    final q = query.toLowerCase();
    return _contacts
        .where(
          (c) =>
              c.nombre.toLowerCase().contains(q) ||
              c.apellido.toLowerCase().contains(q) ||
              c.telefono.toLowerCase().contains(q) ||
              c.email.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }
}
