import 'package:flutter/material.dart';

import 'package:daymark_tracking/core/theme/app_theme.dart';
import 'package:daymark_tracking/features/dashboard/domain/entity/dashboard_entity.dart';

class DashboardHeader extends StatelessWidget {
  final DashboardUserSummaryEntity user;
  final DateTime currentLocalDate;
  final VoidCallback onProfileTap;

  const DashboardHeader({
    super.key,
    required this.user,
    required this.currentLocalDate,
    required this.onProfileTap,
  });

  static const List<String> _weekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _greetingForHour(int hour) {
    if (hour >= 5 && hour < 12) {
      return 'Good Morning';
    }
    if (hour >= 12 && hour < 17) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  String _formatDate(DateTime date) {
    final String weekday = _weekdays[(date.weekday - 1).clamp(0, 6)];
    final String month = _months[(date.month - 1).clamp(0, 11)];
    return '$weekday, $month ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final String greeting = _greetingForHour(DateTime.now().hour);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: AppTheme.primaryButtonGradient,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'DayMark',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            Semantics(
              button: true,
              label: 'Open Profile',
              child: InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(22),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: isDark
                      ? AppTheme.glassFill
                      : theme.colorScheme.primary.withValues(alpha: 0.14),
                  backgroundImage:
                      user.profilePhotoUrl != null &&
                          user.profilePhotoUrl!.isNotEmpty
                      ? NetworkImage(user.profilePhotoUrl!)
                      : null,
                  child:
                      user.profilePhotoUrl == null ||
                          user.profilePhotoUrl!.isEmpty
                      ? Icon(
                          Icons.person_rounded,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  key: Key(
                    isDark
                        ? 'dashboard_night_illustration'
                        : 'dashboard_sunrise_illustration',
                  ),
                  painter: _HeaderSkyPainter(isDark: isDark),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$greeting,\n${user.displayName} 👋',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatDate(currentLocalDate),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderSkyPainter extends CustomPainter {
  final bool isDark;

  const _HeaderSkyPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const <Color>[Color(0xFF141D3D), Color(0xFF211B4E)]
            : const <Color>[Color(0xFFECE9FE), Color(0xFFFDF2F8)],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    if (isDark) {
      // Crescent moon & subtle stars for dark/night theme
      final Offset moonCenter = Offset(size.width * 0.82, size.height * 0.42);
      final Paint moonPaint = Paint()..color = const Color(0xFFFDE68A);
      canvas.drawCircle(moonCenter, 16, moonPaint);
      final Paint cutPaint = Paint()..color = const Color(0xFF1C1C47);
      canvas.drawCircle(moonCenter.translate(6, -3), 14, cutPaint);

      final Paint starPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.7);
      for (final Offset offset in <Offset>[
        Offset(size.width * 0.68, size.height * 0.25),
        Offset(size.width * 0.91, size.height * 0.22),
        Offset(size.width * 0.74, size.height * 0.62),
      ]) {
        canvas.drawCircle(offset, 1.8, starPaint);
      }
    } else {
      // Sunrise sun & soft lavender hills for light theme
      final Offset sunCenter = Offset(size.width * 0.82, size.height * 0.56);
      final Paint glowPaint = Paint()
        ..color = const Color(0x55FBBF24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(sunCenter, 22, glowPaint);
      final Paint sunPaint = Paint()..color = const Color(0xFFFDE047);
      canvas.drawCircle(sunCenter, 15, sunPaint);

      final Path hill = Path()
        ..moveTo(size.width * 0.45, size.height)
        ..quadraticBezierTo(
          size.width * 0.68,
          size.height * 0.68,
          size.width,
          size.height * 0.85,
        )
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(hill, Paint()..color = const Color(0x339E5CFF));
    }
  }

  @override
  bool shouldRepaint(covariant _HeaderSkyPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
