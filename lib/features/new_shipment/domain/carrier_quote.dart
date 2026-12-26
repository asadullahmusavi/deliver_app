class CarrierQuote {
  const CarrierQuote(this.carrier, this.priceOmr, this.hours,
      {this.service,
      this.carrierId,
      this.branchId,
      this.codEnabled = false,
      this.donationOmr});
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

  factory CarrierQuote.fromJson(dynamic row) {
    if (row is Map<String, dynamic>) {
      final name = row['carrier'];
      final price = double.tryParse('${row['price_omr'] ?? row['price']}');
      final hours = int.tryParse('${row['eta_hours']}');
      if (name is String && name.trim().isNotEmpty &&
          price != null && price.isFinite && price >= 0 &&
          hours != null && hours > 0) {
        final service = row['service'];
        final donation = row['donation_omr'];
        return CarrierQuote(name.trim(), price, hours,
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
            service: service is String && const {'standard', 'vip'}.contains(service)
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
