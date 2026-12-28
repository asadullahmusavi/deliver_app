import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../../../core/theme/portal_style.dart';
import '../domain/rate_query.dart';

/// Debug builds only. Opening the details reads the directory once and
/// never repeats a quote, selects a service or starts checkout.
class RateQueryDetails extends StatelessWidget {
  const RateQueryDetails(this.loc, this.client, this.query, this.selectable,
      {super.key});

  final AppLocaleController loc;
  final ApiClient client;
  final RateQuery query;
  final int selectable;

  String get _summary {
    if (query.error case final error?) {
      final status = query.status;
      return status == null ? loc.tr(error) : 'HTTP $status · ${loc.tr(error)}';
    }
    return loc.tr('rate_query_totals', params: {
      'all': '${query.quotes!.length}',
      'usable': '$selectable',
    });
  }

  String? get _reason {
    if (query.error != null) return null;
    final check = query.check;
    if (check == null) return loc.tr('rate_query_legacy');
    if (check['duplicate_groups']! > 0) {
      return loc.tr('rate_query_duplicate', params: {
        'count': '${check['duplicate_groups']}',
      });
    }
    if (check['matching_rows'] == 0) {
      return loc.tr(check['other_options']! > 0
          ? 'rate_query_other'
          : 'rate_query_none');
    }
    return null;
  }

  Future<List<Map<String, Object?>>> _carriers() async {
    final response = await client.getJson(ApiEndpoints.carriers);
    return responseList(response, 'carriers').map(RateQuery.carrier).toList();
  }

  Widget _json(Object value) => Container(
        margin: const EdgeInsets.only(top: 6, bottom: 14),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: PortalStyle.mist,
        ),
        child: Text(const JsonEncoder.withIndent('  ').convert(value),
            textDirection: TextDirection.ltr,
            style: const TextStyle(
                fontFamily: 'monospace', fontSize: 13, color: PortalStyle.ink)),
      );

  Future<void> _open(BuildContext context) async {
    final tr = loc.tr;
    late final directory = _carriers();
    final host = Uri.tryParse(AppEnv.apiBaseUrl)?.host ?? '';
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
        scrollable: true,
        title: Text(tr('rate_query_title')),
        content: SizedBox(
          width: 480,
          child: SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_summary, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (_reason case final reason?) Text(reason),
                if (query.check != null) Text(tr('rate_query_keys')),
                _json({
                  if (query.check != null) 'rate_check': query.check,
                  if (query.quotes != null) 'quotes': query.quotes,
                  if (query.status != null) 'status': query.status,
                  if (query.error case final error?) 'error': tr(error),
                }),
                Text('$host  POST ${ApiEndpoints.quotes}',
                    textDirection: TextDirection.ltr),
                _json(query.request),
                Text(tr('rate_query_directory'),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const Text('GET /carriers', textDirection: TextDirection.ltr),
                FutureBuilder<List<Map<String, Object?>>>(
                  future: directory,
                  builder: (context, state) {
                    if (state.hasError) return Text(tr('rate_query_directory_failed'));
                    if (!state.hasData) return const LinearProgressIndicator();
                    return _json({'carriers': state.data});
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog),
              child: Text(tr('close'))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_summary, style: const TextStyle(
                fontSize: 13, color: PortalStyle.ink, fontWeight: FontWeight.w600)),
            if (query.check != null && _reason != null)
              Text(_reason!, style: const TextStyle(fontSize: 13)),
            OutlinedButton.icon(
              onPressed: () => _open(context),
              icon: const Icon(Icons.data_object, size: 18),
              label: Text(loc.tr('rate_query_view')),
            ),
          ],
        ),
      );
}
