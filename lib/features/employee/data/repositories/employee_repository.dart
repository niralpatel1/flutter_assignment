import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/employee_model.dart';

class EmployeeRepository {
  /// Fetch paginated employees
  /// Returns (employees, totalPages)
  Future<({List<EmployeeModel> employees, int totalPages})> getEmployees(
      int page) async {
    try {
      final response = await ApiClient.reqresDio.get(
        ApiConstants.users,
        queryParameters: {'page': page},
      );
      final data = response.data;
      final employees = (data['data'] as List)
          .map((e) => EmployeeModel.fromJson(e))
          .toList();
      final totalPages = data['total_pages'] as int? ?? 1;
      return (employees: employees, totalPages: totalPages);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// POST new employee
  Future<EmployeeModel> addEmployee(String name, String job) async {
    try {
      final response = await ApiClient.reqresDio.post(
        ApiConstants.users,
        data: {'name': name, 'job': job},
      );
      return EmployeeModel.fromCreateJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      return e.response?.data.toString() ?? 'Request failed';
    }
    return 'Network error. Please check your connection.';
  }
}