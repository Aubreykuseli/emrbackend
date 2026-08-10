import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/queue/queue_entry_model.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Department + status filter row for the live queue panel, plus a manual
/// refresh button and a live "auto-refresh" indicator. Extracted as its
/// own widget so the filter UI for the queue can never visually drift from
/// itself across re-renders/screens — there is exactly one definition now.
class QueueFilterSection extends ConsumerWidget {
  final ApiClient api;
  final String? departmentId;
  final String? departmentName;
  final String? statusFilter;
  final ValueChanged<DepartmentLookup?> onDepartmentSelected;
  final ValueChanged<String?> onStatusChanged;
  final VoidCallback onRefresh;
  final bool isAutoRefreshing;
  final int secondsToNextRefresh;

  const QueueFilterSection({
    super.key,
    required this.api,
    required this.departmentId,
    required this.departmentName,
    required this.statusFilter,
    required this.onDepartmentSelected,
    required this.onStatusChanged,
    required this.onRefresh,
    this.isAutoRefreshing = false,
    this.secondsToNextRefresh = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusOptions = [
      DropdownMenuItem(value: null, child: Text(AppStrings.t(ref, 'activeLabel'))),
      DropdownMenuItem(value: QueueStatus.waiting, child: Text(AppStrings.t(ref, 'queueStatusWaiting'))),
      DropdownMenuItem(value: QueueStatus.called, child: Text(AppStrings.t(ref, 'queueStatusCalled'))),
      DropdownMenuItem(value: QueueStatus.inConsultation, child: Text(AppStrings.t(ref, 'queueStatusInProgress'))),
      DropdownMenuItem(value: QueueStatus.fastTracked, child: Text(AppStrings.t(ref, 'queueStatusFastTracked'))),
      DropdownMenuItem(value: QueueStatus.completed, child: Text(AppStrings.t(ref, 'queueStatusCompleted'))),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchableSelectField<DepartmentLookup>(
          label: AppStrings.t(ref, 'departmentLabel'),
          hint: AppStrings.t(ref, 'selectDeptToViewQueueHint'),
          prefixIcon: Icons.local_hospital_rounded,
          initialId: departmentId,
          initialLabel: departmentName,
          fetchOptions: (q) => fetchDepartments(api, q),
          onSelected: (opt) => onDepartmentSelected(opt?.data),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'statusLabel'),
                  isDense: true,
                  suffixIcon: statusFilter != null
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 16),
                          tooltip: AppStrings.t(ref, 'clearFilterShowActive'),
                          onPressed: () => onStatusChanged(null),
                        )
                      : null,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: statusFilter,
                    isExpanded: true,
                    isDense: true,
                    hint: Text(AppStrings.t(ref, 'activeLabel')),
                    items: statusOptions,
                    onChanged: onStatusChanged,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: departmentId != null ? onRefresh : null,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(AppStrings.t(ref, 'refresh')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              ),
            ),
            if (isAutoRefreshing) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 11),
                child: Tooltip(
                  message: AppStrings.t(ref, 'nextRefreshInTemplate').replaceFirst('{n}', '$secondsToNextRefresh'),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppTheme.success,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.success.withOpacity(0.3),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
