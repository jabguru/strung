import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strung/core/network/custom_dio_logger.dart';

void main() {
  test('keeps passwords, PINs and tokens out of the console', () {
    final lines = <Object>[];
    final logger = DioLogger(
      requestHeader: true,
      requestBody: true,
      logPrint: lines.add,
    );
    final request = RequestOptions(
      path: '/auth',
      headers: {'Authorization': 'Bearer secret-1'},
      data: {
        'email': 'ada@example.com',
        'password': 'secret-2',
        'transactionPin': 'secret-5',
      },
    );

    logger
      ..onRequest(request, RequestInterceptorHandler())
      ..onResponse(
        Response(
          requestOptions: request,
          data: {
            'token': 'secret-3',
            'refreshToken': 'secret-4',
            'user': {'firstName': 'Ada'},
          },
        ),
        ResponseInterceptorHandler(),
      );

    final output = lines.join('\n');
    expect(output, isNot(contains('secret-')));
    expect(output, contains('ada@example.com'));
    expect(output, contains('Ada'));
  });
}
