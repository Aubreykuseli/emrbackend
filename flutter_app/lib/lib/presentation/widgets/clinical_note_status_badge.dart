import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

class ClinicalNoteStatusBadge extends ConsumerWidget {
  final String status;
  const ClinicalNoteStatusBadge({super.key, required this.status});

  static Color colorFor(String status) {
    switch (status) {
      case 'draft':
        return AppTheme.inkMuted;
      case 'pending_cosign':
        return AppTheme.warning;
      case 'cosigned':
      case 'final':
        return AppTheme.success;
      default:
        return AppTheme.inkFaint;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = colorFor(status);
    final label = {
          'draft': AppStrings.t(ref, 'noteStatusDraft'),
          'pending_cosign': AppStrings.t(ref, 'noteStatusPendingCosign'),
          'cosigned': AppStrings.t(ref, 'noteStatusCosigned'),
          'final': AppStrings.t(ref, 'noteStatusFinal'),
        }[status] ??
        status;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.12), border: Border.all(color: color)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
