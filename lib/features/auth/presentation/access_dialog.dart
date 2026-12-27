import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/utils/oman_phone.dart';
import '../data/account_access.dart';

/// Email password recovery and signed-in SMS enrollment share presentation
/// only. The backend issues purpose-specific codes and validates ownership.
class AccessDialog extends StatefulWidget {
  const AccessDialog(this.loc, this.access,
      {this.initialEmail = '', this.phone, super.key});

  final AppLocaleController loc;
  final AccountAccess access;
  final String initialEmail;
  final String? phone;

  @override
  State<AccessDialog> createState() => _AccessDialogState();
}

class _AccessDialogState extends State<AccessDialog> {
  bool get recovery => widget.phone == null;
  late final first = TextEditingController(text: widget.initialEmail);
  final code = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  String? challenge, error;
  bool busy = false;

  @override
  void dispose() {
    first.dispose();
    code.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  String? validate() {
    if (challenge == null) {
      if (first.text.trim().isEmpty) return 'required';
      if (recovery &&
          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(first.text.trim())) {
        return 'auth_invalid';
      }
    } else {
      if (!RegExp(r'^\d{6}$').hasMatch(OmanPhone.digits(code.text.trim()))) {
        return 'access_code_length';
      }
      if (recovery) {
        final length = password.text.runes.length;
        if (length < 8 || length > 72 || password.text.trim().isEmpty) {
          return 'auth_password_length';
        }
        if (confirmation.text != password.text) return 'auth_mismatch';
      }
    }
    return null;
  }

  Future<void> submit() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      error = validate();
      busy = error == null;
    });
    if (!busy) return;
    try {
      final id = challenge;
      if (id == null) {
        challenge = await widget.access.request(
            recovery: recovery, value: first.text);
        if (mounted && !recovery) first.clear();
      } else {
        await widget.access.complete(id, OmanPhone.digits(code.text.trim()),
            password: recovery ? password.text : null);
        if (mounted) {
          Navigator.pop(context, recovery ? first.text.trim() : 'verified');
        }
      }
    } on AppException catch (e) {
      error = switch (e.statusCode) {
        422 when challenge != null => 'otp_expired',
        422 => recovery ? 'auth_invalid' : 'auth_credentials',
        429 => 'auth_throttled',
        409 => 'access_number_unavailable',
        _ => 'request_failed',
      };
    } on Exception {
      error = 'request_failed';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final sent = challenge != null;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(tr(recovery ? 'auth_forgot' : 'access_verify')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(recovery
              ? tr(sent ? 'access_reset_sent' : 'access_reset_help')
              : tr(sent ? 'access_sms_sent' : 'access_sms_help',
                  params: {'number': widget.phone!})),
          const SizedBox(height: 14),
          if (!sent)
            TextField(
              key: const ValueKey('access-contact'),
              controller: first,
              enabled: !busy,
              obscureText: !recovery,
              autocorrect: false,
              keyboardType: recovery ? TextInputType.emailAddress : null,
              textDirection: recovery ? TextDirection.ltr : null,
              decoration: InputDecoration(
                  labelText: tr(recovery ? 'auth_email' : 'password')),
            )
          else ...[
            TextField(
                key: const ValueKey('access-code'),
                controller: code,
                enabled: !busy,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                decoration: InputDecoration(labelText: tr('otp_code'))),
            if (recovery)
              for (final field in [password, confirmation]) ...[
                const SizedBox(height: 12),
                TextField(
                    controller: field,
                    enabled: !busy,
                    obscureText: true,
                    autocorrect: false,
                    decoration: InputDecoration(
                        labelText: tr(field == password
                            ? 'access_new_password'
                            : 'auth_confirm'))),
              ],
            TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                          error = challenge = null;
                          code.clear();
                          password.clear();
                          confirmation.clear();
                        }),
                child: Text(tr('access_restart'))),
          ],
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(tr(error!), style: TextStyle(
                  color: Theme.of(context).colorScheme.error)),
            ),
        ]),
        actions: [
          TextButton(
              onPressed: busy ? null : () => Navigator.pop(context),
              child: Text(tr('close'))),
          FilledButton(
              onPressed: busy ? null : submit,
              child: Text(tr(busy
                  ? 'loading'
                  : !sent
                      ? 'otp_send'
                      : recovery
                          ? 'access_reset'
                          : 'access_verify'))),
        ],
      ),
    );
  }
}
