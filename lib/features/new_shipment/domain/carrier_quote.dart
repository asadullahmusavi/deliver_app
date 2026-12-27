class CarrierQuote {
  const CarrierQuote(this.carrier, this.priceOmr, this.hours,
      {this.service,
      this.carrierId,
      this.branchId,
      this.codEnabled = false,
      this.donationOmr})
      : priceBaisa = null,
        pickupBaisa = null,
        pointsPerShipment = null;

  const CarrierQuote._api(this.carrier, this.priceOmr, this.hours,
      {required this.service,
      required this.carrierId,
      required this.branchId,
      required this.codEnabled,
      required this.donationOmr,
      required this.priceBaisa,
      required this.pickupBaisa,
      required this.pointsPerShipment});

  /// Only API quotes can supply exact amounts for the booking estimate.
  /// The price already covers every parcel for this stop and one pickup.
  final int? priceBaisa, pickupBaisa, pointsPerShipment;
  final bool codEnabled;
  final String? donationOmr;
  final int? carrierId, branchId;
  final String? service;
  final String carrier;
  final double priceOmr;
  final int hours;

  bool canCheckout({required bool pickup}) =>
      (carrierId ?? 0) > 0 &&
      const {'standard', 'vip'}.contains(service) &&
      (pickup ? (branchId ?? 0) > 0 : branchId == null);

  // Per-parcel delivery fees must fit the shipment ledger exactly.
  // Legacy quotes may omit pickup. In that case the final quote validates it.
  bool supportsPrecision(int count) {
    final total = priceBaisa;
    final pickup = pickupBaisa;
    if (count < 1 || total == null) return false;
    if (pickup == null) return true;
    return (total - pickup) % (count * 10) == 0;
  }

  // Parse the original decimal, never a rounded double. Nine OMR digits
  // cover a quote for up to 100 parcels with unsigned 32-bit baisa rates.
  static int? _baisa(Object? value) {
    if (value is! String && value is! num) return null;
    final text = value.toString();
    if (!RegExp(r'^\d{1,9}(?:\.\d{1,3})?$').hasMatch(text)) return null;
    final parts = text.split('.');
    final fraction = parts.length == 1 ? '000' : parts.last.padRight(3, '0');
    return int.parse(parts.first + fraction);
  }

  factory CarrierQuote.fromJson(dynamic row) {
    if (row is Map<String, dynamic>) {
      final name = row['carrier'];
      final rawPrice = row['price_omr'] ?? row['price'];
      final price = double.tryParse('$rawPrice');
      final hours = int.tryParse('${row['eta_hours']}');
      if (name is String &&
          name.trim().isNotEmpty &&
          price != null &&
          price.isFinite &&
          price >= 0 &&
          hours != null &&
          hours > 0) {
        final service = row['service'];
        final donation = row['donation_omr'];
        final total = _baisa(rawPrice);
        final pickup = _baisa(row['pickup_fee_omr']);
        final validPrice = total != null &&
            (row['pickup_fee_omr'] == null ||
                (pickup != null && pickup <= total));
        final points = row['points_per_shipment'];
        return CarrierQuote._api(name.trim(), price, hours,
            priceBaisa: validPrice ? total : null,
            pickupBaisa: validPrice ? pickup : null,
            pointsPerShipment:
                points is int && points >= 0 && points <= 0xFFFFFFFF
                    ? points
                    : null,
            codEnabled: row['cod_enabled'] == true,
            donationOmr: donation is String &&
                    RegExp(r'^\d{1,8}\.\d{3}$').hasMatch(donation) &&
                    int.parse(donation.replaceAll('.', '')) > 0
                ? donation
                : null,
            carrierId: int.tryParse('${row['carrier_id']}'),
            branchId: row['branch_id'] == null
                ? null
                : int.tryParse('${row['branch_id']}') ?? 0,
            service:
                service is String && const {'standard', 'vip'}.contains(service)
                    ? service
                    : null);
      }
    }
    throw const FormatException('Invalid quote');
  }

  static int byPrice(CarrierQuote a, CarrierQuote b) =>
      a.priceOmr.compareTo(b.priceOmr);

  static int byTime(CarrierQuote a, CarrierQuote b) =>
      a.hours == b.hours ? byPrice(a, b) : a.hours.compareTo(b.hours);
}
