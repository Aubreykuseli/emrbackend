import 'package:flutter/material.dart';
import 'package:mustteach_emr/config/theme.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;
  final ButtonType buttonType;
  final double? width;
  final double height;
  final Widget? leadingIcon;
  final Widget? trailingIcon;

  const CustomButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.buttonType = ButtonType.primary,
    this.width,
    this.height = 50,
    this.leadingIcon,
    this.trailingIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: switch (buttonType) {
        ButtonType.primary => _buildPrimaryButton(),
        ButtonType.secondary => _buildSecondaryButton(),
        ButtonType.tertiary => _buildTertiaryButton(),
        ButtonType.danger => _buildDangerButton(),
      },
    );
  }

  Widget _buildPrimaryButton() {
    return ElevatedButton(
      onPressed: isLoading || !isEnabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        disabledBackgroundColor: AppTheme.neutralGray,
        disabledForegroundColor: Color(0xFF999999),
      ),
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
                strokeWidth: 2,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  leadingIcon!,
                  const SizedBox(width: 8),
                ],
                Text(label),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  trailingIcon!,
                ],
              ],
            ),
    );
  }

  Widget _buildSecondaryButton() {
    return ElevatedButton(
      onPressed: isLoading || !isEnabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.primaryBlue,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(
            color: AppTheme.primaryBlue,
            width: 1,
          ),
        ),
        disabledBackgroundColor: Color(0xFFF5F5F5),
        disabledForegroundColor: AppTheme.neutralGray,
      ),
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                strokeWidth: 2,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  leadingIcon!,
                  const SizedBox(width: 8),
                ],
                Text(label),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  trailingIcon!,
                ],
              ],
            ),
    );
  }

  Widget _buildTertiaryButton() {
    return TextButton(
      onPressed: isLoading || !isEnabled ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.primaryBlue,
        disabledForegroundColor: AppTheme.neutralGray,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            leadingIcon!,
            const SizedBox(width: 8),
          ],
          Text(label),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            trailingIcon!,
          ],
        ],
      ),
    );
  }

  Widget _buildDangerButton() {
    return ElevatedButton(
      onPressed: isLoading || !isEnabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.error,
        foregroundColor: AppTheme.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        disabledBackgroundColor: AppTheme.neutralGray,
        disabledForegroundColor: Color(0xFF999999),
      ),
      child: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
                strokeWidth: 2,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  leadingIcon!,
                  const SizedBox(width: 8),
                ],
                Text(label),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  trailingIcon!,
                ],
              ],
            ),
    );
  }
}

enum ButtonType { primary, secondary, tertiary, danger }
