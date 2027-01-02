import 'package:latlong2/latlong.dart';

import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../domain/branch.dart';
import 'demo_directory.dart';

class BranchesRepositoryImpl {
  BranchesRepositoryImpl(this._client, {this.demo = AppEnv.demo});
  final ApiClient _client;
  final bool demo;

  // A preview owns a separate directory so it cannot replace live quote choices.
  BranchesRepositoryImpl get preview =>
      BranchesRepositoryImpl(_client, demo: true);

  Future<List<dynamic>> _rows() async =>
      responseList(await _client.getJson(ApiEndpoints.branches), 'branches');

  Future<List<Courier>> couriers() async {
    if (demo) return const [];
    final json = await _client.getJson(ApiEndpoints.carriers);
    return responseList(json, 'carriers').map(Courier.fromJson).toList();
  }

  // Compatibility for older read-only consumers. Live quotes use directory().
  Future<List<String>> fetchBranches() async => demo
      ? demoDirectory.map((b) => '${b.company} · ${b.name}').toList()
      : (await _rows()).map(_label).toList();

  Future<List<Branch>> directory() async {
    if (demo) return demoDirectory;
    return (await _rows()).map(parseBranch).toList();
  }
}

String _label(dynamic row) => displayLine(row, const ['name', 'city']);

Branch parseBranch(dynamic row) {
  if (row is! Map<String, dynamic>) return Branch(_label(row));
  String field(String key) {
    final value = row[key];
    return value is String ? value.trim() : '';
  }

  final lat = double.tryParse('${row['latitude'] ?? row['lat']}');
  final lng = double.tryParse('${row['longitude'] ?? row['lng']}');
  final valid =
      lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180;
  final id = row['id'] ?? row['branch_id'];
  final sources = row['carrier_ids'];
  final carrierIds = sources is List
      ? sources.whereType<int>().where((n) => n > 0).toSet().toList()
      : <int>[];
  return Branch(field('name').isEmpty ? _label(row) : field('name'),
      id: id is int || (id is String && id.trim().isNotEmpty)
          ? id.toString().trim()
          : null,
      company: field('company'),
      carrierIds: List.unmodifiable(carrierIds),
      hasCarrierList: sources is List,
      governorate: field('governorate'),
      wilayat: field('wilayat').isEmpty ? field('city') : field('wilayat'),
      hours: field('hours'),
      point: valid ? LatLng(lat, lng) : null);
}

class Courier {
  const Courier(this.name, this.labels);
  final String name;
  final List<String> labels;

  factory Courier.fromJson(dynamic row) {
    if (row
        case {
          'name': final String name,
          'services': final List<dynamic> services
        }) {
      return Courier(name, [
        if (services.contains('standard')) 'quote_standard',
        if (services.contains('vip')) 'quote_vip',
        if (row['home_delivery'] == true) 'home_delivery',
        if (row['branch_pickup'] == true) 'branch_pickup',
        if (row['cod'] == true) 'service_cod',
      ]);
    }
    throw const FormatException('Invalid courier');
  }
}
