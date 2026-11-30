import 'package:erp_app/core/permissions/app_permissions.dart';
import 'package:erp_app/core/permissions/sales_entitlement.dart';
import 'package:erp_app/features/auth/presentation/providers/auth_state.dart';
import 'package:erp_app/features/home/presentation/screens/crm_sales_screen.dart';
import 'package:erp_app/features/home/presentation/screens/hrms_screen.dart';
import 'package:erp_app/features/home/presentation/screens/inventory_sales_screen.dart';
import 'package:erp_app/features/home/presentation/screens/production_screen.dart';
import 'package:erp_app/features/home/presentation/screens/tracking_dashboard_screen.dart';
import 'package:erp_app/features/inventory/lowstock/presentations/screen/low_stock_screen.dart';
import 'package:erp_app/features/inventory/product/presentations/products_screen.dart';
import 'package:erp_app/features/inventory/product/presentations/product_categories_screen.dart';
import 'package:erp_app/features/inventory/bom/presentation/bom_screen.dart';
import 'package:erp_app/features/inventory/purchase/vendors/presentations/vendors_screen.dart';
import 'package:erp_app/features/inventory/purchase/orders/presentation/purchase_demand_screen.dart';
import 'package:erp_app/features/inventory/purchase/orders/presentation/purchase_orders_screen.dart';
import 'package:erp_app/features/inventory/purchase/recives/presentation/purchase_received_screen.dart';
import 'package:erp_app/features/inventory/stocklookup/presentation/screens/stock_lookup_screen.dart';
import 'package:erp_app/features/inventory/operations/presenations/inventory_operations_screen.dart';
import 'package:erp_app/features/inventory/documents/presentations/inventory_reports_screen.dart';
import 'package:erp_app/features/inventory/lots/presentation/inventory_advanced_screen.dart';
import 'package:erp_app/features/inventory/lots/presentation/inventory_products_screen.dart';
import 'package:erp_app/features/inventory/bills/presentations/inventory_processed_fg_screen.dart';
import 'package:erp_app/features/inventory/lots/presentation/inventory_sellable_screen.dart';
import 'package:erp_app/features/profile/presentations/screen/appearance_screen.dart';
import 'package:erp_app/features/profile/presentations/screen/change_password_screen.dart';
import 'package:erp_app/features/profile/presentations/screen/my_team_screen.dart';
import 'package:erp_app/features/profile/presentations/screen/profile_screen.dart';
import 'package:erp_app/features/tracking/data/models/tracking_model.dart';
import 'package:erp_app/features/tracking/presentation/claim_reward_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/admin_tracking_dashboard_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/claim_settings_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/day_wise_km_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/my_claim_history_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/my_claim_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/my_sessions_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/session_detail_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/team_claim_requests_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/tracking_home_screen.dart';
import 'package:erp_app/features/tracking/presentation/screens/tracking_reports_screen.dart';
import 'package:erp_app/features/tracking/presentation/tracking_screen.dart';
import 'package:erp_app/shared/widgets/permission_gate.dart';
import 'package:flutter/material.dart';

import '../core/screens/subscription_expired_screen.dart';
import '../features/approvals/presentation/screens/approvals_inbox_screen.dart';
import '../features/attendance/presentation/screens/punch_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/crm/activities/presentation/screens/activities_screen.dart';
import '../features/crm/approvals/presentation/screens/crm_approvals_screen.dart';
import '../features/crm/contacts/presentation/screens/contact_detail_screen.dart';
import '../features/crm/contacts/presentation/screens/contact_form_screen.dart';
import '../features/crm/contacts/presentation/screens/contacts_list_screen.dart';
import '../features/crm/customers/presentation/screens/customer_detail_screen.dart';
import '../features/crm/customers/presentation/screens/customer_form_screen.dart';
import '../features/crm/customers/presentation/screens/customers_list_screen.dart';
import '../features/crm/leads/presentation/screens/lead_detail_screen.dart';
import '../features/crm/leads/presentation/screens/lead_form_screen.dart';
import '../features/crm/leads/presentation/screens/leads_list_screen.dart';
import '../features/crm/pipeline/presentation/screens/pipeline_screen.dart';
import '../features/crm/quotes/presentation/screens/quote_detail_screen.dart';
import '../features/crm/quotes/presentation/screens/quote_form_screen.dart';
import '../features/crm/quotes/presentation/screens/quotes_list_screen.dart';
import '../features/crm/visits/presentation/screens/visit_check_in_screen.dart';
import '../features/crm/visits/presentation/screens/visit_detail_screen.dart';
import '../features/crm/visits/presentation/screens/visit_tracking_screen.dart';
import '../features/crm/visits/presentation/screens/visits_list_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../core/theme/theme_controller.dart';

