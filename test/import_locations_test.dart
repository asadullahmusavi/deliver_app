import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/data/excel_review.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

ExcelReview _review(OmanDirectory? directory) => ExcelReview(
    OrderSheet(const [
      ExcelRow(1, {'A': 'Pickup address', 'B': 'Delivery address'}),
      ExcelRow(2, {'A': 'salalah', 'B': 'sohor'}),
      ExcelRow(3, {'A': 'muscut', 'B': 'nizwha'}),
      ExcelRow(4, {'A': 'salalah', 'B': 'nizwha'}),
    ]),
    directory: directory);

void main() {
  test('available city IDs and coordinates come from the server', () {
    final directory = OmanDirectory.parse({
      'governorates': [
        for (final (region, city, area, en, ar, lat, lon) in [
          (1, 1, 3, 'Muscat', 'مسقط', 23.613518, 58.588534),
          (2, 7, 11196, 'Salalah', 'صلالة', 17.01505, 54.09237),
          (3, 33, 152, 'Sohar', 'صحار', 24.34745, 56.70937),
          (5, 24, 105, 'Nizwa', 'نزوى', 22.93333, 57.53333),
        ])
          {
            'id': region,
            'wilayats': [
              {
                'id': city,
                'name_en': en,
                'name_ar': ar,
                'areas': [
                  {
                    'id': area,
                    'name_en': en,
                    'name_ar': ar,
                    'latitude': lat,
                    'longitude': lon,
                  }
                ],
              }
            ],
          }
      ],
    })!;
    final review = _review(directory);
    final pickups = review.rows.map(review.pickupFor);
    expect(pickups.map((p) => p?.name), ['salalah', 'muscut', 'salalah']);
    expect(pickups.map((p) => p?.cityName), ['Salalah', 'Muscat', 'Salalah']);
    expect(pickups.map((p) => p?.cityId), [7, 1, 7]);
    expect(pickups.map((p) => p?.areaId), [11196, 3, 11196]);
    expect(pickups.elementAt(1)?.point, const LatLng(23.613518, 58.588534));
    expect(review.rows.map((r) => r['address']), ['sohor', 'nizwha', 'nizwha']);
    expect(review.selectedPlaces.values.map((p) => p.cityId), [33, 24, 24]);
    expect(review.selectedPlaces.values.map((p) => p.areaId), [152, 105, 105]);
    expect(review.pins[2], const LatLng(24.34745, 56.70937));
    expect(review.pins[3], const LatLng(22.93333, 57.53333));
    const text = 'Way 1, SOHOR, House 5';
    review.edit(review.rows.first, {'address': text});
    expect(review.rows.first.deliveryAddress, text);
    expect(review.selectedPlaces[2]?.cityName, 'Sohar');
  });

  test('offline city centers have names but no invented IDs', () {
    for (final directory in [null, OmanDirectory.offline]) {
      final review = _review(directory);
      final pickups = review.rows.map(review.pickupFor);
      expect(pickups.map((p) => p?.cityName), ['Salalah', 'Muscat', 'Salalah']);
      expect(pickups.first?.point, const LatLng(17.019, 54.089));
      expect(pickups.elementAt(1)?.point, const LatLng(23.584, 58.408));
      expect(review.selectedPlaces.values.map((p) => p.cityName),
          ['Sohar', 'Nizwa', 'Nizwa']);
      expect(review.selectedPlaces.values.map((p) => p.cityId),
          everyElement(isNull));
      expect(review.pins[2], const LatLng(24.347, 56.708));
      expect(review.pins[3], const LatLng(22.933, 57.533));
      expect(review.approximate, {2, 3, 4});
    }
  });

  test('partial names and conflicting locations need review', () {
    for (final directory in [null, OmanDirectory.offline]) {
      final review = _review(directory);
      final row = review.rows.first;
      for (final text in ['Sohor Mall', 'sohor, nizwha', 'Unknown, muscut']) {
        review.edit(row, {'address': text});
        expect(review.needsPin(row), isTrue, reason: text);
        expect(review.selectedPlaces[row.row], isNull);
      }
    }
  });
}
