import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

typedef _Json = Map<String, dynamic>;
typedef ReviewPage = ({List<PendingBooking> items, bool more, int unavailable});

class ReviewParcel {
  ReviewParcel._fromJson(_Json json)
      : origin = json['origin'] as String?,
        pickupCity = json['pickup_city'] as String? ?? '',
        pickupIndex = json['pickup_index'] as int? ?? 0,
        destination = json['destination'] as String,
        city = json['city'] as String? ?? '',
        area = json['area'] as String? ?? '',
        carrier = json['carrier'] as String,
        branch = json['branch'] as String?,
        service = json['service'] as String,
        contents = json['contents'] as String,
        cod = json['cod_amount_omr'] as String?;

  final String destination, city, area, carrier, service, contents;
  final String? branch, cod, origin;
  final String pickupCity;
  final int pickupIndex;
}

class PendingBooking {
  PendingBooking._fromJson(_Json json)
      : id = json['batch_id'] as String,
        date = json['date'] as String,
        total = json['total_omr'] as String,
        origin = json['origin'] as String,
        pickupCity = json['pickup_city'] as String? ?? '',
        orders = (json['orders'] as List)
            .map((e) => ReviewParcel._fromJson(e as _Json))
            .toList(),
        block = json['blocked_reason'] as String?,
        canApprove = json['can_approve'] == true {
    if (orders.isEmpty || id.isEmpty) {
      throw const FormatException('Incomplete booking');
    }
  }

  final String id, date, total, origin, pickupCity;
  final List<ReviewParcel> orders;
  final String? block;
  final bool canApprove;

  static Future<ReviewPage> load(ApiClient client, int page) async {
    final json = await client
        .getJson(ApiEndpoints.reviewQueue, queryParameters: {'page': page});
    return (
      items: (json['items'] as List)
          .map((e) => PendingBooking._fromJson(e as _Json))
          .toList(),
      more: json['has_more'] as bool,
      unavailable: json['unavailable'] as int? ?? 0,
    );
  }

  Future<List<String>> decide(
    ApiClient client, {
    required bool approve,
    required String pickupCity,
    required List<Map<String, String>> destinations,
  }) async {
    if (approve && (!canApprove || destinations.length != orders.length)) {
      throw StateError('Booking is not ready for approval');
    }
    final json = await client.postJson(ApiEndpoints.reviewBooking(id), data: {
      'decision': approve ? 'approve' : 'reject',
      if (approve) ...{
        'pickup_city': pickupCity,
        'destinations': destinations,
      },
    });
    final ids = List<String>.from(json['tracking_numbers'] as List);
    if (json['status'] != (approve ? 'approved' : 'rejected') ||
        ids.length != (approve ? orders.length : 0) ||
        ids.toSet().length != ids.length ||
        ids.any((id) => id.trim().isEmpty)) {
      throw const FormatException('Invalid review receipt');
    }
    return ids;
  }
}
