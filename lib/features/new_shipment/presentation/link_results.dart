import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../data/map_link.dart';
import '../domain/oman_place.dart';

String? areaDescription(AppLocaleController loc, Place place) {
  final key = place.governorateKey;
  if (key == null) return place.alternative;
  return loc.tr('pickup_area', params: {
    'area': place.wilayat ?? place.name,
    'region': loc.tr(key),
  });
}

/// Key this panel by input so an older network result cannot confirm a new link.
class LinkResults extends StatefulWidget {
  const LinkResults(this.loc, this.input, this.onConfirm, {required super.key});
  final AppLocaleController loc;
  final String input;
  final ValueChanged<Place> onConfirm;

  @override
  State<LinkResults> createState() => _LinkResultsState();
}

class _LinkResultsState extends State<LinkResults> {
  List<Place> matches = const [];
  Place? selection;
  bool loading = false;
  bool started = false;
  String? error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!started) {
      started = true;
      resolve();
    }
  }

  Future<void> resolve() async {
    final short = MapLink.shortUrl(widget.input);
    var value = widget.input;
    if (short != null) {
      final client = LiveScope.maybeOf(context);
      if (client == null) {
        error = 'link_unresolved';
        return;
      }
      setState(() {
        loading = true;
        error = null;
      });
      try {
        value = await MapLink.expand(client, short);
      } on Exception {
        if (!mounted) return;
        setState(() {
          loading = false;
          error = 'link_unresolved';
        });
        return;
      }
      if (!mounted) return;
    }
    setState(() {
      loading = false;
      matches = MapLink.results(value, arabic: widget.loc.isArabic);
      selection = matches.singleOrNull;
      if (matches.isEmpty) {
        error = Place.outsideRegion(value)
            ? 'outside_booking_area'
            : value.isEmpty
                ? 'coordinates_hint'
                : 'link_unresolved';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (loading) ...[
          const LinearProgressIndicator(),
          Text(tr('link_loading'))
        ],
        if (error != null)
          Text(tr(error!), style: const TextStyle(color: PortalStyle.muted)),
        if (matches.length > 1) Text(tr('choose_map_point')),
        if (matches.any((place) => place.wilayat != null))
          Text(tr('link_area_hint')),
        for (final place in matches)
          ListTile(
            title: Text(place.name),
            subtitle: place.wilayat == null
                ? null
                : Text(areaDescription(widget.loc, place)!),
            selected: selection == place,
            trailing: Icon(selection == place
                ? Icons.check_circle
                : Icons.circle_outlined),
            onTap: () => setState(() => selection = place),
          ),
        const SizedBox(height: 10),
        Row(children: [
          TextButton(
              onPressed: () => Navigator.maybePop(context),
              child: Text(tr('close'))),
          const SizedBox(width: 10),
          Expanded(
              child: FilledButton(
            onPressed:
                selection == null ? null : () => widget.onConfirm(selection!),
            child: Text(tr('confirm')),
          )),
        ]),
        if (error == 'link_unresolved' &&
            MapLink.shortUrl(widget.input) != null &&
            LiveScope.maybeOf(context) != null)
          TextButton(onPressed: resolve, child: Text(tr('retry'))),
      ],
    );
  }
}
