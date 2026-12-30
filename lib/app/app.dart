import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/config/env.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/network/api_client.dart';
import '../core/network/live_scope.dart';
import '../core/storage/token_storage.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_repository_impl.dart';
import '../features/auth/data/demo_auth_repository.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../shell/app_shell.dart';
import '../features/engagement/presentation/merchant_access.dart';

class DeliveryPortalApp extends StatefulWidget {
  const DeliveryPortalApp({required this.localeController, super.key});
  final AppLocaleController localeController;

  @override
  State<DeliveryPortalApp> createState() => _DeliveryPortalAppState();
}

class _DeliveryPortalAppState extends State<DeliveryPortalApp> {
  final storage = TokenStorage();
  final navigator = GlobalKey<NavigatorState>();
  late final ApiClient client = ApiClient(
    tokenStorage: storage,
    onExpired: () {
      if (!mounted || !auth.isAuthenticated) return;
      navigator.currentState?.popUntil((route) => route.isFirst);
      auth.expire();
    },
  );
  late final auth = AuthController(
    AppEnv.demo
        ? DemoAuthRepository()
        : AuthRepositoryImpl(apiClient: client, tokenStorage: storage),
  );

  @override
  void initState() {
    super.initState();
    auth.restoreSession();
  }

  @override
  void dispose() {
    auth.dispose();
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.localeController;
    return ListenableBuilder(
      listenable: Listenable.merge([loc, auth]),
      builder: (context, _) => MaterialApp(
        navigatorKey: navigator,
        builder: (context, child) => LiveScope(
          client: !AppEnv.demo && auth.isAuthenticated ? client : null,
          child: MerchantSession(child: child!),
        ),
        debugShowCheckedModeBanner: false,
        title: loc.tr('sub_brand'),
        locale: loc.locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light(),
        home: auth.isAuthenticated
            ? AppShell(
                client: client,
                loc: loc,
                logout: () async {
                  await auth.logout();
                  if (auth.isAuthenticated) return false;
                  // A second page may have opened while revocation was pending.
                  if (mounted) {
                    navigator.currentState?.popUntil((route) => route.isFirst);
                  }
                  return true;
                })
            : auth.restoring
                ? const Scaffold(
                    body: Center(child: CircularProgressIndicator()))
                : LoginScreen(auth: auth, loc: loc, demo: AppEnv.demo),
      ),
    );
  }
}
