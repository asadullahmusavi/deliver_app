import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/widgets/masar_widgets.dart';
import '../../../shared/widgets/portal_cards.dart';
import '../../../shared/widgets/shipment_detail_dialog.dart';
import 'shipments_controller.dart';

enum _ShipFilter { all, sent, received, inProgress, delivered }

class ShipmentsScreen extends StatefulWidget {
  const ShipmentsScreen({
    required this.controller,
    required this.localeController,
    this.onOpenBranches,
    this.onGoNewShipment,
    super.key,
  });

  final ShipmentsController controller;
  final AppLocaleController localeController;
  final VoidCallback? onOpenBranches;
  final VoidCallback? onGoNewShipment;

  @override
  State<ShipmentsScreen> createState() => _ShipmentsScreenState();
}

class _ShipmentsScreenState extends State<ShipmentsScreen> {
  _ShipFilter _filter = _ShipFilter.all;
  int _points = 70;
  final int _stamps = 7;
  final int _freeCredits = 0;
  bool _invited = false;

  static const List<Map<String, Object?>> _demoRows = [
    {
      'code': 'MSR-2612-4821',
      'company': 0,
      'incoming': true,
      'title': 'From Al Sharq Perfumes',
      'area': 'Al Sharq Perfumes — Sohar · Perfume',
      'mode': 'Home delivery',
      'status': 'In transit',
      'date': 'Today',
      'price': null,
      'progress': true,
    },
    {
      'code': 'MSR-2612-4790',
      'company': 1,
      'incoming': true,
      'title': 'From Ahmed (my brother)',
      'area': 'Salalah · Gifts',
      'mode': 'Branch pickup',
      'status': 'Ready at branch',
      'date': 'Yesterday',
      'price': null,
      'progress': true,
    },
    {
      'code': 'MSR-2612-4388',
      'company': 2,
      'incoming': true,
      'title': 'From Electronics store',
      'area': 'Electronics store — Muscat · Headphones',
      'mode': 'Home delivery',
      'status': 'Delivered',
      'date': '15 Dec',
      'price': null,
      'progress': false,
    },
    {
      'code': 'MSR-2612-4710',
      'company': 0,
      'incoming': false,
      'title': 'To Salim Al Harthy',
      'area': 'Sur · Documents',
      'mode': 'Home delivery',
      'status': 'In transit',
      'date': '19 Dec',
      'price': 1.900,
      'progress': true,
    },
    {
      'code': 'MSR-2612-4762',
      'company': 0,
      'incoming': false,
      'title': 'To Umm Ahmed',
      'area': 'Salalah · Perfume',
      'mode': 'Branch pickup',
      'status': 'Ready at branch',
      'date': '18 Dec',
      'price': 2.800,
      'progress': true,
    },
    {
      'code': 'MSR-2612-4413',
      'company': 2,
      'incoming': false,
      'title': 'To Khalid Al Balushi',
      'area': 'Al Khoudh, Seeb · Gift',
      'mode': 'Home delivery',
      'status': 'Delivered',
      'date': '16 Dec',
      'price': 2.100,
      'progress': false,
    },
    {
      'code': 'MSR-2612-4307',
      'company': 3,
      'incoming': false,
      'title': 'To Maryam Al Kindi',
      'area': 'Al Amerat · Books',
      'mode': 'Branch pickup',
      'status': 'Delivered',
      'date': '13 Dec',
      'price': 1.200,
      'progress': false,
    },
    {
      'code': 'MSR-2612-4256',
      'company': 1,
      'incoming': false,
      'title': 'To Hilal Al Riyami',
      'area': 'Nizwa · Clothes',
      'mode': 'Home delivery',
      'status': 'Delivered',
      'date': '22 Nov',
      'price': 2.600,
      'progress': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Controller seeds initial shipments.
  }

  void _toast(String msg) {
    final ScaffoldMessengerState m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(content: Text(msg)));
  }

  void _lookup(String code, void Function(String? err) setError) {
    final String norm = code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    Map<String, Object?>? hit;
    for (final Map<String, Object?> row in _demoRows) {
      final String c = (row['code'] as String).toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
      if (c == norm) {
        hit = row;
        break;
      }
    }
    if (hit == null) {
      setError(widget.localeController.tr('track_not_found'));
      return;
    }
    setError(null);
    _openDetail(hit);
  }

