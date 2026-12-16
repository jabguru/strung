import 'package:dio/dio.dart';

/// Whether [response] means the session is over. A 401 about the transaction
/// PIN only means that the PIN is wrong.
bool isSessionExpired(Response<dynamic>? response) {
  if (response?.statusCode != 401) return false;
  final data = response?.data;
  final message = data is Map ? '${data['message']}' : '';
  return !RegExp(r'\bpin\b', caseSensitive: false).hasMatch(message);
}

class SessionTimeoutInterceptor extends InterceptorsWrapper {
  SessionTimeoutInterceptor({required this.onSessionTimeout});

  /// Given the request that was turned down.
  final void Function(RequestOptions request) onSessionTimeout;

  @override
  Future<dynamic> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (isSessionExpired(err.response)) {
      onSessionTimeout(err.requestOptions);
    }
    return super.onError(err, handler);
  }
}
