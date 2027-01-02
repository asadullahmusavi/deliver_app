import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/data/excel_review.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

Map<String, dynamic> _area(
        int id, String name, String ar, double lat, double lon,
        {int? parent, String? shipment, bool approximate = false}) =>
    {
      'id': id,
      'name_en': name,
      'name_ar': ar,
      'latitude': lat,
      'longitude': lon,
      if (parent != null) 'parent_id': parent,
      if (shipment != null) 'shipment_area': shipment,
      if (approximate) 'approximate': true,
    };

OmanDirectory _directory() => OmanDirectory.parse({
      'governorates': [
        {
          'id': 1,
          'wilayats': [
            {
              'id': 5,
              'name_en': 'Seeb',
              'name_ar': 'السيب',
              'areas': [
                _area(25, 'Al Hail North', 'الحيل الشمالية', 23.642124,
                    58.234674),
                _area(26, 'Al Hail South', 'الحيل الجنوبية', 23.632724,
                    58.220156),
                _area(28, 'Al Khoudh', 'الخوض', 23.621233, 58.185039)
                  ..['aliases'] = ['Al Khoud'],
                _area(29, 'Al Maabilah', 'المعبيلة', 23.67027, 58.18911,
                    approximate: true),
                _area(33, 'Al Seeb', 'السيب', 23.67027, 58.18911),
                _area(10418, 'Al Khoudh Phase 6', 'الخوض المرحلة 6', 23.643348,
                    58.209839,
                    parent: 28, shipment: 'Al Khoudh'),
                _area(10419, 'Al Maabilah North', 'المعبيلة الشمالية',
                    23.695819, 58.092025,
                    parent: 29)
                  ..['aliases'] = ['Al Maabilah', 'Al Mabilah'],
                _area(10420, 'Al Maabilah South', 'المعبيلة الجنوبية',
                    23.641824, 58.097093,
                    parent: 29)
                  ..['aliases'] = ['Al Maabilah', 'Al Mabilah'],
                _area(99990, 'Shared Road - Seeb', 'طريق مشترك - السيب', 23.641,
                    58.21),
                _area(99991, 'Common Street', 'شارع مشترك', 23.64, 58.21),
              ]
            }
          ]
        },
        {
          'id': 3,
          'wilayats': [
            {
              'id': 33,
              'name_en': 'Sohar',
              'name_ar': 'صحار',
              'areas': [
                _area(147, 'Al Hambar', 'الهمبار', 24.34051, 56.74208),
                _area(152, 'Sohar', 'صحار', 24.34745, 56.70937),
                _area(99992, 'Common Street', 'شارع مشترك', 24.34, 56.74),
              ]
            }
          ]
        },
      ]
    })!;

ExcelReview _review(List<Map<String, String>> rows) => ExcelReview(
    OrderSheet([
      const ExcelRow(1, {
        'A': 'City',
        'B': 'Area',
        'C': 'Address',
        'D': 'Governorate',
        'E': 'Latitude',
        'F': 'Longitude',
        'G': 'Branch ID',
        'H': 'Pickup address',
        'I': 'Name',
        'J': 'Phone',
        'K': 'Contents'
      }),
      for (final (index, row) in rows.indexed)
        ExcelRow(
            index + 2, {'I': 'Amal', 'J': '91234567', 'K': 'Books', ...row}),
    ]),
    directory: _directory());

void main() {
  test(
      'literal names beat inherited aliases and repeated aliases stay unresolved',
      () {
    final directory = _directory();
    expect(directory.matchImport('Seeb, Al Maabilah')?.areaId, 29);
    expect(directory.matchImport('Seeb, Al Mabilah'), isNull);
    expect(directory.matchImport('السيب، طريق مشترك - السيب')?.areaId, 99990);
  });
  test(
      'both languages keep the exact district, submitted spelling and house details',
      () {
    final review = _review([
      {'A': 'Sohar', 'B': 'Al Hambar', 'C': 'Gate 5', 'D': 'North Al Batinah'},
      {'A': 'السيب', 'B': 'الحيل الجنوبية', 'C': 'بيت ٧'},
      {'A': 'Seeb', 'B': 'Al Hail North'},
      {'C': 'السيب، الخوض، الخوض المرحلة ٦'},
      {'C': 'Seeb Al Khoud'},
    ]);
    expect(review.selectedPlaces.values.map((p) => p.areaId),
        [147, 26, 25, 10418, 28]);
    expect(review.selectedPlaces[2]?.cityId, 33);
    expect(review.selectedPlaces[2]?.areaName, 'Al Hambar');
    expect(review.selectedPlaces[5]?.areaName, 'Al Khoudh');
    expect(review.orders()[0].address,
        'Al Hambar, Sohar, North Al Batinah, Gate 5');
    expect(review.orders()[1].address, 'الحيل الجنوبية, السيب, بيت ٧');
    expect(review.orders()[1].latitude, isNull);
    expect(review.pins[3], const LatLng(23.632724, 58.220156));
  });

  test(
      'conflicts, partial names, repeated street names and invalid pins need review',
      () {
    final review = _review([
      {'A': 'Sohar', 'B': 'Al Hail South'},
      {'C': 'Sohar, Seeb'},
      {'C': 'Al Hail'},
      {'C': 'Common Street'},
      {'C': 'Seeb, Al Khoudh', 'D': 'North Al Batinah'},
      {'C': 'Al Hambar', 'E': '8'},
      {'C': 'Common Street, Sohar'},
    ]);
    expect(review.rows.map(review.needsPin),
        [true, true, true, true, true, true, false]);
    expect(review.selectedPlaces[8]?.areaId, 99992);
    review.edit(review.rows.first, {'address': 'Sohar, Al Hambar'});
    expect(review.selectedPlaces[2]?.areaId, 147);
    review.edit(review.rows.first, {'address': 'Al Maabilah, Seeb'});
    expect(review.selectedPlaces[2]?.areaId, 29);
    expect(review.selectedPlaces[2]?.approximate, isTrue);
  });

  test(
      'manual pins, coordinates, branch destinations and different pickups stay independent',
      () {
    final review = _review([
      {
        'C': 'Al Hambar',
        'E': '24.341',
        'F': '56.742',
        'H': 'Seeb, Al Maabilah, Gate 6'
      },
      {'C': 'Al Hambar', 'G': '3', 'H': 'صحار، الهمبار'},
      {'C': 'Al Khoudh', 'H': 'صحار، الهمبار'},
    ]);
    expect(review.selectedPlaces.keys, [4]);
    expect(review.pins[2], const LatLng(24.341, 56.742));
    expect(review.pins[3], isNull);
    expect(review.needsPin(review.rows[1]), isFalse);
    final first = review.pickupFor(review.rows[0]);
    expect(first?.areaId, 29);
    expect(first?.name, 'Seeb, Al Maabilah, Gate 6');
    expect(first?.approximate, isTrue);
    expect(review.pickupFor(review.rows[1])?.areaId, 147);
    const explicit = Place('Door', LatLng(23.65, 58.2), explicitPin: true);
    review.selectPin(review.rows.last, explicit);
    expect(review.selectedPlaces[4], explicit);
    expect(review.pins[4], explicit.point);
    expect(review.orders().last.address, 'Al Khoudh');
  });
}
