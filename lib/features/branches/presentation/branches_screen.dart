import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/carrier_color.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/portal_choices.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../data/branches_repository_impl.dart';
import '../domain/branch.dart';
import 'branch_map.dart';
import 'couriers_sheet.dart';

class BranchesScreen extends StatefulWidget {
  const BranchesScreen(
      {required this.repository, required this.loc, super.key});
  final BranchesRepositoryImpl repository;
  final AppLocaleController loc;
  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  final results = LoadState<List<Branch>>();
  List<Branch> _lastDirectory = const [];
  final search = TextEditingController();
  final scroll = ScrollController();
  BranchFilter filter = BranchFilter();
  Branch? selected;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() => results.run(() async {
        final latest = await widget.repository.directory();
        if (mounted) {
          selected = (selected ??
                  filter
                      .matches(_lastDirectory, label)
                      .where((b) => b.point != null)
                      .firstOrNull)
              ?.refreshedIn(latest);
          _lastDirectory = latest;
        }
        return latest;
      });

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    results.dispose();
    super.dispose();
  }

  void change(VoidCallback update) {
    setState(() {
      update();
      selected = null;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  String label(String text) =>
      widget.repository.demo ? widget.loc.tr(text) : text;

  void showDemo() {
    // A separate route preserves the API result, filters and selected branch.
    FocusScope.of(context).unfocus();
    Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => BranchesScreen(
                repository: widget.repository.preview, loc: widget.loc)));
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return Scaffold(
        appBar: AppBar(
            titleSpacing: 8,
            title:
                FittedBox(fit: BoxFit.scaleDown, child: Text(tr('branches'))),
            actions: [
              if (!widget.repository.demo)
                IconButton(
                  tooltip: tr('couriers'),
                  icon: const Icon(Icons.local_shipping_outlined),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    useSafeArea: true,
                    builder: (_) =>
                        CouriersSheet(widget.repository, widget.loc),
                  ),
                ),
              if (widget.repository.demo)
                Text(tr('demo_badge'),
                    style: const TextStyle(
                        color: PortalStyle.muted, fontWeight: FontWeight.w700))
              else
                TextButton(
                    onPressed: showDemo, child: Text(tr('view_demo_branches'))),
              IconButton(
                  tooltip: tr('refresh'),
                  onPressed: load,
                  icon: const Icon(Icons.refresh_rounded))
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: ListenableBuilder(
                        listenable: results,
                        builder: (context, _) => directory())))));
  }

  Widget directory() {
    final tr = widget.loc.tr;
    final data = results.data ?? _lastDirectory;
    if (data.isEmpty &&
        filter.query.isEmpty &&
        filter.governorate.isEmpty &&
        filter.wilayat.isEmpty &&
        filter.company.isEmpty) {
      if (results.busy) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
          child: SingleChildScrollView(
              child: RequestFeedback(widget.loc,
                  retry: results.failed ? load : null)));
    }
    final matches = filter.matches(data, label);
    final active = matches.contains(selected)
        ? selected
        : matches.where((e) => e.point != null).firstOrNull;
    // Keep the active location first even when a distant pin is selected.
    final visible = [
      if (active != null) active,
      ...matches.where((b) => b != active)
    ];
    final map = active == null
        ? null
        : BranchMap(
            matches,
            active,
            select,
            [active.company, label(active.name)]
                .where((e) => e.isNotEmpty)
                .join(' · '),
            tr);
    final filters = _filters(data, matches);
    Widget card(Branch b) =>
        _BranchCard(b, b == active, label, () => select(b));
    final list = <Widget>[
      for (final b in visible) card(b),
    ];
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 900 &&
          c.maxHeight >= 510 &&
          data.any((b) => b.point != null);
      final browser = ListView(
          controller: scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(14),
          children: [
            filters,
            if (results.busy)
              const LinearProgressIndicator()
            else if (results.failed)
              RequestFeedback(widget.loc, retry: load),
            if (!wide && map != null)
              Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SizedBox(height: 244, child: map)),
            if (!wide && matches.isEmpty)
              Center(child: RequestFeedback(widget.loc)),
            ...list,
          ]);
      if (!wide) return browser;
      return Row(children: [
        SizedBox(width: 444, child: browser),
        Expanded(
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox.expand(
                    child: map ?? Center(child: RequestFeedback(widget.loc)))))
      ]);
    });
  }

  void select(Branch b) {
    setState(() => selected = b);
    if (scroll.hasClients) {
      scroll.animateTo(0,
          duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
    }
  }

  Widget _filters(List<Branch> data, List<Branch> matches) {
    final tr = widget.loc.tr;
    Set<String> options(Iterable<String> values) =>
        values.where((s) => s.isNotEmpty).toSet();
    // Keep a narrowed search visible and removable even if a refresh returns
    // no matching branches. Only Reset filters should broaden it again.
    final regions =
        options([...data.map((b) => b.governorate), filter.governorate]);
    final towns = options(
        [...data.where(filter.inRegion).map((b) => b.wilayat), filter.wilayat]);
    final companies = options([...data.expand((b) => b.companies), filter.company]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
          controller: search,
          onChanged: (s) => change(() => filter.query = s),
          decoration: InputDecoration(
              hintText: tr('search_branches'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filter.query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () => change(() {
                            search.clear();
                            filter.query = '';
                          }),
                      icon: const Icon(Icons.clear)))),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, c) {
        final inputs = [
          if (regions.isNotEmpty)
            PortalSelect(
                ['', ...regions],
                filter.governorate,
                (s) => change(() => filter.setRegion(s)),
                (s) => s.isEmpty ? tr('all_governorates') : label(s)),
          if (towns.isNotEmpty)
            PortalSelect(
                ['', ...towns],
                filter.wilayat,
                (s) => change(() => filter.wilayat = s),
                (s) => s.isEmpty ? tr('all_wilayats') : label(s)),
        ];
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (final field in inputs)
            SizedBox(
                width: inputs.length == 2 && c.maxWidth >= 390
                    ? (c.maxWidth - 10) / 2
                    : c.maxWidth,
                child: field)
        ]);
      }),
      if (companies.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 8),
            child: PortalChoices(
                ['', ...companies],
                filter.company,
                (s) => change(() => filter.company = s),
                (s) => s.isEmpty ? tr('all_companies') : s,
                color: carrierColor)),
      Row(children: [
        Expanded(
            child: Text(
                [
                  if (companies.isNotEmpty)
                    "${tr('companies')} · ${options(matches.expand((b) => b.companies)).length}",
                  "${tr('branches')} · ${matches.length}"
                ].join('    '),
                style: const TextStyle(fontWeight: FontWeight.w800))),
        TextButton(
            onPressed: () => change(() {
                  filter = BranchFilter();
                  search.clear();
                }),
            child: Text(tr('reset_filters')))
      ])
    ]);
  }
}

