import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

const int bulkExcelMaxBytes = 4 * 1024 * 1024;

/// Actual Excel coordinates are kept even across blank rows and columns.
class ExcelRow {
  const ExcelRow(this.number, this.cells);
  final int number;
  final Map<String, String> cells;
}

/// Reads only the selected visible worksheet. No formulas are evaluated and
/// no links, macros, or other embedded content are opened.
class ExcelWorkbook {
  ExcelWorkbook._(this._arabic);

  factory ExcelWorkbook.open(Uint8List bytes, {bool arabic = false}) {
    final workbook = ExcelWorkbook._(arabic);
    workbook._guard(() => workbook._open(bytes));
    return workbook;
  }

  final bool _arabic;
  final _entries = <String, ZipFileHeader>{};
  final _paths = <String>[];
  late final List<String> sheetNames;
  late final List<String> _shared =
      _children(_xml('xl/sharedStrings.xml'), 'si')
          .map(_richText)
          .toList(growable: false);

  T _guard<T>(T Function() work) {
    try {
      return work();
    } on _SheetError catch (error) {
      throw FormatException(error.message);
    } catch (_) {
      // XML and ZIP errors can include private spreadsheet contents.
      throw FormatException(_arabic
          ? 'تعذّر قراءة الملف. اختر ملف Excel بصيغة ‎.xlsx من دون كلمة مرور.'
          : 'Cannot read this file. Choose an unlocked Excel .xlsx workbook.');
    }
  }

  Never _fail(String en, String ar, [int? row]) {
    final prefix =
        row == null ? '' : (_arabic ? 'الصف $row — ' : 'Row $row — ');
    throw _SheetError(prefix + (_arabic ? ar : en));
  }

  void _open(Uint8List bytes) {
    if (bytes.length > bulkExcelMaxBytes) {
      _fail('Maximum file size is 4 MB.', 'الحد الأقصى لحجم الملف 4 ميغابايت.');
    }
    // Inspect the directory before inflating anything. archive >= 4.8.3
    // enforces each entry's declared size during decompression.
    final input = InputMemoryStream(bytes, byteOrder: ByteOrder.littleEndian);
    var total = 0;
    for (final h in ZipDirectory().headers(input, verify: true)) {
      final path = h.filename;
      total += h.uncompressedSize;
      if (_entries.length >= 128 ||
          h.uncompressedSize < 0 ||
          h.uncompressedSize > bulkExcelMaxBytes ||
          total > 3 * bulkExcelMaxBytes ||
          _entries.containsKey(path) ||
          h.generalPurposeBitFlag.isOdd ||
          (h.compressionMethod != 0 && h.compressionMethod != 8) ||
          path.toLowerCase().endsWith('.bin') ||
          path.toLowerCase().startsWith('xl/externallinks/')) {
        _fail('Use a smaller workbook without macros or linked files.',
            'استخدم ملفاً أصغر من دون وحدات ماكرو أو روابط خارجية.');
      }
      _entries[path] = h;
    }
    if (!_entries.containsKey('[Content_Types].xml')) {
      throw const FormatException();
    }

    // Relationship IDs, sheet IDs and worksheet filenames are independent.
    // A merchant can reorder or rename tabs without changing their filenames.
    final sheets =
        _children(_children(_xml('xl/workbook.xml'), 'sheets').single, 'sheet');
    final names = <String>[];
    final targets = <String, String>{};
    const rels = 'xl/_rels/workbook.xml.rels';
    final validPath = RegExp(r'^xl/worksheets/[^/\\:?#]+\.xml$');
    if (_entries.containsKey(rels)) {
      for (final rel in _children(_xml(rels), 'Relationship')) {
        if (!(rel.getAttribute('Type') ?? '').endsWith('/worksheet')) continue;
        final id = rel.getAttribute('Id')!;
        final target = rel.getAttribute('Target')!;
        final path =
            target.startsWith('/') ? target.substring(1) : 'xl/$target';
        if ((rel.getAttribute('TargetMode') ?? 'Internal') != 'Internal' ||
            !validPath.hasMatch(path) ||
            targets.containsKey(id)) {
          throw const FormatException();
        }
        targets[id] = path;
      }
    }
    for (final sheet in sheets) {
      if ((sheet.getAttribute('state') ?? 'visible') != 'visible') continue;
      final id = sheet.getAttribute('id', namespaceUri: '*');
      final path = !_entries.containsKey(rels) && sheets.length == 1
          ? _entries.keys.where(validPath.hasMatch).single
          : targets[id];
      if (path == null) continue; // Charts and other non-worksheet tabs.
      final name = sheet.getAttribute('name')!;
      if (name.trim().isEmpty ||
          name.length > 128 ||
          names.contains(name) ||
          !_entries.containsKey(path) ||
          _paths.contains(path)) {
        throw const FormatException();
      }
      names.add(name);
      _paths.add(path);
    }
    if (names.isEmpty) {
      _fail('Show at least one worksheet before importing.',
          'أظهر ورقة عمل واحدة على الأقل قبل الاستيراد.');
    }
    sheetNames = List.unmodifiable(names);
  }

