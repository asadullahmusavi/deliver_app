import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../data/branches_repository_impl.dart';

class BranchesScreen extends StatefulWidget {
  const BranchesScreen({required this.repository, required this.loc, super.key});
  final BranchesRepositoryImpl repository;
  final AppLocaleController loc;

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  final results = LoadState<List<String>>();
  String query = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() => results.run(widget.repository.fetchBranches);

  @override
  void dispose() {
    results.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    return ListenableBuilder(
      listenable: results,
      builder: (context, _) {
        final items = (results.data ?? const <String>[])
            .where((name) => name.toLowerCase().contains(query)).toList();
        return Column(children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => setState(() => query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                labelText: loc.tr('search_branches'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          if (results.busy) const LinearProgressIndicator(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.isEmpty && !results.busy ? 1 : items.length,
                itemBuilder: (context, i) => items.isEmpty
                    ? RequestFeedback(loc, retry: results.failed ? load : null)
                    : Card(child: ListTile(
                        leading: const Icon(Icons.storefront_outlined),
                        title: SelectableText(items[i]),
                      )),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
