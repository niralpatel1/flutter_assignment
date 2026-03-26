import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/student_model.dart';
import '../models/subject_model.dart';
class StudentRepository {
  /// Fetch subject list from GetSubjectList endpoint.
  /// Expected response: a JSON array of subject objects.
  Future<List<SubjectModel>> getSubjects() async {
    try {
      Response response;
      try {
        response = await ApiClient.studentDio.get(ApiConstants.subjectList);
      } on DioException catch (e) {
        if (e.response?.statusCode == 405) {
          response = await ApiClient.studentDio.post(
            ApiConstants.subjectList,
            data: const {},
          );
        } else {
          rethrow;
        }
      }
      final data = response.data;
      final raw = _extractList(data);
      return raw
          .whereType<Map>()
          .map((e) => SubjectModel.fromJson(e.cast<String, dynamic>()))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// POST student details to SaveStudentDetails endpoint.
  Future<void> saveStudent(StudentModel student) async {
    try {
      await ApiClient.studentDio.post(
        ApiConstants.saveStudent,
        data: student.toJson(),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final body = e.response?.data;
      if (body is Map) {
        return body['message']?.toString() ??
            body['Message']?.toString() ??
            'Request failed (${e.response?.statusCode})';
      }
      return body?.toString() ?? 'Request failed';
    }
    return 'Network error. Please check your connection.';
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        return _extractList(decoded);
      } catch (_) {
        return const [];
      }
    }
    if (data is List) return data;
    if (data is Map) {
      final keys = [
        'Data',
        'data',
        'Model',
        'model',
        'Result',
        'result',
        'List',
        'list',
        'Table',
        'SubjectList',
        'subjects',
        'Subjects',
      ];
      for (final k in keys) {
        if (data.containsKey(k)) {
          final v = data[k];
          final l = _extractList(v);
          if (l.isNotEmpty) return l;
        }
      }
      for (final v in data.values) {
        final l = _extractList(v);
        if (l.isNotEmpty) return l;
      }
    }
    return const [];
  }
}
