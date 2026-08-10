import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mustteach_emr/config/theme.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final int maxLines;
  final int minLines;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool enabled;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final bool showCounter;
  final String? helperText;
  final FocusNode? focusNode;
  // Fix: add inputFormatters parameter
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;

  const CustomTextField({
    Key? key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines = 1,
    this.suffixIcon,
    this.prefixIcon,
    this.errorText,
    this.onChanged,
    this.onTap,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.showCounter = false,
    this.helperText,
    this.focusNode,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppTheme.darkGray,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          obscureText: widget.obscureText,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          minLines: widget.minLines,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          enabled: widget.enabled,
          textCapitalization: widget.textCapitalization,
          maxLength: widget.maxLength,
          focusNode: widget.focusNode ?? _focusNode,
          inputFormatters: widget.inputFormatters,
          textAlign: widget.textAlign,
          style: const TextStyle(fontSize: 13.5),
          decoration: InputDecoration(
            isDense: true,
            hintText: widget.hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppTheme.inkFaint),
            helperText: widget.helperText,
            helperStyle: const TextStyle(fontSize: 11.5),
            errorText: widget.errorText,
            errorStyle: const TextStyle(fontSize: 11.5),
            prefixIcon: widget.prefixIcon,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 38,
              minHeight: 18,
            ),
            // Tap target kept >=44dp tall even though the field itself is
            // dense, so icon buttons (e.g. password visibility toggle)
            // stay comfortably tappable.
            suffixIcon: widget.suffixIcon == null
                ? null
                : SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(child: widget.suffixIcon),
                  ),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            counterText: widget.showCounter ? null : '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(0),
              borderSide: const BorderSide(color: Color(0xFFE2E2E8), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(0),
              borderSide: const BorderSide(color: Color(0xFFE2E2E8), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(0),
              borderSide: const BorderSide(
                color: AppTheme.primaryBlue,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(0),
              borderSide: const BorderSide(color: AppTheme.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(0),
              borderSide: const BorderSide(color: AppTheme.error, width: 1.5),
            ),
            filled: true,
            fillColor: widget.enabled
                ? AppTheme.white
                : const Color(0xFFF5F5F5),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
          ),
        ),
      ],
    );
  }
}
