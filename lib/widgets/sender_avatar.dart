import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Circular avatar with network image or initials fallback (Figma chat).
class SenderAvatar extends StatelessWidget {
  const SenderAvatar({
    super.key,
    this.name,
    this.imageUrl,
    this.radius = 18,
    this.backgroundColor,
    this.textColor,
    this.showOnlineDot = false,
  });

  final String? name;
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final bool showOnlineDot;

  String get _initial {
    final n = name?.trim();
    if (n != null && n.isNotEmpty) return n[0].toUpperCase();
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _buildAvatar();

    if (!showOnlineDot) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.45,
            height: radius * 0.45,
            decoration: BoxDecoration(
              color: AppColors.onlineGreen,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    final url = imageUrl?.trim();
    final bg = backgroundColor ?? AppColors.avatarPink;
    final fg = textColor ?? AppColors.avatarPinkText;
    final size = radius * 2;

    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsAvatar(bg, fg, size),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return _initialsAvatar(bg, fg, size);
          },
        ),
      );
    }

    return _initialsAvatar(bg, fg, size);
  }

  Widget _initialsAvatar(Color bg, Color fg, double size) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        _initial,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.85,
        ),
      ),
    );
  }
}
