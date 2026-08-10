import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/data/models/queue/queue_lookup_models.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/core/localization/language_provider.dart';
import 'package:mustteach_emr/core/localization/app_language.dart';

// AppointmentLookup now lives in data/models/queue/queue_lookup_models.dart —
// previously redefined here and (separately) in appointments_screen.dart as
// two independent copies that could drift apart from each other.

/// A read-only text field that opens a search dialog of bookable/checkable
/// appointments (filtered to booked/confirmed by default) so reception
/// staff never have to manually type or paste an appointment UUID.
class AppointmentPickerField extends ConsumerStatefulWidget {
  final String label;
  final String? hint;
  final bool isRequired;
  final String? initialAppointmentId;
  final String? initialDisplayText;
  final ValueChanged<AppointmentLookup?> onSelected;

  const AppointmentPickerField({
    Key? key,
    required this.label,
    this.hint,
    this.isRequired = false,
    this.initialAppointmentId,
    this.initialDisplayText,
    required this.onSelected,
  }) : super(key: key);

  @override
  ConsumerState<AppointmentPickerField> createState() =>
      _AppointmentPickerFieldState();
}

class _AppointmentPickerFieldState
    extends ConsumerState<AppointmentPickerField> {
  late TextEditingController _controller;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialDisplayText ?? '');
    _selectedId = widget.initialAppointmentId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openSearch() async {
    final api = ref.read(apiClientProvider);
    final language = ref.read(languageProvider);
    final result = await showSearch<AppointmentLookup?>(
      context: context,
      delegate: _AppointmentSearchDelegate(api, language),
    );
    if (result != null) {
      final label = [result.patientName, result.hospitalNo]
          .where((s) => s != null && s.isNotEmpty)
          .join(' · ');
      setState(() {
        _controller.text = label.isNotEmpty ? label : result.id;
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
        hintText: widget.hint ?? AppStrings.t(ref, 'tapToSearchByNameOrHospitalNo'),
        prefixIcon: const Icon(Icons.event_available_rounded),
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
              ? AppStrings.t(ref, 'pleaseSelectAppointment')
              : null
          : null,
    );
  }
}

class _AppointmentSearchDelegate extends SearchDelegate<AppointmentLookup?> {
  final ApiClient _api;
  final AppLanguage _language;
  _AppointmentSearchDelegate(this._api, this._language);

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
      return Center(
        child: Text(AppStrings.of(_language, 'searchByNameOrHospitalNo')),
      );
    }
    if (q.length < 2) {
      return Center(child: Text(AppStrings.of(_language, 'pleaseEnterAtLeast2Chars')));
    }
    return FutureBuilder<List<AppointmentLookup>>(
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
          return Center(
            child: Text(AppStrings.of(_language, 'noCheckableAppointmentsFound')),
          );
        }
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final a = list[index];
            return ListTile(
              leading: const Icon(Icons.event_available_rounded),
              title: Text(a.patientName?.isNotEmpty == true
                  ? a.patientName!
                  : AppStrings.of(_language, 'appointmentIdTemplate').replaceFirst('{id}', a.id)),
              subtitle: Text([
                if (a.hospitalNo != null && a.hospitalNo!.isNotEmpty) a.hospitalNo!,
                if (a.displayDate.isNotEmpty) a.displayDate,
                if (a.status != null) a.status!,
              ].join(' · ')),
              onTap: () => close(context, a),
            );
          },
        );
      },
    );
  }

  Future<List<AppointmentLookup>> _search(String q) async {
    // Only appointments that can actually be checked in.
    final resp = await _api.get(
      Endpoints.appointments,
      queryParameters: {
        'search': q,
        'limit': 15,
        'status': 'booked,confirmed',
      },
    );
    final data = resp.data as Map<String, dynamic>?;
    final items = (data?['data'] as List<dynamic>?) ?? [];
    return items
        .map((e) => AppointmentLookup.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
