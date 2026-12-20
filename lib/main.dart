import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/localization/app_locale_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppLocaleController localeController = AppLocaleController();
  await localeController.load(const Locale('en'));
  runApp(DeliveryPortalApp(localeController: localeController));
}