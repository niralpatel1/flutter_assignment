import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/login_model.dart';

class AuthRepository {
  /// Login with email & password — returns token on success
  Future<LoginModel> login(String email, String password) async {
    try {
      final response = await ApiClient.reqresDio.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );
      final model = LoginModel.fromJson(response.data);
      // Persist token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, model.token);
      return model;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  String _handleDioError(DioException e) {
    if (e.response != null) {
      final msg = e.response?.data['error'] ?? 'Login failed';
      return msg.toString();
    }
    return 'Network error. Please check your connection.';
  }
}