import 'package:flutter/material.dart';
import '../../../core/game_manager.dart';
import '../../../core/widgets/user_avatar.dart';

/// Compatibility wrapper around [UserAvatar] for profile surfaces.
/// Prefer using [UserAvatar] directly in new code.
class ProfileAvatar extends StatelessWidget {
  final String? avatarId;
  final String displayName;
  final double size;
  final double? outerRadius;
  final double? innerRadius;
  final double borderWidth;
  final double innerPadding;
  final bool isDark;

  const ProfileAvatar({
    super.key,
    this.avatarId,
    required this.displayName,
    required this.isDark,
    this.size = 96,
    this.outerRadius,
    this.innerRadius,
    this.borderWidth = 3,
    this.innerPadding = 4,
  });

  @override
  Widget build(BuildContext context) {
    return UserAvatar(
      avatarId: avatarId ?? globalAvatarId.value,
      displayName: displayName,
      isDark: isDark,
      size: size,
      outerRadius: outerRadius,
      innerRadius: innerRadius,
      borderWidth: borderWidth,
      innerPadding: innerPadding,
    );
  }
}
