import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/sales_claim_model.dart';
import '../../data/models/tracking_model.dart';
import 'tracking_providers.dart';

/// Admin dashboard KPIs — `GET /api/sales/tracking/dashboard`.
final trackingAdminDashboardSummaryProvider =
    FutureProvider.autoDispose<TrackingDashboardSummary>((ref) async {
      ref.watch(authProvider);
      return ref.read(trackingApiProvider).dashboard();
    });

/// Claim rates / window — `GET /api/sales/claims/settings`.
final claimSettingsProvider =
    AsyncNotifierProvider.autoDispose<ClaimSettingsNotifier, ClaimSettings>(
      ClaimSettingsNotifier.new,
    );

class ClaimSettingsNotifier extends AsyncNotifier<ClaimSettings> {
  @override
  Future<ClaimSettings> build() async {
    ref.watch(authProvider);
    return ref.read(trackingApiProvider).getClaimSettings();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(trackingApiProvider).getClaimSettings(),
    );
  }

  Future<ClaimSettings> save(ClaimSettings settings) async {
    final saved = await ref
        .read(trackingApiProvider)
        .updateClaimSettings(settings);
    state = AsyncData(saved);
    return saved;
  }
}

/// Tracking Excel report preview rows.
final trackingReportProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, reportId) async {
      ref.watch(authProvider);
      return ref.read(trackingApiProvider).trackingReport(reportId);
    });
