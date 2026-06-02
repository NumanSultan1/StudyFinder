import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static AuthService get instance => _instance;

  bool _isLoggedIn = false;
  String? _currentUserEmail;
  String? _currentUserName;

  bool get isLoggedIn => _isLoggedIn;
  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserName => _currentUserName;

  // Default accounts – always available
  static const Map<String, String> _defaultUsers = {
    'user@study.com': 'password123',
    'test@example.com': 'test123',
    'student@university.edu': 'student123',
  };

  // Merged map: defaults + any persisted sign-ups
  Map<String, String> _allUsers = {};

  static const String _usersPrefsKey = 'auth_registered_users';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // ── Restore registered users from disk ──
    _allUsers = Map<String, String>.from(_defaultUsers);
    final storedJson = prefs.getString(_usersPrefsKey);
    if (storedJson != null) {
      try {
        final stored = (jsonDecode(storedJson) as Map).cast<String, String>();
        _allUsers.addAll(stored); // persisted users override/add to defaults
      } catch (_) {
        // Corrupt data – ignore, defaults still work
      }
    }

    // ── Restore session ──
    _currentUserEmail = prefs.getString('userEmail');
    if (_currentUserEmail != null) {
      _isLoggedIn = true;
      _currentUserName = prefs.getString('userName');
    }
    notifyListeners();
  }

  Future<void> _persistUsers() async {
    final prefs = await SharedPreferences.getInstance();
    // Only persist non-default users to keep things clean
    final extra = <String, String>{};
    for (final entry in _allUsers.entries) {
      if (!_defaultUsers.containsKey(entry.key) ||
          _defaultUsers[entry.key] != entry.value) {
        extra[entry.key] = entry.value;
      }
    }
    await prefs.setString(_usersPrefsKey, jsonEncode(extra));
  }

  Future<bool> signIn(String email, String password) async {
    if (_allUsers[email] == password) {
      _currentUserEmail = email;
      _currentUserName = email.split('@')[0].toUpperCase();
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userEmail', email);
      await prefs.setString('userName', _currentUserName!);

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> signUp(String name, String email, String password) async {
    if (_allUsers.containsKey(email)) {
      return false;
    }

    _allUsers[email] = password;
    await _persistUsers(); // ← credentials now survive restart

    _currentUserEmail = email;
    _currentUserName = name;
    _isLoggedIn = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userEmail', email);
    await prefs.setString('userName', name);

    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    _currentUserEmail = null;
    _currentUserName = null;
    _isLoggedIn = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userEmail');
    await prefs.remove('userName');

    notifyListeners();
  }
}
