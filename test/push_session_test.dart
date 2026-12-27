import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/account/data/push_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  final events = <(String, Object?)>[];

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    events.add((path, data));
    return {'id': 3};
  }
}

void main() {
  testWidgets('Push waits for opt-in, refreshes rotated tokens and stops on logout',
      (tester) async {
    const bridge = MethodChannel('masar/notifications');
    final messenger = tester.binding.defaultBinaryMessenger;
    final api = _Api();
    final loc = AppLocaleController();
    final session = PushSession(api, loc);
    final methods = <String>[];
    var token = 'first';
    var enabled = false;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(bridge, (call) async {
      methods.add(call.method);
      switch (call.method) {
        case 'status':
          return enabled;
        case 'request':
        case 'token':
          return token;
        case 'allow':
          enabled = true;
          return true;
        case 'disable':
          enabled = false;
          return null;
        default:
          throw MissingPluginException();
      }
    });
    try {
      session.start();
      await tester.pump();
      expect(methods, ['status']);
      expect(api.events, isEmpty);
      await session.change(true);
      expect(enabled, isTrue);
      expect(api.events.single.$1, ApiEndpoints.devices);
      expect(api.events.single.$2, {
        'push_token': 'first',
        'platform': 'android',
        'locale': 'en',
      });
      token = 'second';
      session.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await tester.pump();
      expect((api.events.last.$2 as Map<String, dynamic>)['push_token'], 'second');
      await session.change(false);
      expect(enabled, isFalse);
      expect(api.events.last.$1, ApiEndpoints.removeDevice);
      await session.change(true);
      await PushSession.signOut(api);
      expect(enabled, isFalse);
      final before = api.events.length;
      session.refresh();
      await tester.pump();
      expect(api.events, hasLength(before));
    } finally {
      session.dispose();
      loc.dispose();
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(bridge, null);
    }
  });
}
