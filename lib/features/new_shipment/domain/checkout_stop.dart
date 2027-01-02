import 'package:latlong2/latlong.dart';

import 'carrier_quote.dart';
import 'oman_place.dart';

/// Distinct areas can share an approximate point for rate comparison.
bool distinctNamedAreas(Place? a, Place? b) =>
    a != null &&
    b != null &&
    a.areaId != null &&
    b.areaId != null &&
    a.areaId != b.areaId &&
    (a.approximate || b.approximate);

/// The planner only carries rate choices and map pins into live checkout.
/// Each stop may have several parcels for the same recipient.
class CheckoutStop {
  const CheckoutStop(
      {required this.rate,
      required this.to,
      required this.count,
      required this.branch,
      this.branchConfirmed = false,
      this.branchDistanceKm,
      this.customerConsentId,
      this.city,
      this.area,
      this.explicitPin = false,
      this.selectedPlace,
      this.address = ''});
  final CarrierQuote rate;
  final LatLng to;
  final String? branch;
  final int count;
  final bool branchConfirmed;
  final double? branchDistanceKm;
  final String address;
  final String? customerConsentId;
  final String? city, area;
  final bool explicitPin;
  final Place? selectedPlace;
}
