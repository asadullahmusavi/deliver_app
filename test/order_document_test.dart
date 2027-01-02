import 'dart:typed_data';

import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_access.dart';
import 'package:delivery_portal/features/masar_ai/data/ai_composer_repository.dart';
import 'package:delivery_portal/features/masar_ai/data/portal_chat.dart';
import 'package:delivery_portal/features/masar_ai/presentation/masar_ai_screen.dart';
import 'package:delivery_portal/features/new_shipment/data/excel_review.dart';
import 'package:delivery_portal/features/new_shipment/data/order_document.dart';
import 'package:delivery_portal/features/new_shipment/presentation/excel_import_screen.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Server extends Fake implements ApiClient {
  int uploads = 0;
  int quotes = 0;
  int size = 120;
  List<List<String>>? custom;
  bool fail = false;
  String expectedFile = 'orders.pdf';
  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    if (path != ApiEndpoints.aiCompose) {
      quotes++;
      throw StateError('Unexpected request: $path');
    }
    uploads++;
    final file = (data as FormData).files.single;
    expect(file.key, 'document');
    expect(file.value.filename, expectedFile);
    if (fail) {
      throw const AppException(code: 'document_ocr_failed', message: 'private');
    }
    if (custom != null) {
      return {
        'tables': [
          {'rows': custom}
        ]
      };
    }
    return {
      'tables': [
        {
          'rows': [
            ['Name', 'Phone', 'Address', 'Contents', 'Pickup address'],
            for (var i = 0; i < size; i++)
              ['Customer $i', '${91000000 + i}', 'Sohar', 'Perfume', 'Seeb'],
          ]
        },
        {
          'rows': [
            [
              'Address',
              'Phone',
              'Name',
              'Delivery company',
              'Contents',
              'Pickup address'
            ],
            ['Nizwa', '99112233', 'Ali', 'Green Line', 'Books', 'Seeb'],
          ]
        }
      ]
    };
  }

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == ApiEndpoints.locations) {
      throw const AppException(message: 'offline');
    }
    expect(path, ApiEndpoints.carriers);
    return {
      'carriers': [
        {
          'name': 'Green Line',
          'id': 7,
          'rates': [
            {
              'service': 'standard',
              'branch_id': null,
              'cod': false,
              'price_baisa': 2000,
              'eta_hours': 24
            }
          ]
        }
      ]
    };
  }
}

final class _Pdf extends PlatformFile {
  @override
  String get name => 'orders.PDF';
  @override
  Stream<Uint8List> readAsByteStream() =>
      Stream.value(Uint8List.fromList([1, 2]));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Picker extends FilePickerPlatform {
  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    expect(allowedExtensions, ['pdf']);
    return [_Pdf()];
  }
}

