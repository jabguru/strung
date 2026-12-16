import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:strung/core/network/endpoints.dart';
import 'package:strung/core/network/network_provider.dart';

void main() {
  test('resolves relative paths against Endpoints.baseUrl', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      request.response
        ..headers.contentType = ContentType.json
        ..write('{"path": "${request.uri.path}"}')
        ..close();
    });
    Endpoints.baseUrl = 'http://${server.address.host}:${server.port}';

    final response = await NetworkProviderImpl(
      isDebug: false,
    ).call(path: Endpoints.getHealthStatus, method: RequestMethod.get);

    expect(response?.data, {'path': '/health'});
  });
}
