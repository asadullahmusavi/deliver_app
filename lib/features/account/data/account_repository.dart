import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';

class AccountProfile {
  const AccountProfile(this.name, this.phone, this.codEnabled,
      {this.phoneVerified = false,
      this.canVerifyPhone = false,
      this.pushEnabled = false,
      this.canReview = false,
      this.canDispatch = false,
      this.canDeliver = false,
      this.canConfirmDelivery = false});
  final bool phoneVerified, canVerifyPhone, pushEnabled;
  final bool canReview, canDispatch, canDeliver, canConfirmDelivery;
  final String name;
  final String? phone;
  final bool codEnabled;
}

class ShipmentAlert {
  const ShipmentAlert({
    required this.id,
    required this.title,
    this.titleKey,
    required this.body,
    required this.tracking,
    required this.created,
    required this.read,
  });

  final int id;
  final String title, body;
  final String? tracking, titleKey;
  final DateTime? created;
  final bool read;

  factory ShipmentAlert.fromJson(dynamic json) {
    if (json
        case {
          'id': final int id,
          'title': final String title,
          'body': final String body,
          'read_at': final String? readAt,
        }) {
      final tracking = json['tracking_number'];
      return ShipmentAlert(
        id: id,
        title: title,
        titleKey: json['title_key'] as String?,
        body: body,
        read: readAt != null,
        created: DateTime.tryParse('${json['created_at']}')?.toLocal(),
        tracking:
            tracking is String && tracking.trim().isNotEmpty ? tracking : null,
      );
    }
    throw const FormatException('Invalid notification');
  }

  ShipmentAlert asRead() => ShipmentAlert(
      id: id,
      title: title,
      body: body,
      titleKey: titleKey,
      read: true,
      tracking: tracking,
      created: created);
}

class AccountRepository {
  const AccountRepository(this._client);
  final ApiClient _client;

  Future<AccountProfile> profile() async {
    final response = await _client.getJson(ApiEndpoints.me);
    if (response
        case {'name': final String name, 'cod_enabled': final bool cod}) {
      final phone = response['phone'];
      return AccountProfile(name, phone is String ? phone : null, cod,
          phoneVerified: response['phone_verified'] == true,
          canVerifyPhone: response['can_verify_phone'] == true,
          pushEnabled: response['push_enabled'] == true,
          canReview: response['can_review_bookings'] == true,
          canDispatch: response['can_dispatch'] == true,
          canDeliver: response['can_deliver'] == true,
          canConfirmDelivery: response['can_confirm_delivery'] == true);
    }
    throw const FormatException('Invalid account');
  }

  Future<List<ShipmentAlert>> notifications() async {
    final response = await _client.getJson(ApiEndpoints.notifications);
    return responseList(response, 'items').map(ShipmentAlert.fromJson).toList();
  }

  Future<void> markRead(int id) async {
    final response = await _client.postJson(ApiEndpoints.markRead(id));
    if (DateTime.tryParse('${response['read_at']}') == null) {
      throw const FormatException('Missing read confirmation');
    }
  }
}

typedef AlertPage = ({List<ShipmentAlert> items, int? cursor, int? unread});

class PagedAccountRepository extends AccountRepository {
  const PagedAccountRepository(ApiClient client) : super(client);

  Future<AlertPage> page({int? before, int? after}) async {
    final json = await _client.getJson(ApiEndpoints.notifications,
        queryParameters: {
          'limit': 40,
          if (before != null) 'before': before,
          if (after != null) 'after': after,
        });
    final cursor = json['next_before'] as int?;
    if (cursor != null && (cursor <= 0 || before != null && cursor >= before)) {
      throw const FormatException('Invalid inbox cursor');
    }
    return (
      items: responseList(json, 'items').map(ShipmentAlert.fromJson).toList(),
      cursor: cursor,
      unread: json['unread'] as int?,
    );
  }
}
