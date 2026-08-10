import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/data/models/billing_model.dart';
import 'package:mustteach_emr/presentation/providers/billing_provider.dart';
import 'package:mustteach_emr/core/utils/billing_helpers.dart' show payerTypeLabel, formatMoney;
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/queue_provider.dart' show fetchPatients;
import 'package:mustteach_emr/presentation/widgets/auth_widgets.dart';
import 'package:mustteach_emr/presentation/widgets/notifications/app_alert.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

/// Full-screen "New Invoice" flow, pushed via Navigator.push and wrapped
/// in AuthenticatedShell — same convention as PatientFormScreen. Pops
/// with the created InvoiceModel on success so BillingScreen can show a
/// confirmation without re-fetching immediately.
class InvoiceFormScreen extends ConsumerStatefulWidget {
  const InvoiceFormScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends ConsumerState<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  SelectOption<PatientLookup>? _selectedPatient;
  String _payerType = 'self';
  final _insuranceCompanyController = TextEditingController();
  final _insurancePolicyController = TextEditingController();
  final _nhimaNoController = TextEditingController();
  final _discountController = TextEditingController();
  final _taxController = TextEditingController();

  final List<InvoiceLineDraft> _lines = [InvoiceLineDraft()];
  bool _submitting = false;
  bool _itemsTouched = false;

  static const _payerTypes = ['self', 'insurance', 'nhima', 'sponsor'];

