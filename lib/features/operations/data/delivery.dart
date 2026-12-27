import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../account/data/account_repository.dart';

typedef DeliveryPage = ({List<DeliveryTask> items, bool more, int unavailable});
typedef _Json = Map<String, dynamic>;

String _required(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  throw const FormatException('Missing delivery details');
}

String? _optional(Object? value) =>
    value == null || value == '' ? null : _required(value);

/// One server-authorized step. A driver reports a handover and a second
/// person confirms it. Branch pickup goes directly to staff confirmation.
class DeliveryTask {
  DeliveryTask._(_Json row, AccountProfile account)
      : tracking = _required(row['tracking_number']),
        status = _required(row['status_key']),
        next = _required(row['next_status']),
        method = _required(row['delivery_method']),
        from = _required(row['from_city']),
        to = _required(row['to_city']),
        area = _required(row['area']),
        driver = _required(row['driver']),
        branch = _optional(row['branch']),
        pickup = _optional(row['pickup_address']),
        pickupPin = _optional(row['pickup_pin']),
        destinationPin = _optional(row['destination_pin']),
        destination = _optional(row['destination']),
        recipient = _optional(row['recipient']),
        recipientPhone = _optional(row['recipient_phone']),
        sender = _optional(row['sender']),
        senderPhone = _optional(row['sender_phone']),
        cod = _optional(row['cod_amount_omr']) {
    // Only an explicit null means no COD. A missing or empty amount is
    // ambiguous, so do not offer a confirmation for that response.
    if (!row.containsKey('cod_amount_omr') ||
        row['cod_amount_omr'] == '' ||
        !RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(tracking) ||
        (cod != null && !RegExp(r'^\d{1,8}\.\d{3}$').hasMatch(cod!)) ||
        !const {'home_delivery', 'branch_pickup'}.contains(method)) {
      throw const FormatException('Invalid delivery task');
    }
    final expected = switch (status) {
      'assigned_to_driver' => 'picked_up',
      'picked_up' => 'in_transit',
      'in_transit' => atBranch ? 'ready_at_branch' : 'out_for_delivery',
      'out_for_delivery' when !atBranch => 'driver_delivered',
      'driver_delivered' when !atBranch => 'delivered',
      'ready_at_branch' when atBranch => 'delivered',
      _ => null,
    };
    if (next != expected) {
      throw const FormatException('Invalid delivery step');
    }
    if (!(staffConfirmation
        ? account.canConfirmDelivery
        : account.canDeliver)) {
      throw const AppException(
          message: 'Delivery access changed', statusCode: 403);
    }
  }

  final String tracking, status, next, method, from, to, area, driver;
  final String? pickupPin, destinationPin;
  final String? branch, pickup, destination, sender, senderPhone;
  final String? recipient, recipientPhone, cod;

  bool get atBranch => method == 'branch_pickup';
  bool get staffConfirmation => next == 'delivered';
  bool get mustVerifyCod => staffConfirmation && cod != null;

  static Future<DeliveryPage> load(
      ApiClient client, AccountProfile account, int page) async {
    final data = await client
        .getJson(ApiEndpoints.deliveryQueue, queryParameters: {'page': page});
    if (data
        case {'items': final List<dynamic> rows, 'has_more': final bool more}) {
      final items = <DeliveryTask>[];
      final codes = <String>{};
      for (final row in rows) {
        if (row is! _Json) throw const FormatException('Invalid delivery task');
        final task = DeliveryTask._(row, account);
        if (!codes.add(task.tracking)) {
          throw const FormatException('Duplicate delivery task');
        }
        items.add(task);
      }
      return (items: items, more: more, unavailable: data['unavailable'] as int? ?? 0);
    }
    throw const FormatException('Invalid delivery queue');
  }

  Future<void> advance(ApiClient client, {bool verifiedCod = false}) async {
    if (mustVerifyCod != verifiedCod) {
      throw StateError('Unexpected COD verification');
    }
    final receipt =
        await client.postJson(ApiEndpoints.advanceDelivery(tracking), data: {
      'expected_status': status,
      'next_status': next,
      if (verifiedCod) 'verified_cod_omr': cod,
    });
    if (receipt['tracking_number'] != tracking ||
        receipt['status_key'] != next) {
      throw const FormatException('Unconfirmed delivery step');
    }
  }
}
