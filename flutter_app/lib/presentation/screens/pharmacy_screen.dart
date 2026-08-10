// ADDED (pharmacy screen build-out): the 'pharmacy' nav item existed in
// nav_config.dart / role_constants.dart (RolePermissions.canAccessPharmacy)
// but auth_widgets.dart's _handleNavTap still routed it into the generic
// placeholder (goToHomeWithInitialNav) — same class of bug 'nursing',
// 'prescriptions', and 'laboratory' had before they were built out. This
// screen is that build-out: a stock_items list with search/filter/sort/
// table + full RBAC, matching the Patients/Prescriptions screens' shape.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/stock_item_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/pharmacy_provider.dart';
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';

String stockItemTypeLabel(WidgetRef ref, String? value) {
  switch (value) {
    case 'drug':
      return AppStrings.t(ref, 'itemTypeDrugLabel');
    case 'consumable':
      return AppStrings.t(ref, 'itemTypeConsumableLabel');
    case 'equipment':
      return AppStrings.t(ref, 'itemTypeEquipmentLabel');
    default:
      return AppStrings.t(ref, 'allItemTypesLabel');
  }
}

class PharmacyScreen extends ConsumerStatefulWidget {
  const PharmacyScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends ConsumerState<PharmacyScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  String? _selectedLocationFilter;
  String? _selectedItemTypeFilter;
  bool _lowStockOnly = false;
  bool _expiredOnly = false;
  String _sortField = 'item_name';
  bool _sortAscending = true;
  int _currentPage = 1;
  final int _limit = 20;

