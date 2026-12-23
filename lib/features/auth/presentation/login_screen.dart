import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../../shared/widgets/language_toggle_button.dart';
import 'auth_controller.dart';
import 'delivery_art.dart';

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
          fillColor: const Color(0xFFF8FAFE),
          prefixIcon: Icon(icon, size: 20),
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
    final loc = widget.loc;
    return Scaffold(
      backgroundColor: PortalStyle.mist,
      body: SafeArea(child: LayoutBuilder(builder: (context, bounds) {
        final wide = bounds.maxWidth >= 860;
        final compact = bounds.maxHeight < 620 || signup;
        final panel = _panel(context, wide);
        return Center(
            child: SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 32 : 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 960 : 440),
            child: Column(children: [
              Row(children: [
                Expanded(
                    child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: PortalWordmark(loc)))),
                const SizedBox(width: 12),
                LanguageToggleButton(localeController: loc),
              ]),
              SizedBox(height: wide ? 22 : 14),
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: PortalStyle.shadow),
                child: wide
                    ? Stack(children: [
                        const PositionedDirectional(
                            start: 0,
                            top: 0,
                            bottom: 0,
                            child: SizedBox(width: 370, child: DeliveryArt())),
                        Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 370),
                            child: panel)
                      ])
                    : Column(children: [
                        if (!compact)
                          const SizedBox(
                              height: 136,
                              width: double.infinity,
                              child: DeliveryArt()),
                        panel
                      ]),
              ),
            ]),
          ),
        ));
      })),
    );
  }

  Widget _panel(BuildContext context, bool wide) {
    final tr = widget.loc.tr;
    final busy = widget.auth.busy;
    return Padding(
      padding: wide
          ? const EdgeInsets.fromLTRB(46, 56, 46, 38)
          : const EdgeInsets.fromLTRB(22, 24, 22, 12),
      child: AutofillGroup(
          child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(tr(signup ? 'auth_create' : 'auth_welcome'),
                      style: TextStyle(
                          fontSize: wide ? 32 : 26,
                          height: 1.25,
                          fontWeight: FontWeight.w900,
                          color: PortalStyle.ink)),
                  if (!signup) ...[
                    const SizedBox(height: 6),
                    Text(tr('auth_intro'),
                        style: const TextStyle(
                            fontSize: 14, color: PortalStyle.muted)),
                  ],
                  const SizedBox(height: 24),
                  if (!available || notice != null) _notice(context),
                  if (signup)
                    field(
                        name, 'name', Icons.person_outline, AutofillHints.name),
                  field(
                      account,
                      signup ? 'auth_email' : 'auth_id',
                      Icons.mail_outline_rounded,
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
                  const SizedBox(height: 4),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: PortalStyle.ink,
                        minimumSize: const Size(48, 54)),
                    onPressed: busy || !available ? null : submit,
                    child: busy
                        ? SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                                color: PortalStyle.blue,
                                strokeWidth: 2,
                                semanticsLabel: tr('loading')))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                Flexible(
                                    child: Text(
                                        tr(signup ? 'auth_create' : 'login'),
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800))),
                                const SizedBox(width: 10),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 19),
                              ]),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                      onPressed: busy ? null : () => switchMode(),
                      child: Text(tr(signup ? 'auth_existing' : 'auth_new'),
                          textAlign: TextAlign.center)),
                ],
              ))),
    );
  }

  Widget _notice(BuildContext context) {
    final info = !available || notice == 'auth_created';
    final color = info ? PortalStyle.ink : Theme.of(context).colorScheme.error;
    return Semantics(
        liveRegion: true,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: info ? PortalStyle.mist : color.withValues(alpha: 0.06)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(
                info ? Icons.info_outline_rounded : Icons.error_outline_rounded,
                size: 19,
                color: info ? PortalStyle.blue : color),
            const SizedBox(width: 9),
            Expanded(
                child: Text(
                    widget.loc.tr(!available ? 'auth_unavailable' : notice!),
                    style: TextStyle(color: color, fontSize: 13))),
          ]),
        ));
  }
}