class _BranchCard extends StatelessWidget {
  const _BranchCard(this.branch, this.active, this.label, this.onTap);
  final Branch branch;
  final bool active;
  final String Function(String) label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final b = branch;
    final region = [b.wilayat, b.governorate]
        .where((s) => s.isNotEmpty)
        .map(label)
        .join(' · ');
    Widget detail(IconData icon, String value) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(children: [
          Icon(icon, size: 15, color: PortalStyle.muted),
          const SizedBox(width: 6),
          Expanded(
              child: Text(value,
                  style:
                      const TextStyle(color: PortalStyle.muted, fontSize: 13)))
        ]));
    return Card(
        margin: const EdgeInsets.only(bottom: 9),
        clipBehavior: Clip.antiAlias,
        color: active ? const Color(0xFFF0F5FF) : Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
                color: active ? PortalStyle.blue : PortalStyle.line,
                width: active ? 1.6 : 1)),
        child: ListTile(
            selected: active,
            selectedColor: PortalStyle.ink,
            onTap: b.point == null ? null : onTap,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            leading: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: carrierColor(b.company),
                    borderRadius: BorderRadius.circular(12)),
                child: b.company.isEmpty
                    ? const Icon(Icons.storefront, color: Colors.white)
                    : Text(b.company.characters.first,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w900))),
            title: Text(
                [b.company, label(b.name)]
                    .where((s) => s.isNotEmpty)
                    .join(' · '),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            subtitle: region.isEmpty && b.hours.isEmpty
                ? null
                : Column(children: [
                    if (region.isNotEmpty) detail(Icons.place_outlined, region),
                    if (b.hours.isNotEmpty)
                      detail(Icons.schedule, label(b.hours))
                  ]),
            trailing: active
                ? const Icon(Icons.check_circle,
                    color: PortalStyle.blue, size: 20)
                : null));
  }
}
