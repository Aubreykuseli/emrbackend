import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/config/app_config.dart';

class EncounterPicker extends ConsumerStatefulWidget {
  final String? patientId;
  final void Function(Map<String, dynamic> encounter) onSelected;
  final String? initialLabel;
  const EncounterPicker({Key? key, this.patientId, required this.onSelected, this.initialLabel}) : super(key: key);

  @override
  ConsumerState<EncounterPicker> createState() => _EncounterPickerState();
}

class _EncounterPickerState extends ConsumerState<EncounterPicker> {
  final _controller = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLabel != null) _controller.text = widget.initialLabel!;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.patientId != null) _loadForPatient(widget.patientId!);
    });
  }

  Future<void> _loadForPatient(String patientId) async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      final res = await api.get('/encounters/patient/$patientId');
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
  void didUpdateWidget(covariant EncounterPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.patientId != oldWidget.patientId && widget.patientId != null) {
      _loadForPatient(widget.patientId!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(labelText: 'Encounter (optional)', suffix: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : null),
          readOnly: true,
          onTap: () async {
            // show selection dialog
            final result = await showDialog<Map<String, dynamic>>(context: context, builder: (_) {
              return SimpleDialog(
                title: const Text('Select encounter'),
                children: _results.map((e) {
                  final label = e['id']?.toString() ?? 'Encounter';
                  final sub = e['reason']?.toString() ?? '';
                  return SimpleDialogOption(
                    onPressed: () => Navigator.of(context).pop(e),
                    child: ListTile(title: Text(label), subtitle: Text(sub)),
                  );
                }).toList(),
              );
            });
            if (result != null) {
              _controller.text = result['id'].toString();
              widget.onSelected(result);
            }
          },
        ),
        if (_results.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            child: Card(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _results.length,
                itemBuilder: (_, i) {
                  final e = _results[i];
                  final label = e['id']?.toString() ?? 'Encounter';
                  final sub = e['reason']?.toString() ?? '';
                  return ListTile(
                    title: Text(label),
                    subtitle: Text(sub),
                    onTap: () {
                      _controller.text = label;
                      widget.onSelected(e);
                      setState(() => _results = []);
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
