import 'package:latlong2/latlong.dart';

import '../../core/utils/local_digits.dart';
import '../new_shipment/domain/oman_place.dart';

/// A public code identifies the destination of a request. Neither mode
/// accepts URLs or treats QR contents as permission to read an address.
String? referenceCode(String raw, {bool scanned = false}) {
  const prefix = 'masar:customer:';
  var text = LocalDigits.digits(raw.trim());
  if (text.startsWith(prefix)) {
    text = text.substring(prefix.length);
  } else if (scanned) {
    return null;
  }
  return RegExp(r'^[a-zA-Z0-9]{8}$').hasMatch(text) ? text.toLowerCase() : null;
}

String referencePayload(String code) {
  final value = referenceCode(code);
  if (value == null) throw const FormatException('Invalid customer code');
  return 'masar:customer:$value';
}

String requiredText(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('Missing reference field');
  }
  return value.trim();
}

class ShareRequest {
  ShareRequest.fromJson(Map<String, dynamic> json, {required bool merchant})
      : id = requiredText(json['id']),
        label = merchant
            ? requiredText(referenceCode(requiredText(json['code'])))
            : requiredText(json['merchant_name']),
        status = requiredText(json['status']),
        expiresAt = DateTime.parse(requiredText(json['expires_at'])).toLocal() {
    if (!RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$')
        .hasMatch(id)) {
      throw const FormatException('Invalid request ID');
    }
  }

  final String id, label, status;
  final DateTime expiresAt;
  bool get approved => status == 'approved';
  bool get active =>
      (approved || status == 'pending') && expiresAt.isAfter(DateTime.now());
}

/// This object only exists in the checkout flow. Never persist it locally.
class ApprovedCustomer {
  const ApprovedCustomer._(
    this.consentId,
    this.name,
    this.phone,
    this.address,
    this.point,
    this.expiresAt,
  );

  final String consentId, name, phone, address;
  final LatLng point;
  final DateTime expiresAt;

  factory ApprovedCustomer.fromResponse(
    ShareRequest request,
    Map<String, dynamic> response,
  ) {
    final current = ShareRequest.fromJson(response, merchant: true);
    final details = response['customer'];
    if (!request.approved ||
        !request.active ||
        current.id != request.id ||
        current.label != request.label ||
        !current.approved ||
        !current.active ||
        details is! Map<String, dynamic>) {
      throw const FormatException('Approval unavailable');
    }
    final phone = requiredText(details['phone']);
    final lat = details['latitude'];
    final lng = details['longitude'];
    if (!RegExp(r'^\+968\d{8}$').hasMatch(phone) ||
        lat is! num ||
        lng is! num ||
        !lat.isFinite ||
        !lng.isFinite) {
      throw const FormatException('Invalid delivery details');
    }
    final point = LatLng(lat.toDouble(), lng.toDouble());
    if (!Place.inRegion(point)) {
      throw const FormatException('Outside delivery area');
    }
    return ApprovedCustomer._(
      request.id,
      requiredText(details['name']),
      phone,
      requiredText(details['address']),
      point,
      current.expiresAt,
    );
  }
}
