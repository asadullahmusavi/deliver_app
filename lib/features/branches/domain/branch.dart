import 'package:latlong2/latlong.dart';

class Branch {
  const Branch(this.name,
      {this.id,
      this.company = '',
      this.governorate = '',
      this.wilayat = '',
      this.hours = '',
      this.point});
  final String? id;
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
    return data
        .where((b) =>
            inRegion(b) &&
            (wilayat.isEmpty || b.wilayat == wilayat) &&
            (company.isEmpty || b.company == company) &&
            (term.isEmpty ||
                [b.name, b.company, b.governorate, b.wilayat].any((s) =>
                    s.toLowerCase().contains(term) ||
                    translate(s).toLowerCase().contains(term))))
        .toList();
  }
}
