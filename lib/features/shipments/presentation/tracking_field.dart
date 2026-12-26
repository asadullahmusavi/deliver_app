import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';
import 'shipment_detail_sheet.dart';
import 'shipments_controller.dart';

class TrackingField extends StatefulWidget {
  const TrackingField(
      {required this.repository, required this.loc, this.onChanged, super.key});
  final ShipmentsRepository repository;
  final AppLocaleController loc;
  final VoidCallback? onChanged;

  @override
  State<TrackingField> createState() => _TrackingFieldState();
}

class _TrackingFieldState extends State<TrackingField> {
  late final controller = ShipmentsController(widget.repository);
  final input = TextEditingController();
  String? error;
  bool _abandoned = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // IndexedStack keeps hidden tabs mounted. Returning to a tab should not
    // open a lookup started before the user navigated away.
    if (!TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false) {
      _abandoned = true;
    }
  }

  @override
  void dispose() {
    input.dispose();
    controller.dispose();
    super.dispose();
  }

  void details(ShipmentEntity shipment) =>
      showDetails(context, shipment, widget.loc, onChanged: widget.onChanged);

  Future<void> track() async {
    if (controller.tracking.busy) return;
    if (input.text.trim().isEmpty) {
      setState(() => error = 'track_placeholder');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => error = null);
    _abandoned = false;
    await controller.track(input.text);
    if (!mounted ||
        _abandoned ||
        ModalRoute.of(context)?.isCurrent == false ||
        context.findAncestorWidgetOfExactType<Offstage>()?.offstage == true) {
      return;
    }
    final result = controller.tracking.data;
    if (result != null) {
      details(result);
    } else {
      setState(() => error =
          controller.tracking.failed ? 'request_failed' : 'track_not_found');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ListenableBuilder(
      listenable: controller.tracking,
      builder: (context, _) =>
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.inventory_2_outlined,
              size: 17, color: Color(0xFFD97706)),
          const SizedBox(width: 7),
          Expanded(
              child: Text(tr('track_shipment'),
                  style: const TextStyle(fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 6),
        TextField(
          controller: input,
          textDirection:
              input.text.isEmpty ? widget.loc.textDirection : TextDirection.ltr,
          autocorrect: false,
          readOnly: controller.tracking.busy,
          onChanged: (_) {
            setState(() => error = null);
          },
          onSubmitted: (_) => track(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: tr('track_placeholder'),
            errorText: error == null ? null : tr(error!),
            helperText: AppEnv.demo ? tr('track_example') : null,
            prefixIcon:
                const Icon(Icons.search, size: 20, color: PortalStyle.blue),
            suffixIcon: Padding(
              padding: const EdgeInsets.all(4),
              child: FilledButton(
                onPressed: controller.tracking.busy ? null : track,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF102052),
                  minimumSize: const Size(56, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(
                    tr(controller.tracking.busy ? 'loading' : 'track_btn')),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

void showDetails(
    BuildContext context, ShipmentEntity shipment, AppLocaleController loc,
    {VoidCallback? onChanged}) {
  final sheet =
      ShipmentDetailSheet(shipment: shipment, loc: loc, onChanged: onChanged);
  if (MediaQuery.sizeOf(context).width >= 640) {
    showDialog<void>(
        context: context,
        builder: (_) => Dialog(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: sheet),
            ));
  } else {
    showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => sheet);
  }
}
