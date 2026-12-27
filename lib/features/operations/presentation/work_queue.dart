import 'package:flutter/widgets.dart';

/// A task can leave the queue while an operator is reviewing it. If a later
/// page disappears, check the first page before declaring the queue empty.
/// Only repeat the read, never the action that changed the queue.
mixin WorkQueue<W extends StatefulWidget, T> on State<W> {
  int page = 1;
  int _revision = 0;
  late Future<T> result = fetchPage(1);

  Future<T> fetchPage(int number);
  bool isEmpty(T data);

  void load(int number) {
    setState(() {
      page = number;
      result = _load(number, ++_revision);
    });
  }

  Future<T> _load(int number, int revision) async {
    final data = await fetchPage(number);
    if (number > 1 && mounted && revision == _revision && isEmpty(data)) {
      // FutureBuilder will rebuild once the fallback completes. If it fails,
      // retry the first page too, even when several pages have disappeared.
      page = 1;
      return fetchPage(1);
    }
    return data;
  }
}
