import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/pdf/invoice_pdf_generator.dart';
import 'package:mustteach_emr/core/utils/billing_helpers.dart';
import 'package:mustteach_emr/core/utils/role_constants.dart';
import 'package:mustteach_emr/data/models/billing_model.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/billing_provider.dart';
import 'package:mustteach_emr/presentation/widgets/access_denied_view.dart';
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/screens/invoice_form_screen.dart';

// Shared by the filter dropdown and the table's status badge so the two
// never drift into inconsistent labels for the same value — see
// core/utils/billing_helpers.dart for invoiceStatusLabel/payerTypeLabel/
// paymentMethodLabel/formatMoney, reused by invoice_form_screen.dart too.

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedStatusFilter;
  String? _selectedPayerTypeFilter;
  String _sortField = 'created_at';
  bool _sortAscending = false;
  bool _helpExpanded = false;
  int _currentPage = 1;
  final int _limit = 20;
  // Tracks which invoice(s) are currently generating a PDF from the row
  // action, so only that row's icon swaps to a spinner (a Set rather than
  // a single bool since more than one row's download could, in theory, be
  // in flight at once).
  final Set<String> _downloadingInvoiceIds = {};

  static const _statusOptions = <String?>[
    null,
    'draft',
    'issued',
    'partially_paid',
    'paid',
    'waived',
    'cancelled',
    'overdue',
  ];

  static const _payerTypeOptions = <String?>[
    null,
    'self',
    'insurance',
    'nhima',
    'sponsor',
  ];

  static const _sortOptions = <Map<String, String>>[
    {'value': 'created_at', 'labelKey': 'newestFirst'},
    {'value': 'invoice_no', 'labelKey': 'invoiceNoHeader'},
    {'value': 'total_amount', 'labelKey': 'totalHeader'},
    {'value': 'balance_due', 'labelKey': 'balanceHeader'},
    {'value': 'patient_name', 'labelKey': 'patientNameLabel'},
  ];

  bool _canRecordPayment(dynamic role) => RolePermissions.canAccessPayments(role);
  bool _canViewInvoiceDetail(dynamic role) => RolePermissions.canAccessInvoices(role);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _search();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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

    await ref.read(billingProvider.notifier).searchInvoices(
          query: query,
          page: _currentPage,
          limit: _limit,
          orderBy: _sortField,
          orderDir: _sortAscending ? 'asc' : 'desc',
          status: _selectedStatusFilter,
          payerType: _selectedPayerTypeFilter,
        );
  }

  Future<void> _refresh() async {
    await _search();
  }

  void _resetFilters() {
    setState(() {
      _selectedStatusFilter = null;
      _selectedPayerTypeFilter = null;
      _sortField = 'created_at';
      _sortAscending = false;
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

  String _displayStatus(String? value) {
    if (value == null) return AppStrings.t(ref, 'allStatuses');
    return invoiceStatusLabel(ref, value);
  }

  String _displayPayerType(String? value) {
    if (value == null) return AppStrings.t(ref, 'allPayerTypes');
    return payerTypeLabel(ref, value);
  }

  Future<void> _showInvoiceDetails(InvoiceModel invoice) async {
    await showDialog(
      context: context,
      builder: (_) => _InvoiceDetailDialog(invoiceId: invoice.invoiceId),
    );
  }

  Future<void> _handleRecordPayment(InvoiceModel invoice) async {
    final recorded = await showDialog<bool>(
      context: context,
      builder: (_) => _RecordPaymentDialog(invoice: invoice),
    );
    if (recorded == true && mounted) {
      AppAlert.success(context, AppStrings.t(ref, 'paymentRecordedSuccess'));
      await _search();
    }
  }

  /// Same PDF as the invoice detail dialog's download button, triggered
  /// straight from the row action so an invoice can be exported without
  /// opening the detail dialog first. The row only holds the summary
  /// invoice, so this fetches items/payments/adjustments the same way the
  /// dialog does before generating.
  Future<void> _handleDownloadInvoicePdf(InvoiceModel summaryInvoice) async {
    if (_downloadingInvoiceIds.contains(summaryInvoice.invoiceId)) return;
    setState(() => _downloadingInvoiceIds.add(summaryInvoice.invoiceId));
    try {
      final notifier = ref.read(billingProvider.notifier);
      final invoice = await notifier.getInvoiceById(summaryInvoice.invoiceId);
      final payments = await notifier.getInvoicePayments(summaryInvoice.invoiceId);
      List<AdjustmentModel> adjustments = [];
      try {
        adjustments = await notifier.getInvoiceAdjustments(summaryInvoice.invoiceId);
      } catch (_) {
        adjustments = [];
      }
      final language = ref.read(languageProvider);
      final bytes = await InvoicePdfGenerator.build(invoice, payments, adjustments, language);
      if (!mounted) return;
      await Printing.sharePdf(bytes: bytes, filename: 'invoice_${invoice.invoiceNo}.pdf');
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.toString(), title: AppStrings.t(ref, 'pdfGenerationFailed'));
    } finally {
      if (mounted) setState(() => _downloadingInvoiceIds.remove(summaryInvoice.invoiceId));
    }
  }

  Future<void> _handleNewInvoice() async {
    final created = await Navigator.of(context).push<InvoiceModel>(
      MaterialPageRoute(builder: (_) => const InvoiceFormScreen()),
    );
    if (created != null && mounted) {
      await _search();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final role = authState.user?.role;

    if (!RolePermissions.canAccessBillingModule(role)) {
      return AuthenticatedShell(
        activeNav: 'billing',
        child: AccessDeniedView(message: AppStrings.t(ref, 'billingAccessRestrictedMessage')),
      );
    }

    final state = ref.watch(billingProvider);
    final invoices = state.searchResult?.invoices ?? <InvoiceModel>[];
    final total = state.searchResult?.total ?? 0;
    final totalPages = state.searchResult?.totalPages ?? 1;

    return AuthenticatedShell(
      activeNav: 'billing',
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
                              labelText: AppStrings.t(ref, 'searchInvoicesLabel'),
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
                        if (RolePermissions.canAccessInvoices(role)) ...[
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: _handleNewInvoice,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(AppStrings.t(ref, 'newInvoiceAction')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: AppTheme.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                            ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppStrings.t(ref, 'filterAndSort'),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.ink,
                                  ),
                            ),
                            const Spacer(),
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
                        const SizedBox(height: 8),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: 180,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'statusLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedStatusFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedStatusFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _statusOptions
                                        .map((status) => DropdownMenuItem(
                                              value: status,
                                              child: Text(_displayStatus(status)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'payerTypeLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value: _selectedPayerTypeFilter,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedPayerTypeFilter = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _payerTypeOptions
                                        .map((type) => DropdownMenuItem(
                                              value: type,
                                              child: Text(_displayPayerType(type)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  isDense: true,
                                  labelText: AppStrings.t(ref, 'sortByLabel'),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _sortField,
                                    isDense: true,
                                    isExpanded: true,
                                    onChanged: (value) {
                                      if (value == null) return;
                                      setState(() {
                                        _sortField = value;
                                        _currentPage = 1;
                                      });
                                      _search();
                                    },
                                    items: _sortOptions
                                        .map((option) => DropdownMenuItem(
                                              value: option['value'],
                                              child: Text(AppStrings.t(ref, option['labelKey']!)),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: AppTheme.border),
                                borderRadius: BorderRadius.circular(0),
                              ),
                              child: IconButton(
                                tooltip: _sortAscending
                                    ? AppStrings.t(ref, 'sortDescending')
                                    : AppStrings.t(ref, 'sortAscending'),
                                onPressed: () {
                                  setState(() {
                                    _sortAscending = !_sortAscending;
                                    _currentPage = 1;
                                  });
                                  _search();
                                },
                                icon: Icon(
                                  _sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => setState(() => _helpExpanded = !_helpExpanded),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.help_outline_rounded, size: 15, color: AppTheme.inkMuted),
                              const SizedBox(width: 8),
                              Text(
                                AppStrings.t(ref, 'helpAndQuickReference'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.inkMuted,
                                    ),
                              ),
                              const Spacer(),
                              AnimatedRotation(
                                turns: _helpExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 220),
                                child: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppTheme.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Divider(height: 1),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 10,
                                  children: [
                                    _HelpTip(
                                      icon: Icons.search_rounded,
                                      title: AppStrings.t(ref, 'liveSearchTitle'),
                                      body: AppStrings.t(ref, 'liveSearchBillingBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.remove_red_eye_outlined,
                                      title: AppStrings.t(ref, 'viewingInvoiceDetailsTitle'),
                                      body: AppStrings.t(ref, 'viewingInvoiceDetailsBody'),
                                    ),
                                    _HelpTip(
                                      icon: Icons.payments_outlined,
                                      title: AppStrings.t(ref, 'recordingPaymentsTitle'),
                                      body: AppStrings.t(ref, 'recordingPaymentsBody'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryMuted,
                                    borderRadius: BorderRadius.circular(0),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.keyboard_rounded, size: 14, color: AppTheme.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          AppStrings.t(ref, 'tipPressEnterBilling'),
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        crossFadeState: _helpExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (state.isLoading)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                else if (invoices.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 40, color: AppTheme.inkFaint),
                          const SizedBox(height: 10),
                          Text(
                            AppStrings.t(ref, 'noInvoicesFound'),
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          clipBehavior: Clip.antiAlias,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Scrollbar(
                                controller: _scrollController,
                                child: SingleChildScrollView(
                                  controller: _scrollController,
                                  scrollDirection: Axis.vertical,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: constraints.maxWidth,
                                        child: _InvoicesTable(
                                          invoices: invoices,
                                          canViewDetail: _canViewInvoiceDetail(role),
                                          canRecordPayment: _canRecordPayment(role),
                                          onView: _showInvoiceDetails,
                                          onRecordPayment: _handleRecordPayment,
                                          onDownloadPdf: _handleDownloadInvoicePdf,
                                          downloadingInvoiceIds: _downloadingInvoiceIds,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                if (invoices.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${AppStrings.t(ref, 'showingOfInvoices')} ${invoices.length} ${AppStrings.t(ref, 'ofWord')} $total ${AppStrings.t(ref, 'invoicesWord')}',
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: AppStrings.t(ref, 'previousPageTooltip'),
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: _currentPage > 1 && !state.isLoading
                                ? () {
                                    setState(() => _currentPage -= 1);
                                    _refresh();
                                  }
                                : null,
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          Text('$_currentPage / $totalPages', style: Theme.of(context).textTheme.bodySmall),
                          IconButton(
                            tooltip: AppStrings.t(ref, 'nextPageTooltip'),
                            iconSize: 18,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: _currentPage < totalPages && !state.isLoading
                                ? () {
                                    setState(() => _currentPage += 1);
                                    _refresh();
                                  }
                                : null,
                            icon: const Icon(Icons.arrow_forward_ios_rounded),
                          ),
                        ],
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

class _InvoicesTable extends ConsumerWidget {
  final List<InvoiceModel> invoices;
  final bool canViewDetail;
  final bool canRecordPayment;
  final ValueChanged<InvoiceModel> onView;
  final ValueChanged<InvoiceModel> onRecordPayment;
  final ValueChanged<InvoiceModel> onDownloadPdf;
  final Set<String> downloadingInvoiceIds;

  const _InvoicesTable({
    required this.invoices,
    required this.canViewDetail,
    required this.canRecordPayment,
    required this.onView,
    required this.onRecordPayment,
    required this.onDownloadPdf,
    this.downloadingInvoiceIds = const {},
  });

  // Invoice No, Patient, Total, Paid, Balance, Payer, Status, Date, Actions.
  static const _flexes = [2, 3, 2, 2, 2, 2, 2, 2, 2];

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
              _HeaderCell(AppStrings.t(ref, 'invoiceNoHeader'), flex: _flexes[0]),
              _HeaderCell(AppStrings.t(ref, 'patientHeader'), flex: _flexes[1]),
              _HeaderCell(AppStrings.t(ref, 'totalHeader'), flex: _flexes[2]),
              _HeaderCell(AppStrings.t(ref, 'paidHeader'), flex: _flexes[3]),
              _HeaderCell(AppStrings.t(ref, 'balanceHeader'), flex: _flexes[4]),
              _HeaderCell(AppStrings.t(ref, 'payerHeader'), flex: _flexes[5]),
              _HeaderCell(AppStrings.t(ref, 'statusHeader'), flex: _flexes[6]),
              _HeaderCell(AppStrings.t(ref, 'dateHeader'), flex: _flexes[7]),
              _HeaderCell(AppStrings.t(ref, 'actionsHeader'), flex: _flexes[8], alignEnd: true),
            ],
          ),
        ),
        ...invoices.asMap().entries.map((entry) {
          final index = entry.key;
          final invoice = entry.value;
          final hasBalance = invoice.balanceDue > 0 &&
              invoice.status != 'cancelled' &&
              invoice.status != 'waived';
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
                  child: Text(
                    invoice.invoiceNo,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[1],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        invoice.patientName?.isNotEmpty == true ? invoice.patientName! : AppStrings.t(ref, 'unknown'),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        invoice.hospitalNo ?? '—',
                        style: const TextStyle(fontSize: 11, color: AppTheme.inkMuted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: _flexes[2],
                  child: Text(
                    formatMoney(invoice.totalAmount),
                    style: const TextStyle(fontSize: 12, color: AppTheme.ink),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[3],
                  child: Text(
                    formatMoney(invoice.amountPaid),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[4],
                  child: Text(
                    formatMoney(invoice.balanceDue),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: hasBalance ? AppTheme.error : AppTheme.success,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[5],
                  child: Text(
                    payerTypeLabel(ref, invoice.payerType),
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[6],
                  child: _InvoiceStatusBadge(status: invoice.status),
                ),
                Expanded(
                  flex: _flexes[7],
                  child: Text(
                    (invoice.invoiceDate ?? invoice.createdAt).toLocal().toString().split(' ').first,
                    style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  flex: _flexes[8],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (canViewDetail)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'viewInvoiceTooltip'),
                          icon: Icons.remove_red_eye_outlined,
                          onPressed: () => onView(invoice),
                        ),
                      if (canRecordPayment && hasBalance)
                        _RowIconButton(
                          tooltip: AppStrings.t(ref, 'recordPaymentTooltip'),
                          icon: Icons.payments_outlined,
                          color: AppTheme.primary,
                          onPressed: () => onRecordPayment(invoice),
                        ),
                      _RowIconButton(
                        tooltip: AppStrings.t(ref, 'downloadInvoicePdfTooltip'),
                        icon: Icons.picture_as_pdf_outlined,
                        color: AppTheme.accent,
                        loading: downloadingInvoiceIds.contains(invoice.invoiceId),
                        onPressed: () => onDownloadPdf(invoice),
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

class _InvoiceStatusBadge extends ConsumerWidget {
  final String status;
  const _InvoiceStatusBadge({required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final normalized = status.toLowerCase();
    final color = normalized == 'paid'
        ? AppTheme.success
        : normalized == 'partially_paid'
            ? AppTheme.warning
            : normalized == 'overdue' || normalized == 'cancelled'
                ? AppTheme.error
                : normalized == 'waived'
                    ? AppTheme.secondary
                    : AppTheme.inkMuted;
    final bg = normalized == 'paid'
        ? AppTheme.successMuted
        : normalized == 'partially_paid'
            ? AppTheme.warningMuted
            : normalized == 'overdue' || normalized == 'cancelled'
                ? AppTheme.errorMuted
                : AppTheme.surface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(0)),
      child: Text(
        invoiceStatusLabel(ref, status),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
        overflow: TextOverflow.ellipsis,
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
  final bool loading;

  const _RowIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        width: 30,
        height: 30,
        child: Padding(
          padding: EdgeInsets.all(7),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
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

class _HelpTip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _HelpTip({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.inkMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.ink,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ── Invoice detail dialog ────────────────────────────────────────────
/// Shows line items + payment history for one invoice. Kept as a dialog
/// (rather than a full-screen route) since it's read-only reference
/// information reached from the list, same pattern as several of the
/// picker/detail popups elsewhere in the app.
class _InvoiceDetailDialog extends ConsumerStatefulWidget {
  final String invoiceId;
  const _InvoiceDetailDialog({required this.invoiceId});

  @override
  ConsumerState<_InvoiceDetailDialog> createState() => _InvoiceDetailDialogState();
}

class _InvoiceDetailDialogState extends ConsumerState<_InvoiceDetailDialog> {
  InvoiceModel? _invoice;
  List<PaymentModel> _payments = [];
  List<AdjustmentModel> _adjustments = [];
  bool _loading = true;
  bool _isGeneratingPdf = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final notifier = ref.read(billingProvider.notifier);
      final invoice = await notifier.getInvoiceById(widget.invoiceId);
      final payments = await notifier.getInvoicePayments(widget.invoiceId);
      // Adjustments need migrations/2026080901_billing_adjustments.sql —
      // don't let a not-yet-migrated database break the whole dialog,
      // just show an empty adjustments section.
      List<AdjustmentModel> adjustments = [];
      try {
        adjustments = await notifier.getInvoiceAdjustments(widget.invoiceId);
      } catch (_) {
        adjustments = [];
      }
      if (!mounted) return;
      setState(() {
        _invoice = invoice;
        _payments = payments;
        _adjustments = adjustments;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AppStrings.t(ref, 'unableToLoadInvoiceDetails');
        _loading = false;
      });
    }
  }

  /// Builds a professional, letterhead-style PDF of this invoice (bill-to
  /// details, itemized charges, payment/adjustment history) and hands it
  /// straight to the OS's save/share flow via `Printing.sharePdf` — same
  /// pattern as `PatientPdfGenerator` on the patient detail screen.
  Future<void> _handleDownloadPdf() async {
    final invoice = _invoice;
    if (invoice == null || _isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    try {
      final language = ref.read(languageProvider);
      final bytes = await InvoicePdfGenerator.build(invoice, _payments, _adjustments, language);
      if (!mounted) return;
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'invoice_${invoice.invoiceNo}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      AppAlert.error(context, e.toString(), title: AppStrings.t(ref, 'pdfGenerationFailed'));
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _handleAddAdjustment() async {
    final invoice = _invoice;
    if (invoice == null) return;
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => _AddAdjustmentDialog(invoice: invoice),
    );
    if (added == true) {
      setState(() => _loading = true);
      await _load();
      if (mounted) {
        AppAlert.success(context, AppStrings.t(ref, 'adjustmentRecordedSuccess'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _loading
              ? const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              : _error != null
                  ? SizedBox(
                      height: 160,
                      child: Center(
                        child: Text(_error!, style: TextStyle(color: AppTheme.error)),
                      ),
                    )
                  : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final invoice = _invoice!;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  invoice.invoiceNo,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              _InvoiceStatusBadge(status: invoice.status),
              const SizedBox(width: 8),
              Tooltip(
                message: AppStrings.t(ref, 'downloadInvoicePdfTooltip'),
                child: SizedBox(
                  height: 30,
                  width: 30,
                  child: _isGeneratingPdf
                      ? const Padding(
                          padding: EdgeInsets.all(6),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18, color: AppTheme.accent),
                          onPressed: _handleDownloadPdf,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${invoice.patientName ?? AppStrings.t(ref, 'unknown')} · ${invoice.hospitalNo ?? '—'}',
            style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
          ),
          const Divider(height: 24),
          Text(
            AppStrings.t(ref, 'invoiceItemsHeader'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (invoice.items.isEmpty)
            Text('—', style: Theme.of(context).textTheme.bodySmall)
          else
            ...invoice.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(item.description, style: const TextStyle(fontSize: 12.5)),
                      ),
                      Expanded(
                        child: Text(
                          '${item.quantity}×',
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          formatMoney(item.totalPrice),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                )),
          const Divider(height: 24),
          _SummaryRow(AppStrings.t(ref, 'subtotalLabel'), formatMoney(invoice.subtotal)),
          if (invoice.discount > 0) _SummaryRow(AppStrings.t(ref, 'discountLabel'), '- ${formatMoney(invoice.discount)}'),
          if (invoice.tax > 0) _SummaryRow(AppStrings.t(ref, 'taxLabel'), formatMoney(invoice.tax)),
          _SummaryRow(AppStrings.t(ref, 'totalHeader'), formatMoney(invoice.totalAmount), bold: true),
          _SummaryRow(AppStrings.t(ref, 'paidHeader'), formatMoney(invoice.amountPaid)),
          _SummaryRow(
            AppStrings.t(ref, 'balanceHeader'),
            formatMoney(invoice.balanceDue),
            bold: true,
            color: invoice.balanceDue > 0 ? AppTheme.error : AppTheme.success,
          ),
          const Divider(height: 24),
          Text(
            AppStrings.t(ref, 'paymentHistoryHeader'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (_payments.isEmpty)
            Text(AppStrings.t(ref, 'noPaymentsYet'), style: Theme.of(context).textTheme.bodySmall)
          else
            ..._payments.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(paymentMethodLabel(ref, p.method), style: const TextStyle(fontSize: 12.5)),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          p.paidAt.toLocal().toString().split(' ').first,
                          style: const TextStyle(fontSize: 12, color: AppTheme.inkMuted),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          formatMoney(p.amount),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                )),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.t(ref, 'adjustmentHistoryHeader'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (RolePermissions.canAccessInvoices(ref.watch(authProvider).user?.role))
                TextButton.icon(
                  onPressed: _handleAddAdjustment,
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: Text(AppStrings.t(ref, 'addAdjustmentAction')),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.primary, padding: EdgeInsets.zero),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_adjustments.isEmpty)
            Text(AppStrings.t(ref, 'noAdjustmentsYet'), style: Theme.of(context).textTheme.bodySmall)
          else
            ..._adjustments.map((a) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(adjustmentTypeLabel(ref, a.adjustmentType), style: const TextStyle(fontSize: 12.5)),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          a.reason?.isNotEmpty == true ? a.reason! : '—',
                          style: const TextStyle(fontSize: 11.5, color: AppTheme.inkMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          formatMoney(a.amount),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: a.adjustmentType == 'debit' ? AppTheme.error : AppTheme.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppStrings.t(ref, 'closeAction')),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _SummaryRow(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: color ?? AppTheme.inkMuted)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color ?? AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// ── Record payment dialog ────────────────────────────────────────────
class _RecordPaymentDialog extends ConsumerStatefulWidget {
  final InvoiceModel invoice;
  const _RecordPaymentDialog({required this.invoice});

  @override
  ConsumerState<_RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends ConsumerState<_RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  final _referenceController = TextEditingController();
  final _mobileMoneyController = TextEditingController();
  final _notesController = TextEditingController();
  String _method = 'cash';
  bool _saving = false;

  static const _methods = ['cash', 'mobile_money', 'insurance', 'bank_transfer', 'waiver', 'nhima', 'other'];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.invoice.balanceDue.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _mobileMoneyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final success = await ref.read(billingProvider.notifier).recordPayment(
          invoiceId: widget.invoice.invoiceId,
          amount: amount,
          method: _method,
          referenceNo: _referenceController.text.trim().isEmpty ? null : _referenceController.text.trim(),
          mobileMoneyNetwork: _mobileMoneyController.text.trim().isEmpty ? null : _mobileMoneyController.text.trim(),
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _saving = false);

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(billingProvider).error ?? AppStrings.t(ref, 'anErrorOccurred');
      AppAlert.error(context, error, title: AppStrings.t(ref, 'paymentRecordFailedTitle'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(ref, 'recordPaymentTitle'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${invoice.invoiceNo} · ${AppStrings.t(ref, 'balanceHeader')}: ${formatMoney(invoice.balanceDue)}',
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'paymentAmountLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  validator: (v) {
                    final value = double.tryParse((v ?? '').trim());
                    if (value == null || value <= 0) return AppStrings.t(ref, 'requiredWord');
                    if (value > invoice.balanceDue + 0.01) {
                      return AppStrings.t(ref, 'paymentAmountExceedsBalanceError');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _method,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'paymentMethodLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: _methods
                      .map((m) => DropdownMenuItem(value: m, child: Text(paymentMethodLabel(ref, m))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _method = v);
                  },
                ),
                if (_method == 'mobile_money') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mobileMoneyController,
                    decoration: InputDecoration(
                      labelText: AppStrings.t(ref, 'paymentMobileMoneyNetworkLabel'),
                      border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _referenceController,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'paymentReferenceLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'paymentNotesLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      child: Text(AppStrings.t(ref, 'cancelAction')),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: AppTheme.white, strokeWidth: 2),
                            )
                          : Text(AppStrings.t(ref, 'recordPaymentAction')),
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

/// ── Add adjustment dialog ────────────────────────────────────────────
/// Credit/debit/waiver correction to an invoice's total, distinct from a
/// payment — see migrations/2026080901_billing_adjustments.sql and
/// billing.controller.js's addAdjustment for how this affects the
/// invoice total and status.
class _AddAdjustmentDialog extends ConsumerStatefulWidget {
  final InvoiceModel invoice;
  const _AddAdjustmentDialog({required this.invoice});

  @override
  ConsumerState<_AddAdjustmentDialog> createState() => _AddAdjustmentDialogState();
}

class _AddAdjustmentDialogState extends ConsumerState<_AddAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  String _adjustmentType = 'credit';
  bool _saving = false;

  static const _types = ['credit', 'debit', 'waiver'];

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final success = await ref.read(billingProvider.notifier).addAdjustment(
          invoiceId: widget.invoice.invoiceId,
          adjustmentType: _adjustmentType,
          amount: amount,
          reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
        );

    if (!mounted) return;
    setState(() => _saving = false);

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(billingProvider).error ?? AppStrings.t(ref, 'anErrorOccurred');
      AppAlert.error(context, error, title: AppStrings.t(ref, 'adjustmentRecordFailedTitle'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.t(ref, 'addAdjustmentTitle'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${invoice.invoiceNo} · ${AppStrings.t(ref, 'totalHeader')}: ${formatMoney(invoice.totalAmount)}',
                  style: const TextStyle(fontSize: 12.5, color: AppTheme.inkMuted),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _adjustmentType,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'adjustmentTypeLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  items: _types
                      .map((t) => DropdownMenuItem(value: t, child: Text(adjustmentTypeLabel(ref, t))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _adjustmentType = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'adjustmentAmountLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  validator: (v) {
                    final value = double.tryParse((v ?? '').trim());
                    if (value == null || value <= 0) return AppStrings.t(ref, 'requiredWord');
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reasonController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'adjustmentReasonLabel'),
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return AppStrings.t(ref, 'adjustmentReasonRequiredError');
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      child: Text(AppStrings.t(ref, 'cancelAction')),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: AppTheme.white, strokeWidth: 2),
                            )
                          : Text(AppStrings.t(ref, 'addAdjustmentAction')),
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