  static const _itemTypeOptions = <String?>[null, 'drug', 'consumable', 'equipment'];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'item_name', 'labelKey': 'sortByItemNameLabel'},
    {'value': 'quantity_in_stock', 'labelKey': 'sortByQuantityLabel'},
    {'value': 'expiry_date', 'labelKey': 'sortByExpiryLabel'},
    {'value': 'unit_cost', 'labelKey': 'sortByUnitCostLabel'},
    {'value': 'updated_at', 'labelKey': 'sortByUpdatedLabel'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _search();
      ref.read(pharmacyProvider.notifier).loadLocations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _scheduleSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 320), () {
      _currentPage = 1;
      _search();
    });
  }

  Future<void> _search() async {
    final query = _searchController.text.trim().isEmpty ? null : _searchController.text.trim();
    await ref.read(pharmacyProvider.notifier).searchStockItems(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          locationId: _selectedLocationFilter,
          itemType: _selectedItemTypeFilter,
          lowStock: _lowStockOnly,
          expired: _expiredOnly,
        );
  }

  void _resetFilters() {
    setState(() {
      _selectedLocationFilter = null;
      _selectedItemTypeFilter = null;
      _lowStockOnly = false;
      _expiredOnly = false;
      _sortField = 'item_name';
      _sortAscending = true;
      _currentPage = 1;
      _searchController.clear();
    });
    _search();
  }

  void _clearSearch() {
    if (_searchController.text.isEmpty) return;
    _searchController.clear();
    _scheduleSearch();
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _search();
  }

  Future<void> _openCreateDialog() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const _StockItemFormDialog(),
    );
    if (saved == true && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'stockItemCreatedSuccess'));
    }
  }

  Future<void> _openEditDialog(StockItemModel item) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _StockItemFormDialog(item: item),
    );
    if (saved == true && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'stockItemUpdatedSuccess'));
    }
  }

  /// Read-only "View more" dialog showing every field on the item,
  /// including the system fields (item ID, last updated, computed low
  /// stock / expired status) that the add/edit form doesn't surface —
  /// reachable both from the row action and from a "View more" link
  /// inside the edit form itself.
  Future<void> _openViewDialog(StockItemModel item) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _StockItemDetailDialog(item: item),
    );
  }

  Future<void> _confirmDelete(StockItemModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 34,
                      width: 34,
                      decoration: BoxDecoration(
                        color: AppTheme.errorMuted,
                        borderRadius: BorderRadius.circular(0),
                      ),
                      child: const Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppStrings.t(ref, 'deleteStockItemDialogTitle'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.t(ref, 'deleteStockItemConfirmTemplate').replaceFirst('{name}', item.itemName),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                        foregroundColor: AppTheme.white,
                      ),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: Text(AppStrings.t(ref, 'deleteWord')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    final ok = await ref.read(pharmacyProvider.notifier).deleteStockItem(item.itemId);
    if (!mounted) return;
    if (ok) {
      AppAlert.success(context, AppStrings.t(ref, 'stockItemDeletedSuccess'));
    } else {
      final err = ref.read(pharmacyProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(authProvider).user?.role;

    if (!RolePermissions.canAccessPharmacy(role)) {
      return const AuthenticatedShell(
        activeNav: 'pharmacy',
        child: AccessDeniedView(),
      );
    }

    final state = ref.watch(pharmacyProvider);
    final items = state.searchResult?.items ?? <StockItemModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;
    final canManage = RolePermissions.canManageStockItems(role);
    final canDelete = RolePermissions.canDeleteStockItems(role);

    return AuthenticatedShell(
      activeNav: 'pharmacy',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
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
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => _scheduleSearch(),
                            onSubmitted: (_) => _search(),
                            decoration: InputDecoration(
                              labelText: AppStrings.t(ref, 'searchStockItemsLabel'),
                              hintText: AppStrings.t(ref, 'searchStockItemsHint'),
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: AppStrings.t(ref, 'clearSearchTooltip'),
                                      icon: const Icon(Icons.close_rounded, size: 17),
                                      onPressed: _clearSearch,
                                    ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                              border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                          ),
                        ),
                        if (canManage) ...[
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: _openCreateDialog,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            ),
                            label: Text(AppStrings.t(ref, 'newStockItemButton')),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  color: AppTheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Text(
                          AppStrings.t(ref, 'filterAndSort'),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.ink,
                              ),
                        ),
                        SizedBox(
                          width: 190,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedLocationFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(AppStrings.t(ref, 'allLocationsLabel'), style: const TextStyle(fontSize: 12.5)),
                              ),
                              ...state.locations.map(
                                (l) => DropdownMenuItem<String?>(
                                  value: l.locationId,
                                  child: Text(l.name, style: const TextStyle(fontSize: 12.5), overflow: TextOverflow.ellipsis),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedLocationFilter = value;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: DropdownButtonFormField<String?>(
                            value: _selectedItemTypeFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _itemTypeOptions
                                .map((t) => DropdownMenuItem<String?>(
                                      value: t,
                                      child: Text(stockItemTypeLabel(ref, t), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedItemTypeFilter = value;
                                _currentPage = 1;
                              });
                              _search();
                            },
                          ),
                        ),
                        FilterChip(
                          label: Text(AppStrings.t(ref, 'lowStockOnlyLabel'), style: const TextStyle(fontSize: 12)),
                          selected: _lowStockOnly,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          onSelected: (value) {
                            setState(() {
                              _lowStockOnly = value;
                              _currentPage = 1;
                            });
                            _search();
                          },
                        ),
                        FilterChip(
                          label: Text(AppStrings.t(ref, 'expiredOnlyLabel'), style: const TextStyle(fontSize: 12)),
                          selected: _expiredOnly,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          onSelected: (value) {
                            setState(() {
                              _expiredOnly = value;
                              _currentPage = 1;
                            });
                            _search();
                          },
                        ),
                        SizedBox(
                          width: 170,
                          child: DropdownButtonFormField<String>(
                            value: _sortField,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                            ),
                            items: _sortOptions
                                .map((s) => DropdownMenuItem<String>(
                                      value: s['value'],
                                      child: Text(AppStrings.t(ref, s['labelKey']!), style: const TextStyle(fontSize: 12.5)),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _sortField = value);
                              _search();
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.t(ref, 'toggleSortDirectionTooltip'),
                          icon: Icon(_sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 18),
                          onPressed: () {
                            setState(() => _sortAscending = !_sortAscending);
                            _search();
                          },
                        ),
                        TextButton(
                          onPressed: _resetFilters,
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          child: Text(AppStrings.t(ref, 'resetLabel')),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    color: AppTheme.surface,
                    child: state.isLoading && items.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : items.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.inventory_2_outlined, size: 40, color: AppTheme.inkFaint),
                                      const SizedBox(height: 10),
                                      Text(AppStrings.t(ref, 'noStockItemsFound')),
                                    ],
                                  ),
                                ),
                              )
                            : Scrollbar(
                                child: SingleChildScrollView(
                                  child: _StockItemsTable(
                                    items: items,
                                    canEdit: canManage,
                                    canDelete: canDelete,
                                    onView: _openViewDialog,
                                    onEdit: _openEditDialog,
                                    onDelete: _confirmDelete,
                                  ),
                                ),
                              ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: _currentPage > 1 ? () => _goToPage(_currentPage - 1) : null,
                      ),
                      Text('$_currentPage / $totalPages  ($total)', style: const TextStyle(fontSize: 12.5)),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: _currentPage < totalPages ? () => _goToPage(_currentPage + 1) : null,
                      ),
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

