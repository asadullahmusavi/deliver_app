import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/account/data/account_repository.dart';
import 'package:delivery_portal/features/account/presentation/inbox_controller.dart';
import 'package:delivery_portal/features/account/presentation/inbox_screen.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/branches/presentation/couriers_sheet.dart';
import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/data/portal_chat.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipment_announcements.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/domain/shipment_entity.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _History extends Fake implements ShipmentsRepository {
  String? tracked;

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    tracked = trackingNumber;
    return ShipmentDto.fromJson({'tracking_number': trackingNumber});
  }
}

class _Api extends Fake implements ApiClient {
  final posted = <String>[];
  Object? payload;
  String? locale;
  bool fail = false;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (fail) throw const FormatException();
    if (path == ApiEndpoints.announcements) {
      locale = queryParameters?['locale'] as String?;
      return {
        'items': [
          {
            'action': 'unsupported',
            'title': 'Private',
            'label': 'X',
            'detail': 'X'
          },
          {
            'action': 'partners',
            'title': 'News $locale',
            'label': 'Now',
            'detail': 'Visit us'
          },
        ]
      };
    }
    if (path == ApiEndpoints.me) {
      return {
        'name': 'Masar Customer',
        'phone': '+96800000000',
        'cod_enabled': true
      };
    }
    if (path == ApiEndpoints.carriers) {
      return {
        'carriers': [
          {
            'name': 'Live Express',
            'services': ['standard'],
            'home_delivery': true,
            'cod': false
          }
        ]
      };
    }
    expect(path, ApiEndpoints.notifications);
    return {
      'items': [
        {
          'id': 23,
          'title': 'Ready',
          'body': 'At the branch',
          'tracking_number': 'ABC123',
          'created_at': '2026-12-24T07:20:00Z',
          'read_at': null
        },
      ]
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    posted.add(path);
    payload = data;
    if (fail) throw const FormatException();
    if (path == ApiEndpoints.chat) return {'reply': 'Masar AI'};
    expect(path, '/notifications/23/read');
    return {'read_at': '2026-12-24T08:22:00Z'};
  }
}

void main() {
  test('Portal voice chat sends only the last three turns to Laravel',
      () async {
    final api = _Api();
    final turns = List.generate(6, (i) => ChatTurn('q$i', 'a$i'));
    final reply =
        await PortalChat(api).reply('اسمي', turns, arabic: true, voice: true);
    expect(reply, 'Masar AI');
    expect(api.posted.single, '/chat');
    expect(api.payload, {
      'prompt': 'اسمي',
      'locale': 'ar',
      'mode': 'voice',
      'history': turns.skip(3).map((t) => t.toJson()).toList()
    });
  });

  test('Unconfirmed alerts remain unread, duplicate reads are suppressed',
      () async {
    final api = _Api();
    final model = InboxController(AccountRepository(api));
    addTearDown(model.dispose);
    await model.refresh();
    expect(model.unread, 1);
    api.fail = true;
    await expectLater(
        model.markRead(model.data!.single), throwsFormatException);
    expect(model.unread, 1);
    api.fail = false;
    await Future.wait([
      model.markRead(model.data!.single),
      model.markRead(model.data!.single)
    ]);
    expect(model.unread, 0);
    expect(api.posted.length, 2);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('Account notifications open authenticated tracking in $lang',
        (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(lang)));
      final api = _Api();
      final inbox = InboxController(AccountRepository(api));
      final history = _History();
      addTearDown(inbox.dispose);
      await inbox.refresh();
      await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          home: Directionality(
              textDirection: loc.textDirection,
              child: InboxScreen(inbox: inbox, shipments: history, loc: loc))));
      await tester.pumpAndSettle();
      expect(find.text('Masar Customer'), findsOneWidget);
      expect(find.text(loc.tr('account_cod_enabled')), findsOneWidget);
      await tester.tap(find.text('Ready'));
      await tester.pumpAndSettle();
      expect(inbox.unread, 0);
      expect(history.tracked, 'ABC123');
      expect(find.byType(ShipmentDetailSheet), findsOneWidget);
    });

    testWidgets('Server promotions and carrier options in $lang',
        (tester) async {
      final api = _Api()..fail = true;
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(lang)));
      final opened = <Announcement>[];
      await tester.pumpWidget(MaterialApp(
          home: LiveScope(
              client: api,
              child: Scaffold(
                body: Directionality(
                    textDirection: loc.textDirection,
                    child: Column(children: [
                      PlannerAnnouncements(loc, opened.add),
                      Expanded(
                          child: CouriersSheet(
                              BranchesRepositoryImpl(api, demo: false), loc)),
                    ])),
              ))));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('retry_announcements')), findsOneWidget);
      expect(find.byType(ShipmentAnnouncements), findsNothing);
      api.fail = false;
      await tester.tap(find.text(loc.tr('retry_announcements')));
      await tester.tap(find.text(loc.tr('retry')));
      await tester.pumpAndSettle();
      expect(api.locale, lang);
      expect(find.text('Live Express'), findsOneWidget);
      expect(find.textContaining(loc.tr('home_delivery')), findsOneWidget);
      expect(find.text('Private'), findsNothing);
      await tester.tap(find.text('News $lang'));
      expect(opened, [Announcement.partners]);
    });
  }
}
