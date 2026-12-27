import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../engagement/presentation/merchant_fields.dart';
import '../data/account_access.dart';
import '../data/demo_auth_repository.dart';
import 'access_dialog.dart';

import 'auth_controller.dart';
import 'delivery_art.dart';
import 'phone_login.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen(
      {required this.auth, required this.loc, this.demo = false, super.key});
  final bool demo;
  final AuthController auth;
  final AppLocaleController loc;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final noticeKey = GlobalKey();
  final account = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final mobile = TextEditingController();
  final scroll = ScrollController();
  var preferences = MerchantPreferences();
  bool personal = false;
  final confirmation = TextEditingController();
  AccessOptions? options;
  bool unavailable = false;
  bool signup = false;
  bool phone = false;
  bool visible = false;
  String? notice;

  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      _fillDemo();
    } else {
      checkAccess();
    }
  }

  Future<void> checkAccess() async {
    final access = widget.auth.access;
    if (access == null) return;
    if (unavailable) setState(() => unavailable = false);
    try {
      final result = await access.options();
      if (mounted) setState(() => options = result);
    } on Exception {
      if (mounted) setState(() => unavailable = true);
    }
  }

  Future<void> recover() async {
    final access = widget.auth.access;
    if (access == null) return;
    final entered = account.text.trim();
    final email = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AccessDialog(widget.loc, access,
          initialEmail: entered.contains('@') ? entered : ''),
    );
    if (!mounted || email == null) return;
    account.text = email;
    password.clear();
    setState(() => notice = 'auth_reset_done');
  }

  void _fillDemo() {
    account.text = DemoAuthRepository.username;
    password.text = DemoAuthRepository.password;
    visible = false;
    notice = null;
  }

  @override
  void dispose() {
    scroll.dispose();
    for (final field in [account, password, name, mobile, confirmation]) {
      field.dispose();
    }
    super.dispose();
  }

  void switchMode({String? created}) {
    FocusScope.of(context).unfocus();
    final email = account.text.trim();
    form.currentState?.reset();
    password.clear();
    confirmation.clear();
    name.clear();
    mobile.clear();
    preferences = MerchantPreferences();
    personal = false;
    account.text = created != null || signup ? email : '';
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      visible = false;
      signup = !signup;
      notice = created;
    });
  }

  Future<void> submit() async {
    final auth = widget.auth;
    if (auth.busy || (signup && !auth.canRegister)) return;
    final invalid = form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      final first = invalid.first;
      await WidgetsBinding.instance.endOfFrame;
      if (first.mounted) {
        await Scrollable.ensureVisible(first.context, alignment: .25);
      }
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => notice = null);
    String? applicationNotice;
    if (signup) {
      final result = await auth.register(name.text, account.text, password.text,
          phone: mobile.text,
          locale: widget.loc.locale.languageCode,
          merchant: personal ? null : preferences.toJson());
      if (!mounted) return;
      if (result != null && !personal) {
        applicationNotice = result.merchantPending
            ? 'merchant_pending'
            : 'auth_merchant_unconfirmed';
        if (result.signedIn) {
          final wide = PortalStyle.sidePanel(MediaQuery.sizeOf(context));
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.fromLTRB(
                  12, 8, 12, wide ? PortalStyle.dockSpace : 12),
              content: Text(widget.loc.tr(applicationNotice))));
        }
      }
    } else {
      await auth.login(account.text, password.text);
    }
    if (!mounted || auth.isAuthenticated) return;
    if (auth.failed) {
      setState(() => notice = widget.demo
          ? 'auth_demo_error'
          : auth.failureKey ?? (signup ? 'auth_failed' : 'login_failed'));
    } else if (signup) {
      switchMode(
          created: applicationNotice == null
              ? 'auth_created'
              : applicationNotice == 'merchant_pending'
                  ? 'auth_merchant_created'
                  : applicationNotice);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final message = noticeKey.currentContext;
      if (message != null) Scrollable.ensureVisible(message, alignment: .2);
    });
  }

  Widget field(TextEditingController controller, String label, IconData icon,
      String hint,
      {bool secret = false, bool last = false}) {
    final tr = widget.loc.tr;
    final email = signup && controller == account;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ExcludeSemantics(
            child: Text(tr(label),
                style: const TextStyle(
                    color: PortalStyle.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700))),
        const SizedBox(height: 7),
        Semantics(
            label: tr(label),
            child: TextFormField(
              key: ObjectKey(controller),
              controller: controller,
              enabled: !widget.auth.busy,
              obscureText: secret && !visible,
              enableSuggestions: !secret,
              autocorrect: false,
              keyboardType: email ? TextInputType.emailAddress : null,
              autofillHints: widget.demo ? null : [hint],
              textInputAction:
                  last ? TextInputAction.done : TextInputAction.next,
              onFieldSubmitted: last ? (_) => submit() : null,
              decoration: InputDecoration(
                hintText: tr(secret ? 'auth_password_hint' : label),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 17, horizontal: 14),
                errorMaxLines: 2,
                prefixIconColor: PortalStyle.muted,
                suffixIconColor: PortalStyle.muted,
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFD7DFED))),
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
                final value = input ?? '';
                final text = secret ? value : value.trim();
                if (text.isEmpty || (signup && text.trim().isEmpty)) {
                  return tr('required');
                }
                if (!signup) return null;
                // Match Laravel's character counts and preserve password spaces.
                final length = text.runes.length;
                if (email && length > 255) return tr('auth_email_length');
                if (email &&
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                  return tr('auth_invalid');
                }
                if (controller == password && (length < 8 || length > 72)) {
                  return tr('auth_password_length');
                }
                if (controller == confirmation && text != password.text) {
                  return tr('auth_mismatch');
                }
                return null;
              },
            ))
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final wide = MediaQuery.sizeOf(context).width >= 560;
    return Scaffold(
      backgroundColor: wide ? PortalStyle.mist : Colors.white,
      body: SafeArea(
          top: wide || signup,
          child: Align(
              alignment: wide ? Alignment.center : Alignment.topCenter,
              child: SingleChildScrollView(
                controller: scroll,
                padding: EdgeInsets.symmetric(vertical: wide ? 32 : 0),
                child: Container(
                  constraints: BoxConstraints(
                      maxWidth: wide ? (signup ? 652 : 456) : double.infinity),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(wide ? 28 : 0),
                      boxShadow: wide ? PortalStyle.shadow : null),
                  child: Column(children: [
                    if (!signup)
                      LoginBanner(
                          loc: loc,
                          compact:
                              MediaQuery.viewInsetsOf(context).bottom > 0 ||
                                  MediaQuery.sizeOf(context).height < 650,
                          wide: wide),
                    _panel(context, wide),
                  ]),
                ),
              ))),
    );
  }

  Widget _panel(BuildContext context, bool wide) {
    final tr = widget.loc.tr;
    final busy = widget.auth.busy;
    final padding = signup
        ? EdgeInsets.all(wide ? 24 : 18)
        : wide
            ? const EdgeInsets.fromLTRB(38, 16, 38, 32)
            : const EdgeInsets.fromLTRB(24, 16, 24, 24);
    if (phone) {
      return Padding(
        padding: padding,
        child: PhoneLogin(
          loc: widget.loc,
          auth: widget.auth,
          onBack: () => setState(() => phone = false),
        ),
      );
    }
    return Padding(
      padding: padding,
      child: AutofillGroup(
          child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (signup)
                    _signupHeader(busy)
                  else
                    Row(children: [
                      Expanded(
                          child: Text(tr('auth_welcome'),
                              style: TextStyle(
                                  fontSize: wide ? 32 : 26,
                                  height: 1.25,
                                  fontWeight: FontWeight.w900,
                                  color: PortalStyle.ink))),
                      if (widget.demo || kDebugMode)
                        Flexible(child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                                color: const Color(0xFFFFF3DC),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(widget.demo ? tr('demo_tag') : AppEnv.endpointLabel,
                                style: const TextStyle(
                                    color: Color(0xFF914409),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)))),
                    ]),
                  if (!signup) ...[
                    const SizedBox(height: 6),
                    Text(tr('auth_signin'),
                        style: const TextStyle(
                            fontSize: 14, color: PortalStyle.muted)),
                  ],
                  SizedBox(height: signup ? 8 : 24),
                  if (notice != null) _notice(context),
                  if (signup && notice != null &&
                      const {'auth_timeout', 'auth_connection', 'auth_server',
                        'auth_storage', 'auth_failed', 'auth_registration_invalid',
                        'auth_email_rejected', 'auth_response'}.contains(notice))
                    TextButton(
                      onPressed: busy ? null : () => switchMode(),
                      child: Text(tr('auth_check_account')),
                    ),
                  if (signup) ...[
                    AbsorbPointer(
                      absorbing: busy,
                      child: ExcludeFocus(
                          excluding: busy,
                          child: MerchantFields(
                            widget.loc,
                            name: name,
                            phone: mobile,
                            preferences: preferences,
                            personal: personal,
                            next: true,
                          )),
                    ),
                    if (!personal) ...[
                      const Divider(height: 32),
                      Text(tr('auth_signin_details'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 17)),
                    ],
                    const SizedBox(height: 14),
                  ],
                  field(
                      account,
                      signup
                          ? 'auth_email'
                          : widget.demo
                              ? 'auth_user'
                              : 'auth_id',
                      signup
                          ? Icons.mail_outline_rounded
                          : Icons.person_outline_rounded,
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
                    onPressed: busy ? null : submit,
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
                                        tr(!signup
                                            ? 'login'
                                            : personal
                                                ? 'auth_create'
                                                : 'auth_apply'),
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800))),
                                const SizedBox(width: 10),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 19),
                              ]),
                  ),
                  const SizedBox(height: 10),
                  if (widget.demo)
                    ListenableBuilder(
                        listenable: Listenable.merge([account, password]),
                        builder: (context, _) => Visibility(
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            visible: account.text !=
                                    DemoAuthRepository.username ||
                                password.text != DemoAuthRepository.password,
                            child: TextButton(
                                onPressed: busy
                                    ? null
                                    : () {
                                        form.currentState?.reset();
                                        setState(_fillDemo);
                                      },
                                child: Text(tr('auth_reset')))))
                  else if (widget.auth.canRegister && options?.registration == true)
                    TextButton(
                        onPressed: busy ? null : () => switchMode(),
                        child: Text(tr(signup ? 'auth_existing' : 'auth_new'),
                            textAlign: TextAlign.center))
                  else if (unavailable)
                    TextButton.icon(
                      icon: const Icon(Icons.refresh),
                      onPressed: busy ? null : checkAccess,
                      label: Text(tr('auth_check_options')),
                    )
                  else if (widget.auth.canRegister && options == null)
                    const LinearProgressIndicator()
                  else
                    Text(tr('auth_unavailable'),
                        style: const TextStyle(color: PortalStyle.muted),
                        textAlign: TextAlign.center),
                  if (!signup && options?.recovery == true)
                    TextButton(
                        onPressed: busy ? null : recover,
                        child: Text(tr('auth_forgot'))),
                  if (AppEnv.phoneLogin && !signup && !widget.demo &&
                      (AppEnv.hosted ? options?.sms == true : options?.sms != false))
                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () {
                              password.clear();
                              setState(() {
                                visible = false;
                                notice = null;
                                phone = true;
                              });
                            },
                      icon: const Icon(Icons.phone_android_rounded),
                      label: Text(tr('otp_login')),
                    ),
                ],
              ))),
    );
  }

  Widget _signupHeader(bool busy) {
    final loc = widget.loc;
    final tr = loc.tr;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Semantics(
            header: true,
            child: Text(tr(personal ? 'auth_create' : 'merchant_title'),
                style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 19))),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
          TextButton(
            key: const ValueKey('registration-mode'),
            onPressed: busy
                ? null
                : () => setState(() {
                      personal = !personal;
                      notice = null;
                    }),
            child: Text(tr(personal ? 'merchant_title' : 'auth_personal')),
          ),
          IconButton(
            tooltip: loc.isArabic ? 'English' : 'العربية',
            onPressed: busy ? null : loc.toggleLocale,
            icon: const Icon(Icons.translate_rounded, size: 20),
          ),
        ]),
      ],
    );
  }

  String _noticeText() {
    final tr = widget.loc.tr;
    if (kDebugMode && notice == 'auth_connection') {
      final api = Uri.tryParse(AppEnv.apiBaseUrl);
      if (api != null && (api.host == '127.0.0.1' || api.host == 'localhost')) {
        return tr('auth_local_connection',
            params: {'address': '${api.host}:${api.port}'});
      }
    }
    return tr(notice!);
  }

  Widget _notice(BuildContext context) {
    final info = notice == 'auth_created' ||
        notice == 'auth_merchant_created' || notice == 'auth_reset_done';
    final color = info ? PortalStyle.ink : Theme.of(context).colorScheme.error;
    return Semantics(
        key: noticeKey,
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
                child: Text(_noticeText(),
                    style: TextStyle(color: color, fontSize: 13))),
          ]),
        ));
  }
}
