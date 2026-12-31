import 'package:delivery_portal/features/new_shipment/data/bulk_excel.dart';
import 'package:delivery_portal/features/new_shipment/data/merchant_rates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

LatLng? _pin(String address, {double? lat, double? lng}) =>
    importPoint(BulkOrder(
        row: 2,
        name: 'Ali',
        phone: '+96891234567',
        contents: 'Books',
        address: address,
        service: 'standard',
        latitude: lat,
        longitude: lng));

void main() {
  test('recognizes exact place names in free-form English and Arabic', () {
    for (final text in [
      'Al Khuwair, Way 3, House 4',
      'House 10 - AL-KHWAIR',
      'Building 4 Al Khuwair',
      'الخوير، شارع ١٦',
      'بيت ٤ الخُوَيْر',
      'Al Khuwair, Bawshar, Street 3, Apartment 6',
      'Al Khuwair, Muscat, Street 3, Apartment 6',
      'الخوير، مسقط، بناية ٤',
      'الخوير | بوشر | شقة ٤',
    ]) {
      expect(_pin(text), const LatLng(23.588, 58.383), reason: text);
    }
    expect(_pin('القرم، بوشر، منزل ٣'), const LatLng(23.613, 58.484));
    expect(_pin('Suhar – Way 6; صحار'), const LatLng(24.347, 56.708));
    expect(_pin('Al Seeb'), const LatLng(23.670, 58.189));
    expect(_pin('House 23, Seeb, Oman'), const LatLng(23.670, 58.189));
    expect(_pin('Muscat, Building 1'), const LatLng(23.584, 58.408));
  });

  test('requires manual pin for ambiguous, unknown and partial matches', () {
    for (final text in [
      'Seeb, Muscat',
      'Sohar - Nizwa, Way 3',
      'House 2 Salalah Seeb',
      'Unknown district, Muscat, Street 4',
      'منطقة غير معروفة، مسقط، بيت ٣',
      'محافظة مسقط',
      'New Seeb Mall',
      'New Seeb Mall 2',
      'Unknown district 4, Muscat',
      'House 4 Seebside',
      'House 4 Surplus',
      'بيت ١ المصورة',
      'House 22',
    ]) {
      expect(_pin(text), isNull, reason: text);
    }
  });

  test(
      'explicit GPS takes priority and incomplete or invalid GPS never falls back',
      () {
    expect(_pin('Seeb, Muscat', lat: 23.67891, lng: 58.11123),
        const LatLng(23.67891, 58.11123));
    expect(_pin('Seeb', lat: 27, lng: 58), isNull);
    expect(_pin('Seeb', lat: 23), isNull);
    expect(_pin('Seeb', lng: 58), isNull);
  });
}
