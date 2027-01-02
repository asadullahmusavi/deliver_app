import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/utils/load_state.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/branches/domain/branch.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/domain/pickup_branches.dart';
import 'package:delivery_portal/features/new_shipment/presentation/live_rates_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/rate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const _receiver = LatLng(24.347, 56.708);
const _sender = LatLng(17.019, 54.089);
const _near = Branch('Receiver depot',
    id: '21', point: LatLng(24.350, 56.708), carrierIds: [7], wilayat: 'Sohar');
const _far = Branch('Sender depot',
    id: '2', point: _sender, carrierIds: [7], wilayat: 'Salalah');

class _Quotes extends Fake implements ApiClient {
  bool multiple = false;
  final requests = <Map<String, dynamic>>[];
  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    final request = data! as Map<String, dynamic>;
    requests.add(request);
    return {
      'quotes': [
        if (multiple)
          {
            'carrier': 'Express',
            'carrier_id': 7,
            'service': 'vip',
            'price_omr': '3.500',
            'pickup_fee_omr': '0.500',
            'eta_hours': 8,
            'branch_id': request['branch_id']
          },
        {
          'carrier': 'Courier',
          'carrier_id': 7,
          'service': 'standard',
          'price_omr': '2.500',
          'pickup_fee_omr': '0.500',
          'eta_hours': 24,
          'branch_id': request['branch_id']
        }
      ]
    };
  }
}

