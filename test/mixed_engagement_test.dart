import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/domain/shipment_entity.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_controller.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_screen.dart';
import 'package:delivery_portal/shared/widgets/preview_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Account implements ShipmentsRepository {
  int requests = 0;
  String? tracked;

  @override
  Future<List<ShipmentEntity>> fetchShipments() async {
    requests++;
    if (requests == 1) throw const FormatException();
    return [
      ShipmentDto.fromJson({
        'tracking_number': 'ACCOUNT-42',
        'status': 'created',
      }),
    ];
  }

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    tracked = trackingNumber;
    return null;
  }
}

void main() {
  for (final locale in ['en', 'ar']) {
    testWidgets('Preview actions stay separate from shipment results in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(390, 1280);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(locale)));
      final account = _Account();
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Directionality(
            textDirection: loc.textDirection,
            child: ShipmentsScreen(repository: account, loc: loc, onNew: () {}),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      void expectPreviews() {
        expect(find.text(loc.tr('rewards_title')), findsOneWidget);
        expect(find.text(loc.tr('sign_up')), findsOneWidget);
        expect(find.text(loc.tr('rate_now')), findsOneWidget);
        expect(find.byType(PreviewBadge), findsNWidgets(3));
      }

      expectPreviews();
      expect(find.text(loc.tr('request_failed')), findsOneWidget);
      expect(find.byType(ShipmentCard), findsNothing);

      await tester.tap(find.text(loc.tr('retry')));
      await tester.pumpAndSettle();
      expectPreviews();
      expect(find.byType(ShipmentCard), findsOneWidget);
      expect(find.text('ACCOUNT-42'), findsOneWidget);

      final received = find.text(loc.tr('tab_received'));
      if (AppEnv.demo) {
        await tester.tap(received.last);
        await tester.pumpAndSettle();
        expect(find.text(loc.tr('empty')), findsOneWidget);
        expect(find.byType(ShipmentCard), findsNothing);
      } else {
        expect(received, findsNothing);
        await tester.tap(find.byKey(const ValueKey(ShipmentTabFilter.sent)));
        await tester.pumpAndSettle();
        expect(find.byType(ShipmentCard), findsOneWidget);
        expect(find.text('ACCOUNT-42'), findsOneWidget);
      }
      expectPreviews();

      await tester.enterText(find.byType(TextField), 'MSR-2612-4710');
      await tester.tap(find.text(loc.tr('track_btn')));
      await tester.pumpAndSettle();
      expect(account.tracked, 'MSR-2612-4710');
      expect(find.text(loc.tr('track_not_found')), findsOneWidget);
      expect(find.byType(ShipmentDetailSheet), findsNothing);
      expect(account.requests, 2);
    });
  }
}
