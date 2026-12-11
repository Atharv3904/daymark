import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';

/// Circular user avatar with glowing blue-purple ring and camera badge.
class ProfileAvatar extends StatefulWidget {
  final String? photoUrl;
  final Uint8List? previewBytes;
  final double radius;
  final VoidCallback? onCameraTap;

  const ProfileAvatar({
    super.key,
    required this.photoUrl,
    this.previewBytes,
    this.radius = 48,
    this.onCameraTap,
  });

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  bool _imageLoadFailed = false;

  @override
  void didUpdateWidget(covariant ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoUrl != widget.photoUrl ||
        oldWidget.previewBytes != widget.previewBytes) {
      _imageLoadFailed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPreview =
        widget.previewBytes != null && widget.previewBytes!.isNotEmpty;
    final bool hasPhoto =
        widget.photoUrl != null && widget.photoUrl!.isNotEmpty;
    final bool showImage = (hasPreview || hasPhoto) && !_imageLoadFailed;
    final ImageProvider<Object>? backgroundImage = showImage
        ? (hasPreview
              ? MemoryImage(widget.previewBytes!)
              : NetworkImage(widget.photoUrl!))
        : null;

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
              radius: widget.radius,
              backgroundColor: AppTheme.bgDeepNavy,
              backgroundImage: backgroundImage,
              onBackgroundImageError: backgroundImage != null
                  ? (_, _) {
                      if (mounted && !_imageLoadFailed) {
                        setState(() => _imageLoadFailed = true);
                      }
                    }
                  : null,
              child: !showImage
                  ? Icon(
                      Icons.person_rounded,
                      size: widget.radius,
                      color: AppTheme.accentIceBlue,
                    )
                  : null,
            ),
          ),
          if (widget.onCameraTap != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onCameraTap,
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
