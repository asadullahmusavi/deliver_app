import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/storage/token_storage.dart';
import 'package:delivery_portal/features/auth/data/account_access.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapabilitiesClient extends Fake implements ApiClient {
  Map<String, dynamic>? data;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, ApiEndpoints.capabilities);
    return data ?? (throw const AppException(message: 'Missing', statusCode: 404));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Hosted API uses the Laravel Masar prefix for each operation', () {
    const expected = 'https://api.mshwaar.cloud/api/v1/masar';
    expect(AppEnv.hostedApi, expected);
    if (!const bool.hasEnvironment('API_BASE_URL') &&
        !const bool.fromEnvironment('MASAR_DEMO')) {
      expect(AppEnv.apiBaseUrl, expected);
    }
    if (!AppEnv.hosted) return;
    final base = BaseOptions(baseUrl: AppEnv.apiBaseUrl);
    for (final route in [
      ApiEndpoints.capabilities,
      ApiEndpoints.login,
      ApiEndpoints.me,
      ApiEndpoints.checkoutQuotes,
      ApiEndpoints.shipments,
    ]) {
      expect(Options().compose(base, route).uri.toString(), '$expected$route');
    }
    if (!const bool.hasEnvironment('REGISTRATION_PATH')) {
      expect(ApiEndpoints.register, '/register');
    }
  });

  test('A missing hosted endpoint never enables signup or SMS', () async {
    if (!AppEnv.hosted) return;
    final client = _CapabilitiesClient();
    final access = AccountAccess(client);
    await expectLater(access.options(), throwsA(isA<AppException>()));
    client.data = {'registration': true};
    final basic = await access.options();
    expect(basic.registration, isTrue);
    expect(basic.sms, isFalse);
    client.data = {'registration': false, 'sms': true};
    final sms = await access.options();
    expect(sms.registration, isFalse);
    expect(sms.sms, isTrue);
  });

  test('A session without a known server is never forwarded', () async {
    FlutterSecureStorage.setMockInitialValues(
        {'treends_masar_bearer_token': 'previous-server'});
    final storage = TokenStorage();
    expect(await storage.readToken(), isNull);
    await storage.writeToken('current-server');
    expect(await TokenStorage().readToken(), 'current-server');
    await storage.clearToken();
    expect(await storage.readToken(), isNull);
  });
}
