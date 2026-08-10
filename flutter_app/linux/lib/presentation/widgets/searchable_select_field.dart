import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mustteach_emr/config/theme.dart';
import 'package:mustteach_emr/core/localization/app_strings.dart';

/// Generic inline searchable select (combobox) widget.
///
/// Replaces every `showSearch()`/`SearchDelegate` usage in the app.
/// Opens a positioned overlay dropdown in place — no navigation, no
/// jarring screen transition. Shows all pre-loaded options immediately
/// on open; filters client-side as the user types. Server-side search
/// is debounced and only fires when the dataset is too large to load
/// up-front (controlled by [fetchOptions]).
///
/// Usage:
/// ```dart
/// SearchableSelectField<DepartmentLookup>(
///   label: 'Department',
///   hint: 'Search departments',
///   prefixIcon: Icons.local_hospital_rounded,
///   isRequired: true,
///   initialId: _deptId,
///   initialLabel: _deptName,
///   fetchOptions: (query) async {
///     final resp = await api.get(Endpoints.lookupDepartments,
///         queryParameters: {'search': query, 'limit': 30});
///     return (resp.data['data'] as List)
///         .map((e) => SelectOption(id: e['id'], label: e['name']))
///         .toList();
///   },
///   onSelected: (opt) => setState(() {
///     _deptId = opt?.id;
///     _deptName = opt?.label;
///   }),
/// )
/// ```
class SelectOption<T> {
  final String id;
  final String label;
  final String? subtitle;
  final T? data;

  const SelectOption({
    required this.id,
    required this.label,
    this.subtitle,
    this.data,
  });
}

typedef OptionFetcher<T> = Future<List<SelectOption<T>>> Function(String query);

class SearchableSelectField<T> extends ConsumerStatefulWidget {
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final bool isRequired;
  final String? requiredMessage;

  /// Pre-load these options immediately on open (before any typing).
  final List<SelectOption<T>>? initialOptions;

  /// Called on open (empty query) and on debounced keystroke.
  final OptionFetcher<T> fetchOptions;

  final String? initialId;
  final String? initialLabel;
  final ValueChanged<SelectOption<T>?> onSelected;

  /// If true, show a clear (×) button when a value is selected.
  final bool clearable;

  const SearchableSelectField({
    Key? key,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.isRequired = false,
    this.requiredMessage,
    this.initialOptions,
    required this.fetchOptions,
    this.initialId,
    this.initialLabel,
    required this.onSelected,
    this.clearable = true,
  }) : super(key: key);

  @override
  ConsumerState<SearchableSelectField<T>> createState() =>
      _SearchableSelectFieldState<T>();
}

class _SearchableSelectFieldState<T>
    extends ConsumerState<SearchableSelectField<T>> {
  final _fieldKey = GlobalKey();
  final _textController = TextEditingController();
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  String? _selectedId;

  List<SelectOption<T>> _allOptions = [];
  List<SelectOption<T>> _filtered = [];
  bool _loading = false;
  String? _loadError;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialId;
    _textController.text = widget.initialLabel ?? '';
    if (widget.initialOptions != null) {
      _allOptions = List.from(widget.initialOptions!);
      _filtered = _allOptions;
    }
  }

  @override
  void dispose() {
    _closeOverlay();
    _debounce?.cancel();
    _textController.dispose();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Overlay lifecycle ─────────────────────────────────────────────────────

  void _openOverlay() {
    if (_isOpen) return;
    _isOpen = true;

    // Fetch initial options if we don't have any yet
    if (_allOptions.isEmpty) {
      _fetchOptions('');
    } else {
      _filtered = _allOptions;
    }

    final renderBox =
        _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => _DropdownOverlay<T>(
        anchorOffset: offset,
        anchorSize: size,
        searchController: _searchController,
        filtered: _filtered,
        loading: _loading,
        loadError: _loadError,
        typeToFilterHint: AppStrings.t(ref, 'typeToFilterHint'),
        noResultsText: AppStrings.t(ref, 'noResultsFound'),
        failedToLoadPrefix: AppStrings.t(ref, 'failedToLoadPrefix'),
        onSearchChanged: _onSearchChanged,
        onSelect: _select,
        onDismiss: _closeOverlay,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    _searchController.clear();
  }

  void _closeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isOpen = false;
    _searchController.clear();
  }

  void _refreshOverlay() {
    if (!_isOpen || _overlayEntry == null) return;
    _overlayEntry!.markNeedsBuild();
  }

  // ── Fetch / filter ────────────────────────────────────────────────────────

  Future<void> _fetchOptions(String query) async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    _refreshOverlay();

    try {
      final results = await widget.fetchOptions(query);
      _allOptions = results;
      _applyFilter(_searchController.text);
    } catch (e) {
      _loadError = e.toString();
      _filtered = [];
    } finally {
      _loading = false;
      _refreshOverlay();
    }
  }

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      _filtered = _allOptions;
    } else {
      _filtered = _allOptions
          .where((o) =>
              o.label.toLowerCase().contains(q) ||
              (o.subtitle?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    _refreshOverlay();
  }

  void _onSearchChanged(String value) {
    // Immediate client-side filter
    _applyFilter(value);

    // Debounced server search (for large datasets)
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (value.trim().isNotEmpty) {
        _fetchOptions(value.trim());
      } else if (_allOptions.isEmpty) {
        _fetchOptions('');
      }
    });
  }

  void _select(SelectOption<T>? opt) {
    setState(() {
      _selectedId = opt?.id;
      _textController.text = opt?.label ?? '';
    });
    widget.onSelected(opt);
    _closeOverlay();
  }

  void _clear() {
    _select(null);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final hasValue = _selectedId != null && _selectedId!.isNotEmpty;

    return GestureDetector(
      onTap: _openOverlay,
      child: TextFormField(
        key: _fieldKey,
        controller: _textController,
        focusNode: _focusNode,
        readOnly: true,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint ?? AppStrings.t(ref, 'tapToSelect'),
          prefixIcon: widget.prefixIcon != null
              ? Icon(widget.prefixIcon, size: 18)
              : null,
          suffixIcon: hasValue && widget.clearable
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 17),
                  padding: EdgeInsets.zero,
                  onPressed: _clear,
                )
              : Icon(
                  _isOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppTheme.inkFaint,
                ),
        ),
        onTap: _openOverlay,
        validator: widget.isRequired
            ? (v) => (_selectedId == null || _selectedId!.isEmpty)
                ? (widget.requiredMessage ??
                    '${AppStrings.t(ref, 'pleaseSelectGeneric')} ${widget.label.toLowerCase()}')
                : null
            : null,
      ),
    );
  }
}

