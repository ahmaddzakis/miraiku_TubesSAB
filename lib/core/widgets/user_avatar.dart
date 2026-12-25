import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../features/profile/account_validators.dart';
import '../models/avatar_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Visual frame shape for [UserAvatar].
enum UserAvatarShape {
  roundedSquare,
  circle,
}

/// Single shared avatar widget across the MIRAIku app.
///
/// - Uses the Edit Profile avatar frame (`size = 96`, `outerRadius = 28`,
///   `innerRadius = 20`, `borderWidth = 3`, `innerPadding = 4`) as the
///   canonical reference across all screens (Profile, Edit Profile, Settings,
///   Avatar Gallery grid/preview/dialogs, and Leaderboard).
/// - Scales [outerRadius] and [innerRadius] proportionally to the rendered
///   content side when not explicitly overridden, so the rounded clip always
///   matches the mascot artwork curvature (no white corners at any size) while
///   keeping border thickness and padding consistent.
class UserAvatar extends StatelessWidget {
  /// Reference inner content side at `size = 96`, `borderWidth = 3`, `innerPadding = 4`
  /// (`96 - 2 * (3 + 4) = 82.0`), where `innerRadius = 20.0` (`AppSpacing.radiusXl`).
  static const double _referenceContentSide = 82.0;

  final String? avatarId;
  final String? assetPathOverride;
  final String displayName;
  final bool isDark;
  final double size;
  final UserAvatarShape shape;
  final double? outerRadius;
  final double? innerRadius;
  final double borderWidth;
  final double innerPadding;
  final Color? borderColor;
  final Gradient? borderGradient;
  final bool showBorder;
  final bool dimmed;
  final Color? backgroundColor;
  final Color? initialsColor;
  final String? semanticsLabel;

  const UserAvatar({
    super.key,
    required this.avatarId,
    this.assetPathOverride,
    required this.displayName,
    required this.isDark,
    this.size = 96,
    this.shape = UserAvatarShape.roundedSquare,
    this.outerRadius,
    this.innerRadius,
    this.borderWidth = 3,
    this.innerPadding = 4,
    this.borderColor,
    this.borderGradient,
    this.showBorder = true,
    this.dimmed = false,
    this.backgroundColor,
    this.initialsColor,
    this.semanticsLabel,
  });

  /// Computes the proportional inner clip radius matching Edit Profile
  /// (`20.0` at `contentSide = 82.0`, i.e. `size = 96`).
  static double computeInnerRadius({
    required double size,
    required double borderWidth,
    required double innerPadding,
    bool showBorder = true,
  }) {
    final double effectiveBorder = showBorder ? borderWidth : 0.0;
    final double effectivePad = showBorder ? innerPadding : 0.0;
    final double contentSide =
        math.max(12.0, size - 2.0 * (effectiveBorder + effectivePad));
    return contentSide * (AppSpacing.radiusXl / _referenceContentSide);
  }

  /// Computes the concentric outer frame radius matching Edit Profile
  /// (`28.0` at `size = 96`, `borderWidth = 3`, `innerPadding = 4`).
  static double computeOuterRadius({
    required double size,
    required double borderWidth,
    required double innerPadding,
    bool showBorder = true,
  }) {
    final double inner = computeInnerRadius(
      size: size,
      borderWidth: borderWidth,
      innerPadding: innerPadding,
      showBorder: showBorder,
    );
    if (!showBorder) return inner;
    return inner + borderWidth + innerPadding + 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final Color surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final Color containerBg = backgroundColor ??
        (isDark
            ? AppColors.primaryContainerDark
            : AppColors.primaryContainerLight);
    final Color resolvedBorderColor = borderColor ?? primaryColor;
    final Color resolvedInitialsColor = initialsColor ?? primaryColor;

    final String initials = AccountValidators.extractInitials(displayName);
    final String? resolvedAsset =
        (assetPathOverride != null && assetPathOverride!.isNotEmpty)
            ? assetPathOverride
            : AvatarCatalog.resolveAssetPath(avatarId);

    final double effectiveBorder = showBorder ? borderWidth : 0.0;
    final double effectivePadding = showBorder ? innerPadding : 0.0;
    final double contentSide =
        (size - 2.0 * (effectiveBorder + effectivePadding)).clamp(12.0, size);
    final double resolvedInnerRadius = innerRadius ??
        computeInnerRadius(
          size: size,
          borderWidth: borderWidth,
          innerPadding: innerPadding,
          showBorder: showBorder,
        );
    final double resolvedOuterRadius = outerRadius ??
        computeOuterRadius(
          size: size,
          borderWidth: borderWidth,
          innerPadding: innerPadding,
          showBorder: showBorder,
        );

    final double dpr = MediaQuery.devicePixelRatioOf(context);
    final int cachePx = (contentSide * dpr).round().clamp(48, 512);

    final Widget initialsFallback = Container(
      color: containerBg,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppTextStyles.displayMedium.copyWith(
          fontSize: (contentSide * 0.38).clamp(12.0, 44.0),
          fontWeight: FontWeight.w900,
          color: resolvedInitialsColor,
          height: 1.0,
        ),
      ),
    );

    Widget content = resolvedAsset != null
        ? Container(
            color: containerBg,
            child: Image.asset(
              resolvedAsset,
              width: contentSide,
              height: contentSide,
              fit: BoxFit.cover,
              cacheWidth: cachePx,
              cacheHeight: cachePx,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => initialsFallback,
            ),
          )
        : initialsFallback;

    if (dimmed) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          content,
          Container(
            color: Colors.black.withValues(alpha: 0.12),
          ),
        ],
      );
    }

    final Widget clippedContent = shape == UserAvatarShape.circle
        ? ClipOval(child: content)
        : ClipRRect(
            borderRadius: BorderRadius.circular(resolvedInnerRadius),
            child: content,
          );

    final Widget avatarFrame;
    if (showBorder && borderGradient != null) {
      final double middleRadius = resolvedOuterRadius - effectiveBorder;
      avatarFrame = Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(effectiveBorder),
        decoration: BoxDecoration(
          shape: shape == UserAvatarShape.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: shape == UserAvatarShape.circle
              ? null
              : BorderRadius.circular(resolvedOuterRadius),
          gradient: borderGradient,
        ),
        child: Container(
          padding: EdgeInsets.all(effectivePadding),
          decoration: BoxDecoration(
            color: surfaceColor,
            shape: shape == UserAvatarShape.circle
                ? BoxShape.circle
                : BoxShape.rectangle,
            borderRadius: shape == UserAvatarShape.circle
                ? null
                : BorderRadius.circular(math.max(0.0, middleRadius)),
          ),
          child: clippedContent,
        ),
      );
    } else {
      avatarFrame = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: shape == UserAvatarShape.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: shape == UserAvatarShape.circle
              ? null
              : BorderRadius.circular(resolvedOuterRadius),
          border: showBorder
              ? Border.all(
                  color: resolvedBorderColor,
                  width: borderWidth,
                )
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.all(effectivePadding),
          child: clippedContent,
        ),
      );
    }

    if (semanticsLabel != null && semanticsLabel!.isNotEmpty) {
      return Semantics(
        image: true,
        label: semanticsLabel,
        child: avatarFrame,
      );
    }

    return avatarFrame;
  }
}
