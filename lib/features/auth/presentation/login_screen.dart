import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import "../../../core/network/api_endpoints.dart";
import "../../../core/theme/portal_style.dart";
import "../../../shared/widgets/portal_brand.dart";
import '../../../shared/widgets/language_toggle_button.dart';
import 'auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.auth, required this.loc, super.key});
  final AuthController auth;
  final AppLocaleController loc;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final account = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final confirmation = TextEditingController();
  bool signup = false;
  bool visible = false;
  String? notice;

  bool get available => !signup || ApiEndpoints.register.isNotEmpty;

  @override
  void dispose() {
    for (final field in [account, password, name, confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  void switchMode({bool created = false}) {
    final email = account.text.trim();
    form.currentState?.reset();
    password.clear();
    confirmation.clear();
    name.clear();
    account.text = created ? email : '';
    setState(() {
      visible = false;
      signup = !signup;
      notice = created ? 'auth_created' : null;
    });
  }

  Future<void> submit() async {
    final auth = widget.auth;
    if (auth.busy || !available || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => notice = null);
    if (signup) {
      await auth.register(name.text, account.text, password.text);
    } else {
      await auth.login(account.text, password.text);
    }
    if (!mounted || auth.isAuthenticated) return;
    if (auth.failed) {
      setState(() => notice = signup ? 'auth_failed' : 'login_failed');
    } else if (signup) {
      switchMode(created: true);
    }
  }

  Widget field(TextEditingController controller, String label, IconData icon,
      String hint,
      {bool secret = false, bool last = false}) {
    final tr = widget.loc.tr;
    final email = signup && controller == account;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ObjectKey(controller),
        controller: controller,
        enabled: available && !widget.auth.busy,
        obscureText: secret && !visible,
        enableSuggestions: !secret,
        autocorrect: false,
        keyboardType: email ? TextInputType.emailAddress : null,
        autofillHints: [hint],
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: last ? (_) => submit() : null,
        decoration: InputDecoration(
          labelText: tr(label),
          prefixIcon: Icon(icon, size: 21),
          suffixIcon: controller == password
              ? IconButton(
                  tooltip: tr(visible ? 'auth_hide' : 'auth_show'),
                  onPressed: () => setState(() => visible = !visible),
                  icon: Icon(visible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined),
                )
              : null,
        ),
        validator: (input) {
          final text = input ?? '';
          if ((secret ? text : text.trim()).isEmpty) return tr('required');
          if (email &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text.trim())) {
            return tr('auth_invalid');
          }
          if (controller == confirmation && text != password.text) {
            return tr('auth_mismatch');
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final busy = widget.auth.busy;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: PortalStyle.navy),
        child: SafeArea(
            child: Center(
                child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 14),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: PortalStyle.shadow),
            child: AutofillGroup(
                child: Form(
              key: form,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            const MasarOrb(size: 38),
                            const SizedBox(width: 10),
                            Flexible(
                                child: Text(tr('sub_brand'),
                                    style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w900))),
                          ]),
                          LanguageToggleButton(localeController: widget.loc),
                        ]),
                    const SizedBox(height: 26),
                    Text(tr(signup ? 'auth_create' : 'auth_welcome'),
                        style: const TextStyle(
                            fontSize: 25, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 20),
                    if (!available || notice != null)
                      Semantics(
                          liveRegion: true,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                                tr(!available ? 'auth_unavailable' : notice!),
                                style: TextStyle(
                                    color: !available ||
                                            notice == 'auth_created'
                                        ? PortalStyle.blue
                                        : Theme.of(context).colorScheme.error)),
                          )),
                    if (signup)
                      field(name, 'name', Icons.person_outline,
                          AutofillHints.name),
                    field(
                        account,
                        signup ? 'auth_email' : 'auth_id',
                        Icons.alternate_email,
                        signup ? AutofillHints.email : AutofillHints.username),
                    field(
                        password,
                        'password',
                        Icons.lock_outline,
                        signup
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                        secret: true,
                        last: !signup),
                    if (signup)
                      field(confirmation, 'auth_confirm', Icons.lock_outline,
                          AutofillHints.newPassword,
                          secret: true, last: true),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: PortalStyle.ink),
                      onPressed: busy || !available ? null : submit,
                      child: busy
                          ? SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                  color: PortalStyle.blue,
                                  strokeWidth: 2,
                                  semanticsLabel: tr('loading')))
                          : Text(tr(signup ? 'auth_create' : 'login')),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                        onPressed: busy ? null : () => switchMode(),
                        child: Text(tr(signup ? 'auth_existing' : 'auth_new'),
                            textAlign: TextAlign.center)),
                  ]),
            )),
          ),
        ))),
      ),
    );
  }
}
