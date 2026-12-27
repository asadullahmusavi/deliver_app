import 'package:delivery_portal/features/auth/data/demo_auth_repository.dart';
import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/storage/token_storage.dart';
import 'package:delivery_portal/features/auth/data/auth_repository_impl.dart';
import 'package:delivery_portal/features/auth/presentation/auth_controller.dart';
import 'package:delivery_portal/features/auth/presentation/login_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Storage implements TokenStorage {
  String? token;
  bool writable = true;
  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> writeToken(String value) async {
    if (!writable) throw Exception('Storage unavailable');
    token = value;
  }

  @override
  Future<void> clearToken() async {
    token = null;
  }
}

void main() {
  testWidgets(
      'Demo sign-in is prefilled, rejects mistakes and never stores a bearer token',
      (tester) async {
    final demo = DemoAuthRepository();
    final controller = AuthController(demo);
    addTearDown(controller.dispose);
    final loc = AppLocaleController();
    addTearDown(() => rootBundle.evict('assets/translations/en.json'));
    await loc.load(const Locale('en'));
    await tester.pumpWidget(
        MaterialApp(home: LoginScreen(auth: controller, loc: loc, demo: true)));
    final fields = find.byType(TextFormField);
    expect(tester.widget<TextFormField>(fields.first).controller!.text, 'test');
    expect(
        tester.widget<TextFormField>(fields.last).controller!.text, 'test123');
    expect(tester.widget<TextField>(find.byType(TextField).last).obscureText,
        isTrue);
    final button = find.byType(FilledButton);
    await tester.enterText(fields.last, 'wrong');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(controller.isAuthenticated, isFalse);
    expect(find.text(loc.tr('auth_demo_error')), findsOneWidget);
    final reset = find.text(loc.tr('auth_reset'));
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(controller.isAuthenticated, isTrue);
    expect(await demo.readToken(), isNull);
    await controller.logout();
    expect(controller.isAuthenticated, isFalse);
  });
  late _Storage storage;
  late AuthController auth;
  late RequestOptions request;
  late Map<String, dynamic> response;
  int? errorStatus;
  DioExceptionType? failure;
  setUp(() {
    failure = null;
    errorStatus = null;
    response = {
      'data': {'access_token': 'session'}
    };
    storage = _Storage();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8000/api/v1'));
    final client = ApiClient(tokenStorage: storage, dio: dio);
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      request = options;
      if (failure != null) {
        handler.reject(
            DioException(
                requestOptions: options,
                type: failure!,
                response: errorStatus == null
                    ? null
                    : Response(
                        requestOptions: options,
                        statusCode: errorStatus,
                        data: {'message': 'private server detail'})),
            true);
        return;
      }
      handler.resolve(Response<dynamic>(
          requestOptions: options, data: response, statusCode: 200));
    }));
    auth = AuthController(
        AuthRepositoryImpl(apiClient: client, tokenStorage: storage));
    addTearDown(client.close);
    addTearDown(auth.dispose);
  });

  test('login preserves password and restores and clears the session',
      () async {
    storage.token = 'previous';
    await auth.login(' user ', ' secret ');
    expect(request.uri.path, '/api/v1/login');
    expect(request.method, 'POST');
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(request.data, {'email_or_username': 'user', 'password': ' secret '});
    expect(storage.token, 'session');
    await auth.restoreSession();
    expect(auth.isAuthenticated, isTrue);
    await auth.logout();
    expect(request.path, ApiEndpoints.logout);
    expect(request.method, 'POST');
    expect(request.headers['Authorization'], 'Bearer session');
    expect(storage.token, isNull);
    expect(auth.isAuthenticated, isFalse);
  });

  test('missing token and rejected responses cannot start sessions', () async {
    for (final value in [
      {'token': ' '},
      {'success': false, 'token': 'invalid'}
    ]) {
      response = value;
      await auth.login('test', 'test');
      expect(auth.failed, isTrue);
      expect(auth.isAuthenticated, isFalse);
      expect(storage.token, isNull);
    }
  });

  test('sign-in errors distinguish API, account and storage failures',
      () async {
    failure = DioExceptionType.badResponse;
    for (final entry in {
      401: 'auth_credentials',
      403: 'auth_denied',
      404: 'auth_endpoint',
      419: 'auth_endpoint',
      429: 'auth_throttled',
      500: 'auth_server',
      504: 'auth_timeout',
    }.entries) {
      errorStatus = entry.key;
      await auth.login('sender', 'passphrase');
      expect(auth.failureKey, entry.value);
      expect(auth.isAuthenticated, isFalse);
      expect(storage.token, isNull);
    }
    failure = null;
    response = {};
    await auth.login('sender', 'passphrase');
    expect(auth.failureKey, 'auth_response');
    storage.writable = false;
    response = {'token': 'fixture-session'};
    await auth.login('sender', 'passphrase');
    expect(auth.failureKey, 'auth_storage');
    expect(auth.isAuthenticated, isFalse);
    expect(storage.token, isNull);
  });

  testWidgets('unreachable API keeps inputs and allows a successful retry',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(() => rootBundle.evict('assets/translations/en.json'));
    await loc.load(const Locale('en'));
    await tester
        .pumpWidget(MaterialApp(home: LoginScreen(auth: auth, loc: loc)));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'sender');
    await tester.enterText(fields.last, 'passphrase');
    final button = find.byType(FilledButton);
    Future<void> submit() async {
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    failure = DioExceptionType.connectionError;
    await submit();
    expect(auth.failureKey, 'auth_connection');
    expect(auth.isAuthenticated, isFalse);
    if (AppEnv.apiBaseUrl == 'http://127.0.0.1:8000/api/v1/masar') {
      expect(find.textContaining('127.0.0.1:8000'), findsOneWidget);
    } else if (AppEnv.demo) {
      expect(find.text(loc.tr('auth_connection')), findsOneWidget);
    }
    failure = DioExceptionType.badResponse;
    errorStatus = 401;
    await submit();
    expect(find.text(loc.tr('auth_credentials')), findsOneWidget);
    expect(find.textContaining('private server detail'), findsNothing);
    failure = null;
    response = {'token': 'fixture-session', 'token_type': 'Bearer'};
    await submit();
    expect(auth.isAuthenticated, isTrue);
    expect(auth.failed, isFalse);
    expect(auth.failureKey, isNull);
    expect(storage.token, 'fixture-session');
    expect(request.data,
        {'email_or_username': 'sender', 'password': 'passphrase'});
  });

  testWidgets('account fields survive keyboard and layout changes',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    final loc = AppLocaleController();
    // Keep the cached asset future inside this widget test's clock.
    addTearDown(() => rootBundle.evict('assets/translations/en.json'));
    await loc.load(const Locale('en'));
    await tester
        .pumpWidget(MaterialApp(home: LoginScreen(auth: auth, loc: loc)));
    await tester.enterText(find.byType(TextFormField).first, 'sender');
    tester.view.physicalSize = const Size(320, 680);
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(find.text('sender'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'passphrase');
    final submit = find.byType(FilledButton);
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(auth.isAuthenticated, isTrue);
    expect(request.data['email_or_username'], 'sender');
  });

  test('Registration accepts a Masar session only after saving its token',
      () async {
    if (!auth.canRegister) {
      await auth.register('Test', 'test@example.com', 'password');
      expect(auth.failed, isTrue);
      expect(auth.isAuthenticated, isFalse);
      return;
    }
    storage.token = 'old-session';
    response = {'token': 'new-session', 'token_type': 'Bearer'};
    await auth.register('Test', 'test@example.com', 'password');
    expect(request.path, ApiEndpoints.register);
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(auth.isAuthenticated, isTrue);
    expect(storage.token, 'new-session');
  });

  for (final language in ['en', 'ar']) {
    testWidgets('account forms in $language', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      await loc.load(Locale(language));
      await tester.pumpWidget(MaterialApp(
          home: Directionality(
              textDirection: loc.textDirection,
              child: LoginScreen(auth: auth, loc: loc))));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('required')), findsNWidgets(2));
      if (!auth.canRegister) {
        expect(find.text(loc.tr('auth_new')), findsNothing);
        expect(find.text(loc.tr('auth_unavailable')), findsOneWidget);
        expect(find.byType(TextFormField), findsNWidgets(2));
        expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
            isNotNull);
        return;
      }
      await tester.tap(find.text(loc.tr('auth_new')));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(4));
      final fields = find.byType(TextFormField);
      final button = find.byType(FilledButton);
      Future<void> submit() async {
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tester.enterText(fields.at(0), 'م' * 101);
      await tester.enterText(fields.at(1), '${'x' * 244}@example.com');
      await tester.enterText(fields.at(2), 'test123');
      await tester.enterText(fields.at(3), 'test123');
      await submit();
      for (final key in [
        'auth_name_length',
        'auth_email_length',
        'auth_password_length',
      ]) {
        expect(loc.tr(key), isNot(key));
        expect(find.text(loc.tr(key)), findsOneWidget);
      }
      expect(auth.isAuthenticated, isFalse);

      await tester.enterText(fields.at(0), ' ${'م' * 100} ');
      await tester.enterText(fields.at(1), 'missing-domain');
      await tester.enterText(fields.at(2), 'x' * 73);
      await tester.enterText(fields.at(3), 'x' * 73);
      await submit();
      expect(find.text(loc.tr('auth_name_length')), findsNothing);
      expect(find.text(loc.tr('auth_invalid')), findsOneWidget);
      expect(find.text(loc.tr('auth_password_length')), findsOneWidget);
      expect(auth.isAuthenticated, isFalse);

      await tester.enterText(fields.at(0), ' Test ');
      await tester.enterText(fields.at(1), 'test@example.com');
      final validPassword = language == 'en' ? ' 123456 ' : 'x' * 72;
      await tester.enterText(fields.at(2), validPassword);
      await tester.enterText(fields.at(3), 'different');
      await submit();
      expect(find.text(loc.tr('auth_mismatch')), findsOneWidget);
      await tester.enterText(fields.at(3), validPassword);
      failure = DioExceptionType.badResponse;
      for (final rejected in {
        503: 'auth_unavailable',
        422: 'auth_registration_invalid'
      }.entries) {
        errorStatus = rejected.key;
        await submit();
        expect(find.text(loc.tr(rejected.value)).hitTestable(), findsOneWidget);
        expect(find.text('test@example.com'), findsOneWidget);
        expect(find.text(loc.tr('auth_created')), findsNothing);
        expect(auth.isAuthenticated, isFalse);
        expect(storage.token, isNull);
      }
      failure = null;
      response = {'success': true};
      await submit();
      expect(request.path, ApiEndpoints.register);
      expect(request.data, {
        'name': 'Test',
        'email': 'test@example.com',
        'password': validPassword,
        'password_confirmation': validPassword
      });
      expect(find.text(loc.tr('auth_created')), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(auth.isAuthenticated, isFalse);
    });
  }
}