// ── Overlay widget ────────────────────────────────────────────────────────────

class _DropdownOverlay<T> extends StatefulWidget {
  final Offset anchorOffset;
  final Size anchorSize;
  final TextEditingController searchController;
  final List<SelectOption<T>> filtered;
  final bool loading;
  final String? loadError;
  final String typeToFilterHint;
  final String noResultsText;
  final String failedToLoadPrefix;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<SelectOption<T>?> onSelect;
  final VoidCallback onDismiss;

  const _DropdownOverlay({
    Key? key,
    required this.anchorOffset,
    required this.anchorSize,
    required this.searchController,
    required this.filtered,
    required this.loading,
    this.loadError,
    required this.typeToFilterHint,
    required this.noResultsText,
    required this.failedToLoadPrefix,
    required this.onSearchChanged,
    required this.onSelect,
    required this.onDismiss,
  }) : super(key: key);

  @override
  State<_DropdownOverlay<T>> createState() => _DropdownOverlayState<T>();
}

class _DropdownOverlayState<T> extends State<_DropdownOverlay<T>> {
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus search when overlay opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final top = widget.anchorOffset.dy + widget.anchorSize.height + 2;
    final left = widget.anchorOffset.dx;
    final width = widget.anchorSize.width;

    // If dropdown would overflow bottom, open upward
    const dropdownH = 300.0;
    final openUpward = top + dropdownH > screenSize.height - 16;
    final positionTop = openUpward
        ? widget.anchorOffset.dy - dropdownH - 2
        : top;

    return Stack(
      children: [
        // Dismiss backdrop
        Positioned.fill(
          child: GestureDetector(
            onTap: widget.onDismiss,
            behavior: HitTestBehavior.translucent,
            child: const SizedBox.expand(),
          ),
        ),
        // Dropdown panel
        Positioned(
          top: positionTop,
          left: left,
          width: width,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(0),
            color: AppTheme.surface,
            child: Container(
              constraints: const BoxConstraints(maxHeight: dropdownH),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search field
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                          bottom: BorderSide(color: AppTheme.border)),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    child: TextField(
                      controller: widget.searchController,
                      focusNode: _searchFocus,
                      onChanged: widget.onSearchChanged,
                      decoration: InputDecoration(
                        hintText: widget.typeToFilterHint,
                        prefixIcon:
                            const Icon(Icons.search_rounded, size: 16),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  // Results
                  Flexible(
                    child: _buildResults(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    if (widget.loading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
            child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    if (widget.loadError != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          '${widget.failedToLoadPrefix}: ${widget.loadError}',
          style:
              const TextStyle(color: AppTheme.error, fontSize: 12),
        ),
      );
    }
    if (widget.filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          widget.noResultsText,
          style: const TextStyle(color: AppTheme.inkFaint, fontSize: 13),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: widget.filtered.length,
      itemBuilder: (context, i) {
        final opt = widget.filtered[i];
        return InkWell(
          onTap: () => widget.onSelect(opt),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  opt.label,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (opt.subtitle != null && opt.subtitle!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      opt.subtitle!,
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.inkFaint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
