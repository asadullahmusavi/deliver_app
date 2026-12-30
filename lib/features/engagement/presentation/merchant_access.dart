import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/live_scope.dart';

/// Only an explicit null status means the customer has never applied.
/// A missing endpoint, invalid response or timeout must never offer signup.
enum MerchantAccess {
  loading,
  unavailable,
  none,
  pending,
  approved,
  rejected;

  static MerchantAccess parse(Map<String, dynamic> data) {
    if (!data.containsKey('status')) return unavailable;
    return switch (data['status']) {
      null => none,
      'approved' => approved,
      'pending' => pending,
      'rejected' => rejected,
      _ => unavailable,
    };
  }

  String get label => 'merchant_state_$name';
  bool get canApply => this == none || this == rejected;
  bool get editable => canApply || this == pending;
}

/// One request per session across the navigator, including dialogs and checkout.
class MerchantSession extends StatefulWidget {
  const MerchantSession({required this.child, super.key});
  final Widget child;
  @override
  State<MerchantSession> createState() => _MerchantSessionState();
}

class _MerchantSessionState extends State<MerchantSession>
    with WidgetsBindingObserver {
  ApiClient? client;
  MerchantAccess access = MerchantAccess.loading;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = LiveScope.maybeOf(context);
    if (identical(client, next)) return;
    client = next;
    access = MerchantAccess.loading;
    refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  Future<void> refresh() async {
    // Discard delayed replies after a submission, logout or account switch.
    final request = ++generation;
    final api = client;
    if (api == null) return;
    MerchantAccess result;
    try {
      result = MerchantAccess.parse(
          await api.getJson(ApiEndpoints.merchantApplications));
    } catch (_) {
      result = MerchantAccess.unavailable;
    }
    if (!mounted || request != generation) return;
    if (result == MerchantAccess.unavailable &&
        (access == MerchantAccess.approved ||
            access == MerchantAccess.pending)) {
      return;
    }
    setState(() => access = result);
  }

  void submitted(MerchantAccess value) {
    generation++;
    setState(() => access = value);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MerchantScope(
      access: client == null ? null : access,
      refresh: refresh,
      submitted: submitted,
      child: widget.child);
}

class MerchantScope extends InheritedWidget {
  const MerchantScope(
      {required this.access,
      required this.refresh,
      required this.submitted,
      required super.child,
      super.key});
  final MerchantAccess? access;
  final VoidCallback refresh;
  final ValueChanged<MerchantAccess> submitted;

  static MerchantScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MerchantScope>();
  @override
  bool updateShouldNotify(MerchantScope oldWidget) =>
      oldWidget.access != access;
}

/// Pair color with text and an icon so state is visible without color vision.
class MerchantBadge extends StatelessWidget {
  const MerchantBadge(this.loc, this.access, {super.key});
  final AppLocaleController loc;
  final MerchantAccess access;

  @override
  Widget build(BuildContext context) {
    final (background, ink, icon) = switch (access) {
      MerchantAccess.approved => (
          0xffdcfce7,
          0xff166534,
          Icons.check_circle_outline
        ),
      MerchantAccess.pending => (0xfffef3c7, 0xff854d0e, Icons.schedule),
      MerchantAccess.rejected => (0xffffe4e6, 0xff9f1239, Icons.info_outline),
      _ => (0xffeff6ff, 0xff1e40af, Icons.storefront_outlined),
    };
    return Semantics(
        liveRegion: true,
        child: Container(
            decoration: BoxDecoration(
                color: Color(background),
                borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 16, color: Color(ink)),
              const SizedBox(width: 5),
              Flexible(
                  child: Text(loc.tr(access.label),
                      style: TextStyle(
                          fontSize: 12,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: Color(ink)))),
            ])));
  }
}
