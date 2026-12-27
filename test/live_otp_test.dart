import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/storage/token_storage.dart';
import 'package:delivery_portal/features/auth/data/auth_repository_impl.dart';
import 'package:delivery_portal/features/auth/data/demo_auth_repository.dart';
import 'package:delivery_portal/features/auth/presentation/auth_controller.dart';
import 'package:delivery_portal/features/auth/presentation/login_screen.dart';
import 'package:delivery_portal/features/auth/presentation/phone_login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  final requests = <(String, Object?)>[];
  Map<String, dynamic> verification = {};
  AppException? verifyFailure;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, ApiEndpoints.capabilities);
    return {'registration': true, 'sms': true};
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    requests.add((path, data));
    if (path == ApiEndpoints.requestOtp) {
      return {'challenge_id': 'challenge', 'resend_after': 30};
    }
    expect(path, ApiEndpoints.verifyOtp);
    if (verifyFailure case final error?) throw error;
    return verification;
  }
}

class _Storage extends Fake implements TokenStorage {
  String? token;
  @override
  Future<void> writeToken(String value) async {
    token = value;
  }
}

void main() {
  test('Demo sessions cannot use a phone code to sign in', () async {
    final auth = AuthController(DemoAuthRepository());
    addTearDown(auth.dispose);
    expect(await auth.requestOtp('+96890000000'), isNull);
    await auth.verifyOtp('challenge', '123456');
    expect(auth.isAuthenticated, isFalse);
  });

  test('A challenge, six digits and a real session token are required',
      () async {
    final api = _Api();
    final storage = _Storage();
    final auth = AuthController(
        AuthRepositoryImpl(apiClient: api, tokenStorage: storage));
    addTearDown(auth.dispose);
    expect(await auth.requestOtp('12345'), isNull);
    expect(api.requests, isEmpty);
    final challenge = await auth.requestOtp('+96890000000');
    expect(auth.isAuthenticated, isFalse);
    expect(challenge?.id, 'challenge');
    await auth.verifyOtp(challenge!.id, '1234');
    expect(api.requests, hasLength(1));
    for (final token in ['', 'demo_masar_session_token']) {
      api.verification = {'token': token};
      await auth.verifyOtp(challenge.id, '123456');
      expect(auth.isAuthenticated, isFalse);
      expect(storage.token, isNull);
    }
    api.verification = {'token': 'session'};
    await auth.verifyOtp(challenge.id, '123456');
    expect(auth.isAuthenticated, isTrue);
    expect(storage.token, 'session');
  });

  testWidgets(
      'Only a rejected SMS code shows an expiry error and retries keep the challenge',
      (tester) async {
    final api = _Api();
    final storage = _Storage();
    final auth = AuthController(
        AuthRepositoryImpl(apiClient: api, tokenStorage: storage));
    final loc = AppLocaleController();
    addTearDown(auth.dispose);
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: PhoneLogin(loc: loc, auth: auth, onBack: () {})))));
    await tester.enterText(find.byType(TextField), '+٩٦٨ ٩١٢٣ ٤٥٦٧');
    await tester.tap(find.text(loc.tr('otp_send')));
    await tester.pumpAndSettle();
    expect(api.requests.single.$2, {'phone': '+96891234567'});
    await tester.enterText(find.byType(TextField), '123456');

    Future<void> verify() async {
      await tester.tap(find.text(loc.tr('otp_check')));
      await tester.pumpAndSettle();
      expect(api.requests.last.$2,
          {'challenge_id': 'challenge', 'code': '123456'});
    }

    for (final rejection in {
      const AppException(message: 'Unreachable', code: 'connectionError'):
          'auth_connection',
      const AppException(message: 'Timeout', code: 'receiveTimeout'):
          'auth_timeout',
      const AppException(message: 'Throttled', statusCode: 429):
          'auth_throttled',
      const AppException(message: 'SMS unavailable', statusCode: 503):
          'auth_server',
      const AppException(message: 'Unknown'): 'otp_verify_problem',
      const AppException(message: 'Invalid code', statusCode: 422):
          'otp_expired',
    }.entries) {
      api.verifyFailure = rejection.key;
      await verify();
      expect(find.text(loc.tr(rejection.value)), findsOneWidget);
      if (rejection.value != 'otp_expired') {
        expect(find.text(loc.tr('otp_expired')), findsNothing);
      }
      expect(auth.isAuthenticated, isFalse);
      expect(storage.token, isNull);
    }
    api.verifyFailure = null;
    api.verification = {'token': 'verified'};
    await verify();
    expect(storage.token, 'verified');
    expect(api.requests.where((entry) => entry.$1 == ApiEndpoints.requestOtp),
        hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Phone sign-in requires a configured API and explicit opt-in',
      (tester) async {
    final api = _Api();
    final auth = AuthController(
        AuthRepositoryImpl(apiClient: api, tokenStorage: _Storage()));
    final loc = AppLocaleController();
    addTearDown(auth.dispose);
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('ar')));
    tester.view.physicalSize = const Size(360, 970);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: Directionality(
            textDirection: TextDirection.rtl,
            child: LoginScreen(auth: auth, loc: loc))));
    final open = find.text(loc.tr('otp_login'));
    if (!AppEnv.phoneLogin) {
      expect(open, findsNothing);
      return;
    }
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(PhoneLogin), findsOneWidget);
    await tester.enterText(find.byType(TextField), '٩٠٠٠٠٠٠٠');
    await tester.tap(find.text(loc.tr('otp_send')));
    await tester.pumpAndSettle();
    expect(api.requests.single.$2, {'phone': '+96890000000'});
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text(loc.tr('otp_check')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('otp_six')), findsOneWidget);
    expect(api.requests, hasLength(1));
    api.verification = {'token': 'session'};
    await tester.enterText(find.byType(TextField), '١٢٣٤٥٦');
    await tester.tap(find.text(loc.tr('otp_check')));
    await tester.pumpAndSettle();
    expect(
        api.requests.last.$2, {'challenge_id': 'challenge', 'code': '123456'});
    expect(auth.isAuthenticated, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
