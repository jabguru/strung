import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/error/api_error.dart';
import 'package:strung/core/network/network_provider.dart';

void main() {
  Future<void> serve(int status, String Function(HttpRequest) body) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(body(request))
        ..close();
    });
    Endpoints.baseUrl = 'http://${server.address.host}:${server.port}';
  }

  Matcher throwsMessage(String message) => throwsA(
    isA<ApiError>().having((e) => e.errorMessage, 'errorMessage', message),
  );

  test('resolves relative paths against Endpoints.baseUrl', () async {
    await serve(200, (request) => '{"path": "${request.uri.path}"}');

    final response = await NetworkProviderImpl(isDebug: false)
        .call(path: Endpoints.getHealthStatus, method: RequestMethod.get);

    expect(response?.data, {'path': '/health'});
  });

  group('errors', () {
    Future<void> request() =>
        NetworkProviderImpl(isDebug: false)
            .call(path: Endpoints.login, method: RequestMethod.post);

    test('uses the message from the API', () async {
      await serve(
        400,
        (_) =>
            '{"message": "Email or password is incorrect", '
            '"error": "Bad Request", "statusCode": 400}',
      );
      await expectLater(
        request(),
        throwsMessage('Email or password is incorrect'),
      );
    });

    test('uses the first of several messages', () async {
      await serve(
        400,
        (_) =>
            '{"message": ["email must be an email", '
            '"password should not be empty"], "statusCode": 400}',
      );
      await expectLater(request(), throwsMessage('email must be an email'));
    });
  });

  group('a 401', () {
    late NetworkProviderImpl provider;
    late int timeouts;

    setUp(() async {
      timeouts = 0;
      provider = NetworkProviderImpl(isDebug: false)
        ..setSessionTimeoutCallback(() => timeouts++);
      await serve(
        401,
        (_) =>
            '{"message": "No token provided", "error": "Unauthorized", '
            '"statusCode": 401}',
      );
    });

    Future<void> request() => expectLater(
      provider.call(path: Endpoints.getUser, method: RequestMethod.get),
      throwsMessage('Please log in again to continue.'),
    );

    test('ends the session once for several requests', () async {
      provider.updateToken('token');
      await Future.wait([request(), request(), request()]);
      expect(timeouts, 1);
    });

    test('ends each session', () async {
      provider.updateToken('first');
      await request();
      provider.updateToken('second');
      await request();
      expect(timeouts, 2);
    });

    test('is not a session ending without a token', () async {
      await request();
      expect(timeouts, 0);
    });
  });
}
