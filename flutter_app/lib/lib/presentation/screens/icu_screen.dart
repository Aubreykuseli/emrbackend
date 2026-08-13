import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/icu_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/icu_provider.dart';
import 'package:mustteach_emr/presentation/screens/icu_detail_screen.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/icu_admit_form.dart';

class IcuScreen extends ConsumerStatefulWidget {
  const IcuScreen({super.key});

  @override
  ConsumerState<IcuScreen> createState() => _IcuScreenState();
}

class _IcuScreenState extends ConsumerState<IcuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() => ref.read(icuProvider.notifier).loadCensus();

  Future<void> _handleAdmit() async {
    final created = await showDialog<bool>(context: context, builder: (_) => const IcuAdmitForm());
    if (created == true) await _load();
  }

  Future<void> _openDetail(IcuAdmissionModel item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => IcuDetailScreen(icuAdmission: item)),
    );
    if (changed == true) await _load();
  }

  Widget _statusIcon(IconData icon, bool active, {Color? color}) {
    if (!active) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Icon(icon, size: 16, color: color ?? AppTheme.accent),
    );
  }

  Widget _patientRow(IcuAdmissionModel item) {
    return InkWell(
      onTap: () => _openDetail(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppTheme.border))),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.patientName ?? AppStrings.t(ref, 'unknown'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.hospitalNo != null)
                    Text(item.hospitalNo!, style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted)),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                item.admissionReason,
                style: const TextStyle(fontSize: 12.5),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _statusIcon(Icons.air_rounded, item.ventilated),
                _statusIcon(Icons.bloodtype_outlined, item.onVasopressors),
                _statusIcon(Icons.water_drop_outlined, item.onRenalSupport),
                _statusIcon(Icons.warning_amber_rounded, item.sepsisAlert, color: AppTheme.error),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<IcuAdmissionModel> items) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Text(AppStrings.t(ref, 'noActiveIcuPatients'), style: const TextStyle(color: AppTheme.inkMuted)),
        ),
      );
    }
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      color: AppTheme.surface,
      child: Column(children: items.map(_patientRow).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(icuProvider);
    final user = ref.watch(authProvider).user;

    return AuthenticatedShell(
      activeNav: 'icu',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.t(ref, 'icuCensusTitle'),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.t(ref, 'refresh'),
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: _load,
                        ),
                        const SizedBox(width: 8),
                        if (RolePermissions.canAdmitToICU(user?.role))
                          ElevatedButton.icon(
                            onPressed: _handleAdmit,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(AppStrings.t(ref, 'admitToIcuAction')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Material(
                  color: AppTheme.surface,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppTheme.primary,
                    unselectedLabelColor: AppTheme.inkMuted,
                    indicatorColor: AppTheme.primary,
                    tabs: [
                      Tab(text: '${AppStrings.t(ref, 'icuTab')} (${state.icu.length})'),
                      Tab(text: '${AppStrings.t(ref, 'hduTab')} (${state.hdu.length})'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (state.isLoading && state.icu.isEmpty && state.hdu.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  SizedBox(
                    height: 480,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        SingleChildScrollView(child: _buildList(state.icu)),
                        SingleChildScrollView(child: _buildList(state.hdu)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
