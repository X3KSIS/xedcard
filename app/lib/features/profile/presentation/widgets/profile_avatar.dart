import 'package:flutter/material.dart';

/// Circular avatar showing the user's initials (photos come later), with an
/// optional camera button for changing the photo.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    this.radius = 48,
    this.onEdit,
    this.editTooltip,
  });

  final String initials;
  final double radius;

  /// When set, a camera button is shown on the avatar.
  final VoidCallback? onEdit;
  final String? editTooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final avatar = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: scheme.surface, shape: BoxShape.circle),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        child: initials.isEmpty
            ? Icon(Icons.person_outline, size: radius)
            : Text(
                initials,
                style: TextStyle(
                  fontSize: radius * 0.7,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );

    if (onEdit == null) return avatar;

    return Stack(
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: IconButton.filled(
            onPressed: onEdit,
            tooltip: editTooltip,
            iconSize: 18,
            icon: const Icon(Icons.photo_camera_outlined),
          ),
        ),
      ],
    );
  }
}
