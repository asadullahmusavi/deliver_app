import 'package:latlong2/latlong.dart';

import '../../new_shipment/domain/oman_place.dart';

class Branch {
  const Branch(this.name,
      {this.id,
      this.company = '',
      this.carrierIds = const [],
      this.hasCarrierList = false,
      this.governorate = '',
      this.wilayat = '',
      this.hours = '',
      this.point});
  final String? id;
  final List<int> carrierIds;
  // Legacy directories omit carrier_ids. An explicit empty list has no rates.
  final bool hasCarrierList;
  Iterable<String> get companies => company
      .split(' · ')
      .map((name) => name.trim())
      .where((s) => s.isNotEmpty);
  String get label => [name, if (wilayat.isNotEmpty) wilayat].join(' · ');
  int? get numericId => int.tryParse(id ?? '');
  String get choiceKey => numericId == null ? 'name:$label' : 'id:$id';
  String get choiceLabel => numericId == null ? label : '$label · #$id';
  final String name, company, governorate, wilayat, hours;
  final LatLng? point;

  // Refresh creates new objects. Prefer a server ID, and match old directory
  // formats by name and area only when they identify a single mapped branch.
  Branch? refreshedIn(List<Branch> branches) {
    final matches = branches.where((b) =>
        b.point != null &&
        (id != null
            ? b.id == id
            : b.name == name &&
                b.company == company &&
                b.governorate == governorate &&
                b.wilayat == wilayat));
    return matches.singleOrNull ??
        matches.where((b) => b.point == point).singleOrNull;
  }
}

class BranchFilter {
  String query = '', governorate = '', wilayat = '', company = '';

  void setRegion(String value) {
    governorate = value;
    wilayat = '';
  }

  bool inRegion(Branch b) =>
      governorate.isEmpty || governorate == b.governorate;

  List<Branch> matches(List<Branch> data, String Function(String) translate) {
    final term = query.trim().toLowerCase();
    final areas = Place.aliasesFor(term);
    // The live directory returns the joined names in carrier_ids order.
    // Resolve a filter to memberships, with name matching for legacy rows.
    final selectedIds = <int>{};
    if (company.isNotEmpty) {
      for (final branch in data) {
        final names = branch.companies.toList();
        if (names.length != branch.carrierIds.length) continue;
        for (final (index, name) in names.indexed) {
          if (name == company) selectedIds.add(branch.carrierIds[index]);
        }
      }
    }
    bool matchesCompany(Branch branch) {
      if (company.isEmpty) return true;
      if (branch.carrierIds.isEmpty || selectedIds.isEmpty) {
        return branch.companies.contains(company);
      }
      return branch.carrierIds.any(selectedIds.contains);
    }

    bool matchesText(String value) =>
        value.toLowerCase().contains(term) ||
        translate(value).toLowerCase().contains(term) ||
        areas.any((alias) => value.toLowerCase().contains(alias));
    return data
        .where((b) =>
            inRegion(b) &&
            (wilayat.isEmpty || b.wilayat == wilayat) &&
            matchesCompany(b) &&
            (term.isEmpty ||
                [b.name, b.company, b.governorate, b.wilayat].any(matchesText)))
        .toList();
  }
}
