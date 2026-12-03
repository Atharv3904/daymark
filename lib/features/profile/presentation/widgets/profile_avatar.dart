import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';

/// Circular user avatar with glowing blue-purple ring and camera badge.
class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;
  final double radius;
  final VoidCallback? onCameraTap;

  const ProfileAvatar({
    super.key,
    required this.photoUrl,
    this.radius = 48,
    this.onCameraTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.primaryButtonGradient,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppTheme.accentBlue.withValues(alpha: 0.35),
                  blurRadius: 20,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: radius,
              backgroundColor: AppTheme.bgDeepNavy,
              backgroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
              child: !hasPhoto
                  ? Icon(
                      Icons.person_rounded,
                      size: radius,
                      color: AppTheme.accentIceBlue,
                    )
                  : null,
            ),
          ),
          if (onCameraTap != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onCameraTap,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryButtonGradient,
                      border: Border.all(color: AppTheme.bgObsidian, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
