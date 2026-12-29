import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../data/cash_checkout.dart';

/// Pinned checkout controls. Updating the clock never rebuilds the form.
class CheckoutActionBar extends StatefulWidget {
  const CheckoutActionBar({
    required this.loc,
    required this.price,
    required this.submitted,
    required this.busy,
    required this.onExpireRefresh,
    required this.action,
    this.warnOnly = false,
    super.key,
  });

  final AppLocaleController loc;
  final CheckoutPrice? price;
  final bool submitted, busy, warnOnly;
  final VoidCallback onExpireRefresh;
  final Widget action;

  @override
  State<CheckoutActionBar> createState() => _CheckoutActionBarState();
}

class _CheckoutActionBarState extends State<CheckoutActionBar>
    with WidgetsBindingObserver {
  Timer? _tick;
  int? _seconds;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncClock();
  }

  @override
  void didUpdateWidget(CheckoutActionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.price != widget.price ||
        oldWidget.submitted != widget.submitted ||
        oldWidget.busy != widget.busy) {
      _syncClock();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(_syncClock);
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _tick?.cancel();
    }
  }

  void _syncClock() {
    _tick?.cancel();
    final price = widget.price;
    // An uncertain submission must retry its original request, even after expiry.
    if (widget.submitted ||
        widget.busy ||
        price == null ||
        !price.amountSupported) {
      _seconds = null;
      return;
    }
    final remaining = price.expiresAt.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      _seconds = 0;
      return;
    }
    // Round up, then wake on the next displayed second, including the deadline.
    final seconds =
        (remaining.inMicroseconds / Duration.microsecondsPerSecond).ceil();
    _seconds = seconds;
    _tick = Timer(
        remaining - Duration(seconds: seconds - 1), () => setState(_syncClock));
  }

  @override
  void dispose() {
    _tick?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _status(int seconds) {
    final expired = seconds == 0;
    final time =
        "${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}";
    return Semantics(
      // Only expiry interrupts a screen reader.
      liveRegion: expired,
      child: Text(
        expired
            ? widget.loc.tr('checkout_expired')
            : widget.loc.tr('checkout_expires_in', params: {'time': time}),
        textAlign: TextAlign.center,
        style: TextStyle(
          color:
              expired ? Theme.of(context).colorScheme.error : PortalStyle.muted,
          fontFeatures: const [FontFeature.tabularFigures()],
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, BoxConstraints box) {
    final seconds = _seconds;
    final action = seconds == 0
        ? FilledButton(
            key: const ValueKey('checkout-refresh-price'),
            onPressed: widget.onExpireRefresh,
            style: FilledButton.styleFrom(
              backgroundColor: PortalStyle.ink,
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17)),
            ),
            child: Text(widget.loc.tr('checkout_refresh_price'),
                textAlign: TextAlign.center),
          )
        : widget.action;
    final compact = box.maxHeight < 300;
    Widget controls = action;
    if (seconds != null && (!widget.warnOnly || seconds <= 60)) {
      final status = seconds == 0 || compact
          ? _status(seconds)
          : Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                Text("${widget.loc.tr('total')} · ${widget.price!.total} OMR",
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                _status(seconds),
              ],
            );
      controls = compact && box.maxWidth >= 440
          ? Row(children: [
              Expanded(child: status),
              const SizedBox(width: 12),
              Expanded(child: action),
            ])
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [status, const SizedBox(height: 6), action],
            );
    }
    // With enlarged text and a tall keyboard, keep the button in view and
    // reserve room for the form. Extra lines can scroll above the action.
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: math.max(64, box.maxHeight / 2)),
      child: SingleChildScrollView(
        primary: false,
        reverse: true,
        padding:
            EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 4 : 10),
        child: controls,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold anchors this slot to the physical bottom. Including the keyboard
    // here also gives the form the correct remaining height.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: Colors.white,
        shape: const Border(top: BorderSide(color: Color(0xffe6e8ee))),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: double.infinity),
              child: LayoutBuilder(builder: _controls),
            ),
          ),
        ),
      ),
    );
  }
}