void main() {
  test('each receiver has a separate ranking, without changing directory order',
      () {
    final input = [
      _far,
      _near,
      const Branch('No service', id: '4', point: _receiver)
    ];
    final first = PickupBranches(input, _receiver, null);
    expect(first.options, [_near, _far]);
    expect(first.km(_near), closeTo(0.332, 0.002));
    expect(PickupBranches(input, _sender, null).options, [_far, _near]);
    expect(input.first, _far);
  });

  test('compare before rounding, then break exact ties by numeric ID', () {
    const input = [
      Branch('A', id: '1', point: LatLng(24.347001, 56.708)),
      Branch('B', id: '10', point: _receiver),
      Branch('C', id: '9', point: _receiver),
    ];
    final ranked = PickupBranches(input, _receiver, null);
    expect(ranked.options.map((b) => b.id), ['9', '10', '1']);
    expect(ranked.km(input.last), 0);
    expect(ranked.km(input.first), greaterThan(0));
  });

  test(
      'unmapped branches use the wilayat as a hint without fabricating a distance',
      () {
    const input = [
      Branch('No city', id: '1'),
      Branch('Other city', id: '2', wilayat: 'Salalah'),
      Branch('Local', id: '3', wilayat: 'صُحار'),
      Branch('Nearby city', id: '4', wilayat: 'Shinas'),
      Branch('Mapped', id: '5', point: LatLng(24.348, 56.71)),
    ];
    const area =
        Place('Al Hambar', _receiver, cityName: 'Suhar', approximate: true);
    final ranking = PickupBranches(input, _receiver, area);
    expect(ranking.options.map((b) => b.id), ['5', '3', '4', '2', '1']);
    expect(ranking.km(input[2]), isNull);
    expect(
        PickupBranches(input.take(4).toList(), _receiver, null)
            .options
            .first
            .id,
        '3');
  });

  test('reject invalid pins, keep legacy data and exclude unavailable rates',
      () {
    final empty = parseBranch({'name': 'Off', 'id': 1, 'carrier_ids': <int>[]});
    expect(PickupBranches([empty], _receiver, null).options, isEmpty);
    final legacy = parseBranch({'name': 'Original', 'city': 'Sohar'});
    expect(PickupBranches([legacy], _receiver, null).options, [legacy]);
    const wrong = Branch('Outside', id: '4', point: LatLng(0, 0));
    expect(PickupBranches([wrong], _receiver, null).options, isEmpty);
    const moved =
        Branch('Other label', id: '21', point: _sender, carrierIds: [7]);
    final refreshed = PickupBranches([_near, moved], _receiver, null);
    expect(refreshed.options, [moved]);
    expect(refreshed.current(_near), moved);
    expect(refreshed.km(_near), greaterThan(800));
  });

  testWidgets(
      'sorting a confirmed order preserves the selected rate and survives reopening',
      (tester) async {
    final api = _Quotes()..multiple = true;
    final loc = AppLocaleController();
    final rows = LoadState<List<Branch>>()..data = [_far, _near];
    addTearDown(rows.dispose);
    RateSelection? selected;
    Widget panel(int order) => MaterialApp(
            home: Scaffold(
                body: SingleChildScrollView(
                    child: LiveRatesPanel(
          key: ValueKey(order),
          client: api,
          loc: loc,
          from: _sender,
          to: _receiver,
          address: 'Sohar',
          route: null,
          branches: rows,
          retryBranches: () {},
          initialBranch: _far,
          selection: selected,
          onSelect: (value) => selected = value,
        ))));
    await tester.pumpWidget(panel(1));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    Future<void> sort(String key) async {
      final chip = find.byKey(ValueKey('sort-$key'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    RateCard first() => tester.widget<RateCard>(find.byType(RateCard).first);
    expect(first().quote.service, 'standard');
    await sort('fastest');
    expect(first().quote.service, 'vip');
    first().onTap!();
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('use_branch')));
    await tester.pumpAndSettle();
    final original = selected!.stop;
    await tester.pumpWidget(panel(1));
    await sort('nearest');
    await tester.pumpWidget(panel(2));
    await tester.pumpAndSettle();
    expect(selected!.stop, same(original));
    expect(selected!.stop.rate.branchId, 2);
    expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('sort-nearest')))
            .selected,
        isTrue);
    expect(first().quote.service, 'standard');
    expect(
        tester.widget<RateCard>(find.byType(RateCard).last).selected, isTrue);
    await sort('cheapest');
    expect(find.byKey(const ValueKey('near-id:21')), findsNothing);
    expect(first().quote.service, 'standard');
    expect(api.requests, hasLength(1));
  });

  for (final ar in [false, true]) {
    testWidgets(
        'receiver first, manual override, review and home delivery ar=$ar',
        (tester) async {
      final api = _Quotes();
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(ar ? 'ar' : 'en')));
      final state = LoadState<List<Branch>>()..data = [_far, _near];
      addTearDown(state.dispose);
      Branch? chosen;
      RateSelection? selection;
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Directionality(
                  textDirection: loc.textDirection,
                  child: SingleChildScrollView(
                      child: LiveRatesPanel(
                    loc: loc,
                    client: api,
                    from: _sender,
                    to: _receiver,
                    address: 'Sohar',
                    route: null,
                    branches: state,
                    retryBranches: () {},
                    onBranchChanged: (branch) => chosen = branch,
                    onSelect: (value) => selection = value,
                  ))))));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key));
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(find.byKey(const ValueKey('sort-nearest')), findsNothing);
      await tap('method-branch');
      expect(chosen, _near);
      expect(api.requests.last['branch_id'], 21);
      expect(api.requests.last['to'], '24.347000, 56.708000');
      expect(find.textContaining('0.3'), findsWidgets);
      await tap('change-branch');
      expect(tester.getTopLeft(find.byKey(const ValueKey('id:21'))).dy,
          lessThan(tester.getTopLeft(find.byKey(const ValueKey('id:2'))).dy));
      expect(
          find.textContaining(
              ar ? 'أقرب فرع على الخريطة' : 'Nearest mapped branch'),
          findsOneWidget);
      await tap('id:2');
      expect(chosen, _far);
      expect(api.requests.last['branch_id'], 2);
      final requestsBeforeSort = api.requests.length;
      await tap('sort-nearest');
      expect(find.text(ar ? 'الأقرب' : 'Nearest'), findsOneWidget);
      expect(
          tester
              .widget<ChoiceChip>(find.byKey(const ValueKey('sort-nearest')))
              .selected,
          isTrue);
      expect(api.requests.length, requestsBeforeSort);
      expect(chosen, _far);
      final closest = find.byKey(const ValueKey('near-id:21'));
      final further = find.byKey(const ValueKey('near-id:2'));
      expect(tester.getTopLeft(closest).dy,
          lessThan(tester.getTopLeft(further).dy));
      expect(tester.getTopLeft(further).dy,
          lessThan(tester.getTopLeft(find.byType(RateCard)).dy));
      expect(tester.widget<RateCard>(find.byType(RateCard)).quote.branchId, 2);
      await tap('near-id:21');
      expect(api.requests.last['branch_id'], 21);
      expect(api.requests.last['sort'], 'cheapest');
      expect(tester.widget<RateCard>(find.byType(RateCard)).quote.branchId, 21);
      expect(tester.getTopLeft(find.byType(RateCard)).dy,
          lessThan(tester.getTopLeft(further).dy));
      await tap('near-id:2');
      await tap('sort-fastest');
      expect(closest, findsNothing);
      await tap('change-branch');
      expect(
          tester.widget<ListTile>(find.byKey(const ValueKey('id:2'))).selected,
          isTrue);
      await tap('id:21');
      tester.widget<RateCard>(find.byType(RateCard)).onTap!();
      await tester.pumpAndSettle();
      expect(selection, isNull);
      await tester.tap(find.text(loc.tr('use_branch')));
      await tester.pumpAndSettle();
      expect(selection!.stop.rate.branchId, 21);
      expect(selection!.stop.to, _receiver);
      expect(selection!.stop.branchConfirmed, isTrue);
      expect(selection!.stop.branchDistanceKm, closeTo(0.332, 0.002));
      await tap('sort-nearest');
      await tap('method-home');
      expect(find.byKey(const ValueKey('sort-nearest')), findsNothing);
      expect(api.requests.last['sort'], 'cheapest');
      expect(chosen, isNull);
      expect(api.requests.last['branch_pickup'], false);
      expect(api.requests.last['branch_id'], isNull);
    });
  }
}
