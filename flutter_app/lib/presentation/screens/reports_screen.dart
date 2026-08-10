import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/report_model.dart';
import 'package:mustteach_emr/presentation/providers/reports_provider.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _sortField = 'count';
  bool _sortAscending = false;

  static final _dateLabelFormat = DateFormat('dd MMM yyyy');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(reportsProvider.notifier).fetchReports();
    });

    _searchController.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), () {
        ref.read(reportsProvider.notifier).updateFilterValue(_searchController.text.trim());
        ref.read(reportsProvider.notifier).fetchReports(
          type: ref.read(reportsProvider).activeType,
          fromDate: _fromDate,
          toDate: _toDate,
        );
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final initialDate = isFrom ? (_fromDate ?? now) : (_toDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
    ref.read(reportsProvider.notifier).fetchReports(
      type: ref.read(reportsProvider).activeType,
      fromDate: _fromDate,
      toDate: _toDate,
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _fromDate = null;
      _toDate = null;
      _sortField = 'count';
      _sortAscending = false;
    });
    ref.read(reportsProvider.notifier).clearFilters();
    ref.read(reportsProvider.notifier).fetchReports(
      type: ref.read(reportsProvider).activeType,
    );
  }

  void _selectReportType(ReportType type) {
    setState(() {
      _sortField = 'count';
      _sortAscending = false;
      _searchController.clear();
      _fromDate = null;
      _toDate = null;
    });
    ref.read(reportsProvider.notifier).updateActiveType(type);
    ref.read(reportsProvider.notifier).fetchReports(type: type);
  }

  void _onSort(String field) {
    setState(() {
      if (_sortField == field) {
        _sortAscending = !_sortAscending;
      } else {
        _sortField = field;
        _sortAscending = false;
      }
    });
  }

  List<UserActivityReportRow> _sortedUserActivity(List<UserActivityReportRow> rows) {
    final sorted = [...rows];
    sorted.sort((a, b) {
      final compare = _sortField == 'userId'
          ? a.userId.compareTo(b.userId)
          : _sortField == 'action'
              ? a.action.compareTo(b.action)
              : a.count.compareTo(b.count);
      return _sortAscending ? compare : -compare;
    });
    return sorted;
  }

  List<DataModificationReportRow> _sortedDataModifications(List<DataModificationReportRow> rows) {
    final sorted = [...rows];
    sorted.sort((a, b) {
      final compare = _sortField == 'tableName'
          ? a.tableName.compareTo(b.tableName)
          : _sortField == 'action'
              ? a.action.compareTo(b.action)
              : a.count.compareTo(b.count);
      return _sortAscending ? compare : -compare;
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportsProvider);
    final activeType = reportState.activeType;
    final isMobile = MediaQuery.of(context).size.width < 760;
    final filterLabel = activeType == ReportType.userActivity
        ? AppStrings.t(ref, 'reportsFilterUserId')
        : activeType == ReportType.dataModifications
            ? AppStrings.t(ref, 'reportsFilterTableName')
            : AppStrings.t(ref, 'reportsFilterLabel');

    Widget _buildTypeChips() {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: ReportType.values.map((type) {
          return ChoiceChip(
            label: Text(AppStrings.t(ref, type.key)),
            selected: activeType == type,
            onSelected: (_) => _selectReportType(type),
          );
        }).toList(),
      );
    }

    Widget _buildFilterRow() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: AppStrings.t(ref, 'reportsSearchHint'),
                    labelText: filterLabel,
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) {
                    ref.read(reportsProvider.notifier).fetchReports(
                          type: activeType,
                          fromDate: _fromDate,
                          toDate: _toDate,
                        );
                  },
                ),
              ),
              if (!isMobile) const SizedBox(width: 12),
              if (!isMobile)
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _DatePickerButton(
                          label: AppStrings.t(ref, 'reportsFromDate'),
                          value: _fromDate == null ? null : _dateLabelFormat.format(_fromDate!),
                          onTap: () => _pickDate(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DatePickerButton(
                          label: AppStrings.t(ref, 'reportsToDate'),
                          value: _toDate == null ? null : _dateLabelFormat.format(_toDate!),
                          onTap: () => _pickDate(isFrom: false),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ElevatedButton(
                onPressed: () => ref.read(reportsProvider.notifier).fetchReports(
                      type: activeType,
                      fromDate: _fromDate,
                      toDate: _toDate,
                    ),
                child: Text(AppStrings.t(ref, 'reportsApplyFilters')),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: _clearFilters,
                child: Text(AppStrings.t(ref, 'reportsClearFilters')),
              ),
            ],
          ),
          if (isMobile) const SizedBox(height: 10),
          if (isMobile)
            Row(
              children: [
                Expanded(
                  child: _DatePickerButton(
                    label: AppStrings.t(ref, 'reportsFromDate'),
                    value: _fromDate == null ? null : _dateLabelFormat.format(_fromDate!),
                    onTap: () => _pickDate(isFrom: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DatePickerButton(
                    label: AppStrings.t(ref, 'reportsToDate'),
                    value: _toDate == null ? null : _dateLabelFormat.format(_toDate!),
                    onTap: () => _pickDate(isFrom: false),
                  ),
                ),
              ],
            ),
        ],
      );
    }

    Widget _buildReportOverview(ReportsState reportState, bool isMobile) {
      if (activeType == ReportType.complianceSummary) {
        return const SizedBox.shrink();
      }

      final rows = activeType == ReportType.userActivity
          ? reportState.userActivityRows
          : reportState.dataModificationRows;

      if (rows.isEmpty) {
        return const SizedBox.shrink();
      }

      final summaryCards = activeType == ReportType.userActivity
          ? _buildUserActivitySummaryCards(reportState)
          : _buildDataModificationsSummaryCards(reportState);

      final barChartItems = activeType == ReportType.userActivity
          ? _buildTopUserReportItems(reportState.userActivityRows)
          : _buildTopTableReportItems(reportState.dataModificationRows);

      final pieChartItems = activeType == ReportType.userActivity
          ? _buildActionDistributionItemsForUserActivity(reportState.userActivityRows)
          : _buildActionDistributionItemsForDataModifications(reportState.dataModificationRows);

      final barChartTitle = activeType == ReportType.userActivity
          ? AppStrings.t(ref, 'reportsTopUsersTitle')
          : AppStrings.t(ref, 'reportsTopTablesTitle');

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: summaryCards,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final useWide = constraints.maxWidth > 1000 && !isMobile;
              if (useWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildBarChartCard(
                        title: barChartTitle,
                        items: barChartItems,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPieChartCard(
                        title: AppStrings.t(ref, 'reportsActionDistributionTitle'),
                        items: pieChartItems,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _buildBarChartCard(
                    title: barChartTitle,
                    items: barChartItems,
                  ),
                  const SizedBox(height: 12),
                  _buildPieChartCard(
                    title: AppStrings.t(ref, 'reportsActionDistributionTitle'),
                    items: pieChartItems,
                  ),
                ],
              );
            },
          ),
        ],
      );
    }

    Widget _buildTable() {
      if (activeType == ReportType.complianceSummary) {
        final summary = reportState.complianceSummary;
        if (summary == null) {
          return Center(child: Text(AppStrings.t(ref, 'reportsNoResults')));
        }

        final successCount = (summary.loginAttempts - summary.failedLogins).clamp(0, summary.loginAttempts).toDouble();
        final failureCount = summary.failedLogins.toDouble();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _ReportMetricCard(
                  title: AppStrings.t(ref, 'reportsMetricAuditEvents'),
                  value: summary.auditEvents.toString(),
                ),
                _ReportMetricCard(
                  title: AppStrings.t(ref, 'reportsMetricLoginAttempts'),
                  value: summary.loginAttempts.toString(),
                ),
                _ReportMetricCard(
                  title: AppStrings.t(ref, 'reportsMetricFailedLogins'),
                  value: summary.failedLogins.toString(),
                ),
                _ReportMetricCard(
                  title: AppStrings.t(ref, 'reportsMetricSuccessRate'),
                  value: '${summary.successRate.toStringAsFixed(1)}%',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildPieChartCard(
              title: AppStrings.t(ref, 'reportsComplianceRatioTitle'),
              items: [
                _ReportChartItem(
                  AppStrings.t(ref, 'reportsSuccessfulLogins'),
                  successCount,
                  AppTheme.primary,
                ),
                _ReportChartItem(
                  AppStrings.t(ref, 'reportsFailedLogins'),
                  failureCount,
                  AppTheme.error,
                ),
              ],
            ),
          ],
        );
      }

      final List<DataRow> dataRows;
      final bool isEmpty;
      if (activeType == ReportType.userActivity) {
        final userRows = _sortedUserActivity(reportState.userActivityRows);
        isEmpty = userRows.isEmpty;
        dataRows = userRows.map((row) {
          return DataRow(cells: [
            DataCell(Text(row.userId)),
            DataCell(Text(row.action)),
            DataCell(Text(row.count.toString())),
          ]);
        }).toList();
      } else {
        final modRows = _sortedDataModifications(reportState.dataModificationRows);
        isEmpty = modRows.isEmpty;
        dataRows = modRows.map((row) {
          return DataRow(cells: [
            DataCell(Text(row.tableName)),
            DataCell(Text(row.action)),
            DataCell(Text(row.count.toString())),
          ]);
        }).toList();
      }

      if (isEmpty) {
        return Center(child: Text(AppStrings.t(ref, 'reportsNoResults')));
      }

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          sortColumnIndex: _sortField == 'count'
              ? 2
              : _sortField == 'action'
                  ? 1
                  : 0,
          sortAscending: _sortAscending,
          columns: [
            DataColumn(
              label: Text(activeType == ReportType.userActivity
                  ? AppStrings.t(ref, 'reportsColumnUserId')
                  : AppStrings.t(ref, 'reportsColumnTableName')),
              onSort: (_, __) => _onSort(activeType == ReportType.userActivity ? 'userId' : 'tableName'),
            ),
            DataColumn(
              label: Text(AppStrings.t(ref, 'reportsColumnAction')),
              onSort: (_, __) => _onSort('action'),
            ),
            DataColumn(
              label: Text(AppStrings.t(ref, 'reportsColumnCount')),
              numeric: true,
              onSort: (_, __) => _onSort('count'),
            ),
          ],
          rows: dataRows,
        ),
      );
    }

    return AuthenticatedShell(
      activeNav: 'reports',
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AppStrings.t(ref, 'navReports'), style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(AppStrings.t(ref, 'navReportsDesc'), style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 16),
                    _buildTypeChips(),
                    const SizedBox(height: 16),
                    _buildFilterRow(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: reportState.error != null
                          ? Center(child: Text(reportState.error!, style: TextStyle(color: AppTheme.error)))
                          : reportState.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 60),
                                  child: Center(child: CircularProgressIndicator()),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    _buildReportOverview(reportState, isMobile),
                                    if (activeType != ReportType.complianceSummary) const SizedBox(height: 16),
                                    Expanded(child: _buildTable()),
                                  ],
                                ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildUserActivitySummaryCards(ReportsState reportState) {
    final uniqueUsers = reportState.userActivityRows.map((row) => row.userId).toSet().length;
    final uniqueActions = reportState.userActivityRows.map((row) => row.action).toSet().length;
    final totalEvents = reportState.userActivityRows.fold<int>(0, (sum, row) => sum + row.count);

    return [
      _ReportMetricCard(
        title: AppStrings.t(ref, 'reportsUniqueUsers'),
        value: uniqueUsers.toString(),
      ),
      _ReportMetricCard(
        title: AppStrings.t(ref, 'reportsActions'),
        value: uniqueActions.toString(),
      ),
      _ReportMetricCard(
        title: AppStrings.t(ref, 'reportsTotalEvents'),
        value: totalEvents.toString(),
      ),
    ];
  }

  List<Widget> _buildDataModificationsSummaryCards(ReportsState reportState) {
    final uniqueTables = reportState.dataModificationRows.map((row) => row.tableName).toSet().length;
    final uniqueActions = reportState.dataModificationRows.map((row) => row.action).toSet().length;
    final totalEvents = reportState.dataModificationRows.fold<int>(0, (sum, row) => sum + row.count);

    return [
      _ReportMetricCard(
        title: AppStrings.t(ref, 'reportsTopTablesTitle'),
        value: uniqueTables.toString(),
      ),
      _ReportMetricCard(
        title: AppStrings.t(ref, 'reportsModificationTypes'),
        value: uniqueActions.toString(),
      ),
      _ReportMetricCard(
        title: AppStrings.t(ref, 'reportsTotalModifications'),
        value: totalEvents.toString(),
      ),
    ];
  }

  List<_ReportChartItem> _buildTopUserReportItems(List<UserActivityReportRow> rows) {
    final totals = <String, int>{};
    for (final row in rows) {
      totals[row.userId] = (totals[row.userId] ?? 0) + row.count;
    }
    return _buildSortedChartItems(totals);
  }

  List<_ReportChartItem> _buildTopTableReportItems(List<DataModificationReportRow> rows) {
    final totals = <String, int>{};
    for (final row in rows) {
      totals[row.tableName] = (totals[row.tableName] ?? 0) + row.count;
    }
    return _buildSortedChartItems(totals);
  }

  List<_ReportChartItem> _buildActionDistributionItemsForUserActivity(List<UserActivityReportRow> rows) {
    final totals = <String, int>{};
    for (final row in rows) {
      totals[row.action] = (totals[row.action] ?? 0) + row.count;
    }
    return _buildSortedChartItems(totals);
  }

  List<_ReportChartItem> _buildActionDistributionItemsForDataModifications(List<DataModificationReportRow> rows) {
    final totals = <String, int>{};
    for (final row in rows) {
      totals[row.action] = (totals[row.action] ?? 0) + row.count;
    }
    return _buildSortedChartItems(totals);
  }

  List<_ReportChartItem> _buildSortedChartItems(Map<String, int> totals) {
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return _ReportChartItem(
        item.key,
        item.value.toDouble(),
        _chartColors[index % _chartColors.length],
      );
    }).take(8).toList();
  }

  Widget _buildBarChartCard({
    required String title,
    String? subtitle,
    required List<_ReportChartItem> items,
  }) {
    if (items.isEmpty) {
      return _ReportPanelCard(
        title: title,
        subtitle: subtitle,
        child: Center(child: Text(AppStrings.t(ref, 'reportsNoResults'))),
      );
    }

    final maxY = items.map((item) => item.value).fold<double>(0, (previousValue, element) => element > previousValue ? element : previousValue);
    final chartItems = items.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: item.value,
            width: 18,
            color: item.color,
            borderRadius: BorderRadius.circular(0),
          ),
        ],
      );
    }).toList();

    return _ReportPanelCard(
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: maxY * 1.15,
                barGroups: chartItems,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= items.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: SizedBox(
                            width: 70,
                            child: Text(
                              items[index].label,
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildChartLegend(items),
        ],
      ),
    );
  }

  Widget _buildPieChartCard({
    required String title,
    String? subtitle,
    required List<_ReportChartItem> items,
  }) {
    if (items.isEmpty) {
      return _ReportPanelCard(
        title: title,
        subtitle: subtitle,
        child: Center(child: Text(AppStrings.t(ref, 'reportsNoResults'))),
      );
    }

    final total = items.fold<double>(0, (sum, item) => sum + item.value);

    return _ReportPanelCard(
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: items.map((item) {
                  final percent = total > 0 ? (item.value / total * 100).toStringAsFixed(0) : '0';
                  return PieChartSectionData(
                    color: item.color,
                    value: item.value,
                    title: '$percent%',
                    radius: 48,
                    titleStyle: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildChartLegend(items),
        ],
      ),
    );
  }

  Widget _buildChartLegend(List<_ReportChartItem> items) {
    final total = items.fold<double>(0, (sum, item) => sum + item.value);
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: items.map((item) {
        final percent = total > 0 ? (item.value / total * 100).toStringAsFixed(0) : '0';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              '${item.label} ($percent%)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _DatePickerButton extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onTap;

  const _DatePickerButton({
    Key? key,
    required this.label,
    this.value,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        alignment: Alignment.centerLeft,
      ),
      child: Text(value ?? label),
    );
  }
}

class _ReportMetricCard extends StatelessWidget {
  final String title;
  final String value;

  const _ReportMetricCard({
    Key? key,
    required this.title,
    required this.value,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        color: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.displaySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportPanelCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _ReportPanelCard({
    Key? key,
    required this.title,
    this.subtitle,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _ReportChartItem {
  final String label;
  final double value;
  final Color color;

  const _ReportChartItem(this.label, this.value, this.color);
}

const List<Color> _chartColors = [
  AppTheme.primary,
  AppTheme.accent,
  AppTheme.warning,
  AppTheme.error,
  AppTheme.success,
];
