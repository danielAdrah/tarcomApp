import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tarcom/core/api/errors/api_excptions.dart';
import 'package:tarcom/core/api/network/api_client.dart';

void main() {
  test('concurrent 401 requests share one token refresh and retry', () async {
    var initialRequestCount = 0;
    var refreshCount = 0;
    final refreshCompleter = Completer<bool>();

    final client = ApiClient(
      MockClient((request) async {
        initialRequestCount++;
        if (initialRequestCount <= 2) {
          return http.Response('{"message":"Unauthorized"}', 401);
        }
        return http.Response('{"ok":true}', 200);
      }),
    );
    client.onTokenRefresh = () {
      refreshCount++;
      return refreshCompleter.future;
    };

    final first = client.get('/protected-one');
    final second = client.get('/protected-two');

    await Future<void>.delayed(Duration.zero);
    expect(refreshCount, 1);

    refreshCompleter.complete(true);
    final responses = await Future.wait([first, second]);

    expect(responses, [
      {'ok': true},
      {'ok': true},
    ]);
    expect(refreshCount, 1);
  });

  test('failed concurrent refresh triggers auth failure once', () async {
    var refreshCount = 0;
    var authFailureCount = 0;
    final refreshCompleter = Completer<bool>();

    final client = ApiClient(
      MockClient((request) async {
        return http.Response('{"message":"Unauthorized"}', 401);
      }),
    );
    client.onTokenRefresh = () {
      refreshCount++;
      return refreshCompleter.future;
    };
    client.onAuthFailure = () {
      authFailureCount++;
    };

    final first = client.get('/protected-one');
    final second = client.get('/protected-two');

    await Future<void>.delayed(Duration.zero);
    expect(refreshCount, 1);

    refreshCompleter.complete(false);
    await expectLater(first, throwsA(isA<UnauthorizedException>()));
    await expectLater(second, throwsA(isA<UnauthorizedException>()));

    expect(authFailureCount, 1);
  });

  test('refresh POST does not recursively refresh', () async {
    var refreshCount = 0;

    final client = ApiClient(
      MockClient((request) async {
        return http.Response('{"message":"Unauthorized"}', 401);
      }),
    );
    client.onTokenRefresh = () {
      refreshCount++;
      return Future.value(true);
    };

    await expectLater(
      client.post('/auth/token/refresh/', allowTokenRefresh: false),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(refreshCount, 0);
  });
}
