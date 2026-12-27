import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/account/data/account_repository.dart';
import 'package:delivery_portal/features/account/presentation/inbox_controller.dart';
import 'package:delivery_portal/features/account/presentation/inbox_screen.dart';
import 'package:delivery_portal/features/operations/data/delivery.dart';
import 'package:delivery_portal/features/shipments/data/sample_shipments_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _driver = AccountProfile('Driver', null, false, canDeliver: true);
const _staff = AccountProfile('Staff', null, false, canConfirmDelivery: true);

class _Api extends Fake implements ApiClient {
  _Api({this.account = _driver, this.branch = false, this.stage = 0});

  final AccountProfile account;
  final bool branch;
  int stage;
  final pages = <int>[];
  final posts = <Object?>[];
  int? failure;
  String? cod;
  bool wrongReceipt = false;
  final changes = <String, dynamic>{};

  List<String> get sequence => [
        'assigned_to_driver',
        'picked_up',
        'in_transit',
        if (branch)
          'ready_at_branch'
        else ...['out_for_delivery', 'driver_delivered'],
        'delivered',
      ];

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == '/me') {
      return {
        'name': account.name,
        'cod_enabled': false,
        'can_deliver': account.canDeliver,
        'can_confirm_delivery': account.canConfirmDelivery,
      };
    }
    if (path == '/notifications') return {'items': <dynamic>[]};
    expect(path, '/operations/deliveries');
    pages.add(queryParameters!['page'] as int);
    final visible =
        stage < sequence.length - (account.canConfirmDelivery ? 1 : 2);
    return {
      'items': [
        if (pages.last == 1 && visible)
          <String, dynamic>{
            'tracking_number': 'T1234567890ABCD1',
            'status_key': sequence[stage],
            'next_status': sequence[stage + 1],
            'delivery_method': branch ? 'branch_pickup' : 'home_delivery',
            'from_city': 'Muscat',
            'to_city': 'Sohar',
            'area': 'Falaj',
            'branch': branch ? 'Central' : null,
            'driver': 'Ali',
            'pickup_address': 'Pickup gate',
            'sender': 'Sara',
            'sender_phone': '+96890000001',
            'destination': 'Door 17',
            'recipient': 'Salim',
            'recipient_phone': '+96890000002',
            'cod_amount_omr': cod,
            ...changes,
          }
      ],
      'has_more': visible && pages.last == 1,
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    expect(path, '/operations/deliveries/T1234567890ABCD1/advance');
    posts.add(data);
    if (failure != null) {
      throw AppException(statusCode: failure, message: 'Failed');
    }
    return {
      'tracking_number': wrongReceipt ? 'OTHER' : 'T1234567890ABCD1',
      'status_key': sequence[++stage],
    };
  }
}

Future<AppLocaleController> _open(WidgetTester tester, _Api api,
    [String language = 'en']) async {
  tester.view.physicalSize = const Size(320, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  final inbox = InboxController(AccountRepository(api));
  addTearDown(loc.dispose);
  addTearDown(inbox.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    builder: (_, child) => LiveScope(
        client: api,
        child: Directionality(textDirection: loc.textDirection, child: child!)),
    home: InboxScreen(
      inbox: inbox,
      shipments: const SampleShipmentsRepository(),
      loc: loc,
    ),
  ));
  await tester.pumpAndSettle();
  return loc;
}

