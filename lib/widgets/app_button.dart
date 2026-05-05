import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppButton extends StatelessWidget {
  final String text;
  final dynamic Function()? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final Color? backgroundColor;
  final Color? textColor;
  final double? height;
  final Widget? icon;
  final bool isOutlined;
  final bool isSmall;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.backgroundColor,
    this.textColor,
    this.height,
    this.icon,
    this.isOutlined = false,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = isOutlined
        ? TextButton.styleFrom(
            foregroundColor: backgroundColor ?? AppTheme.primaryColor,
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 16 : 24,
              vertical: isSmall ? 8 : 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: backgroundColor?.withOpacity(0.5) ??
                    AppTheme.primaryColor.withOpacity(0.5),
                width: 1.5,
              ),
            ),
          )
        : ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? AppTheme.primaryColor,
            foregroundColor: textColor ?? Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 16 : 24,
              vertical: isSmall ? 8 : 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );

    final textStyle = TextStyle(
      fontSize: isSmall ? 14 : 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    );

    final loadingIndicator = SizedBox(
      width: isSmall ? 16 : 20,
      height: isSmall ? 16 : 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          isOutlined
              ? backgroundColor ?? AppTheme.primaryColor
              : textColor ?? Colors.white,
        ),
      ),
    );

    Widget buttonChild = isLoading
        ? loadingIndicator
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                icon!,
                SizedBox(width: isSmall ? 8 : 12),
              ],
              Text(text, style: textStyle),
            ],
          );

    final button = isOutlined
        ? TextButton(
            onPressed: isLoading ? null : onPressed,
            style: buttonStyle,
            child: buttonChild,
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: buttonStyle,
            child: buttonChild,
          );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: button,
    );
  }
}
