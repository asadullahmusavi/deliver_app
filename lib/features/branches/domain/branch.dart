import 'package:latlong2/latlong.dart';

class Branch {
  const Branch(this.name,
      {this.company = '',
      this.governorate = '',
      this.wilayat = '',
      this.hours = '',
      this.point});
  final String name, company, governorate, wilayat, hours;
  final LatLng? point;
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
