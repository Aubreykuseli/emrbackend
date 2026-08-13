import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';

// DepartmentLookup now lives in data/models/queue/queue_lookup_models.dart —
// it was previously redefined here, in appointments_screen.dart, and in
// appointment_picker_field.dart as three independent copies. Re-exported
// via the import above so existing call sites referencing
// `DepartmentPickerField`'s `DepartmentLookup` keep working unchanged.

/// A read-only text field that opens a search dialog of departments when
/// tapped, so users never have to manually type or paste a department UUID.
///
/// Usage:
/// ```dart
/// DepartmentPickerField(
///   label: 'Department',
///   initialDepartmentId: _deptId,
///   initialDepartmentName: _deptName,
///   onSelected: (dept) => setState(() {
///     _deptId = dept?.id;
///     _deptName = dept?.name;
///   }),
/// )
/// ```
class DepartmentPickerField extends ConsumerStatefulWidget {
  final String label;
  final String? hint;
  final bool isRequired;
  final String? initialDepartmentId;
  final String? initialDepartmentName;
  final ValueChanged<DepartmentLookup?> onSelected;

  const DepartmentPickerField({
    Key? key,
    required this.label,
    this.hint,
    this.isRequired = false,
    this.initialDepartmentId,
    this.initialDepartmentName,
    required this.onSelected,
  }) : super(key: key);

  @override
  ConsumerState<DepartmentPickerField> createState() =>
      _DepartmentPickerFieldState();
}

class _DepartmentPickerFieldState extends ConsumerState<DepartmentPickerField> {
  late TextEditingController _controller;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialDepartmentName ?? '');
    _selectedId = widget.initialDepartmentId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openSearch() async {
    final api = ref.read(apiClientProvider);
    final language = ref.read(languageProvider);
    final result = await showSearch<DepartmentLookup?>(
      context: context,
      delegate: _DepartmentSearchDelegate(api, language),
    );
    if (result != null) {
      setState(() {
        _controller.text = result.name;
        _selectedId = result.id;
      });
      widget.onSelected(result);
    }
  }

  void _clear() {
    setState(() {
      _controller.text = '';
      _selectedId = null;
    });
    widget.onSelected(null);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint ?? AppStrings.t(ref, 'tapToSearchDepartments'),
        prefixIcon: const Icon(Icons.local_hospital_rounded),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear_rounded, size: 18),
                onPressed: _clear,
              )
            : const Icon(Icons.search_rounded),
      ),
      onTap: _openSearch,
      validator: widget.isRequired
          ? (v) => (_selectedId == null || _selectedId!.isEmpty)
              ? AppStrings.t(ref, 'pleaseSelectDepartment')
              : null
          : null,
    );
  }
}

class _DepartmentSearchDelegate extends SearchDelegate<DepartmentLookup?> {
  final ApiClient _api;
  final AppLanguage _language;
  _DepartmentSearchDelegate(this._api, this._language);

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final q = query.trim();
    if (q.isEmpty) {
      return Center(child: Text(AppStrings.of(_language, 'searchDeptsByNameOrCode')));
    }
    if (q.length < 2) {
      return Center(child: Text(AppStrings.of(_language, 'pleaseEnterAtLeast2Chars')));
    }
    return FutureBuilder<List<DepartmentLookup>>(
      future: _search(q),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text(AppStrings.of(_language, 'searchFailedTemplate').replaceFirst('{error}', '${snap.error}')));
        }
        final list = snap.data ?? [];
        if (list.isEmpty) {
          return Center(child: Text(AppStrings.of(_language, 'noDepartmentsFound')));
        }
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final d = list[index];
            return ListTile(
              leading: const Icon(Icons.local_hospital_rounded),
              title: Text(d.name),
              subtitle: d.subtitle.isNotEmpty ? Text(d.subtitle) : null,
              onTap: () => close(context, d),
            );
          },
        );
      },
    );
  }

  Future<List<DepartmentLookup>> _search(String q) async {
    final resp = await _api.get(
      Endpoints.lookupDepartments,
      queryParameters: {'search': q, 'limit': 15},
    );
    final data = resp.data as Map<String, dynamic>?;
    final items = (data?['data'] as List<dynamic>?) ?? [];
    return items
        .map((e) => DepartmentLookup.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
