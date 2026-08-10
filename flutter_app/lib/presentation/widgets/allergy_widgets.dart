import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/allergy_model.dart';
import 'package:mustteach_emr/presentation/providers/allergy_provider.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

/// Small colored chip for an allergy's severity. Shared between the
/// banner list and the record-allergy form's preview.
class AllergySeverityBadge extends ConsumerWidget {
  final String? severity;
  const AllergySeverityBadge({super.key, required this.severity});

  static Color colorFor(String? severity) {
    switch (severity) {
      case 'life_threatening':
        return AppTheme.error;
      case 'severe':
        return AppTheme.error;
      case 'moderate':
        return AppTheme.warning;
      case 'mild':
        return AppTheme.inkMuted;
      default:
        return AppTheme.inkFaint;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (severity == null || severity!.isEmpty) return const SizedBox.shrink();
    final color = colorFor(severity);
    final label = {
          'mild': AppStrings.t(ref, 'severityMild'),
          'moderate': AppStrings.t(ref, 'severityModerate'),
          'severe': AppStrings.t(ref, 'severitySevere'),
          'life_threatening': AppStrings.t(ref, 'severityLifeThreatening'),
        }[severity] ??
        severity!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.12), border: Border.all(color: color)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

/// Allergy alert banner — mounted once per patient (patient detail screen,
/// admission/emergency detail screens once a patient is loaded there).
/// Visible to every role that can view the patient; the "Record allergy"
/// action and per-item remove icon are gated by canRecordAllergy.
class AllergyBanner extends ConsumerStatefulWidget {
  final String patientId;
  const AllergyBanner({super.key, required this.patientId});

  @override
  ConsumerState<AllergyBanner> createState() => _AllergyBannerState();
}

class _AllergyBannerState extends ConsumerState<AllergyBanner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(allergyProvider(widget.patientId).notifier).load();
    });
  }

  Future<void> _openRecordDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _RecordAllergyDialog(patientId: widget.patientId),
    );
    if (result == true && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'allergyRecordedSuccess'));
    }
  }

  Future<void> _confirmRemove(AllergyModel allergy) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        title: Text(allergy.allergen),
        content: Text(AppStrings.t(ref, 'removeAllergyConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(AppStrings.t(ref, 'cancel'))),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(AppStrings.t(ref, 'delete'), style: const TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await ref.read(allergyProvider(widget.patientId).notifier).removeAllergy(allergy.id);
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'allergyRemovedSuccess'));
    } else {
      final err = ref.read(allergyProvider(widget.patientId)).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(allergyProvider(widget.patientId));
    final user = ref.watch(authProvider).user;
    final canRecord = RolePermissions.canRecordAllergy(user?.role);
    final active = state.active;
    final hasHighSeverity = state.hasHighSeverityAllergy;

    if (state.isLoading && state.allergies.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final bannerColor = active.isEmpty ? AppTheme.border : (hasHighSeverity ? AppTheme.error : AppTheme.warning);
    final backgroundColor = active.isEmpty
        ? AppTheme.surface
        : (hasHighSeverity ? AppTheme.errorMuted : AppTheme.warningMuted);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: backgroundColor, border: Border.all(color: bannerColor)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                active.isEmpty ? Icons.health_and_safety_outlined : Icons.warning_amber_rounded,
                size: 18,
                color: active.isEmpty ? AppTheme.inkMuted : bannerColor,
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.t(ref, 'allergiesTitle'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: active.isEmpty ? AppTheme.inkMuted : bannerColor,
                    ),
              ),
              const Spacer(),
              if (canRecord)
                TextButton.icon(
                  onPressed: _openRecordDialog,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(AppStrings.t(ref, 'recordAllergyAction')),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.primary, padding: EdgeInsets.zero),
                ),
            ],
          ),
          if (active.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                AppStrings.t(ref, 'noKnownAllergies'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: active.map((allergy) => _AllergyChip(allergy: allergy, onRemove: canRecord ? () => _confirmRemove(allergy) : null)).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _AllergyChip extends StatelessWidget {
  final AllergyModel allergy;
  final VoidCallback? onRemove;
  const _AllergyChip({required this.allergy, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final color = AllergySeverityBadge.colorFor(allergy.severity);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: color)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(allergy.allergen, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          if (allergy.reaction != null && allergy.reaction!.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text('— ${allergy.reaction}', style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted)),
          ],
          if (allergy.severity != null) ...[
            const SizedBox(width: 6),
            AllergySeverityBadge(severity: allergy.severity),
          ],
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(Icons.close_rounded, size: 15, color: AppTheme.inkFaint),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecordAllergyDialog extends ConsumerStatefulWidget {
  final String patientId;
  const _RecordAllergyDialog({required this.patientId});

  @override
  ConsumerState<_RecordAllergyDialog> createState() => _RecordAllergyDialogState();
}

class _RecordAllergyDialogState extends ConsumerState<_RecordAllergyDialog> {
  final _allergenController = TextEditingController();
  final _reactionController = TextEditingController();
  String _allergenType = 'drug';
  String? _severity;
  String? _error;

  @override
  void dispose() {
    _allergenController.dispose();
    _reactionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final allergen = _allergenController.text.trim();
    if (allergen.isEmpty) {
      setState(() => _error = AppStrings.t(ref, 'allergenRequiredError'));
      return;
    }
    final ok = await ref.read(allergyProvider(widget.patientId).notifier).recordAllergy(
          allergen: allergen,
          allergenType: _allergenType,
          reaction: _reactionController.text.trim(),
          severity: _severity,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = ref.read(allergyProvider(widget.patientId)).error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(allergyProvider(widget.patientId)).isSaving;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      title: Text(AppStrings.t(ref, 'recordAllergyTitle')),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _allergenController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'allergenLabel'),
                  hintText: AppStrings.t(ref, 'allergenHint'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'allergenTypeLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _allergenType,
                    isExpanded: true,
                    onChanged: (v) => setState(() => _allergenType = v ?? 'drug'),
                    items: [
                      DropdownMenuItem(value: 'drug', child: Text(AppStrings.t(ref, 'allergenTypeDrug'))),
                      DropdownMenuItem(value: 'food', child: Text(AppStrings.t(ref, 'allergenTypeFood'))),
                      DropdownMenuItem(value: 'environmental', child: Text(AppStrings.t(ref, 'allergenTypeEnvironmental'))),
                      DropdownMenuItem(value: 'other', child: Text(AppStrings.t(ref, 'allergenTypeOther'))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reactionController,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'reactionLabel'),
                  hintText: AppStrings.t(ref, 'reactionHint'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                ),
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'severityLabel'),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: _severity,
                    isExpanded: true,
                    hint: Text(AppStrings.t(ref, 'severityLabel')),
                    onChanged: (v) => setState(() => _severity = v),
                    items: [
                      DropdownMenuItem(value: 'mild', child: Text(AppStrings.t(ref, 'severityMild'))),
                      DropdownMenuItem(value: 'moderate', child: Text(AppStrings.t(ref, 'severityModerate'))),
                      DropdownMenuItem(value: 'severe', child: Text(AppStrings.t(ref, 'severitySevere'))),
                      DropdownMenuItem(value: 'life_threatening', child: Text(AppStrings.t(ref, 'severityLifeThreatening'))),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 12.5)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(AppStrings.t(ref, 'cancel')),
        ),
        ElevatedButton(
          onPressed: isSaving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: AppTheme.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
          ),
          child: isSaving
              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white))
              : Text(AppStrings.t(ref, 'save')),
        ),
      ],
    );
  }
}
