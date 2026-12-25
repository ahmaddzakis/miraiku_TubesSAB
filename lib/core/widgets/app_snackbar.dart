import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Placement position for [AppSnackbar].
enum AppSnackbarPosition {
  top,
  bottom,
}

/// A modern floating notification utility for MIRAIku.
/// Supports top or bottom placement and respects reduce-motion.
class AppSnackbar {
  static OverlayEntry? _currentEntry;

  /// Shows a success notification with the theme's primary color.
  static void showSuccess(
    BuildContext context,
    String message, {
    AppSnackbarPosition position = AppSnackbarPosition.top,
  }) {
    _show(
      context,
      message,
      AppColors.primaryLight,
      Icons.check_circle_rounded,
      position: position,
    );
  }

  /// Shows an error notification with the semantic error color.
  static void showError(
    BuildContext context,
    String message, {
    AppSnackbarPosition position = AppSnackbarPosition.top,
  }) {
    _show(
      context,
      message,
      AppColors.errorLight,
      Icons.error_outline_rounded,
      position: position,
    );
  }

  /// Shows a friendly, neutral-warm warning notification (non-punitive tone).
  /// Defaults to [AppSnackbarPosition.bottom] so it never obscures top AppBars
  /// or XP balance pills.
  static void showWarning(
    BuildContext context,
    String message, {
    AppSnackbarPosition position = AppSnackbarPosition.bottom,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    _show(
      context,
      message,
      isDark ? AppColors.surfaceVariantDark : AppColors.textPrimaryLight,
      Icons.bolt_rounded,
      iconColor: isDark ? AppColors.accentDark : AppColors.accentLight,
      borderColor: isDark ? AppColors.accentDark : AppColors.accentLight,
      position: position,
    );
  }

  static void _show(
    BuildContext context,
    String message,
    Color color,
    IconData icon, {
    Color? iconColor,
    Color? borderColor,
    AppSnackbarPosition position = AppSnackbarPosition.top,
  }) {
    _currentEntry?.remove();
    _currentEntry = null;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    _currentEntry = OverlayEntry(
      builder: (context) => _FloatingSnackbarWidget(
        message: message,
        color: color,
        icon: icon,
        iconColor: iconColor ?? Colors.white,
        borderColor: borderColor,
        position: position,
        onDismiss: () {
          _currentEntry?.remove();
          _currentEntry = null;
        },
      ),
    );

    overlay.insert(_currentEntry!);
  }
}

class _FloatingSnackbarWidget extends StatefulWidget {
  final String message;
  final Color color;
  final IconData icon;
  final Color iconColor;
  final Color? borderColor;
  final AppSnackbarPosition position;
  final VoidCallback onDismiss;

  const _FloatingSnackbarWidget({
    required this.message,
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.position,
    required this.onDismiss,
    this.borderColor,
  });

  @override
  State<_FloatingSnackbarWidget> createState() =>
      _FloatingSnackbarWidgetState();
}

class _FloatingSnackbarWidgetState extends State<_FloatingSnackbarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  bool _isRemoving = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppSpacing.animNormal,
      vsync: this,
    );

    final Offset beginOffset = widget.position == AppSnackbarPosition.bottom
        ? const Offset(0, 1.5)
        : const Offset(0, -1.5);

    _offsetAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && !_isRemoving) {
        _dismiss();
      }
    });
  }

  void _dismiss() {
    if (_isRemoving) return;
    setState(() => _isRemoving = true);
    _controller.reverse().then((_) {
      widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isBottom = widget.position == AppSnackbarPosition.bottom;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    final Widget card = Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _dismiss,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: widget.borderColor != null
                ? Border.all(
                    color: widget.borderColor!.withValues(alpha: 0.55),
                    width: 1.5,
                  )
                : null,
            boxShadow: AppShadows.dialog(isDark),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.iconColor, size: 22),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Text(
                  widget.message,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return SafeArea(
      child: Align(
        alignment: isBottom ? Alignment.bottomCenter : Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            isBottom ? 0 : AppSpacing.sm,
            AppSpacing.lg,
            isBottom ? AppSpacing.xl : 0,
          ),
          child: disableAnimations
              ? card
              : SlideTransition(
                  position: _offsetAnimation,
                  child: card,
                ),
        ),
      ),
    );
  }
}