Future<void> _press(WidgetTester tester, String label) async {
  final item = find.text(label).last;
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('A customer has no delivery queue', (tester) async {
    final api = _Api(account: const AccountProfile('Customer', null, false));
    final loc = await _open(tester, api);
    for (final key in [
      'delivery_queue',
      'delivery_confirmations',
      'delivery_tasks'
    ]) {
      expect(find.text(loc.tr(key)), findsNothing);
    }
    expect(api.pages, isEmpty);
  });

  for (final branch in [false, true]) {
    final mode = branch ? 'branch' : 'home';
    final language = branch ? 'ar' : 'en';
    testWidgets('Driver confirms each $mode step in $language', (tester) async {
      final api = _Api(branch: branch)..cod = '18.000';
      final loc = await _open(tester, api, language);
      Future<void> press(String key) => _press(tester, loc.tr(key));
      await press('delivery_queue');
      expect(find.text('+96890000001'), findsOneWidget);
      expect(find.text(branch ? 'Central' : 'Door 17'), findsOneWidget);
      expect(find.text('+96890000002'), branch ? findsNothing : findsOneWidget);
      await press('booking_next');
      expect(find.text(loc.tr('delivery_empty')), findsNothing);
      expect(find.text(loc.tr('booking_previous')), findsNothing);
      expect(api.pages, [1, 2, 1]);
      await press('delivery_action_picked_up');
      await press('ops_back');
      expect(api.posts, isEmpty);
      for (var i = 0; i < api.sequence.length - 2; i++) {
        final next = api.sequence[i + 1];
        await press('delivery_action_$next');
        expect(find.text(loc.tr('delivery_confirm_$next')), findsOneWidget);
        expect(find.byType(Checkbox), findsNothing);
        await press('confirm');
        expect(find.text('+96890000001'), findsNothing);
        expect(api.posts[i],
            {'expected_status': api.sequence[i], 'next_status': next});
      }
      expect(api.posts, hasLength(api.sequence.length - 2));
      expect(find.text(loc.tr('delivery_empty')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Staff must verify exact COD for $mode handover',
        (tester) async {
      final api = _Api(account: _staff, branch: branch, stage: branch ? 3 : 4)
        ..cod = '18.000';
      final loc = await _open(tester, api, language);
      Future<void> press(String key) => _press(tester, loc.tr(key));
      await press('delivery_confirmations');
      expect(find.text('Pickup gate'), findsNothing);
      expect(find.text('Door 17'), findsNothing);
      expect(find.text('Salim'), branch ? findsOneWidget : findsNothing);
      final action = branch ? 'branch_handover' : 'delivered';
      await press('delivery_action_$action');
      expect(find.text(loc.tr('delivery_confirm_$action')), findsOneWidget);
      expect(find.text(loc.tr('delivery_cod_notice')), findsOneWidget);
      final submit = find.widgetWithText(FilledButton, loc.tr('confirm'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await press('delivery_verify_cod');
      await press('ops_back');
      expect(api.posts, isEmpty);
      await press('delivery_action_$action');
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await press('delivery_verify_cod');
      await press('confirm');
      expect(api.posts, [
        {
          'expected_status': branch ? 'ready_at_branch' : 'driver_delivered',
          'next_status': 'delivered',
          'verified_cod_omr': '18.000',
        }
      ]);
      expect(find.text(loc.tr('delivery_empty')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('A redacted staff task can be confirmed without a cash amount',
      (tester) async {
    final api = _Api(
      account: const AccountProfile('Operator', null, false,
          canDeliver: true, canConfirmDelivery: true),
      stage: 4,
    );
    api.changes.addAll({
      'sender_phone': null,
      'sender': null,
      'recipient_phone': null,
      'recipient': null,
      'pickup_address': null,
      'destination': null,
    });
    final loc = await _open(tester, api);
    await _press(tester, loc.tr('delivery_tasks'));
    await _press(tester, loc.tr('delivery_action_delivered'));
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text(loc.tr('delivery_no_payment')), findsOneWidget);
    await _press(tester, loc.tr('confirm'));
    expect(api.posts.single,
        {'expected_status': 'driver_delivered', 'next_status': 'delivered'});
  });

  for (final (error, key) in [
    (403, 'delivery_forbidden'),
    (409, 'delivery_stale'),
    (500, 'delivery_unknown'),
    (null, 'delivery_unknown'),
  ]) {
    testWidgets('Uncertain update ($error) never replays a step',
        (tester) async {
      final api = _Api()
        ..failure = error
        ..wrongReceipt = error == null;
      final loc = await _open(tester, api);
      await _press(tester, loc.tr('delivery_queue'));
      await _press(tester, loc.tr('delivery_action_picked_up'));
      await _press(tester, loc.tr('confirm'));
      expect(api.posts, hasLength(1));
      expect(api.pages.length, error == 403 ? 1 : 2);
      expect(find.text(loc.tr(key)), findsOneWidget);
      if (error == 403) expect(find.text('Pickup gate'), findsNothing);
    });
  }

  test('Unexpected steps, roles or amounts never authorize a submission',
      () async {
    final api = _Api();
    for (final invalid in [
      {'next_status': 'delivered'},
      {'delivery_method': 'unknown'},
      {'cod_amount_omr': '15.46'},
      {'cod_amount_omr': ''},
      {'tracking_number': ''},
    ]) {
      api.changes
        ..clear()
        ..addAll(invalid);
      await expectLater(
          DeliveryTask.load(api, _driver, 1), throwsFormatException);
    }
    api.changes.clear();
    await expectLater(
        DeliveryTask.load(api, _staff, 1), throwsA(isA<AppException>()));
    expect(api.posts, isEmpty);
    final staffApi = _Api(account: _staff, stage: 4)..cod = '16.800';
    await expectLater(
        DeliveryTask.load(staffApi, _driver, 1), throwsA(isA<AppException>()));
    final task = (await DeliveryTask.load(staffApi, _staff, 1)).items.single;
    await expectLater(task.advance(staffApi), throwsStateError);
    expect(staffApi.posts, isEmpty);
  });
}