  @override
  void dispose() {
    _insuranceCompanyController.dispose();
    _insurancePolicyController.dispose();
    _nhimaNoController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  double get _subtotal => _lines.fold(0, (sum, l) => sum + l.totalPrice);
  double get _discount => double.tryParse(_discountController.text.trim()) ?? 0;
  double get _tax => double.tryParse(_taxController.text.trim()) ?? 0;
  double get _total => (_subtotal - _discount + _tax).clamp(0, double.infinity);

  void _addLine() {
    setState(() => _lines.add(InvoiceLineDraft()));
  }

  void _removeLine(int index) {
    setState(() {
      _lines.removeAt(index);
      if (_lines.isEmpty) _lines.add(InvoiceLineDraft());
    });
  }

  bool get _hasValidLine => _lines.any((l) => l.description.trim().isNotEmpty && l.unitPrice > 0);

  Future<void> _submit() async {
    setState(() {
      _itemsTouched = true;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (_selectedPatient == null || !_hasValidLine || !formValid) {
      return;
    }

    setState(() => _submitting = true);

    final validLines = _lines
        .where((l) => l.description.trim().isNotEmpty && l.unitPrice > 0)
        .toList();

    final invoice = await ref.read(billingProvider.notifier).createInvoice(
          patientId: _selectedPatient!.id,
          items: validLines,
          discount: _discount,
          tax: _tax,
          payerType: _payerType,
          insuranceCompany: _payerType == 'insurance' ? _insuranceCompanyController.text.trim() : null,
          insurancePolicyNo: _payerType == 'insurance' ? _insurancePolicyController.text.trim() : null,
          nhimaNo: _payerType == 'nhima' ? _nhimaNoController.text.trim() : null,
        );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (invoice != null) {
      AppAlert.success(context, AppStrings.t(ref, 'invoiceCreatedSuccess'));
      Navigator.of(context).pop(invoice);
    } else {
      final error = ref.read(billingProvider).error ?? AppStrings.t(ref, 'anErrorOccurred');
      AppAlert.error(context, error, title: AppStrings.t(ref, 'invoiceCreateFailedTitle'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.read(apiClientProvider);
    return AuthenticatedShell(
      activeNav: 'billing',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Text(
                          AppStrings.t(ref, 'newInvoiceTitle'),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppStrings.t(ref, 'selectPatientLabel'),
                      child: SearchableSelectField<PatientLookup>(
                        label: AppStrings.t(ref, 'patientColumnHeader'),
                        hint: AppStrings.t(ref, 'searchByNameOrHospitalNo'),
                        prefixIcon: Icons.person_rounded,
                        isRequired: true,
                        requiredMessage: AppStrings.t(ref, 'selectPatientRequiredError'),
                        fetchOptions: (q) => fetchPatients(api, q),
                        onSelected: (opt) => setState(() => _selectedPatient = opt),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppStrings.t(ref, 'payerTypeLabel'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String>(
                            value: _payerType,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                              isDense: true,
                            ),
                            items: _payerTypes
                                .map((t) => DropdownMenuItem(value: t, child: Text(payerTypeLabel(ref, t))))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _payerType = v);
                            },
                          ),
                          if (_payerType == 'insurance') ...[
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _insuranceCompanyController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'insuranceCompanyLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _insurancePolicyController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'insurancePolicyNoLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                isDense: true,
                              ),
                            ),
                          ],
                          if (_payerType == 'nhima') ...[
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _nhimaNoController,
                              decoration: InputDecoration(
                                labelText: AppStrings.t(ref, 'nhimaNoLabel'),
                                border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                isDense: true,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: AppStrings.t(ref, 'lineItemsHeader'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_itemsTouched && !_hasValidLine)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                AppStrings.t(ref, 'invoiceItemsRequiredError'),
                                style: const TextStyle(color: AppTheme.error, fontSize: 12),
                              ),
                            ),
                          ..._lines.asMap().entries.map((entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _InvoiceLineRow(
                                  line: entry.value,
                                  payerType: _payerType,
                                  showRemove: _lines.length > 1,
                                  onRemove: () => _removeLine(entry.key),
                                  onChanged: () => setState(() {}),
                                ),
                              )),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _addLine,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(AppStrings.t(ref, 'addItemAction')),
                              style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      title: '',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _discountController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    labelText: AppStrings.t(ref, 'discountOptionalLabel'),
                                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _taxController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  onChanged: (_) => setState(() {}),
                                  decoration: InputDecoration(
                                    labelText: AppStrings.t(ref, 'taxOptionalLabel'),
                                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          _SummaryLine(AppStrings.t(ref, 'subtotalLabel'), formatMoney(_subtotal)),
                          if (_discount > 0) _SummaryLine(AppStrings.t(ref, 'discountLabel'), '- ${formatMoney(_discount)}'),
                          if (_tax > 0) _SummaryLine(AppStrings.t(ref, 'taxLabel'), formatMoney(_tax)),
                          _SummaryLine(AppStrings.t(ref, 'totalHeader'), formatMoney(_total), bold: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                          child: Text(AppStrings.t(ref, 'cancelAction')),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: AppTheme.white,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          ),
                          child: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(color: AppTheme.white, strokeWidth: 2),
                                )
                              : Text(AppStrings.t(ref, 'createInvoiceAction')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
      color: AppTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title.isNotEmpty) ...[
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.ink),
              ),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryLine(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.inkMuted)),
          Text(
            value,
            style: TextStyle(fontSize: bold ? 15 : 13, fontWeight: bold ? FontWeight.w800 : FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// One editable invoice line: a service-catalogue search box (typing
/// filters live against GET /api/billing/services) that autofills
/// description + payer-appropriate unit price on selection, or the user
/// can just type a free-text description and price directly.
class _InvoiceLineRow extends ConsumerStatefulWidget {
  final InvoiceLineDraft line;
  final String payerType;
  final bool showRemove;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _InvoiceLineRow({
    required this.line,
    required this.payerType,
    required this.showRemove,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  ConsumerState<_InvoiceLineRow> createState() => _InvoiceLineRowState();
}

class _InvoiceLineRowState extends ConsumerState<_InvoiceLineRow> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  Timer? _debounce;
  List<ServiceCatalogueItem> _suggestions = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.line.description);
    _quantityController = TextEditingController(text: widget.line.quantity.toString());
    _priceController = TextEditingController(text: widget.line.unitPrice > 0 ? widget.line.unitPrice.toStringAsFixed(2) : '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged(String value) {
    widget.line.description = value;
    widget.line.serviceCatalogueId = null;
    widget.onChanged();

    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() => _suggestions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 280), () async {
      setState(() => _searching = true);
      try {
        final results = await ref.read(billingProvider.notifier).searchServices(search: value.trim());
        if (!mounted) return;
        setState(() => _suggestions = results);
      } catch (_) {
        if (mounted) setState(() => _suggestions = []);
      } finally {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  void _selectService(ServiceCatalogueItem service) {
    final price = service.priceForPayerType(widget.payerType);
    setState(() {
      widget.line.description = service.serviceName;
      widget.line.serviceCatalogueId = service.id;
      widget.line.unitPrice = price;
      _descriptionController.text = service.serviceName;
      _priceController.text = price.toStringAsFixed(2);
      _suggestions = [];
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: TextFormField(
                  controller: _descriptionController,
                  onChanged: _onDescriptionChanged,
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'searchServiceLabel'),
                    isDense: true,
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                    suffixIcon: _searching
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  onChanged: (v) {
                    widget.line.quantity = int.tryParse(v) ?? 1;
                    widget.onChanged();
                  },
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'quantityShort'),
                    isDense: true,
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (v) {
                    widget.line.unitPrice = double.tryParse(v) ?? 0;
                    widget.onChanged();
                  },
                  decoration: InputDecoration(
                    labelText: AppStrings.t(ref, 'unitPriceHeader'),
                    isDense: true,
                    border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                  ),
                ),
              ),
              if (widget.showRemove)
                IconButton(
                  tooltip: AppStrings.t(ref, 'removeItemTooltip'),
                  icon: const Icon(Icons.close_rounded, size: 18, color: AppTheme.inkMuted),
                  onPressed: widget.onRemove,
                ),
            ],
          ),
          if (_suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(border: Border.all(color: AppTheme.border), color: AppTheme.canvas),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _suggestions.length,
                itemBuilder: (_, i) {
                  final s = _suggestions[i];
                  return ListTile(
                    dense: true,
                    title: Text(s.serviceName, style: const TextStyle(fontSize: 13)),
                    subtitle: s.category != null ? Text(s.category!, style: const TextStyle(fontSize: 11)) : null,
                    trailing: Text(
                      formatMoney(s.priceForPayerType(widget.payerType)),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    onTap: () => _selectService(s),
                  );
                },
              ),
            ),
          if (widget.line.description.trim().length >= 2 &&
              widget.line.serviceCatalogueId == null &&
              _suggestions.isEmpty &&
              !_searching)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                AppStrings.t(ref, 'noServicesFound'),
                style: const TextStyle(fontSize: 11, color: AppTheme.inkFaint),
              ),
            ),
        ],
      ),
    );
  }
}
