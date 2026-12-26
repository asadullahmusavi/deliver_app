import 'package:flutter/widgets.dart';

import 'api_client.dart';

/// The signed-in portal and its modal routes share one authenticated client.
/// Previews work without this scope and never need a token.
class LiveScope extends InheritedWidget {
  const LiveScope({required this.client, required super.child, super.key});

  final ApiClient? client;

  static ApiClient? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LiveScope>()?.client;

  @override
  bool updateShouldNotify(LiveScope oldWidget) => oldWidget.client != client;
}
