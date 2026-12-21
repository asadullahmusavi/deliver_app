import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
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
  final account = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    account.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(alignment: AlignmentDirectional.centerEnd,
                        child: LanguageToggleButton(localeController: widget.loc)),
                    const SizedBox(height: 32),
                    Text(tr('app_name'), style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 24),
                    TextField(
                      controller: account,
                      autofillHints: const [AutofillHints.username],
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: tr('account')),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(labelText: tr('password')),
                    ),
                    if (widget.auth.failed) Text(tr('login_failed')),
                    const SizedBox(height: 20),
                    ListenableBuilder(
                      listenable: Listenable.merge([account, password]),
                      builder: (context, _) => FilledButton(
                        onPressed: widget.auth.busy || account.text.trim().isEmpty ||
                                password.text.isEmpty
                            ? null
                            : () => widget.auth.login(account.text, password.text),
                        child: Text(tr(widget.auth.busy ? 'loading' : 'login')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