  XmlElement _xml(String path) {
    final entry = _entries[path]!;
    final data = entry.file!.getStream().toUint8List();
    if (data.length != entry.uncompressedSize) throw const FormatException();
    final text = utf8.decode(data);
    if (text.contains('<!DOCTYPE') ||
        text.contains('<!ENTITY') ||
        '<'.allMatches(text).take(40001).length > 40000) {
      throw const FormatException();
    }
    return XmlDocument.parse(text).rootElement;
  }

  static Iterable<XmlElement> _children(XmlElement node, String tag) =>
      node.childElements.where((child) => child.name.local == tag);

  static bool _hidden(XmlElement element) {
    final size = element.name.local == 'row' ? 'ht' : 'width';
    return const {'1', 'true'}
            .contains(element.getAttribute('hidden')?.toLowerCase()) ||
        double.tryParse(element.getAttribute(size) ?? '') == 0;
  }

  static final _ref = RegExp(r'^([A-Za-z]{1,3})([1-9]\d{0,6})$');

  List<ExcelRow> read(int index) => _guard(() {
        final page = _xml(_paths[index]);
        if (_children(page, 'cols')
            .expand((cols) => _children(cols, 'col'))
            .any(_hidden)) {
          _fail('Unhide all columns before importing.',
              'أظهر كل الأعمدة قبل الاستيراد.');
        }
        // The top-left cell carries the text of a merged title. Never fill it
        // across, or infer any values for subsequent rows of a merged range.
        final rows = <ExcelRow>[];
        final columns = <String>{};
        var previous = 0;
        final data = _children(page, 'sheetData').single;
        for (final row in _children(data, 'row')) {
          final number = int.parse(row.getAttribute('r')!);
          if (number <= previous || number > 1048576) {
            throw const FormatException();
          }
          previous = number;
          final cells = <String, String>{};
          final seen = <String>{};
          for (final cell in _children(row, 'c')) {
            final match = _ref.firstMatch(cell.getAttribute('r') ?? '');
            if (match == null || int.parse(match[2]!) != number) {
              throw const FormatException();
            }
            final column = match[1]!.toUpperCase();
            if (!seen.add(column) ||
                (column.length == 3 && column.compareTo('XFD') > 0)) {
              throw const FormatException();
            }
            final raw = _cell(cell, number);
            if (raw.length > 2048) {
              _fail(
                  'A cell is too long.', 'نص إحدى الخلايا طويل جداً.', number);
            }
            final value = raw.trim();
            if (value.isEmpty) continue;
            columns.add(column);
            if (columns.length > 128) {
              _fail('Choose a worksheet with at most 128 columns.',
                  'اختر ورقة عمل فيها 128 عموداً كحد أقصى.', number);
            }
            cells[column] = value;
          }
          if (cells.isEmpty) continue;
          if (_hidden(row)) {
            _fail('Unhide or delete this row before importing.',
                'أظهر هذا الصف أو احذفه قبل الاستيراد.', number);
          }
          if (rows.length >= 500) {
            _fail('Choose a worksheet with at most 500 non-empty rows.',
                'اختر ورقة عمل فيها 500 صف غير فارغ كحد أقصى.');
          }
          rows.add(ExcelRow(number, Map.unmodifiable(cells)));
        }
        return List<ExcelRow>.unmodifiable(rows);
      });

  static String _richText(XmlElement item) {
    final value = StringBuffer();
    for (final child in item.childElements) {
      if (child.name.local == 't') value.write(child.innerText);
      if (child.name.local == 'r') {
        for (final text in _children(child, 't')) {
          value.write(text.innerText);
        }
      }
    }
    return value.toString();
  }

  static final _scientific =
      RegExp(r'^(\d)(?:\.(\d{1,14}))?[Ee]\+?0?(\d|1[0-4])$');
  static final _trailingZeroes = RegExp(r'\.0+$');

  String _cell(XmlElement cell, int row) {
    if (_children(cell, 'f').isNotEmpty) {
      _fail('Paste values instead of formulas.',
          'الصق القيم بدلاً من المعادلات.', row);
    }
    final value = _children(cell, 'v').singleOrNull?.innerText ?? '';
    switch (cell.getAttribute('t')) {
      case 's':
        return _shared[int.parse(value)];
      case 'inlineStr':
        final item = _children(cell, 'is').singleOrNull;
        return item == null ? '' : _richText(item);
      case 'str':
      case 'd':
        return value;
      case 'b':
        if (value.isEmpty) return '';
        if (value != '1' && value != '0') throw const FormatException();
        return value == '1' ? 'TRUE' : 'FALSE';
      case 'n':
      case null:
        // Some exports encode an entire phone number as 9.6891234567E+10.
        // Expand only exact integers. Never round an amount.
        final scientific = _scientific.firstMatch(value);
        if (scientific != null) {
          final fraction =
              (scientific[2] ?? '').replaceFirst(RegExp(r'0+$'), '');
          final exponent = int.parse(scientific[3]!);
          if (fraction.length <= exponent) {
            return scientific[1]! + fraction.padRight(exponent, '0');
          }
        }
        return value.replaceFirst(_trailingZeroes, '');
      default:
        _fail('Check this row for Excel errors.',
            'تحقق من وجود أخطاء Excel في هذا الصف.', row);
    }
  }
}

class _SheetError implements Exception {
  const _SheetError(this.message);
  final String message;
}
