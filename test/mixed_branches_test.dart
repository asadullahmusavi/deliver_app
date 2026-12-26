import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/branches/data/demo_directory.dart';
import 'package:delivery_portal/features/branches/domain/branch.dart';
import 'package:delivery_portal/features/branches/presentation/branches_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  int requests = 0;
  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    requests++;
    return {
      'branches': [
        {'name': 'Depot', 'city': 'Sur', 'company': '', 'latitude': null}
      ]
    };
  }
}

// A fixture without map pins keeps widget tests independent of online tiles.
class _Directory extends Fake implements BranchesRepositoryImpl {
  _Directory({this.demo = false});
  @override
  final bool demo;
  int requests = 0;
  bool failed = false;
  bool empty = false;

  @override
  BranchesRepositoryImpl get preview => _Directory(demo: true);

  @override
  Future<List<Branch>> directory() async {
    requests++;
    if (failed) throw Exception('Offline');
    if (empty) return [];
    return demo ? const [Branch('Sample')] : const [Branch('Depot')];
  }
}

void main() {
  test('Exploring samples cannot supply live coordinates or quote choices',
      () async {
    final api = _Api();
    final live = BranchesRepositoryImpl(api, demo: false);
    final branch = (await live.directory()).single;
    expect(branch.company, isEmpty);
    expect(branch.point, isNull);
    expect(branch.hours, isEmpty);
    expect(await live.preview.directory(), same(demoDirectory));
    expect(api.requests, 1);
    expect(await live.fetchBranches(), ['Depot · Sur']);
  });

  testWidgets('Preview preserves live searches, empty states and retry',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    final live = _Directory();
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: BranchesScreen(repository: live, loc: loc)));
    await tester.pumpAndSettle();
    final preview = find.text(loc.tr('view_demo_branches'));
    expect(find.text('Depot'), findsOneWidget);
    expect(find.text('Sample'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Dep');
    await tester.pumpAndSettle();
    await tester.tap(preview);
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('demo_badge')), findsOneWidget);
    expect(find.text('Sample'), findsOneWidget);
    expect(find.text('Depot'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Dep'), findsOneWidget);
    expect(find.text('Depot'), findsOneWidget);
    expect(live.requests, 1);

    live.failed = true;
    await tester.tap(find.byTooltip(loc.tr('refresh')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('retry')), findsOneWidget);
    expect(preview, findsOneWidget);
    live
      ..failed = false
      ..empty = true;
    await tester.tap(find.text(loc.tr('retry')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('empty')), findsOneWidget);
    expect(preview, findsOneWidget);
    expect(find.text('Sample'), findsNothing);
  });
}
