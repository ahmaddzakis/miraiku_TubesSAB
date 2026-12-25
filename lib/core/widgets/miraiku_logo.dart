import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Shared brand wordmark widget for "MIRAIku".
///
/// Centralizes the exact typography (`Nunito` italic, `FontWeight.w900`,
/// `letterSpacing: 2.0`) and warm terracotta-to-amber gradient used across
/// the app header ([TopStatusBar]) and authentication gate ([AuthScreen]) so
/// brand styling is never duplicated.
class MiraikuLogo extends StatelessWidget {
  /// Font size in logical pixels. Defaults to `26.0` (matching [TopStatusBar]).
  final double fontSize;

  /// Optional text alignment.
  final TextAlign? textAlign;

  const MiraikuLogo({
    super.key,
    this.fontSize = 26.0,
    this.textAlign,
  });

  static const String brandText = 'MIRAIku';

  static const LinearGradient brandGradient = LinearGradient(
    colors: [AppColors.primaryLight, AppColors.streakFlame],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: brandText,
      excludeSemantics: true,
      child: ShaderMask(
        shaderCallback: (Rect bounds) => brandGradient.createShader(bounds),
        child: Text(
          brandText,
          textAlign: textAlign,
          style: AppTextStyles.headlineLarge.copyWith(
            fontSize: fontSize,
            color: AppColors.onPrimaryLight,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}
