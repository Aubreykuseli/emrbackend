// lib/presentation/screens/broadcast_compose_screen.dart
//
// Admin-only announcement composer — POST /api/messages/broadcast.
// Reachable from the Messages inbox's compose sheet ("New broadcast")
// for ADMIN_ROLES only; gated again here in case of a direct deep link.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/message_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/message_provider.dart';
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/department_picker_field.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

class BroadcastComposeScreen extends ConsumerStatefulWidget {
  const BroadcastComposeScreen({super.key});

  @override
  ConsumerState<BroadcastComposeScreen> createState() => _BroadcastComposeScreenState();
}

class _BroadcastComposeScreenState extends ConsumerState<BroadcastComposeScreen> {
  String _audienceType = 'all';
  final Set<String> _selectedRoles = {};
  String? _departmentId;
  String? _departmentName;
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    if (_titleController.text.trim().isEmpty) return false;
    if (_bodyController.text.trim().isEmpty) return false;
    if (_audienceType == 'roles' && _selectedRoles.isEmpty) return false;
    if (_audienceType == 'department' && _departmentId == null) return false;
    return true;
  }

  Future<void> _submit() async {
    if (!_canSubmit || _isSending) return;
    setState(() => _isSending = true);

    final audience = switch (_audienceType) {
      'roles' => BroadcastAudience.roles(_selectedRoles.toList()),
      'department' => BroadcastAudience.department(_departmentId),
      _ => const BroadcastAudience.all(),
    };

    try {
      final result = await ref.read(messageRepositoryProvider).createBroadcast(
            audience: audience,
            title: _titleController.text.trim(),
            body: _bodyController.text.trim(),
          );
      if (!mounted) return;
      final count = result['recipientCount'] ?? 0;
      AppAlert.toast(
        context,
        '${AppStrings.t(ref, 'broadcastSentSuccess')} — $count ${AppStrings.t(ref, 'broadcastRecipientCount')}',
        type: AppAlertType.success,
      );
      ref.read(inboxProvider.notifier).load();
      Navigator.of(context).pop();
    } catch (e) {
      setState(() => _isSending = false);
      if (mounted) AppAlert.toast(context, e.toString(), type: AppAlertType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(authProvider).user?.role;
    if (!RolePermissions.canBroadcastMessages(role)) {
      return const AuthenticatedShell(
        activeNav: 'messages',
        child: AccessDeniedView(),
      );
    }

    return AuthenticatedShell(
      activeNav: 'messages',
      child: Column(
        children: [
          _buildComposeHeader(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
              Text(AppStrings.t(ref, 'broadcastAudienceTitle'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(AppStrings.t(ref, 'broadcastAudienceAll')),
                    selected: _audienceType == 'all',
                    onSelected: (_) => setState(() => _audienceType = 'all'),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  ),
                  ChoiceChip(
                    label: Text(AppStrings.t(ref, 'broadcastAudienceRoles')),
                    selected: _audienceType == 'roles',
                    onSelected: (_) => setState(() => _audienceType = 'roles'),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  ),
                  ChoiceChip(
                    label: Text(AppStrings.t(ref, 'broadcastAudienceDepartment')),
                    selected: _audienceType == 'department',
                    onSelected: (_) => setState(() => _audienceType = 'department'),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  ),
                ],
              ),
              if (_audienceType == 'roles') ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: UserRoles.canonicalRoles.map((r) {
                      final selected = _selectedRoles.contains(r);
                      return FilterChip(
                        label: Text(UserRoles.label(r), style: const TextStyle(fontSize: 11.5)),
                        selected: selected,
                        onSelected: (v) => setState(() => v ? _selectedRoles.add(r) : _selectedRoles.remove(r)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      );
                    }).toList(),
                  ),
                ),
              ],
              if (_audienceType == 'department') ...[
                const SizedBox(height: 12),
                DepartmentPickerField(
                  label: AppStrings.t(ref, 'broadcastAudienceDepartment'),
                  isRequired: true,
                  initialDepartmentId: _departmentId,
                  initialDepartmentName: _departmentName,
                  onSelected: (dept) => setState(() {
                    _departmentId = dept?.id;
                    _departmentName = dept?.name;
                  }),
                ),
              ],
              const SizedBox(height: 20),
              TextField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'broadcastTitleHint'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bodyController,
                onChanged: (_) => setState(() {}),
                minLines: 5,
                maxLines: 10,
                maxLength: 4000,
                decoration: InputDecoration(
                  labelText: AppStrings.t(ref, 'broadcastBodyHint'),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(0)),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _canSubmit && !_isSending ? _submit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.warning,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isSending
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                        )
                      : Text(AppStrings.t(ref, 'sendBroadcastAction'), style: const TextStyle(color: AppTheme.white, fontWeight: FontWeight.w700)),
                ),
              ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposeHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            tooltip: AppStrings.t(ref, 'back'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Text(
            AppStrings.t(ref, 'newBroadcastAction'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
