import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';

enum MerchantStatus { pending, approved }

class RewardsBalance {
  const RewardsBalance({
    required this.points,
    required this.freeShipments,
    required this.perShipment,
    required this.threshold,
    required this.referralBonus,
  });

  final int points, freeShipments, perShipment, threshold, referralBonus;

  factory RewardsBalance.fromJson(Map<String, dynamic> row) {
    int count(String field) {
      final value = row[field];
      if (value is int && value >= 0) return value;
      throw FormatException('Invalid reward field: $field');
    }

    return RewardsBalance(
      points: count('points'),
      freeShipments: count('free_shipments'),
      perShipment: count('points_per_shipment'),
      threshold: count('free_shipment_threshold'),
      referralBonus: count('referral_bonus'),
    );
  }
}

/// Only called from an authenticated session. Never send an account ID,
/// approval status, balance or bonus amount from the device.
class EngagementRepository {
  const EngagementRepository(this._client);
  final ApiClient _client;

  Future<RewardsBalance> rewards() async =>
      RewardsBalance.fromJson(await _client.getJson(ApiEndpoints.rewards));

  Future<({String code, String? link})> invite() async {
    final row = await _client.postJson(ApiEndpoints.referrals);
    final code = row['code'];
    if (code is! String || code.trim().isEmpty) {
      throw const FormatException('Missing referral code');
    }
    final link = row['share_url'];
    final uri = link is String ? Uri.tryParse(link) : null;
    final valid = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    return (code: code.trim(), link: valid ? uri.toString() : null);
  }

  Future<void> rate(int score) async {
    final row =
        await _client.postJson(ApiEndpoints.ratings, data: {'score': score});
    if (row['id'] == null || row['score'] != score) {
      throw const FormatException('Unconfirmed rating');
    }
  }

  // The keys are server IDs, independent of language and display order.
  Future<Map<int, String>> governorates({required bool arabic}) async {
    final data = await _client.getJson(ApiEndpoints.locations);
    final names = <int, String>{};
    for (final row in responseList(data, 'governorates')) {
      if (row is! Map<String, dynamic>) continue;
      final id = row['id'];
      final name = row[arabic ? 'name_ar' : 'name_en'];
      if (id is int && id > 0 && name is String && name.trim().isNotEmpty) {
        names[id] = name.trim();
      }
    }
    if (names.isEmpty) throw const FormatException('No governorates');
    return names;
  }

  Future<MerchantStatus> apply({
    required String name,
    required String phone,
    required int governorateId,
    required String channel,
    required String monthly,
    required String callback,
  }) async {
    final row =
        await _client.postJson(ApiEndpoints.merchantApplications, data: {
      'name': name.trim(),
      'phone': '+968$phone',
      'governorate_id': governorateId,
      'channel': channel,
      'monthly': monthly,
      'callback': callback,
    });
    if (row['id'] == null) throw const FormatException('Missing application');
    return switch (row['status']) {
      'pending' => MerchantStatus.pending,
      'approved' => MerchantStatus.approved,
      _ => throw const FormatException('Unknown application status'),
    };
  }
}
