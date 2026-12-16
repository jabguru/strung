import 'dart:convert';

import 'package:dio/dio.dart';

/// A debug-only Dio interceptor that pretty-prints requests/responses.
/// Attached only when `NetworkProviderImpl` is constructed with `isDebug: true`.
class DioLogger extends Interceptor {
  DioLogger({
    this.request = true,
    this.requestHeader = false,
    this.requestBody = false,
    this.responseHeader = false,
    this.responseBody = true,
    this.error = true,
    this.logPrint = print,
  });

  final bool request;
  final bool requestHeader;
  final bool requestBody;
  final bool responseBody;
  final bool responseHeader;
  final bool error;
  final void Function(Object object) logPrint;

  static const _secrets = {
    'password',
    'transactionpin',
    'token',
    'refreshtoken',
    'authorization',
  };

  /// Keeps passwords, PINs and tokens out of the console.
  dynamic _redact(dynamic data) => data is Map
      ? {
          for (final MapEntry(:key, :value) in data.entries)
            key: _secrets.contains('$key'.toLowerCase())
                ? '***'
                : _redact(value),
        }
      : data;

  String _prettyJson(dynamic data) {
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (request) {
      logPrint('┌─ Request ── ${options.method} ${options.uri}');
    }
    if (requestHeader) {
      logPrint('├─ Headers: ${_redact(options.headers)}');
    }
    if (requestBody && options.data != null) {
      logPrint('├─ Body: ${_prettyJson(_redact(options.data))}');
    }
    logPrint('└──────────────────────────────');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    logPrint(
      '┌─ Response ── ${response.requestOptions.method} '
      '${response.requestOptions.uri} [${response.statusCode}]',
    );
    if (responseHeader) {
      logPrint('├─ Headers: ${response.headers}');
    }
    if (responseBody) {
      logPrint('├─ Body: ${_prettyJson(_redact(response.data))}');
    }
    logPrint('└──────────────────────────────');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (error) {
      logPrint(
        '┌─ Error ── ${err.requestOptions.method} ${err.requestOptions.uri}\n'
        '├─ Type: ${err.type}\n'
        '├─ Message: ${err.message}\n'
        '└──────────────────────────────',
      );
    }
    handler.next(err);
  }
}
