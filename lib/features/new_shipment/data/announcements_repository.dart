import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';

class PortalNotice {
  const PortalNotice(this.action, this.label, this.title, this.detail);
  final String action, label, title, detail;
}

class AnnouncementsRepository {
  const AnnouncementsRepository(this._client);
  final ApiClient _client;

  Future<List<PortalNotice>> fetch(String language) async {
    final data = await _client.getJson(ApiEndpoints.announcements,
        queryParameters: {'locale': language});
    return [
      for (final row in responseList(data, 'items'))
        if (row
            case {
              'action': final String action,
              'label': final String label,
              'title': final String title,
              'detail': final String detail,
            })
          PortalNotice(action, label, title, detail),
    ];
  }
}
