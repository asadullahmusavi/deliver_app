import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets('The initial center never doubles as a confirmed pickup',
      (tester) async {
    const center = LatLng(23.556, 58.405);
    const destination = LatLng(23.58456, 58.42273);
    final routes = <OmanRouteResult>[];
    final lines = find.byWidgetPredicate((widget) => widget is PolylineLayer);
    final road = find.byTooltip('show_road_route');
    Future<void> show({required bool pickup, required bool recipient}) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: OmanRouteMap(
            tr: (key) => key,
            fromPoint: center,
            toPoint: destination,
            hasPickup: pickup,
            hasDestination: recipient,
            onRouteComputed: routes.add,
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    LatLng focus() => tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .mapController!
        .camera
        .center;

    await show(pickup: false, recipient: false);
    expect(find.text('From'), findsNothing);
    expect(find.text('1'), findsNothing);
    expect(focus().latitude, closeTo(center.latitude, .0001));
    await show(pickup: false, recipient: true);
    expect(find.text('From'), findsNothing);
    expect(find.text('1'), findsOneWidget);
    expect(focus().latitude, closeTo(destination.latitude, .0001));
    expect(focus().longitude, closeTo(destination.longitude, .0001));
    expect(road, findsNothing);
    expect(lines, findsNothing);
    expect(routes, isEmpty);

    // Explicitly choosing the exact center still needs to start the route.
    await show(pickup: true, recipient: true);
    expect(find.text('From'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(road, findsOneWidget);
    expect(lines, findsOneWidget);
    expect(routes.single.points, [center, destination]);

    await show(pickup: false, recipient: true);
    expect(find.text('From'), findsNothing);
    expect(find.text('1'), findsOneWidget);
    expect(road, findsNothing);
    expect(lines, findsNothing);
    expect(routes, hasLength(1));
  });
}
