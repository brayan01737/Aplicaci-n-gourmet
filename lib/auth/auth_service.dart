import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/api_service.dart';

class AuthService extends ChangeNotifier {
  Usuario? _usuario;

  Usuario? get usuario => _usuario;
  bool get isLoggedIn => _usuario != null;

  Future<void> login(String email, String password) async {
    final data = await ApiService.post('/api/auth/login', {
      'email': email,
      'password': password,
    });
    _usuario = Usuario.fromJson(data);
    ApiService.setToken(_usuario!.token);
    notifyListeners();
  }

  void logout() {
    _usuario = null;
    ApiService.setToken(null);
    notifyListeners();
  }
}
