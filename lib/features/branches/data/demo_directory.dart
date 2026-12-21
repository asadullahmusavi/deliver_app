import 'package:latlong2/latlong.dart';

import '../domain/branch.dart';

// Illustrative placements and schedules only. Never merge these with API data.
const _areas = [
  ('Al Khuwair', 'Bawshar', 'Muscat', 23.588, 58.421),
  ('Bawshar', 'Bawshar', 'Muscat', 23.556, 58.405),
  ('Al Khoudh', 'Seeb', 'Muscat', 23.637, 58.214),
  ('Al Maabilah', 'Seeb', 'Muscat', 23.646, 58.151),
  ('Al Amerat', 'Al Amerat', 'Muscat', 23.519, 58.498),
  ('Muttrah', 'Muttrah', 'Muscat', 23.615, 58.563),
  ('Al Saada', 'Salalah', 'Dhofar', 17.051, 54.164),
  ('Ibri Center', 'Ibri', 'Al Dhahirah', 23.226, 56.517),
  ('Sohar', 'Sohar', 'North Al Batinah', 24.347, 56.708),
  ('Saham', 'Saham', 'North Al Batinah', 24.172, 56.888),
  ('Nizwa', 'Nizwa', 'Ad Dakhiliyah', 22.933, 57.533),
  ('Barka', 'Barka', 'South Al Batinah', 23.685, 57.89),
];
const _coverage = {
  'Genakom': [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
  'Asyad': [0, 1, 2, 4, 5, 6, 8, 9, 10, 11],
  'Wasalli': [0, 2, 3, 4, 5, 6, 7, 8, 11],
  'Daleeli': [0, 1, 2, 5, 6, 8, 10, 11]
};
final demoDirectory = [
  for (final (index, company) in _coverage.keys.indexed)
    for (final area in _coverage[company]!) _sample(company, index, area),
];

Branch _sample(String company, int index, int area) {
  final (name, wilayat, region, lat, lng) = _areas[area];
  return Branch(name,
      company: company,
      governorate: region,
      wilayat: wilayat,
      hours: area == 6 ? 'late_hours' : 'regular_hours',
      point: LatLng(lat + [0.0, -.004, .003, .006][index],
          lng + [0.0, -.008, -.013, .008][index]));
}