  void _openDetail(Map<String, Object?> row) {
    final AppLocaleController loc = widget.localeController;
    final bool incoming = row['incoming'] as bool;
    final String status = row['status'] as String;
    final int statusIndex = switch (status) {
      'Order created' => 0,
      'Picked up from sender' => 1,
      'In transit' => 2,
      'Out for delivery' || 'Ready at branch' => 3,
      'Delivered' || 'Collected' => 4,
      _ => 2,
    };

    final String from = row['from'] as String? ?? (row['area'] as String);
    final String to = row['to'] as String? ?? 'Home â€” Bawshar';
    final String partyLabel = incoming
        ? (loc.isArabic ? 'Ø§Ù„Ù…Ø±Ø³Ù„' : 'Sender')
        : loc.tr('detail_recipient');
    final String partyValue = row['party'] as String? ??
        (incoming
            ? (row['title'] as String).replaceFirst('From ', '')
            : (row['title'] as String).replaceFirst('To ', ''));

    showShipmentDetailDialog(
      context,
      loc,
      ShipmentDetailData(
        tracking: row['code'] as String,
        carrierIndex: row['company'] as int,
        incoming: incoming,
        homeDelivery: (row['mode'] as String) == 'Home delivery',
        from: from,
        to: to,
        partyLabel: partyLabel,
        partyValue: partyValue,
        contents: (row['area'] as String).split('Â·').last.trim(),
        dateLabel: row['date'] as String,
        statusIndex: statusIndex,
        priceOmr: row['price'] as double?,
      ),
      onNotify: _toast,
    );
  }

