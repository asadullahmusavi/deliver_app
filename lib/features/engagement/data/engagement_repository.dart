import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../../../core/utils/local_digits.dart';

enum MerchantStatus { pending, approved }

class RewardsBalance {
  const RewardsBalance({
    required this.points,
    required this.freeShipments,
    required this.perShipment,
    required this.threshold,
    required this.referralBonus,
    this.invitationsEnabled = true,
    this.active = true,
    this.canClaim = false,
    this.friendBonus = 0,
    this.completed,
    this.donated,
  });

  final int points, freeShipments, perShipment, threshold, referralBonus;
  final bool active, invitationsEnabled, canClaim;
  final int friendBonus;
  final int? completed;
  final String? donated;

  factory RewardsBalance.fromJson(Map<String, dynamic> row) {
    int count(String field) {
      final value = row[field];
      if (value is int && value >= 0) return value;
      throw FormatException('Invalid reward field: $field');
    }

    return RewardsBalance(
      active: row['active'] != false,
      invitationsEnabled: row['invitations_enabled'] != false,
      canClaim: row['can_claim_invite'] == true,
      friendBonus: row['friend_bonus'] == null ? 0 : count('friend_bonus'),
      completed: row['completed_shipments'] == null
          ? null
          : count('completed_shipments'),
      donated: row['donated_omr']?.toString(),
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

  // Existing user codes have eight characters. Preserve older invitation formats.
  static String _referralCode(String code) {
    final value = LocalDigits.digits(code.trim());
    return RegExp(r'^[a-zA-Z0-9]{8}$').hasMatch(value)
        ? value.toLowerCase()
        : code.trim();
  }

  Future<void> claim(String code) async {
    final row = await _client.postJson('${ApiEndpoints.referrals}/claim',
        data: {'code': _referralCode(code)});
    if (row['accepted'] != true) {
      throw const FormatException('Invitation rejected');
    }
  }

  Future<({String code, String? link})> invite() async {
    final row = await _client.postJson(ApiEndpoints.referrals);
    final code = row['code'];
    if (code is! String || code.trim().isEmpty) {
      throw const FormatException('Missing referral code');
    }
    final link = row['share_url'];
    final uri = link is String ? Uri.tryParse(link) : null;
    final valid = uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
    return (code: _referralCode(code), link: valid ? uri.toString() : null);
  }

  Future<({int id, int? score})> ratingSnapshot() async {
    final row = await _client.getJson(ApiEndpoints.ratings);
    final id = row['id'];
    final score = row['score'];
    if (id == 0 && score == null) return (id: 0, score: null);
    if (id is! int || id <= 0 || score is! int || score < 1 || score > 5) {
      throw const FormatException('Invalid rating');
    }
    return (id: id, score: score);
  }

  Future<int?> latestRating() async => (await ratingSnapshot()).score;

  Future<void> rate(int score, {required int previousId}) async {
    final row = await _client.postJson(ApiEndpoints.ratings,
        data: {'score': score, 'previous_id': previousId});
    if (row['id'] == null || row['score'] != score) {
      throw const FormatException('Unconfirmed rating');
    }
  }

  Future<Map<String, dynamic>> merchantApplication() async {
    try {
      return await _client.getJson(ApiEndpoints.merchantApplications);
    } on AppException catch (error) {
      if (error.statusCode == 404 || error.statusCode == 405) {
        return const {'status': null};
      }
      rethrow;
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