void main() {
  test('every attachment uses the merchant endpoint with a neutral file name',
      () async {
    final api = _Server()..size = 1;
    final document = OrderDocument(api, PortalChat(api), arabic: false);
    for (final ext in OrderDocument.spreadsheets) {
      api.expectedFile = 'orders.$ext';
      final result = await document.read(ext.toUpperCase(), Uint8List(9));
      final review = ExcelReview(result.sheet);
      expect(review.rows.first['name'], 'Customer 0');
      expect(review.rows.last['carrier_name'], isEmpty);
      expect(review.rows.last['phone'], '99112233');
    }
    expect(api.uploads, OrderDocument.spreadsheets.length);
    expect(api.quotes, 0);
  });

  test('multi-table PDF aligns values by meaning and retains every order',
      () async {
    final api = _Server();
    final document = OrderDocument(api, PortalChat(api), arabic: false);
    final result = await document.read('PDF', Uint8List(1));
    final review = ExcelReview(result.sheet);
    expect(review.rows, hasLength(121));
    expect(review.rows.last['carrier_name'], isEmpty);
    expect(review.rows.last['phone'], '99112233');
    expect(review.rows.first['carrier_name'], isEmpty);
    expect(review.rows.last['name'], 'Ali');
    expect(review.rows.last['address'], 'Nizwa');
    expect(review.rows[119]['phone'], '91000119');
    expect(review.pins, hasLength(121));
    expect(review.orders().last.contents, 'Books');
    expect(review.rows.map((e) => e.row).toSet(), hasLength(121));
    expect(api.uploads, 1);
    expect(api.quotes, 0);
  });

  for (final extension in ['xlsx', 'pdf']) {
    test(
        '$extension keeps phones on their own rows and requires missing ones before checkout',
        () async {
      final api = _Server()
        ..expectedFile = 'orders.$extension'
        ..custom = [
          [
            'Company',
            'Name',
            'Mobile',
            'To',
            'From',
            'Contents',
            'Carrier ID',
            'Sender Phone',
            'Service'
          ],
          [
            'Green Line',
            'Ali',
            '+968 9123-4567',
            'Sohar',
            'Seeb',
            'Paper',
            '1',
            '95555555',
            'VIP'
          ],
          [
            'Green Line',
            'Huda',
            '',
            'Nizwa',
            'Seeb',
            'Tea',
            '1',
            '95555555',
            'VIP'
          ],
          [
            'Green Line',
            'Nora',
            '٠٠٩٦٨٩٢٣٤٥٦٧٨',
            'Sohar',
            'Seeb',
            'Books',
            '1',
            '95555555',
            'VIP'
          ],
        ];
      final result = await OrderDocument(api, PortalChat(api), arabic: false)
          .read(extension, Uint8List(10));
      final review = ExcelReview(result.sheet);
      expect(review.rows, hasLength(3));
      for (final row in review.rows) {
        expect(row['carrier_name'], isEmpty);
        expect(row['carrier_id'], isEmpty);
        expect(row.extra.values, isNot(contains('Green Line')));
        expect(row.requireOrder,
            row == review.rows[1] ? throwsFormatException : returnsNormally);
      }
      expect(review.rows[1]['phone'], isEmpty);
      expect(review.rows[1].problems.keys, contains('phone'));
      expect(review.orders, throwsFormatException);
      review.rows[1].edit({'phone': '91112222'});
      final orders = review.orders();
      expect(orders.map((e) => e.phone),
          ['+96891234567', '+96891112222', '+96892345678']);
      expect(orders.map((e) => e.service), everyElement('vip'));
      expect(api.quotes, 0);
    });
  }

  test('extensionless uploads require the PDF signature', () async {
    final api = _Server()..size = 1;
    final document = OrderDocument(api, PortalChat(api), arabic: false);
    await expectLater(document.read('', Uint8List(10)), throwsFormatException);
    final result =
        await document.read('', Uint8List.fromList('%PDF-1.7'.codeUnits));
    expect(api.uploads, 1);
    expect(result.sheet.data, hasLength(2));
  });

  test('invalid extensions and unreadable pages cannot create partial orders',
      () async {
    final api = _Server()..fail = true;
    final document = OrderDocument(api, PortalChat(api), arabic: false);
    await expectLater(
        document.read('exe', Uint8List(5)), throwsFormatException);
    await expectLater(
        document.read('pdf', Uint8List(0)), throwsFormatException);
    expect(api.uploads, 0);
    await expectLater(
        document.read('pdf', Uint8List(2)),
        throwsA(isA<FormatException>()
            .having((e) => e.message, 'message', isNot(contains('private')))));
    expect(api.uploads, 1);
    api
      ..fail = false
      ..size = 200;
    final overflow = await document.read('pdf', Uint8List(2));
    expect(() => ExcelReview(overflow.sheet), throwsFormatException);
    expect(api.quotes, 0);
  });

  testWidgets('paperclip opens PDF directly in editable review without booking',
      (tester) async {
    // The composer and loading indicators can animate continuously on web.
    // Wait for each destination to appear and the route animation to finish.
    Future<void> ready(Finder target) async {
      for (var i = 0; i < 50 && target.evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 400));
      expect(target, findsOneWidget);
    }

    final original = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _Picker();
    addTearDown(() => FilePickerPlatform.instance = original);
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final client = _Server();
    await tester.pumpWidget(MaterialApp(
        builder: (_, child) => LiveScope(
            client: client,
            child: MerchantScope(
                access: MerchantAccess.approved,
                refresh: () {},
                submitted: (_) {},
                child: child!)),
        home: Scaffold(
            body: MasarAiScreen(
                repository: AiComposerRepository(client),
                loc: loc,
                createChat: () => PortalChat(client)))));
    await ready(find.byIcon(Icons.attach_file_rounded));
    await tester.tap(find.byIcon(Icons.attach_file_rounded));
    await ready(find.byIcon(Icons.picture_as_pdf_outlined));
    await tester.tap(find.byIcon(Icons.picture_as_pdf_outlined));
    await ready(find.byType(ExcelImportScreen));
    await ready(find.text('121 orders without a company'));
    expect(find.text('Review order'), findsOneWidget);
    final screen =
        tester.widget<ExcelImportScreen>(find.byType(ExcelImportScreen));
    expect(screen.review.rows.length, 121);
    expect(find.text('121 orders without a company'), findsOneWidget);
    expect(client.uploads, 1);
    expect(client.quotes, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
