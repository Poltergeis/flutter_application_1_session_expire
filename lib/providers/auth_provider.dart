import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  var credentials = {"username": "julio", "password": "1234"};
  
  String? _token;
  Timer? _inactivityTimer;
  DateTime? _lastInteractionTime;
  
  bool get isAuthenticated => _token != null;
  String? get token => _token;
  
  int get secondsRemaining {
    if (_token == null || _lastInteractionTime == null) return 0;
    final elapsed = DateTime.now().difference(_lastInteractionTime!).inSeconds;
    final remaining = 10 - elapsed;
    return remaining > 0 ? remaining : 0;
  }
  
  AuthProvider() {
    _startInactivityTimer();
  }
  
  void login(String username, String password) async {
    if(username != credentials["username"] || password != credentials["password"])return;
    _token = 'token_${username}_${DateTime.now().millisecondsSinceEpoch}';
    _lastInteractionTime = DateTime.now();
    
    // Guardar en storage encriptado
    await _storage.write(key: 'auth_token', value: _token);
    await _storage.write(
      key: 'last_interaction', 
      value: _lastInteractionTime!.toIso8601String()
    );
    
    notifyListeners();
  }
  
  void logout() async {
    _token = null;
    _lastInteractionTime = null;
    
    // Limpiar storage
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'last_interaction');
    
    notifyListeners();
  }
  
  void registerInteraction() {
    _lastInteractionTime = DateTime.now();
    _saveLastInteractionTime();
  }
  
  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_token != null && _lastInteractionTime != null) {
        final difference = DateTime.now().difference(_lastInteractionTime!);
        
        if (difference.inSeconds >= 10) {
          logout();
        } else {
          // Notificar para actualizar el countdown en la UI
          notifyListeners();
        }
      }
    });
  }
  
  Future<void> _saveLastInteractionTime() async {
    if (_lastInteractionTime != null) {
      await _storage.write(
        key: 'last_interaction',
        value: _lastInteractionTime!.toIso8601String()
      );
    }
  }
  
  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }
}