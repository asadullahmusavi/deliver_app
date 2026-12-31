import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'features/new_shipment/domain/oman_localities.dart';
import 'core/localization/app_locale_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
        ['Oman localities'], omanLocalitiesAttribution);
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Vazirmatn'], license);
  });
  final AppLocaleController localeController = AppLocaleController();
  await localeController.restore();
  runApp(DeliveryPortalApp(localeController: localeController));
}
