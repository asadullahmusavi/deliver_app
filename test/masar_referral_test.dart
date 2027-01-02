import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/engagement/data/engagement_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _Referrals extends Fake implements ApiClient {
  Object? claim;

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    if (path == ApiEndpoints.referrals) return {'code': 'ABC01234'};
    expect(path, '${ApiEndpoints.referrals}/claim');
    claim = data;
    return {'accepted': true};
  }
}

void main() {
  test('Referral codes preserve leading zeroes and accept local digits',
      () async {
    final client = _Referrals();
    final repository = EngagementRepository(client);
    expect((await repository.invite()).code, 'abc01234');
    for (final code in [' ABC01234 ', 'Abc٠١٢٣٤', 'ABC۰۱۲۳۴']) {
      await repository.claim(code);
      expect(client.claim, {'code': 'abc01234'});
    }
    await repository.claim('OLD-Invite-01');
    expect(client.claim, {'code': 'OLD-Invite-01'});
  });
}
