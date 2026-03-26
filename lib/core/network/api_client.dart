import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../logging/app_logger.dart';

class ApiClient {
  ApiClient._();

  static final Dio _reqresDio = _createReqresDio();
  static final Dio _studentDio = _createStudentDio();

  static Dio get reqresDio => _reqresDio;
  static Dio get studentDio => _studentDio;

  static Dio _createReqresDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'x-api-key': ApiConstants.reqresApiKey,
          'Content-Type': 'application/json',
        },
      ),
    );
    dio.interceptors.add(_LogInterceptor());
    return dio;
  }

  static Dio _createStudentDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(_LogInterceptor());
    return dio;
  }
}

class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final uri = options.uri.toString();
    AppLogger.instance.i('[log] REQUEST ${options.method} `$uri`');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final uri = response.requestOptions.uri.toString();
    AppLogger.instance.i('[log] RESPONSE ${response.statusCode} `$uri`');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final uri = err.requestOptions.uri.toString();
    final code = err.response?.statusCode;
    if (code == 405 && uri.contains('GetSubjectList')) {
      handler.next(err);
      return;
    }
    AppLogger.instance.e('[log] ERROR ${code ?? ''} `$uri`');
    handler.next(err);
  }
}
