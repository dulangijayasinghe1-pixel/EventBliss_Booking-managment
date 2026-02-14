import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../core/constants.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String get userRole => _user?.role ?? 'GUEST'; 

  AuthProvider() { 
    // Automatically attempt to restore session on app start
    _init(); 
  }

  Future<void> _init() async {
    await loadUserFromStorage();
  }

  /// Loads the user object and token from SharedPreferences to maintain the session
  Future<void> loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasToken = prefs.containsKey(AppConstants.tokenKey);
      final userJson = prefs.getString(AppConstants.userKey);
      
      if (hasToken && userJson != null) {
        _user = UserModel.fromJson(jsonDecode(userJson));
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Auth Init Error: $e");
    }
  }

  /// Used by Splash Screen to determine initial navigation
  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(AppConstants.tokenKey)) return false;

    final userJson = prefs.getString(AppConstants.userKey);
    if (userJson == null) return false;

    try {
      _user = UserModel.fromJson(jsonDecode(userJson));
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Login Logic
  Future<String?> login(String username, String password) async {
    _setLoading(true);
    try {
      final response = await _authService.login(username, password);
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        _user = UserModel.fromJson(data);
        
        // Save to local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _user!.token);
        await prefs.setString(AppConstants.userKey, jsonEncode(data));
        
        notifyListeners();
        return null; // Success
      } else {
        final errorData = jsonDecode(response.body);
        return errorData['message'] ?? "Login failed. Please check credentials.";
      }
    } catch (e) {
      debugPrint("Login Error: $e");
      return "Connection error. Is the server running?";
    } finally { 
      _setLoading(false); 
    }
  }

  /// Registration Logic
  Future<String?> register(String name, String username, String email, String pass) async {
    _setLoading(true);
    try {
      final response = await _authService.register(name, username, email, pass);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return null; // Success
      }
      final errorData = jsonDecode(response.body);
      return errorData['message'] ?? "Registration failed";
    } catch (e) {
      return "Connection error";
    } finally { 
      _setLoading(false); 
    }
  }

  /// OTP Verification
  Future<bool> verifyOtp(String email, String otp) async {
    try {
      final response = await _authService.verifyOtp(email, otp);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Password Reset: Requesting OTP
  Future<bool> requestReset(String email) async {
    try {
      final response = await _authService.forgotPassword(email);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Password Reset: Confirming new password with OTP
  Future<bool> confirmReset(String email, String otp, String newPass) async {
    try {
      final response = await _authService.resetPassword(email, otp, newPass);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Change Password (for logged-in users)
  Future<bool> changePassword(String currentPass, String newPass) async {
    if (_user == null) return false;
    try {
      final response = await _authService.changePassword(_user!.username, currentPass, newPass);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Logout Logic: Clear API session and local storage
  Future<void> logout() async {
    try {
      // Optional: Inform backend of logout
      await _authService.logout();
    } catch (e) {
      debugPrint("Backend logout failed: $e");
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // Remove Token and User info
      _user = null;
      notifyListeners();
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}