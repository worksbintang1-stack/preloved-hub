import 'package:flutter/material.dart';
import '../utils/colors.dart';

enum ButtonVariant { primary, secondary, outline, text }
enum ButtonSize { small, medium, large }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Size configuration
    double height;
    double fontSize;
    double iconSize;
    EdgeInsets padding;

    switch (size) {
      case ButtonSize.small:
        height = 36;
        fontSize = 12;
        iconSize = 16;
        padding = EdgeInsets.symmetric(horizontal: AppSpacing.md);
        break;
      case ButtonSize.large:
        height = 56;
        fontSize = 16;
        iconSize = 24;
        padding = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
        break;
      case ButtonSize.medium:
        height = 44;
        fontSize = 14;
        iconSize = 20;
        padding = EdgeInsets.symmetric(horizontal: AppSpacing.md);
        break;
    }

    // Color configuration
    Color backgroundColor;
    Color textColor;
    Color? borderColor;

    switch (variant) {
      case ButtonVariant.primary:
        backgroundColor = AppColors.primary;
        textColor = AppColors.textOnPrimary;
        borderColor = null;
        break;
      case ButtonVariant.secondary:
        backgroundColor = AppColors.secondary;
        textColor = AppColors.textOnPrimary;
        borderColor = null;
        break;
      case ButtonVariant.outline:
        backgroundColor = Colors.transparent;
        textColor = AppColors.primary;
        borderColor = AppColors.primary;
        break;
      case ButtonVariant.text:
        backgroundColor = Colors.transparent;
        textColor = AppColors.primary;
        borderColor = null;
        break;
    }

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          )
        else if (icon != null)
          Icon(icon, size: iconSize, color: textColor),
        if ((icon != null || isLoading) && text.isNotEmpty) SizedBox(width: AppSpacing.sm),
        if (text.isNotEmpty)
          Text(
            text,
            style: AppTypography.button.copyWith(
              fontSize: fontSize,
              color: textColor,
            ),
          ),
      ],
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: variant == ButtonVariant.primary || variant == ButtonVariant.secondary ? 2 : 0,
          shadowColor: AppColors.shadow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: borderColor != null
                ? BorderSide(color: borderColor, width: 1.5)
                : BorderSide.none,
          ),
          padding: padding,
          disabledBackgroundColor: backgroundColor.withOpacity(0.5),
          disabledForegroundColor: textColor.withOpacity(0.5),
        ),
        child: content,
      ),
    );
  }
}
