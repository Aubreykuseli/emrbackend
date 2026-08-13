import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/presentation/widgets/searchable_select_field.dart';

class WardBedPicker extends ConsumerStatefulWidget {
  final String? initialWardId;
  final String? initialBedId;
  // FIX: previously only handed the caller raw ward/bed IDs, even though
  // this widget has the ward/bed *names* in memory the whole time (they're
  // what's shown in the dropdowns) — callers that wanted to show a name
  // immediately after picking (e.g. the new-admission local cache write,
  // see AdmissionRepositoryImpl.createAdmission) had no way to get it
  // without a second round trip. Every call site below is updated to
  // accept (and may ignore) the two trailing name/number params.
  final void Function(String? wardId, String? bedId, String? wardName, String? bedNumber) onChanged;

  const WardBedPicker({Key? key, this.initialWardId, this.initialBedId, required this.onChanged}) : super(key: key);

  @override
  ConsumerState<WardBedPicker> createState() => _WardBedPickerState();
}

class _WardBedPickerState extends ConsumerState<WardBedPicker> {
  List<Map<String, dynamic>> _wards = [];
  List<Map<String, dynamic>> _beds = [];
  String? _wardId;
  String? _bedId;
  bool _loadingWards = false;
  bool _loadingBeds = false;
  String? _wardsError;
  String? _bedsError;

  @override
  void initState() {
    super.initState();
    _wardId = widget.initialWardId;
    _bedId = widget.initialBedId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadWards());
  }

  Future<void> _loadWards() async {
    setState(() {
      _loadingWards = true;
      _wardsError = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.get('${Endpoints.admissions}/wards');
      final raw = resp.data;
      final list = (raw is Map && raw['data'] is List) ? (raw['data'] as List) : (raw is List ? raw : []);
      setState(() {
        _wards = list.map((e) => e as Map<String, dynamic>).toList();
      });
      if (_wardId != null) await _loadBedsForWard(_wardId!);
    } catch (e) {
      // FIX: was a bare `catch (_) {}` — a 404/network error left the
      // dropdown silently empty with no indication anything went wrong.
      setState(() => _wardsError = AppStrings.t(ref, 'couldNotLoadWardsRetry'));
    } finally {
      setState(() => _loadingWards = false);
    }
  }

  Future<void> _loadBedsForWard(String wardId) async {
    setState(() {
      _beds = [];
      _loadingBeds = true;
      _bedsError = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.get('${Endpoints.admissions}/wards/$wardId/beds');
      final raw = resp.data;
      final list = (raw is Map && raw['data'] is List) ? (raw['data'] as List) : (raw is List ? raw : []);
      setState(() {
        _beds = list.map((e) => e as Map<String, dynamic>).toList();
      });
    } catch (_) {
      setState(() => _bedsError = AppStrings.t(ref, 'couldNotLoadBedsForWard'));
    } finally {
      setState(() => _loadingBeds = false);
    }
  }

  /// Only ever offers beds whose status is 'available' — this is what was
  /// missing before: the old plain dropdown listed every bed in the ward
  /// (occupied ones included), so picking one that happened to already be
  /// occupied got silently accepted client-side and only failed later, on
  /// submit, with "Selected bed is not available" from the backend. Also
  /// supports typing to filter by bed number, matching the patient search
  /// field's UX.
  Future<List<SelectOption<Map<String, dynamic>>>> _fetchAvailableBeds(String query) async {
    final q = query.trim().toLowerCase();
    final available = _beds.where((b) => (b['status']?.toString() ?? '') == 'available');
    final filtered = q.isEmpty
        ? available
        : available.where((b) => (b['bed_number']?.toString() ?? '').toLowerCase().contains(q));
    return filtered
        .map((b) => SelectOption<Map<String, dynamic>>(
              id: b['id'].toString(),
              label: b['bed_number']?.toString() ?? b['id'].toString(),
              subtitle: AppStrings.t(ref, 'availableLabel'),
              data: b,
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final availableCount = _beds.where((b) => (b['status']?.toString() ?? '') == 'available').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_wardsError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_wardsError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ),
        DropdownButtonFormField<String>(
          value: _wardId,
          decoration: InputDecoration(labelText: AppStrings.t(ref, 'fieldWard')),
          items: _wards.map((w) => DropdownMenuItem(value: w['id']?.toString(), child: Text(w['name']?.toString() ?? w['id'].toString()))).toList(),
          onChanged: (v) async {
            setState(() {
              _wardId = v;
              _bedId = null;
              _beds = [];
              _bedsError = null;
            });
            final wardName = v == null
                ? null
                : _wards.firstWhere((w) => w['id']?.toString() == v, orElse: () => const {})['name']?.toString();
            widget.onChanged(_wardId, _bedId, wardName, null);
            if (v != null) await _loadBedsForWard(v);
          },
        ),
        const SizedBox(height: 8),
        // Keyed by wardId so switching wards remounts this field and clears
        // any stale bed selection/search text from the previous ward,
        // instead of silently keeping a bed_id that belongs to a ward the
        // admin isn't looking at anymore.
        SearchableSelectField<Map<String, dynamic>>(
          key: ValueKey('bed-picker-$_wardId'),
          label: AppStrings.t(ref, 'bedOptionalLabel'),
          hint: _wardId == null
              ? AppStrings.t(ref, 'selectWardFirst')
              : _loadingBeds
                  ? AppStrings.t(ref, 'loadingBedsShort')
                  : availableCount == 0
                      ? AppStrings.t(ref, 'noAvailableBedsInWard')
                      : AppStrings.t(ref, 'searchByBedNumber'),
          prefixIcon: Icons.bed_rounded,
          fetchOptions: _wardId == null ? (_) async => [] : _fetchAvailableBeds,
          onSelected: (opt) {
            setState(() => _bedId = opt?.id);
            final wardName = _wardId == null
                ? null
                : _wards.firstWhere((w) => w['id']?.toString() == _wardId, orElse: () => const {})['name']?.toString();
            widget.onChanged(_wardId, _bedId, wardName, opt?.label);
          },
        ),
        if (_bedsError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_bedsError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
          )
        else if (_wardId != null && !_loadingBeds && availableCount == 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              AppStrings.t(ref, 'allBedsOccupiedNotice'),
              style: const TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

