import '../../features/auth/presentation/providers/auth_state.dart';
import 'app_permissions.dart';

/// Gate for the Sales Tracking surfaces, per doc 05 — User & Team Management.
///
/// Sales Tracking (docs 01/02/04) is shown only when the company has the
/// `sales` module *and* the `tracking` feature entitlement, plus the matching
/// permission. Keeping this in one place stops each screen from re-deriving it.
extension SalesEntitlement on AuthState {
  bool get canTrack =>
      entitlements.moduleSales &&
      entitlements.featureTracking &&
      can(AppPermissions.salesTrackingSync);

  /// My visits list / detail — feature `tracking` + `sales_visits.view` (or manage).
  bool get canViewVisits =>
      entitlements.moduleSales &&
      entitlements.featureTracking &&
      (can(AppPermissions.salesVisitsView) ||
          can(AppPermissions.salesVisitsManage));

  /// Add visit — feature `tracking` + `sales_visits.manage` (doc 02).
  bool get canVisit =>
      entitlements.moduleSales &&
      entitlements.featureTracking &&
      can(AppPermissions.salesVisitsManage);

  /// Add remark on a visit — `.remark` or `.manage`.
  bool get canRemarkVisit =>
      can(AppPermissions.salesVisitsRemark) ||
      can(AppPermissions.salesVisitsManage);

  bool get canClaim =>
      entitlements.featureTracking &&
      can(AppPermissions.salesDistanceClaimsView);

  bool get canReviewClaims =>
      can(AppPermissions.salesDistanceClaimsReview) ||
      can(AppPermissions.salesDistanceClaimsManage);

  bool get canCrm =>
      entitlements.moduleSales && can(AppPermissions.salesCrmLeadsView);

  /// Admin tracking dashboard KPIs (scoped open sessions / visits / claims / KM).
  bool get canViewTrackingDashboard =>
      entitlements.featureTracking &&
      canAny(AppPermissions.trackingAdminDashboard);

  bool get canViewTrackingReports =>
      entitlements.featureTracking &&
      can(AppPermissions.salesTrackingReportsView);

  bool get canExportTrackingReports =>
      can(AppPermissions.salesTrackingReportsManage);

  bool get canViewClaimSettings =>
      entitlements.featureTracking &&
      can(AppPermissions.salesClaimSettingsView);

  bool get canManageClaimSettings =>
      can(AppPermissions.salesClaimSettingsManage);

  bool get canTrackingAdmin =>
      entitlements.featureTracking &&
      canAny(AppPermissions.trackingAdminModule);
}

/// Const-friendly predicates so the tracking surfaces can be gated from
/// `const` link lists (home sections, CRM quick actions) and route maps.
bool salesCanTrack(AuthState auth) => auth.canTrack;
bool salesCanViewVisits(AuthState auth) => auth.canViewVisits;
bool salesCanVisit(AuthState auth) => auth.canVisit;
bool salesCanRemarkVisit(AuthState auth) => auth.canRemarkVisit;
bool salesCanClaim(AuthState auth) => auth.canClaim;
bool salesCanReviewClaims(AuthState auth) => auth.canReviewClaims;
bool salesCanTrackingDashboard(AuthState auth) => auth.canViewTrackingDashboard;
bool salesCanTrackingReports(AuthState auth) => auth.canViewTrackingReports;
bool salesCanClaimSettings(AuthState auth) => auth.canViewClaimSettings;
bool salesCanTrackingAdmin(AuthState auth) => auth.canTrackingAdmin;

/// Whole Claims section gate (doc 04): hidden when the tracking feature is
/// off. A manager may hold only `review` (not `view`), so accept either.
bool salesCanClaimSurface(AuthState auth) =>
    auth.entitlements.featureTracking &&
    (auth.can(AppPermissions.salesDistanceClaimsView) ||
        auth.canReviewClaims);
