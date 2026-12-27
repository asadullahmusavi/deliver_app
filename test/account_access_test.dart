import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/storage/token_storage.dart';
import 'package:delivery_portal/features/auth/data/account_access.dart';
import 'package:delivery_portal/features/auth/data/auth_repository_impl.dart';
import 'package:delivery_portal/features/auth/presentation/auth_controller.dart';
import 'package:delivery_portal/features/auth/presentation/login_screen.dart';
import 'package:delivery_portal/features/engagement/data/engagement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Storage extends Fake implements TokenStorage {}

class _Api extends Fake implements ApiClient {
  int? failure;
  final writes = <(String, Object?)>[];

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (failure != null) {
      throw AppException(message: 'Unavailable', statusCode: failure);
    }
    if (path == ApiEndpoints.ratings) return {'id': 55, 'score': 4};
    expect(path, ApiEndpoints.capabilities);
    return {'registration': false, 'recovery': true, 'sms': false};
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    writes.add((path, data));
    return switch (path) {
      ApiEndpoints.requestRecovery || ApiEndpoints.requestEnrollment =>
        {'challenge_id': 'fake-challenge'},
      ApiEndpoints.resetPassword => {'reset': true},
      ApiEndpoints.verifyEnrollment => {'phone_verified': true},
      _ => throw StateError('Unexpected path'),
    };
  }
}

void main() {
  testWidgets('Server can disable sign up while leaving recovery available',
      (tester) async {
    final api = _Api();
    final auth = AuthController(
        AuthRepositoryImpl(apiClient: api, tokenStorage: _Storage()));
    final loc = AppLocaleController();
    addTearDown(auth.dispose);
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(
        MaterialApp(home: LoginScreen(auth: auth, loc: loc)));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('auth_new')), findsNothing);
    expect(find.text(loc.tr('auth_unavailable')), findsOneWidget);
    expect(find.text(loc.tr('auth_forgot')), findsOneWidget);
    expect(api.writes, isEmpty);
  });

  test('Account capabilities distinguish an outage from an older server',
      () async {
    final api = _Api();
    final access = AccountAccess(api);
    expect((await access.options()).registration, isFalse);
    api.failure = 404;
    expect((await access.options()).registration, isTrue);
    api.failure = 503;
    await expectLater(access.options(), throwsA(isA<AppException>()));
  });

  test('Enrollment and password recovery use separate API actions', () async {
    final api = _Api();
    final access = AccountAccess(api);
    final verification = await access.request(recovery: false, value: 'demo');
    await access.complete(verification, '123456');
    expect(api.writes.first.$2, {'current_password': 'demo'});
    expect(api.writes[1].$1, ApiEndpoints.verifyEnrollment);
    final reset = await access.request(recovery: true, value: ' person@test.om ');
    await access.complete(reset, '123456', password: 'new-password');
    expect(api.writes[2].$2, {'email': 'person@test.om'});
    expect(api.writes.last.$1, ApiEndpoints.resetPassword);
    expect(api.writes.last.$2, {
      'code': '123456',
      'challenge_id': 'fake-challenge',
      'password': 'new-password',
      'password_confirmation': 'new-password',
    });
  });

  test('Returning customers read their last score without posting a rating',
      () async {
    final api = _Api();
    expect(await EngagementRepository(api).latestRating(), 4);
    expect(api.writes, isEmpty);
  });
}
