import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/api_endpoints.dart';
import 'base_service.dart';

class AuthService extends BaseService {
  // POST /api/auth/register
  Future<http.Response> register(String fullName, String username, String email, String password) async {
    return await http.post(
      Uri.parse(ApiEndpoints.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "fullName": fullName,
        "username": username,
        "email": email,
        "password": password
      }),
    );
  }

  // POST /api/auth/verify-otp
  Future<http.Response> verifyOtp(String email, String otp) async {
    return await http.post(
      Uri.parse(ApiEndpoints.verifyOtp),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "otp": otp}),
    );
  }

  // POST /api/auth/login
  Future<http.Response> login(String username, String password) async {
    return await http.post(
      Uri.parse(ApiEndpoints.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"username": username, "password": password}),
    );
  }

  // POST /api/auth/forgot-password
  Future<http.Response> forgotPassword(String email) async {
    return await http.post(
      Uri.parse(ApiEndpoints.forgotPassword),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email}),
    );
  }

  // POST /api/auth/reset-password
  Future<http.Response> resetPassword(String email, String otp, String newPassword) async {
    return await http.post(
      Uri.parse(ApiEndpoints.resetPassword),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "email": email,
        "otp": otp,
        "newPassword": newPassword
      }),
    );
  }

  // POST /api/auth/change-password (Authenticated)
  Future<http.Response> changePassword(String username, String oldPass, String newPass) async {
    return await http.post(
      Uri.parse(ApiEndpoints.changePassword),
      headers: await getHeaders(), // Uses JWT token
      body: jsonEncode({
        "username": username,
        "currentPassword": oldPass,
        "newPassword": newPass
      }),
    );
  }

  // POST /api/auth/logout
  Future<http.Response> logout() async {
    return await http.post(
      Uri.parse(ApiEndpoints.logout),
      headers: await getHeaders(),
    );
  }
}