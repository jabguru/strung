import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:strung/core/network/session_timeout_interceptor.dart';

class ApiError implements Exception {
  ApiError({
    this.errorCode = '400',
    required this.errorMessage,
    this.errorTitle,
    this.mayHaveSucceeded = false,
  });

  factory ApiError.fromDioError(Object error) {
    String errorMessage = '';
    String errorCode = '';
    String? errorTitle;

    if (error is DioException) {
      final dioError = error;
      switch (dioError.type) {
        case DioExceptionType.cancel:
          errorMessage = 'Request was cancelled';
          errorCode = 'REQUEST_CANCELLED';
        case DioExceptionType.connectionTimeout:
          errorMessage = 'Please check your internet and retry.';
          errorTitle = 'Connection issue';
        case DioExceptionType.connectionError:
          errorMessage = 'Please check your internet and retry.';
          errorTitle = 'Connection issue';
          errorCode = 'NETWORK_ERROR';
        case DioExceptionType.receiveTimeout:
          errorMessage = 'Receive timeout in connection';
          errorCode = 'RECEIVE_TIMEOUT';
        case DioExceptionType.unknown || DioExceptionType.badResponse:
          if (isSessionExpired(dioError.response) ||
              dioError.response?.statusCode == 300) {
            errorTitle = 'Session expired';
            errorMessage = 'Please log in again to continue.';
            errorCode = 'SESSION_TIMEOUT';
          } else if (dioError.response?.statusCode == 413) {
            errorMessage = 'The uploaded file is too large.';
            errorCode = 'FILE_TOO_LARGE';
            errorTitle = 'Upload error';
          } else {
            errorMessage = 'Unable to process the request, Retry!';
            errorCode = 'SERVER_FAILURE';

            if (error.response?.data is Map<String, dynamic>) {
              final data = error.response!.data as Map<String, dynamic>;
              if (data.containsKey('errors')) {
                List errors = data['errors'] as List;
                if (errors.isNotEmpty) {
                  List<String> splitString = (errors[0] as String).split(": ");
                  if (splitString.length > 1) {
                    errorTitle = splitString.first;
                  }
                  errorMessage = splitString.last;
                }
              } else if (data.containsKey('message')) {
                // One message, or a list of them when several fields are wrong.
                final message = data['message'];
                final first = message is List ? message.firstOrNull : message;
                if (first is String) errorMessage = first;
              }
            }
          }
        case DioExceptionType.sendTimeout:
          errorMessage = 'Send timeout in connection';
          errorCode = 'SEND_TIMEOUT';
        case DioExceptionType.badCertificate:
          errorMessage = 'Bad certificate';
          errorCode = 'BAD_CERTIFICATE';
        case DioExceptionType.transformTimeout:
          errorMessage = 'Transform timeout';
          errorCode = 'TRANSFORM_TIMEOUT';
      }
    } else {
      errorMessage = _handleException(error);
    }
    log(
      'errorCode: $errorCode, errorTitle: $errorTitle, errorMessage: $errorMessage',
    );

    return ApiError(
      errorCode: errorCode,
      errorMessage: errorMessage,
      errorTitle: errorTitle,
      mayHaveSucceeded: _mayHaveSucceeded(error),
    );
  }

  final String errorCode;
  final String errorMessage;
  final String? errorTitle;

  /// Whether the server may have done what was asked anyway, such as when the
  /// connection drops before its answer arrives.
  final bool mayHaveSucceeded;

  static bool _mayHaveSucceeded(Object error) {
    if (error is! DioException) return false;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.badCertificate => false,
      DioExceptionType.connectionError => !_neverConnected(error.error),
      DioExceptionType.badResponse =>
        (error.response?.statusCode ?? 500) >= 500,
      _ => true,
    };
  }

  /// Dio reports a connection that never opened the same way as one that was
  /// lost after the request was sent. Only the first is safe to repeat.
  static bool _neverConnected(Object? error) =>
      error is SocketException &&
      const [
        'Failed host lookup',
        'Connection refused',
        'Connection failed',
      ].any(error.message.startsWith);

  static String _handleException(dynamic exception) {
    if (exception is String) {
      return 'Unable to process the request, Retry!';
    } else if (exception is ApiError) {
      return exception.errorMessage;
    } else {
      return 'Unable to process the request, Retry!';
    }
  }

  @override
  String toString() =>
      'ApiError(errorCode: $errorCode, errorMessage: $errorMessage, errorTitle: $errorTitle)';
}
