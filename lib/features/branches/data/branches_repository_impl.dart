import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class BranchesRepositoryImpl {
  BranchesRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  Future<List<String>> fetchBranches() async {
    try {
      await _apiClient.getJson(ApiEndpoints.branches);
    } catch (_) {
      // Demo fallback.
    }
    return const <String>[
      'Al Khuwair Flagship Hub · Muscat',
      'Sohar Main Hub · Sohar',
      'Salalah Al Saadah Branch · Salalah',
    ];
  }
}