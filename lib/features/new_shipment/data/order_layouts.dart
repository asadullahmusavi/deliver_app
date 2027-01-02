import 'excel_classifier.dart';
import 'excel_workbook.dart';

/// Convert high-confidence layouts to one row per order. Keep unknown cells
/// for review and fall back to the original sheet on conflicting evidence.
List<ExcelRow> normalizeOrderLayout(List<ExcelRow> rows) {
  if (rows.isEmpty) return rows;
  final labeled = _labeledOrders(rows);
  if (labeled != null) return labeled;
  if (rows.length < 2) return rows;
  final start = rows.first.cells.length == 1 &&
          predictExcelField(rows.first.cells.values.first) == null
      ? 1
      : 0;
  final body = rows.sublist(start);
  final grouped = _grouped(body);
  final vertical = grouped == null ? _vertical(body) : null;
  if (vertical != null) return vertical;

  // Printed reports often repeat the same headings after each page break.
  final table = grouped ?? body;
  final header = table.first.cells;
  final fields = header.values.map(predictExcelField).toSet();
  if (table.length >= 4 && fields.length >= 3 && !fields.contains(null)) {
    final filtered = [
      for (final (i, row) in table.indexed)
        if (i < 2 ||
            i == table.length - 1 ||
            row.cells.length != header.length ||
            header.entries.any((e) => row.cells[e.key] != e.value))
          row
    ];
    if (filtered.length < table.length) {
      return [...rows.take(start), ...filtered];
    }
  }
  return grouped == null ? rows : [...rows.take(start), ...grouped];
}

// Some exports put "Phone: …" and "From: …" in cells instead of a
// heading row. Only reshape complete, consistently labelled records. Do
// not split addresses on commas, URLs on colons or infer missing values.
List<ExcelRow>? _labeledOrders(List<ExcelRow> rows) {
  if (!rows.first.cells.values.any((v) => v.contains(':') || v.contains('：'))) {
    return null;
  }
  final labels = <String, String>{};
  final records = <ExcelRow>[];
  final lines = <ExcelRow>[];
  final pair = RegExp(r'^([^:：]{1,100})[:：]\s*(.*)$');
  for (final row in rows) {
    final fields = <String>{};
    final cells = <String, String>{};
    for (final value in row.cells.values) {
      for (final line in value.split('\n')) {
        if (line.trim().isEmpty) continue;
        final match = pair.firstMatch(line.trim());
        if (match == null) return null;
        final label = match[1]!.trim();
        final field = predictExcelField(label);
        if (field == null || !fields.add(field)) return null;
        final key = labels.putIfAbsent(label, () => _column(labels.length));
        if (labels.length > 128) return null;
        final text = match[2]!.trim();
        if (text.isNotEmpty) cells[key] = text;
        if (fields.length == 1) {
          lines.add(ExcelRow(
              row.number, {'A': label, if (text.isNotEmpty) 'B': text}));
        }
      }
    }
    if (fields.isEmpty) return null;
    if (fields.length > 1) {
      if (cells.isEmpty) return null;
      records.add(ExcelRow(row.number, cells));
    }
  }
  if (records.isEmpty) return _vertical(lines);
  if (labels.length < 3 || records.length != rows.length) return null;
  return [
    ExcelRow(0, {for (final e in labels.entries) e.value: e.key}),
    ...records
  ];
}

int _compare(String a, String b) =>
    a.length == b.length ? a.compareTo(b) : a.length.compareTo(b.length);

String _column(int i) =>
    (i >= 26 ? _column(i ~/ 26 - 1) : '') + String.fromCharCode(65 + i % 26);

String? _role(String? label) => switch (label?.trim().toLowerCase()) {
      'sender' ||
      'pickup' ||
      'from' ||
      'shipper' ||
      'origin' ||
      'المرسل' ||
      'من' ||
      'بيانات المرسل' =>
        'sender',
      'recipient' ||
      'receiver' ||
      'to' ||
      'customer' ||
      'consignee' ||
      'destination' ||
      'المستلم' ||
      'إلى' ||
      'الى' ||
      'بيانات المستلم' =>
        'recipient',
      'item' ||
      'product' ||
      'parcel' ||
      'package' ||
      'الطرد' ||
      'المنتج' =>
        'parcel',
      _ => null,
    };

