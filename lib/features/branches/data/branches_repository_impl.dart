import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';

class BranchesRepositoryImpl {
  BranchesRepositoryImpl(this._client);
  final ApiClient _client;

  Future<List<String>> fetchBranches() async {
    if (AppEnv.demo) {
      return const [
        'Al Khuwair Flagship Hub · Muscat',
        'Sohar Main Hub · Sohar',
        'Salalah Al Saadah Branch · Salalah',
        'Nizwa Firq Hub · Nizwa',
        'Sur Center · Sur',
      ];
    }
    final json = await _client.getJson(ApiEndpoints.branches);
    return responseList(json, 'branches')
        .map((item) => displayLine(item, const ['name', 'city']))
        .toList();
  }
}