class _HeaderCell extends StatelessWidget {
  final String label;
  final int flex;
  final bool alignEnd;
  const _HeaderCell(this.label, {required this.flex, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        textAlign: alignEnd ? TextAlign.right : TextAlign.left,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.ink),
      ),
    );
  }
}

class _RowIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color? color;
  final VoidCallback onPressed;
  const _RowIconButton({required this.tooltip, required this.icon, required this.onPressed, this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, size: 17, color: color ?? AppTheme.inkMuted),
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(0)),
      child: Text(
        label,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3),
      ),
    );
  }
}

class _StockItemsTable extends ConsumerWidget {
  final List<StockItemModel> items;
  final bool canEdit;
  final bool canDelete;
  final ValueChanged<StockItemModel> onView;
  final ValueChanged<StockItemModel> onEdit;
  final ValueChanged<StockItemModel> onDelete;

  const _StockItemsTable({
    required this.items,
    required this.canEdit,
    required this.canDelete,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  // Item, Location, Batch/Expiry, Qty/Reorder, Unit cost, Actions.
  static const _flexes = [3, 2, 3, 2, 2, 2];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppTheme.accentMuted,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              _HeaderCell(AppStrings.t(ref, 'itemNameHeader'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'locationHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'batchExpiryHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'quantityReorderHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'unitCostHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[5], alignEnd: true),
            ],
          ),
        ),
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Container(
            decoration: BoxDecoration(
              color: index.isEven ? AppTheme.surface : AppTheme.canvas.withOpacity(0.4),
              border: const Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: _flexes[0],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.itemName,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        stockItemTypeLabel(ref, item.itemType),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Text(
                    item.locationName?.isNotEmpty == true
                        ? item.locationName!
                        : AppStrings.t(ref, 'notApplicableShort'),
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.batchNo?.isNotEmpty == true ? item.batchNo! : AppStrings.t(ref, 'notApplicableShort'),
                        style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item.expiryDate != null
                            ? '${item.expiryDate!.year}-${item.expiryDate!.month.toString().padLeft(2, '0')}-${item.expiryDate!.day.toString().padLeft(2, '0')}'
                            : AppStrings.t(ref, 'notApplicableShort'),
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                      ),
                      if (item.isExpired) _Badge(label: AppStrings.t(ref, 'expiredBadge'), color: AppTheme.error),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${item.quantityInStock}${item.unit != null && item.unit!.isNotEmpty ? ' ${item.unit}' : ''}'
                        '${item.reorderLevel != null ? ' / ${item.reorderLevel}' : ''}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (item.belowReorderLevel) _Badge(label: AppStrings.t(ref, 'lowStockBadge'), color: AppTheme.warning),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    item.unitCost != null ? item.unitCost!.toStringAsFixed(2) : AppStrings.t(ref, 'notApplicableShort'),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'viewStockItemTooltip'),
                        icon: Icons.remove_red_eye_outlined,
                        onPressed: () => onView(item),
                      ),
                      if (canEdit)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'editStockItemTooltip'),
                          icon: Icons.edit_outlined,
                          onPressed: () => onEdit(item),
                        ),
                      if (canDelete)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'deleteStockItemTooltip'),
                          icon: Icons.delete_outline_rounded,
                          color: AppTheme.error,
                          onPressed: () => onDelete(item),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

