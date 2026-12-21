import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recon/clients/api_client.dart';

void main() {
  const storage = FlutterSecureStorage(aOptions: AndroidOptions.defaultOptions);
  const savedSession = {ApiClient.userIdKey: 'U-test', ApiClient.machineIdKey: 'test-machine', ApiClient.tokenKey: 'test-token', ApiClient.uidKey: 'test-uid'};

  test('sign-in saves the returned session without saving the password', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final auth = await http.runWithClient(
      () => ApiClient.tryLogin(username: 'test', password: 'test-password'),
      () => MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/userSessions');
        expect(jsonDecode(request.body), containsPair('rememberMe', true));
        return http.Response(
          jsonEncode({
            'entity': {'userId': 'U-test', 'secretMachineIdHash': 'test-machine', 'token': 'test-token'},
          }),
          200,
        );
      }),
    );

    expect(auth.isAuthenticated, isTrue);
    expect(await storage.readAll(), {...savedSession, ApiClient.uidKey: auth.uid});
  });

  test('restoring an existing session deletes the legacy password and keeps the token', () async {
    FlutterSecureStorage.setMockInitialValues({...savedSession, 'password': 'test-password'});
    final auth = await http.runWithClient(
      ApiClient.tryCachedLogin,
      () => MockClient((request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/userSessions');
        expect(request.headers['Authorization'], 'res U-test:test-token');
        expect(request.headers['UID'], 'test-uid');
        return http.Response('', 204);
      }),
    );

    expect(auth.isAuthenticated, isTrue);
    expect(auth.token, 'test-token');
    expect(await storage.readAll(), savedSession);
  });

  test('startup clears the legacy password even when no token is saved', () async {
    FlutterSecureStorage.setMockInitialValues({...savedSession, 'password': 'test-password'}..remove(ApiClient.tokenKey));
    final auth = await http.runWithClient(ApiClient.tryCachedLogin, () => MockClient((_) async => fail('Startup should make no request without a token')));

    expect(auth.isAuthenticated, isFalse);
    expect(await storage.read(key: 'password'), isNull);
  });

  test('a rejected token requires sign-in instead of retrying with a legacy password', () async {
    FlutterSecureStorage.setMockInitialValues({...savedSession, 'password': 'test-password'});
    final requests = <String>[];
    final auth = await http.runWithClient(
      ApiClient.tryCachedLogin,
      () => MockClient((request) async {
        requests.add(request.method);
        return http.Response('', 403);
      }),
    );

    expect(auth.isAuthenticated, isFalse);
    expect(requests, ['PATCH']);
    expect(await storage.read(key: 'password'), isNull);
  });
}
