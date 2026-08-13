import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/config/app_config.dart';

class PatientPicker extends ConsumerStatefulWidget {
  final void Function(Map<String, dynamic> patient) onSelected;
  final String? initialPatientId;
  final String? initialLabel;
  const PatientPicker({Key? key, required this.onSelected, this.initialPatientId, this.initialLabel}) : super(key: key);

  @override
  ConsumerState<PatientPicker> createState() => _PatientPickerState();
}

class _PatientPickerState extends ConsumerState<PatientPicker> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLabel != null) _controller.text = widget.initialLabel!;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(v));
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.get(Endpoints.patients, queryParameters: {'search': q, 'limit': 10});
      final raw = res.data;
      final list = (raw is Map && raw['data'] is List) ? (raw['data'] as List) : (raw is List ? raw : []);
      setState(() => _results = list.map((e) => e as Map<String, dynamic>).toList());
    } catch (_) {
      setState(() => _results = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(labelText: 'Patient', suffix: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : null),
          onChanged: _onChanged,
        ),
        if (_results.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            child: Card(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _results.length,
                itemBuilder: (_, i) {
                  final p = _results[i];
                  final label = '${p['first_name'] ?? ''} ${p['last_name'] ?? ''}'.trim();
                  final hosp = p['hospital_no']?.toString();
                  final dobRaw = p['dob'] ?? p['date_of_birth'] ?? p['birth_date'];
                  final dob = dobRaw != null ? dobRaw.toString().split('T').first : null;
                  return ListTile(
                    title: Text(label.isEmpty ? (hosp ?? p['id'].toString()) : label),
                    subtitle: Text([if (hosp != null) hosp, if (dob != null) dob].join(' • ')),
                    onTap: () {
                      _controller.text = label.isEmpty ? (hosp ?? p['id'].toString()) : label;
                      setState(() => _results = []);
                      widget.onSelected(p);
                    },
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
