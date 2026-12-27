import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/oman_phone.dart';
import 'auth_controller.dart';

/// A challenge is local to this sign-in attempt. Only successful verification
/// can start a portal session, even if the number is unknown to the server.
class PhoneLogin extends StatefulWidget {
  const PhoneLogin({
    required this.loc,
    required this.auth,
    required this.onBack,
    super.key,
  });
  final AppLocaleController loc;
  final AuthController auth;
  final VoidCallback onBack;

  @override
  State<PhoneLogin> createState() => _PhoneLoginState();
}

class _PhoneLoginState extends State<PhoneLogin> {
  final phone = TextEditingController();
  final code = TextEditingController();
  String? challengeId;
  String? error;
  String? lastNumber;
  Timer? countdown;
  int remaining = 0;

  @override
  void dispose() {
    countdown?.cancel();
    phone.dispose();
    code.dispose();
    super.dispose();
  }

  bool get waiting =>
      remaining > 0 && OmanPhone.local(phone.text) == lastNumber;

  Future<void> submit() async {
    final auth = widget.auth;
    final id = challengeId;
    if (auth.busy || (id == null && waiting)) return;
    FocusScope.of(context).unfocus();
    final number = OmanPhone.local(phone.text);
    if (number == null) {
      setState(() => error = 'eight_digits');
      return;
    }
    if (id != null && code.text.length != 6) {
      setState(() => error = 'otp_six');
      return;
    }
    setState(() => error = null);
    if (id != null) {
      await auth.verifyOtp(id, OmanPhone.digits(code.text));
      if (mounted && auth.failed) {
        setState(() => error = auth.failureKey ?? 'otp_verify_problem');
      }
      return;
    }

    final challenge = await auth.requestOtp('+968$number');
    if (!mounted) return;
    if (challenge == null) {
      setState(() => error = auth.failureKey ?? 'otp_problem');
      return;
    }
    countdown?.cancel();
    setState(() {
      challengeId = challenge.id;
      lastNumber = number;
      remaining = challenge.resendAfter;
    });
    if (remaining > 0) {
      countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => remaining--);
        if (remaining == 0) timer.cancel();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final verify = challengeId != null;
    return ListenableBuilder(
      listenable: widget.auth,
      builder: (context, _) {
        final busy = widget.auth.busy;
        final disabled = busy || (!verify && waiting);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('otp_login'),
                style: const TextStyle(
                    color: PortalStyle.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 26)),
            const SizedBox(height: 8),
            Text(tr(verify ? 'otp_hint' : 'otp_help'),
                style: const TextStyle(color: PortalStyle.muted)),
            const SizedBox(height: 24),
            TextField(
              key: ValueKey(verify),
              enabled: !busy,
              controller: verify ? code : phone,
              textDirection: TextDirection.ltr,
              keyboardType: verify ? TextInputType.number : TextInputType.phone,
              autofillHints: [
                verify
                    ? AutofillHints.oneTimeCode
                    : AutofillHints.telephoneNumberNational
              ],
              inputFormatters: verify
                  ? [
                      FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
                      LengthLimitingTextInputFormatter(6),
                    ]
                  : [OmanPhone.formatter],
              onChanged: (_) => setState(() => error = null),
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                labelText: tr(verify ? 'otp_code' : 'phone'),
                prefixIcon: verify
                    ? const Icon(Icons.sms_outlined)
                    : const Center(
                        widthFactor: 1.6,
                        child: Text('+968', textDirection: TextDirection.ltr)),
                errorText: error == null ? null : tr(error!),
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: PortalStyle.ink,
                  minimumSize: const Size(48, 54)),
              onPressed: disabled ? null : submit,
              child: Text(busy
                  ? tr('loading')
                  : verify
                      ? tr('otp_check')
                      : waiting
                          ? tr('otp_wait', params: {'n': '$remaining'})
                          : tr('otp_send')),
            ),
            if (verify)
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                          challengeId = null;
                          code.clear();
                          error = null;
                        }),
                child: Text(tr('otp_change'), textAlign: TextAlign.center),
              ),
            TextButton.icon(
              icon: const Icon(Icons.lock_outline),
              onPressed: busy ? null : widget.onBack,
              label: Text(tr('email_login')),
            ),
          ],
        );
      },
    );
  }
}
