import 'package:dio/dio.dart';

class SessionTimeoutInterceptor extends InterceptorsWrapper {
  SessionTimeoutInterceptor({required this.onSessionTimeout});

  /// Given the request that was turned down.
  final void Function(RequestOptions request) onSessionTimeout;

  @override
  Future<dynamic> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      onSessionTimeout(err.requestOptions);
    }
    return super.onError(err, handler);
  }
}
