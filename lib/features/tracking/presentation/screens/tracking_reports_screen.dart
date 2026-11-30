import 'package:erp_app/core/permissions/sales_entitlement.dart';
import 'package:erp_app/core/theme/app_theme.dart';
import 'package:erp_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tracking_admin_providers.dart';
import '../providers/tracking_providers.dart';

const _reports = <({String id, String label})>[
  (id: 'team-performance', label: 'Team performance'),
  (id: 'visit-productivity', label: 'Visit productivity'),
  (id: 'claim-reconciliation', label: 'Claim reconciliation'),
  (id: 'employee-tracking-km', label: 'Employee tracking KM'),
];

/// Tracking Excel reports — same IDs / APIs as web `TrackingReportsSection`.
class TrackingReportsScreen extends ConsumerStatefulWidget {
  const TrackingReportsScreen({super.key});

  @override
  ConsumerState<TrackingReportsScreen> createState() =>
      _TrackingReportsScreenState();
}

class _TrackingReportsScreenState extends ConsumerState<TrackingReportsScreen> {
  String _reportId = _reports.first.id;
  bool _exporting = false;

  void _snack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.danger : AppColors.success,
        ),
      );
  }

  Future<void> _export() async {
    final canExport = ref.read(authProvider).canExportTrackingReports;
    if (!canExport) {
      _snack(
        'You need tracking reports manage permission to export Excel.',
        isError: true,
      );
      return;
    }

    setState(() => _exporting = true);
    try {
      final bytes = await ref
          .read(trackingApiProvider)
          .exportTrackingReport(_reportId);
      final savedPath = await FileSaver.instance.saveFile(
        name: _reportId,
        bytes: Uint8List.fromList(bytes),
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
      _snack(
        kIsWeb
            ? 'Report exported'
            : 'Report exported\nSaved to: $savedPath',
      );
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(trackingReportProvider(_reportId));
    final canExport = ref.watch(authProvider).canExportTrackingReports;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Tracking reports',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (canExport)
            IconButton(
              tooltip: 'Export Excel',
              onPressed: _exporting ? null : _export,
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.download_rounded, color: AppColors.text),
            ),
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(Icons.refresh_rounded, color: AppColors.text),
            onPressed: () =>
                ref.invalidate(trackingReportProvider(_reportId)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Field performance, visits, KM, and claims',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _reports.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final r = _reports[index];
                final selected = r.id == _reportId;
                return ChoiceChip(
                  label: Text(r.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _reportId = r.id),
                  selectedColor: AppColors.primary.withValues(alpha: 0.18),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.text,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        e.toString().replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () =>
                            ref.invalidate(trackingReportProvider(_reportId)),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (rows) {
                if (rows.isEmpty) {
                  return Center(
                    child: Text(
                      'No rows',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  );
                }
                final keys = rows.first.keys.toList(growable: false);
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async =>
                      ref.invalidate(trackingReportProvider(_reportId)),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStatePropertyAll(
                          AppColors.card,
                        ),
                        columns: [
                          for (final k in keys)
                            DataColumn(
                              label: Text(
                                k,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                        rows: [
                          for (final row in rows)
                            DataRow(
                              cells: [
                                for (final k in keys)
                                  DataCell(
                                    Text(
                                      row[k] == null ? '—' : '${row[k]}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