/// Create/edit form dialog — same shape as prescriptions_screen.dart's
/// _PrescriptionFormDialog: a plain AlertDialog with a scrollable Form.
class _StockItemFormDialog extends ConsumerStatefulWidget {
  final StockItemModel? item;
  const _StockItemFormDialog({this.item});

  @override
  ConsumerState<_StockItemFormDialog> createState() => _StockItemFormDialogState();
}

class _StockItemFormDialogState extends ConsumerState<_StockItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _itemNameController;
  late final TextEditingController _batchController;
  late final TextEditingController _expiryController;
  late final TextEditingController _quantityController;
  late final TextEditingController _reorderController;
  late final TextEditingController _unitController;
  late final TextEditingController _unitCostController;
  late final TextEditingController _supplierController;
  late final TextEditingController _receivedController;
  String _itemType = 'drug';
  String? _locationId;
  bool _submitting = false;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _itemNameController = TextEditingController(text: item?.itemName ?? '');
    _batchController = TextEditingController(text: item?.batchNo ?? '');
    _expiryController = TextEditingController(
      text: item?.expiryDate != null ? item!.expiryDate!.toIso8601String().split('T').first : '',
    );
    _quantityController = TextEditingController(text: item != null ? '${item.quantityInStock}' : '0');
    _reorderController = TextEditingController(text: item?.reorderLevel != null ? '${item!.reorderLevel}' : '');
    _unitController = TextEditingController(text: item?.unit ?? '');
    _unitCostController = TextEditingController(text: item?.unitCost != null ? '${item!.unitCost}' : '');
    _supplierController = TextEditingController(text: item?.supplier ?? '');
    _receivedController = TextEditingController(
      text: item?.receivedDate != null ? item!.receivedDate!.toIso8601String().split('T').first : '',
    );
    _itemType = item?.itemType ?? 'drug';
    _locationId = item?.locationId;
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _batchController.dispose();
    _expiryController.dispose();
    _quantityController.dispose();
    _reorderController.dispose();
    _unitController.dispose();
    _unitCostController.dispose();
    _supplierController.dispose();
    _receivedController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      controller.text = picked.toIso8601String().split('T').first;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final notifier = ref.read(pharmacyProvider.notifier);
    final quantity = num.tryParse(_quantityController.text.trim()) ?? 0;
    final reorder = _reorderController.text.trim().isEmpty ? null : num.tryParse(_reorderController.text.trim());
    final unitCost = _unitCostController.text.trim().isEmpty ? null : num.tryParse(_unitCostController.text.trim());

    final result = _isEdit
        ? await notifier.updateStockItem(
            widget.item!.itemId,
            locationId: _locationId,
            itemName: _itemNameController.text.trim(),
            itemType: _itemType,
            batchNo: _batchController.text.trim(),
            expiryDate: _expiryController.text.trim(),
            quantityInStock: quantity,
            reorderLevel: reorder,
            unit: _unitController.text.trim(),
            unitCost: unitCost,
            supplier: _supplierController.text.trim(),
            receivedDate: _receivedController.text.trim(),
          )
        : await notifier.createStockItem(
            locationId: _locationId,
            itemName: _itemNameController.text.trim(),
            itemType: _itemType,
            batchNo: _batchController.text.trim().isEmpty ? null : _batchController.text.trim(),
            expiryDate: _expiryController.text.trim().isEmpty ? null : _expiryController.text.trim(),
            quantityInStock: quantity,
            reorderLevel: reorder,
            unit: _unitController.text.trim().isEmpty ? null : _unitController.text.trim(),
            unitCost: unitCost,
            supplier: _supplierController.text.trim().isEmpty ? null : _supplierController.text.trim(),
            receivedDate: _receivedController.text.trim().isEmpty ? null : _receivedController.text.trim(),
          );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result != null) {
      Navigator.of(context).pop(true);
    } else {
      final err = ref.read(pharmacyProvider).error;
      AppAlert.error(context, err ?? AppStrings.t(ref, 'somethingWentWrong'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locations = ref.watch(pharmacyProvider).locations;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.t(ref, _isEdit ? 'stockItemFormTitleEdit' : 'stockItemFormTitleNew'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (_isEdit)
                      TextButton.icon(
                        onPressed: () async {
                          await showDialog<void>(
                            context: context,
                            builder: (_) => _StockItemDetailDialog(item: widget.item!),
                          );
                        },
                        icon: const Icon(Icons.info_outline_rounded, size: 16),
                        label: Text(AppStrings.t(ref, 'viewMoreAction')),
                        style: TextButton.styleFrom(foregroundColor: AppTheme.accent, padding: EdgeInsets.zero),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _itemNameController,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'itemNameLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? AppStrings.t(ref, 'itemNameRequiredError')
                              : null,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: _itemType,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'itemTypeLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                          items: const ['drug', 'consumable', 'equipment']
                              .map((t) => DropdownMenuItem<String>(
                                    value: t,
                                    child: Text(stockItemTypeLabel(ref, t)),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _itemType = v ?? 'drug'),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String?>(
                          value: _locationId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'locationOptionalLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                          items: [
                            DropdownMenuItem<String?>(value: null, child: Text(AppStrings.t(ref, 'noneLabel'))),
                            ...locations.map((l) => DropdownMenuItem<String?>(value: l.locationId, child: Text(l.name))),
                          ],
                          onChanged: (v) => setState(() => _locationId = v),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _quantityController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: AppStrings.t(ref, 'quantityInStockLabel'),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                validator: (v) =>
                                    num.tryParse(v?.trim() ?? '') == null ? AppStrings.t(ref, 'quantityRequiredError') : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _reorderController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: AppStrings.t(ref, 'reorderLevelOptionalLabel'),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _unitController,
                                decoration: InputDecoration(
                                  labelText: AppStrings.t(ref, 'unitOptionalLabel'),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _unitCostController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: AppStrings.t(ref, 'unitCostOptionalLabel'),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _batchController,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'batchNoOptionalLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _expiryController,
                          readOnly: true,
                          onTap: () => _pickDate(_expiryController),
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'expiryDateOptionalLabel'),
                            suffixIcon: const Icon(Icons.calendar_today_rounded, size: 16),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _supplierController,
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'supplierOptionalLabel'),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _receivedController,
                          readOnly: true,
                          onTap: () => _pickDate(_receivedController),
                          decoration: InputDecoration(
                            labelText: AppStrings.t(ref, 'receivedDateOptionalLabel'),
                            suffixIcon: const Icon(Icons.calendar_today_rounded, size: 16),
                            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                      child: Text(AppStrings.t(ref, 'cancel')),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.white),
                            )
                          : Text(AppStrings.t(ref, 'save')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Read-only "view more" — every field on the item, including the system
/// fields the add/edit form doesn't surface (item ID, drug ID, last
/// updated, and the computed low-stock/expired flags). Same shape as
/// billing's invoice detail dialog: bordered sections of label/value
/// pairs, empty values dropped rather than shown as placeholders.
class _StockItemDetailDialog extends ConsumerWidget {
  final StockItemModel item;
  const _StockItemDetailDialog({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String dateStr(DateTime? d) => d == null
        ? '—'
        : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.itemName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.belowReorderLevel) ...[
                      _Badge(label: AppStrings.t(ref, 'lowStockBadge'), color: AppTheme.warning),
                      const SizedBox(width: 6),
                    ],
                    if (item.isExpired) _Badge(label: AppStrings.t(ref, 'expiredBadge'), color: AppTheme.error),
                  ],
                ),
                Text(
                  stockItemTypeLabel(ref, item.itemType),
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                ),
                const Divider(height: 24),
                _detailSection(ref, AppStrings.t(ref, 'sectionIdentity'), [
                  _kv(AppStrings.t(ref, 'itemIdLabel'), item.itemId),
                  _kv(AppStrings.t(ref, 'itemTypeLabel'), stockItemTypeLabel(ref, item.itemType)),
                  _kv(AppStrings.t(ref, 'locationOptionalLabel').replaceAll(' (optional)', ''), item.locationName),
                ]),
                _detailSection(ref, AppStrings.t(ref, 'stockStatusLabel'), [
                  _kv(
                    AppStrings.t(ref, 'quantityInStockLabel'),
                    '${item.quantityInStock}${item.unit != null && item.unit!.isNotEmpty ? ' ${item.unit}' : ''}',
                  ),
                  _kv(AppStrings.t(ref, 'reorderLevelOptionalLabel').replaceAll(' (optional)', ''), item.reorderLevel?.toString()),
                  _kv(
                    AppStrings.t(ref, 'inStockLabel'),
                    item.belowReorderLevel ? AppStrings.t(ref, 'lowStockBadge') : AppStrings.t(ref, 'yes'),
                  ),
                ]),
                _detailSection(ref, AppStrings.t(ref, 'batchExpiryHeader'), [
                  _kv(AppStrings.t(ref, 'batchNoOptionalLabel').replaceAll(' (optional)', ''), item.batchNo),
                  _kv(AppStrings.t(ref, 'expiryDateOptionalLabel').replaceAll(' (optional)', ''), dateStr(item.expiryDate)),
                ]),
                _detailSection(ref, AppStrings.t(ref, 'unitCostHeader'), [
                  _kv(AppStrings.t(ref, 'unitCostOptionalLabel').replaceAll(' (optional)', ''), item.unitCost?.toStringAsFixed(2)),
                  _kv(AppStrings.t(ref, 'supplierOptionalLabel').replaceAll(' (optional)', ''), item.supplier),
                  _kv(AppStrings.t(ref, 'receivedDateOptionalLabel').replaceAll(' (optional)', ''), dateStr(item.receivedDate)),
                ]),
                _detailSection(ref, AppStrings.t(ref, 'sectionRegistration'), [
                  _kv(AppStrings.t(ref, 'lastUpdatedLabel'), dateStr(item.updatedAt)),
                ]),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppStrings.t(ref, 'close')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _KV _kv(String label, String? value) => _KV(label, value);

  Widget _detailSection(WidgetRef ref, String title, List<_KV> fields) {
    final visible = fields.where((f) => f.value != null && f.value!.trim().isNotEmpty && f.value != '—').toList();
    if (visible.isEmpty) return const SizedBox();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: AppTheme.border, width: 0.75)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.primary, letterSpacing: 0.8),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 28,
            runSpacing: 10,
            children: visible
                .map(
                  (f) => SizedBox(
                    width: 190,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.label, style: const TextStyle(fontSize: 10.5, color: AppTheme.inkMuted, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(f.value!, style: const TextStyle(fontSize: 13, color: AppTheme.ink)),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _KV {
  final String label;
  final String? value;
  const _KV(this.label, this.value);
}