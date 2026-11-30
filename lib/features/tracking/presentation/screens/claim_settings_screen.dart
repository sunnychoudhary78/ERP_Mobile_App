import 'package:erp_app/core/permissions/sales_entitlement.dart';
import 'package:erp_app/core/theme/app_theme.dart';
import 'package:erp_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/sales_claim_model.dart';
import '../providers/tracking_admin_providers.dart';

/// KM rates + monthly claim window — same as web `TrackingSettingsSection`.
class ClaimSettingsScreen extends ConsumerStatefulWidget {
  const ClaimSettingsScreen({super.key});

  @override
  ConsumerState<ClaimSettingsScreen> createState() =>
      _ClaimSettingsScreenState();
}

class _ClaimSettingsScreenState extends ConsumerState<ClaimSettingsScreen> {
  final _twoWheel = TextEditingController();
  final _fourWheel = TextEditingController();
  final _fromDay = TextEditingController();
  final _toDay = TextEditingController();
  bool _hydrated = false;
  bool _saving = false;

  @override
  void dispose() {
    _twoWheel.dispose();
    _fourWheel.dispose();
    _fromDay.dispose();
    _toDay.dispose();
    super.dispose();
  }

  void _hydrate(ClaimSettings s) {
    if (_hydrated) return;
    _hydrated = true;
    _twoWheel.text = _fmt(s.twoWheelerRate);
    _fourWheel.text = _fmt(s.fourWheelerRate);
    _fromDay.text = '${s.fromDay}';
    _toDay.text = '${s.toDay}';
  }

  String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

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

  Future<void> _save(ClaimSettings current) async {
    final canManage = ref.read(authProvider).canManageClaimSettings;
    if (!canManage) {
      _snack('You do not have permission to edit claim settings.', isError: true);
      return;
    }

    final two = double.tryParse(_twoWheel.text.trim());
    final four = double.tryParse(_fourWheel.text.trim());
    final from = int.tryParse(_fromDay.text.trim());
    final to = int.tryParse(_toDay.text.trim());
    if (two == null || four == null || from == null || to == null) {
      _snack('Enter valid numbers for rates and days.', isError: true);
      return;
    }
    if (from < 1 || from > 31 || to < 1 || to > 31) {
      _snack('Claim window days must be between 1 and 31.', isError: true);
      return;
    }

    setState(() => _saving = true);
    try {
      final updated = current.copyWith(
        twoWheelerRate: two,
        fourWheelerRate: four,
        fromDay: from,
        toDay: to,
      );
      await ref.read(claimSettingsProvider.notifier).save(updated);
      _hydrated = false;
      _snack('Claim settings saved');
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(claimSettingsProvider);
    final canManage = ref.watch(authProvider).canManageClaimSettings;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Claim settings',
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
            onPressed: () {
              _hydrated = false;
              ref.read(claimSettingsProvider.notifier).refresh();
            },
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
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    _hydrated = false;
                    ref.read(claimSettingsProvider.notifier).refresh();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (settings) {
          _hydrate(settings);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'KM rates and monthly claim window',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              if (!canManage) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Text(
                    'View only — you need claim settings manage permission to edit.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _Field(
                label: 'Two-wheeler rate (₹/km)',
                controller: _twoWheel,
                enabled: canManage,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              _Field(
                label: 'Four-wheeler rate (₹/km)',
                controller: _fourWheel,
                enabled: canManage,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Field(
                      label: 'Submit from day',
                      controller: _fromDay,
                      enabled: canManage,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Field(
                      label: 'Submit to day',
                      controller: _toDay,
                      enabled: canManage,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Current window: ${settings.windowLabel}',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              if (canManage) ...[
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : () => _save(settings),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save settings'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.enabled,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