import '../features/leave/presentation/screens/leave_apply_screen.dart';
import '../features/leave/presentation/screens/leave_balance_screen.dart';
import '../features/leave/presentation/screens/leave_status_screen.dart';
import '../features/notifications/presentation/screens/notifications_screen.dart';
import '../features/production/presentation/screens/work_orders_screen.dart';

Widget _gate(List<String> anyOf, Widget child) {
  return PermissionGate(anyOf: anyOf, child: child);
}

/// Doc 05 item 5: Sales Tracking / Visits / Claims surfaces require the
/// company entitlement *and* the matching permission.
Widget _salesGate(bool Function(AuthState) entitlement, Widget child) {
  return PermissionGate(anyOf: const [], entitlement: entitlement, child: child);
}

class AppRoutes {
  /// Wraps every route in a [ThemeRebuilder] so the active screen picks up
  /// palette / brightness changes without an app restart.
  static final Map<String, WidgetBuilder> routes = _rawRoutes.map(
    (path, builder) =>
        MapEntry(path, (context) => ThemeRebuilder(childBuilder: builder)),
  );

  static final Map<String, WidgetBuilder> _rawRoutes = {
    '/login': (_) => const LoginScreen(),
    '/forgot_password_screen': (_) => const ForgotPasswordScreen(),
    '/home': (_) => const HomeScreen(),
    '/subscription-expired': (_) => const SubscriptionExpiredScreen(),

    // HRMS
    '/punch': (_) => _gate(AppPermissions.punch, const PunchScreen()),
    '/leave-balance': (_) =>
        _gate(AppPermissions.leaveSelf, const LeaveBalanceScreen()),
    '/leave-apply': (_) =>
        _gate(AppPermissions.leaveSelf, const LeaveApplyScreen()),
    '/leave-status': (_) =>
        _gate(AppPermissions.leaveSelf, const LeaveStatusScreen()),
    '/approvals': (_) =>
        _gate(AppPermissions.leaveApprovals, const ApprovalsInboxScreen()),
    '/notifications': (_) => const NotificationsScreen(),

    // CRM
    '/crm/leads': (_) =>
        _gate(AppPermissions.crmLeads, const LeadsListScreen()),
    '/crm/leads/detail': (_) =>
        _gate(AppPermissions.crmLeads, const LeadDetailScreen()),
    '/crm/leads/form': (_) =>
        _gate(AppPermissions.crmLeadsManage, const LeadFormScreen()),
    '/crm/contacts': (_) =>
        _gate(AppPermissions.crmCustomers, const ContactsListScreen()),
    '/crm/contacts/detail': (_) =>
        _gate(AppPermissions.crmCustomers, const ContactDetailScreen()),
    '/crm/contacts/form': (_) =>
        _gate(AppPermissions.crmLeadsManage, const ContactFormScreen()),
    '/crm/customers': (_) =>
        _gate(AppPermissions.crmCustomers, const CustomersListScreen()),
    '/crm/customers/detail': (_) =>
        _gate(AppPermissions.crmCustomers, const CustomerDetailScreen()),
    '/crm/customers/form': (_) =>
        _gate(AppPermissions.crmCustomersManage, const CustomerFormScreen()),
    '/crm/pipeline': (_) =>
        _gate(AppPermissions.crmLeads, const PipelineScreen()),
    '/crm/activities': (_) =>
        _gate(AppPermissions.crmActivities, const ActivitiesScreen()),
    '/crm/approvals': (_) =>
        _gate(AppPermissions.crmApprovals, const CrmApprovalsScreen()),
    '/crm/quotes': (_) =>
        _gate(AppPermissions.crmQuotes, const QuotesListScreen()),
    '/crm/quotes/detail': (_) =>
        _gate(AppPermissions.crmQuotes, const QuoteDetailScreen()),
    '/crm/quotes/form': (_) =>
        _gate(AppPermissions.crmLeadsManage, const QuoteFormScreen()),
    '/crm/visits': (_) =>
        _salesGate(salesCanViewVisits, const VisitsListScreen()),
    '/crm/visits/add': (_) =>
        _salesGate(salesCanVisit, const VisitCheckInScreen()),
    '/crm/visits/detail': (_) =>
        _salesGate(salesCanViewVisits, const VisitDetailScreen()),
    '/crm/tracking': (_) =>
        _salesGate(salesCanViewVisits, const VisitTrackingScreen()),
    '/crm/crm_sales_screen': (_) =>
        _gate(AppPermissions.crmModule, const CrmSalesScreen()),
    '/crm/hrms_sales_screen': (_) =>
        _gate(AppPermissions.hrmsDashboard, const HrmsScreen()),
    '/crm/inventory_sales_screen': (_) => const InventorySalesScreen(),

    // Inventory / Production
    '/stock-lookup': (_) =>
        _gate(AppPermissions.stockLookup, const StockLookupScreen()),
    '/work-orders': (_) =>
        _gate(AppPermissions.productionModule, const WorkOrdersScreen()),
    '/low-stock': (_) => _gate(AppPermissions.lowStock, const LowStockScreen()),
    '/production_screen': (_) => const ProductionDashboardScreen(),
    '/products_screen': (_) =>
        _gate(AppPermissions.productAccess, const ProductsScreen()),
    '/product-categories': (_) => _gate(
      AppPermissions.productCategories,
      const ProductCategoriesScreen(),
    ),
    '/bom': (_) => _gate(AppPermissions.bomAccess, const BomScreen()),
    '/vendors': (_) => _gate(AppPermissions.vendors, const VendorsScreen()),
    '/purchase-demand': (_) =>
        _gate(AppPermissions.purchaseDemand, const PurchaseDemandScreen()),
    '/purchase-orders': (_) =>
        _gate([AppPermissions.purchaseOrderView], const PurchaseOrdersScreen()),
    '/purchase-received': (_) =>
        _gate(AppPermissions.purchaseReceived, const PurchaseReceivedScreen()),
    '/inventory-operations': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(),
    ),
    '/inventory/payables': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 0),
    ),
    '/inventory/lots': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 1),
    ),
    '/inventory/products': (_) =>
        _gate([AppPermissions.inventoryView], const InventoryProductsScreen()),
    '/inventory/stock': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 2),
    ),
    '/inventory/warehouses': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 3),
    ),
    '/inventory/ledger': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 4),
    ),
    '/inventory/reports': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 5),
    ),
    '/inventory/reports/pl': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryReportsScreen(initialTab: 1),
    ),
    '/inventory/documents': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryOperationsScreen(initialTab: 6),
    ),
    '/inventory/sellable': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventorySellableScreen(),
    ),
    '/inventory/processed-fg': (_) => _gate(
      AppPermissions.inventoryOperations,
      const InventoryProcessedFgScreen(),
    ),
    '/inventory-advanced': (_) => _gate(
      AppPermissions.inventoryAdvanced,
      const InventoryAdvancedScreen(),
    ),

    // Tracking
    '/tracking-dashboard': (_) =>
        _salesGate(salesCanTrack, const TrackingDashboardScreen()),
    '/tracking_screen': (_) =>
        _salesGate(salesCanTrack, const TrackingScreen()),
    '/claim_reward_screen': (_) =>
        _salesGate(salesCanClaim, const ClaimRewardScreen()),

    // GPS field tracking (doc 01)
    '/sales/tracking': (_) =>
        _salesGate(salesCanTrack, const TrackingHomeScreen()),
    '/sales/tracking/sessions': (_) =>
        _salesGate(salesCanTrack, const MySessionsScreen()),
    '/sales/tracking/session': (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is TrackingSession) {
        return _salesGate(salesCanTrack, SessionDetailScreen(session: args));
      }
      return _salesGate(salesCanTrack, const MySessionsScreen());
    },

    // Tracking admin (same as web: dashboard KPIs / reports / claim settings)
    '/sales/tracking/dashboard': (_) => _salesGate(
      salesCanTrackingDashboard,
      const AdminTrackingDashboardScreen(),
    ),
    '/sales/tracking/reports': (_) =>
        _salesGate(salesCanTrackingReports, const TrackingReportsScreen()),
    '/sales/tracking/settings': (_) =>
        _salesGate(salesCanClaimSettings, const ClaimSettingsScreen()),

    // Claims (doc 04 — Expense & Claim)
    '/claims': (_) => _salesGate(salesCanClaim, const MyClaimScreen()),
    '/claims/history': (_) =>
        _salesGate(salesCanClaim, const MyClaimHistoryScreen()),
    '/claims/day-wise': (_) =>
        _salesGate(salesCanClaim, const DayWiseKmScreen()),
    '/claims/team': (_) =>
        _salesGate(salesCanReviewClaims, const TeamClaimRequestsScreen()),

    // profile
    '/profile': (_) => const ProfileScreen(),
    '/change-password': (_) => const ChangePasswordScreen(),
    '/my-team': (_) => const MyTeamScreen(),
    '/appearance': (_) => const AppearanceScreen(),
  };
}
