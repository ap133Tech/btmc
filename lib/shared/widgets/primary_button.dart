// lib/shared/widgets/primary_button.dart

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Full-width gradient call-to-action button with a built-in loading state.
///
/// Shared across auth and form screens so the primary action looks identical
/// everywhere.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
    this.backgroundColor,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool enabled;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !isLoading;
    return AnimatedOpacity(
      opacity: active || isLoading ? 1 : 0.5,
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: active ? onPressed : null,
          child: Ink(
            height: 54,
            decoration: BoxDecoration(
              color: backgroundColor,
              gradient: backgroundColor == null
                  ? AppColors.accentGradient
                  : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, color: Colors.white, size: 20),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