// A merged "Sender" cell can span Name, Phone and City. Carry only the
// heading's role across that span, never a merchant's actual order data.
List<ExcelRow>? _grouped(List<ExcelRow> rows) {
  if (rows.length < 3) return null;
  final top = rows.first.cells;
  final roles = top.values.map(_role);
  if (!roles.contains('sender') || !roles.contains('recipient')) return null;
  final lower = rows[1].cells;
  final columns = {...top.keys, ...lower.keys}.toList()..sort(_compare);
  final labels = <String, String>{};
  String? role;
  final matched = <String>{};
  for (final c in columns) {
    if (top.containsKey(c)) role = _role(top[c]);
    final child = lower[c];
    if (child == null) {
      labels[c] = top[c]!;
      continue;
    }
    final key = predictExcelField(child);
    if (key == null) return null;
    const contacts = {
      'name',
      'first_name',
      'last_name',
      'phone',
      'address',
      'city',
      'area',
      'governorate',
      'address2'
    };
    if (contacts.contains(key) && role != null) matched.add(role);
    labels[c] = switch (role) {
      'sender' when const {'first_name', 'last_name', 'name'}.contains(key) =>
        'Sender name',
      'sender' when key == 'phone' => 'Sender phone',
      'sender' when contacts.contains(key) => 'Sender address',
      // A bare "Company" below a person belongs to that person. An
      // explicit delivery company remains a carrier, even after a merged cell.
      'sender' ||
      'recipient'
          when key == 'carrier_name' &&
              const {'company', 'company name', 'شركة', 'اسم الشركة', 'الشركة'}
                  .contains(child.trim().toLowerCase()) =>
        '$role $child',
      'parcel' when key == 'name' => 'Parcel contents',
      _ => child,
    };
  }
  if (!matched.containsAll(['sender', 'recipient'])) return null;
  return [ExcelRow(rows[1].number, labels), ...rows.skip(2)];
}

// Field names down the left, with one order per column, or a stack of
// two-column forms. Only split a stack at a repeated first heading.
List<ExcelRow>? _vertical(List<ExcelRow> rows) {
  if (rows.length < 3 || rows.first.cells.isEmpty) return null;
  final columns = rows.expand((r) => r.cells.keys).toSet().toList()
    ..sort(_compare);
  if (columns.length < 2 || columns.length > 128) return null;
  final left = columns.removeAt(0);
  final first = rows.first.cells[left];
  if (first == null ||
      (predictExcelField(first) == null &&
          !const {
            'field',
            'label',
            'order',
            'order id',
            'order no',
            'order number',
            'الحقل',
            'رقم الطلب'
          }.contains(first.toLowerCase())) ||
      rows.first.cells.entries
          .any((e) => e.key != left && predictExcelField(e.value) != null)) {
    return null;
  }

  final blocks = <List<ExcelRow>>[];
  final fields = <String, String>{};
  for (final row in rows) {
    final label = row.cells[left];
    if (label == null || label.length > 100) return null;
    if (label == first) blocks.add([]);
    if (blocks.last.any((r) => r.cells[left] == label)) return null;
    blocks.last.add(row);
    fields.putIfAbsent(label, () => _column(fields.length));
    if (fields.length > 128) return null;
  }
  if (blocks.length > 1 && columns.length > 1) return null;
  final result = [
    ExcelRow(1, {for (final f in fields.entries) f.value: f.key})
  ];
  for (final block in blocks) {
    final known = block
        .map((r) => predictExcelField(r.cells[left]!))
        .whereType<String>()
        .toSet();
    if (known.length < 3 ||
        known.length * 2 < block.length ||
        !known.any(
            const {'address', 'phone', 'pickup_address', 'city'}.contains)) {
      return null;
    }
    for (final col in columns) {
      final cells = {
        for (final row in block)
          if (row.cells[col] case final value?) fields[row.cells[left]]!: value
      };
      if (cells.isEmpty) return null;
      result.add(ExcelRow(result.length + 1, cells));
    }
  }
  return result;
}
