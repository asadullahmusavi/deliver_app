import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

/// Android keeps only an opt-in marker. The session bearer stays in Flutter,
/// and neither the FCM token nor the account is persisted by this controller.
class PushSession extends ChangeNotifier with WidgetsBindingObserver {
  PushSession(this.client, this.loc);

  static const _bridge = MethodChannel('masar/notifications');
  static final _sessions = Expando<PushSession>();
  static PushSession? of(ApiClient client) => _sessions[client];

  final ApiClient client;
  final AppLocaleController loc;
  bool supported = false;
  bool active = false;
  bool busy = false;
  String? error;
  bool _closed = false;
  bool _removePending = false;
  bool _refreshPending = false;

  void start() {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _sessions[client] = this;
    WidgetsBinding.instance.addObserver(this);
    loc.addListener(refresh);
    _bridge.setMethodCallHandler((call) async {
      if (call.method == 'refresh') refresh();
    });
    refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  void retry() {
    if (_removePending || active) {
      refresh();
    } else {
      unawaited(change(true));
    }
  }

  void refresh() {
    if (_closed) return;
    if (busy) {
      _refreshPending = true;
      return;
    }
    unawaited(_sync());
  }

  Future<void> change(bool enabled) => _sync(enable: enabled);

  Future<void> _sync({bool? enable}) async {
    if (_closed || busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final optedIn = await _bridge.invokeMethod<bool>('status');
      if (_closed || optedIn == null) return;
      supported = true;
      active = optedIn;
      if (enable == false || (_removePending && enable == null)) {
        await _bridge.invokeMethod<void>('disable');
        if (_closed) return;
        active = false;
        _removePending = true;
        await client.postJson(ApiEndpoints.removeDevice);
        _removePending = false;
        return;
      }
      if (!active && enable != true) return;
      final token = await _bridge.invokeMethod<String>(
          enable == true ? 'request' : 'token');
      if (_closed) return;
      if (token == null || token.isEmpty) {
        throw const FormatException('Missing device token');
      }
      final result = await client.postJson(ApiEndpoints.devices, data: {
        'platform': 'android',
        'push_token': token,
        'locale': loc.locale.languageCode,
      });
      if (_closed) return;
      if (result['id'] == null) {
        throw const FormatException('Missing device registration');
      }
      if (!active) {
        active = await _bridge.invokeMethod<bool>('allow') == true;
        if (!active) throw const FormatException('Consent not saved');
      }
      _removePending = false;
    } on MissingPluginException {
      supported = false;
    } on PlatformException catch (e) {
      error = e.code == 'denied' ? 'push_denied' : 'push_retry';
    } on Exception {
      error = _removePending ? 'push_offline' : 'push_retry';
    } finally {
      busy = false;
      if (!_closed) {
        notifyListeners();
        if (_refreshPending) {
          _refreshPending = false;
          refresh();
        }
      }
    }
  }

  static Future<void> signOut(ApiClient client) async {
    final session = of(client);
    if (session == null) return;
    session._closed = true;
    try {
      await _bridge.invokeMethod<void>('disable')
          .timeout(const Duration(seconds: 2));
    } on Exception {
      // Logout must still revoke the remote session when Firebase is offline.
    }
  }

  @override
  void dispose() {
    _closed = true;
    if (of(client) == this) {
      _sessions[client] = null;
      _bridge.setMethodCallHandler(null);
      WidgetsBinding.instance.removeObserver(this);
      loc.removeListener(refresh);
    }
    super.dispose();
  }
}