  List<Map<String, Object?>> _filteredRows() {
    switch (_filter) {
      case _ShipFilter.all:
        return _demoRows;
      case _ShipFilter.sent:
        return _demoRows.where((Map<String, Object?> r) => !(r['incoming'] as bool)).toList();
      case _ShipFilter.received:
        return _demoRows.where((Map<String, Object?> r) => r['incoming'] as bool).toList();
      case _ShipFilter.inProgress:
        return _demoRows.where((Map<String, Object?> r) => r['progress'] as bool).toList();
      case _ShipFilter.delivered:
        return _demoRows.where((Map<String, Object?> r) => !(r['progress'] as bool)).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocaleController loc = widget.localeController;
    final List<Map<String, Object?>> rows = _filteredRows();

    final int sentCount = _demoRows.where((Map<String, Object?> r) => !(r['incoming'] as bool)).length;
    final int recvCount = _demoRows.where((Map<String, Object?> r) => r['incoming'] as bool).length;
    final int progCount = _demoRows.where((Map<String, Object?> r) => r['progress'] as bool).length;
    final int delivCount = _demoRows.length - progCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 112),
      children: <Widget>[
        Row(
          children: <Widget>[
            const TreendsLogo(),
            const Spacer(),
            if (widget.onOpenBranches != null) ...<Widget>[
              CircleIconBtn(icon: Icons.storefront_outlined, onTap: widget.onOpenBranches!),
              const SizedBox(width: 8),
            ],
            CircleIconBtn(
              icon: Icons.translate,
              onTap: loc.toggleLanguage,
              child: Text(
                loc.isArabic ? 'EN' : 'ع',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppPalette.navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Text(
              loc.tr('nav_shipments'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppPalette.navy,
              ),
            ),
            const SizedBox(width: 8),
            DemoBadge(label: loc.tr('demo_tag')),
          ],
        ),
        const SizedBox(height: 12),
        TrackCard(locale: loc, onLookup: _lookup),
        const SizedBox(height: 12),
        RewardsCard(
          locale: loc,
          points: _points,
          stamps: _stamps,
          freeCredits: _freeCredits,
          invited: _invited,
          onAwardInvite: () => setState(() {
            _invited = true;
            _points += 30;
          }),
          onNotify: _toast,
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            _statTile(sentCount, loc.tr('tab_sent'), AppPalette.blue, _ShipFilter.sent),
            const SizedBox(width: 8),
            _statTile(recvCount, loc.tr('tab_received'), AppPalette.orange, _ShipFilter.received),
            const SizedBox(width: 8),
            _statTile(progCount, loc.tr('tab_in_progress'), AppPalette.sky, _ShipFilter.inProgress),
            const SizedBox(width: 8),
            _statTile(delivCount, loc.tr('detail_date') == 'التاريخ' ? 'تم التسليم' : 'Delivered', AppPalette.navy, _ShipFilter.delivered),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppPalette.tabTrack,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: <Widget>[
              _segTab(_ShipFilter.all, loc.tr('tab_all')),
              _segTab(_ShipFilter.sent, loc.tr('tab_sent')),
              _segTab(_ShipFilter.received, loc.tr('tab_received')),
              _segTab(_ShipFilter.inProgress, loc.tr('tab_in_progress')),
              _segTab(_ShipFilter.delivered, loc.isArabic ? 'تم التسليم' : 'Delivered'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...rows.map((Map<String, Object?> r) {
          final int ci = r['company'] as int;
          final CarrierSpec carrier = AppPalette.carrierAt(ci);
          final bool incoming = r['incoming'] as bool;
          final String status = r['status'] as String;
          final double? price = r['price'] as double?;

          final bool isDelivered = status == 'Delivered';
          final bool isReady = status == 'Ready at branch';
          final Color chipFg = isDelivered
              ? const Color(0xFF3A4568)
              : isReady
                  ? const Color(0xFF0B7E68)
                  : AppPalette.blue;
          final Color chipBg = isDelivered
              ? const Color(0xFFEEF1F7)
              : isReady
                  ? AppPalette.tealSoft
                  : AppPalette.blueSoft;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: AppPalette.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _openDetail(r),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppPalette.line),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      CompanyAvatar(companyIndex: ci, size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                DirBadge(
                                  incoming: incoming,
                                  label: incoming ? loc.tr('incoming') : loc.tr('tab_sent'),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    r['title'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppPalette.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            IconLine(icon: Icons.location_on_outlined, text: r['area'] as String),
                            const SizedBox(height: 2),
                            IconLine(
                              icon: Icons.local_shipping_outlined,
                              text: '${carrier.name} · ${r['mode']}',
                            ),
                            const SizedBox(height: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: chipBg,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: chipFg,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          if (price == null)
                            Text(
                              loc.tr('paid_by_sender'),
                              style: const TextStyle(fontSize: 9.5, color: AppPalette.faint),
                            )
                          else ...<Widget>[
                            Text(
                              price.toStringAsFixed(3),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.navy,
                              ),
                            ),
                            const Text('OMR', style: TextStyle(fontSize: 9, color: AppPalette.faint)),
                          ],
                          const SizedBox(height: 5),
                          Text(
                            r['date'] as String,
                            style: const TextStyle(fontSize: 10.5, color: AppPalette.sub),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        _promoBanner(
          icon: Icons.campaign_outlined,
          title: loc.isArabic ? 'قيّم تجربتك' : 'Rate your experience',
          subtitle: loc.isArabic
              ? 'ساعدنا في تحسين منصة مصار'
              : 'Help us improve the Masar platform',
          cta: loc.isArabic ? 'قيّم الآن' : 'Rate now',
          onTap: () => _toast(loc.isArabic ? 'شكرًا لتقييمك' : 'Thanks for rating Masar'),
        ),
        const SizedBox(height: 10),
        _promoBanner(
          icon: Icons.account_balance_wallet_outlined,
          title: loc.isArabic
              ? 'تبيع أونلاين؟ فعّل الدفع عند الاستلام'
              : 'Sell online? Turn on cash on delivery',
          subtitle: loc.isArabic
              ? 'مجاني · بدون سجل تجاري · تصلك الأموال عبر تريندز'
              : 'Free · No commercial registration · money reaches you via Treends',
          cta: loc.isArabic ? 'سجّل' : 'Sign up',
          onTap: widget.onGoNewShipment ?? () {},
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            loc.isArabic ? 'بيانات تجريبية للعرض.' : 'Demo data for display.',
            style: const TextStyle(fontSize: 11, color: AppPalette.faint),
          ),
        ),
      ],
    );
  }

  Widget _promoBanner({
    required IconData icon,
    required String title,
    required String subtitle,
    required String cta,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppPalette.navy2, AppPalette.navy3],
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, color: AppPalette.orange, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppPalette.navy,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: Text(cta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _statTile(int count, String label, Color dot, _ShipFilter filter) {
    final bool active = _filter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = active ? _ShipFilter.all : filter),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppPalette.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? dot : AppPalette.line,
              width: active ? 1.6 : 1,
            ),
          ),
          child: Column(
            children: <Widget>[
              Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: dot)),
              const SizedBox(height: 5),
              Text(
                '$count',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppPalette.navy),
              ),
              const SizedBox(height: 2),
              FittedBox(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(label, style: const TextStyle(fontSize: 9.5, color: AppPalette.sub)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segTab(_ShipFilter filter, String label) {
    final bool active = _filter == filter;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: active ? AppPalette.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: active
                ? <BoxShadow>[
                    BoxShadow(
                      color: AppPalette.navy.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.15,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppPalette.navy : AppPalette.sub,
            ),
          ),
        ),
      ),
    );
  }
}

