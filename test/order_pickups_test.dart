import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/new_shipment/data/cash_checkout.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _Client extends Fake implements ApiClient {
  late Map<String, dynamic> quote;
  late Map<String, dynamic> booking;

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    final body = data! as Map<String, dynamic>;
    final orders = body['orders'] as List;
    final total = '${orders.length * 2}.500';
    if (path == ApiEndpoints.checkoutQuotes) {
      quote = body;
      return {
        'quote_id': '88888888-4444-4444-8888-aaaaaaaaaaaa',
        'currency': 'OMR',
        'expires_in': 600,
        'total_omr': total,
        'pickup_fee_omr': '0.500',
        'donation_omr': '0.000',
        'lines': [
          for (final order in orders)
            {
              'client_order_id': order['client_order_id'],
              'service': order['service'],
              'shipping_omr': '2.000',
            },
        ],
      };
    }
    expect(path, ApiEndpoints.shipments);
    booking = body;
    return {
      'batch_id': '88888888-4444-4444-8888-bbbbbbbbbbbb',
      'status': 'pending_review',
      'total_omr': total,
      'payment_status': 'pending',
    };
  }
}

const _sohar = Place('Al Hambar', LatLng(24.34051, 56.74208),
    cityId: 33, areaId: 147, cityName: 'Sohar', areaName: 'Al Hambar');
const _seeb = Place('Al Maabilah', LatLng(23.67027, 58.18911),
    cityId: 5,
    areaId: 29,
    cityName: 'Seeb',
    areaName: 'Al Maabilah',
    approximate: true);
const _seebCenter = Place('Al Seeb', LatLng(23.67027, 58.18911),
    cityId: 5, areaId: 33, cityName: 'Seeb', areaName: 'Al Seeb');
const _khoudh = Place('Al Khoudh', LatLng(23.621233, 58.185039),
    cityId: 5, areaId: 28, cityName: 'Seeb', areaName: 'Al Khoudh');

CheckoutStop _stop(Place to, {int count = 1}) => CheckoutStop(
    to: to.point,
    address: to.name,
    selectedPlace: to,
    count: count,
    branch: null,
    rate: const CarrierQuote('Carrier', 2.5, 24,
        service: 'standard', carrierId: 1));

void main() {
  test('each order keeps its pickup and all of its parcels through booking',
      () async {
    final api = _Client();
    final checkout = CashCheckout.forStops(api,
        from: _sohar.point,
        pickup: _sohar.name,
        pickups: const [_sohar, _seeb, _khoudh],
        stops: [_stop(_seeb), _stop(_sohar, count: 2), _stop(_seeb)]);
    await checkout.quoteStops('Al Hambar', const [
      (address: 'Al Maabilah', codAmount: null),
      (address: 'Al Hambar', codAmount: null),
      (address: 'Al Maabilah', codAmount: null),
    ], pickupAddresses: const [
      'Al Hambar',
      'Al Maabilah, gate 2',
      'Al Khoudh'
    ]);
    expect(checkout.pickupCount, 3);
    expect(api.quote['origin']['area_id'], 147);
    final orders = api.quote['orders'] as List;
    expect(orders, hasLength(4));
    expect(orders[0].containsKey('origin'), isFalse);
    expect(orders[0]['destination']['area_id'], 29);
    expect(orders[0]['destination']['map_pin'], isFalse);
    expect(orders[1]['origin']['area_id'], 29);
    expect(orders[1]['origin']['address'], 'Al Maabilah, gate 2');
    expect(orders[1]['origin']['map_pin'], isFalse);
    expect(orders[2]['origin'], orders[1]['origin']);
    expect(orders[3]['origin']['area_id'], 28);
    await checkout.bookStops(const [
      (name: 'A', phone: '91234567', contents: 'Shoes'),
      (name: 'B', phone: '91234568', contents: 'Books'),
      (name: 'C', phone: '91234569', contents: 'Cards'),
    ]);
    expect(api.booking['origin'], api.quote['origin']);
    for (final (i, order) in orders.indexed) {
      expect(api.booking['orders'][i]['origin'], order['origin']);
      expect(api.booking['orders'][i]['destination'], order['destination']);
    }
  });

  test(
      'different named areas sharing an estimate are allowed, identical stops are not',
      () async {
    final api = _Client();
    CashCheckout checkout(Place to) => CashCheckout.forStops(api,
        from: _seeb.point,
        pickup: _seeb.name,
        pickups: const [_seeb],
        stops: [_stop(to)]);
    await checkout(_seebCenter).quote(_seeb.name, _seebCenter.name);
    expect(api.quote['origin']['area_id'], 29);
    expect(api.quote['orders'][0]['destination']['area_id'], 33);
    await expectLater(
        checkout(_seeb).quote(_seeb.name, _seeb.name), throwsFormatException);
  });
}
