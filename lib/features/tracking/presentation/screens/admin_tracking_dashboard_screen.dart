import 'package:erp_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tracking_admin_providers.dart';

/// Admin tracking KPIs — same as web `TrackingDashboardSection`
/// (`GET /api/sales/tracking/dashboard`).
class AdminTrackingDashboardScreen extends ConsumerWidget {
  const AdminTrackingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(trackingAdminDashboardSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Tracking dashboard',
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
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(Icons.refresh_rounded, color: AppColors.text),
            onPressed: () =>
                ref.invalidate(trackingAdminDashboardSummaryProvider),
          ),
        ],
      ),
      body: async.when(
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
                  style: TextStyle(color: AppColors.text),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      ref.invalidate(trackingAdminDashboardSummaryProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (stats) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async =>
              ref.invalidate(trackingAdminDashboardSummaryProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'Live field force, visits, distance, and KM claims',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _KpiCard(
                    icon: Icons.wifi_tethering_rounded,
                    label: 'Open sessions',
                    value: '${stats.openSessions}',
                    color: AppColors.primary,
                  ),
                  _KpiCard(
                    icon: Icons.location_on_rounded,
                    label: 'Visits today',
                    value: '${stats.visitsToday}',
                    color: AppColors.success,
                  ),
                  _KpiCard(
                    icon: Icons.route_rounded,
                    label: 'KM today',
                    value: stats.kmToday.toStringAsFixed(
                      stats.kmToday == stats.kmToday.roundToDouble() ? 0 : 1,
                    ),
                    color: const Color(0xFFEA580C),
                  ),
                  _KpiCard(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Open claims',
                    value: '${stats.openClaims}',
                    color: const Color(0xFF7C3AED),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Shortcuts',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ShortcutChip(
                    label: 'My tracking',
                    onTap: () =>
                        Navigator.pushNamed(context, '/sales/tracking'),
                  ),
                  _ShortcutChip(
                    label: 'Sessions',
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/sales/tracking/sessions',
                    ),
                  ),
                  _ShortcutChip(
                    label: 'Reports',
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/sales/tracking/reports',
                    ),
                  ),
                  _ShortcutChip(
                    label: 'Claim settings',
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/sales/tracking/settings',
                    ),
                  ),
                  _ShortcutChip(
                    label: 'Claims',
                    onTap: () => Navigator.pushNamed(context, '/claims'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  const _ShortcutChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: AppColors.card,
      side: BorderSide(color: AppColors.border.withValues(alpha: 0.8)),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    );
  }
}
