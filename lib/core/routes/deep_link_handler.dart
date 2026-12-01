import 'dart:async';

import 'package:app_links/app_links.dart';

import 'package:daymark_tracking/core/routes/routes.dart';

/// Parses incoming deep-link URIs into internal GoRouter locations.
String? resolveAuthDeepLinkRoute(Uri uri) {
  final String normalizedPath = uri.path.endsWith('/') && uri.path.length > 1
      ? uri.path.substring(0, uri.path.length - 1)
      : uri.path;

  final bool isResetPassword =
      normalizedPath == AppRoutes.resetPassword ||
      (uri.host == 'reset-password' && normalizedPath.isEmpty);
  if (isResetPassword) {
    return Uri(
      path: AppRoutes.resetPassword,
      queryParameters: uri.queryParameters.isEmpty ? null : uri.queryParameters,
    ).toString();
  }

  final bool isVerifyEmail =
      normalizedPath == AppRoutes.verifyEmail ||
      (uri.host == 'verify-email' && normalizedPath.isEmpty);
  if (isVerifyEmail) {
    return Uri(
      path: AppRoutes.verifyEmail,
      queryParameters: uri.queryParameters.isEmpty ? null : uri.queryParameters,
    ).toString();
  }

  return null;
}

/// Listens for cold-start and warm-start platform deep links via [AppLinks].
class DeepLinkService {
  final AppLinks _appLinks;
  final void Function(String route) onRoute;
  StreamSubscription<Uri>? _subscription;

  DeepLinkService({required this.onRoute, AppLinks? appLinks})
    : _appLinks = appLinks ?? AppLinks();

  Future<void> init() async {
    try {
      final Uri? initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleUri(initialUri);
      }
    } catch (_) {
      // Ignore malformed initial platform links safely.
    }

    try {
      _subscription = _appLinks.uriLinkStream.listen(
        _handleUri,
        onError: (_) {
          // Ignore stream errors without crashing the app.
        },
      );
    } catch (_) {
      // Ignore missing platform channel implementations safely.
    }
  }

  void _handleUri(Uri uri) {
    final String? route = resolveAuthDeepLinkRoute(uri);
    if (route != null) {
      onRoute(route);
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
