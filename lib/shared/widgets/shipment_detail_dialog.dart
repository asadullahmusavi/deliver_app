import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../core/theme/app_palette.dart';
import 'masar_widgets.dart';

class ShipmentDetailData {
  const ShipmentDetailData({
    required this.tracking,
    required this.carrierIndex,
    required this.incoming,
    required this.homeDelivery,
    required this.from,
    required this.to,
    required this.partyLabel,
    required this.partyValue,
    required this.contents,
    required this.dateLabel,
    required this.statusIndex,
    this.priceOmr,
  });

  final String tracking;
  final int carrierIndex;
  final bool incoming;
  final bool homeDelivery;
  final String from;
  final String to;
  final String partyLabel;
  final String partyValue;
  final String contents;
  final String dateLabel;
  final int statusIndex;
  final double? priceOmr;
}

Future<void> showShipmentDetailDialog(
  BuildContext context,
  AppLocaleController locale,
  ShipmentDetailData data, {
  void Function(String message)? onNotify,
}) {
  final CarrierSpec carrier = AppPalette.carrierAt(data.carrierIndex);
  final bool isAr = locale.isArabic;

  final String headerPrefix = data.incoming
      ? (isAr ? 'شحنة واردة' : 'Incoming shipment')
      : (isAr ? 'شحنة صادرة' : 'Outgoing shipment');
  final String modeText = data.homeDelivery
      ? (isAr ? 'توصيل للمنزل' : 'Home delivery')
      : (isAr ? 'استلام من الفرع' : 'Branch pickup');

  final List<String> steps = data.homeDelivery
      ? <String>[
          isAr ? 'تم إنشاء الطلب' : 'Order created',
          isAr ? 'تم الاستلام من المرسل' : 'Picked up from sender',
          isAr ? 'قيد النقل' : 'In transit',
          isAr ? 'خرجت للتوصيل' : 'Out for delivery',
          isAr ? 'تم التسليم' : 'Delivered',
        ]
      : <String>[
          isAr ? 'تم إنشاء الطلب' : 'Order created',
          isAr ? 'تم الاستلام من المرسل' : 'Picked up from sender',
          isAr ? 'قيد النقل' : 'In transit',
          isAr ? 'جاهزة في الفرع' : 'Ready at branch',
          isAr ? 'تم الاستلام' : 'Collected',
        ];

  final int activeIndex = data.statusIndex.clamp(0, steps.length - 1);
  final bool isDelivered = activeIndex == steps.length - 1;

  final List<List<String>> metaRows = <List<String>>[
    <String>[isAr ? 'من' : 'From', data.from],
    <String>[isAr ? 'إلى' : 'To', data.to],
    <String>[data.partyLabel, data.partyValue],
    <String>[isAr ? 'المحتويات' : 'Contents', data.contents],
    <String>[isAr ? 'التاريخ' : 'Date', data.dateLabel],
    if (data.priceOmr != null)
      <String>[
        isAr ? 'السعر' : 'Price',
        '${data.priceOmr!.toStringAsFixed(3)} ${isAr ? 'ر.ع' : 'OMR'}',
      ],
  ];

  return showBlurredDialog<void>(
    context,
    locale,
    Material(
      color: AppPalette.surface,
      borderRadius: BorderRadius.circular(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '$headerPrefix · ${data.tracking}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppPalette.navy,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${carrier.name} · $modeText',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppPalette.sub,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: data.tracking));
                      onNotify?.call(locale.tr('code_copied'));
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.copy_rounded, size: 16, color: AppPalette.faint),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppPalette.field,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppPalette.line),
                ),
                child: Column(
                  children: List.generate(metaRows.length, (int i) {
                    final bool isLast = i == metaRows.length - 1;
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: isLast
                            ? null
                            : const Border(bottom: BorderSide(color: AppPalette.line)),
                      ),
                      child: Row(
                        children: <Widget>[
                          Text(
                            metaRows[i][0],
                            style: const TextStyle(fontSize: 12.5, color: AppPalette.sub),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              metaRows[i][1],
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppPalette.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 18),
              ...List.generate(steps.length, (int i) {
                final bool completed = i < activeIndex || (isDelivered && i == activeIndex);
                final bool isCurrent = i == activeIndex && !isDelivered;
                final bool hasRailBelow = i < steps.length - 1;

                Widget marker;
                if (isCurrent) {
                  marker = Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppPalette.surface,
                      border: Border.all(color: AppPalette.blue, width: 2.6),
                    ),
                  );
                } else {
                  marker = Container(
                    width: 11,
                    height: 11,
                    margin: const EdgeInsets.only(top: 3.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: completed ? AppPalette.blue : const Color(0xFFCFD6E6),
                    ),
                  );
                }

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        width: 18,
                        child: Column(
                          children: <Widget>[
                            marker,
                            if (hasRailBelow)
                              Expanded(
                                child: Container(
                                  width: 1.5,
                                  margin: const EdgeInsets.symmetric(vertical: 2),
                                  color: i < activeIndex
                                      ? AppPalette.blue.withValues(alpha: 0.45)
                                      : AppPalette.line,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: hasRailBelow ? 12 : 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                steps[i],
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.25,
                                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                                  color: (completed || isCurrent)
                                      ? AppPalette.ink
                                      : AppPalette.faint,
                                ),
                              ),
                              if (isCurrent) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  isAr ? 'الحالة الحالية' : 'Current status',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppPalette.sub,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppPalette.navy,
                    side: const BorderSide(color: AppPalette.line, width: 1.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    locale.tr('close'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}