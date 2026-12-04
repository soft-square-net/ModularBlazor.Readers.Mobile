import 'package:flutter/material.dart';

/// What one white-label build is: its API, the site it shows and its fallback look. Set at build time with
/// `--dart-define-from-file=tenants/<tenant>.json`; the site's own branding (`/v1/site`) overrides the look at run time.
class AppConfig {
  const AppConfig({
    required this.appName,
    required this.apiBaseUrl,
    required this.siteHost,
    required this.defaultLocale,
    required this.seedColor,
  });

  /// Shown before the site's name is known.
  final String appName;

  /// The Readers service, e.g. `https://api.readers.example.com`. The app never calls the newsroom.
  final Uri apiBaseUrl;

  /// The site's host, sent as `X-Readers-Site` so a shared API host knows the tenant.
  final String siteHost;

  final Locale defaultLocale;
  final Color seedColor;

  factory AppConfig.fromEnvironment() => AppConfig(
        appName: const String.fromEnvironment('APP_NAME', defaultValue: 'Readers'),
        apiBaseUrl: Uri.parse(const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:5610')),
        siteHost: const String.fromEnvironment('SITE_HOST', defaultValue: 'demo.localhost'),
        defaultLocale: Locale(const String.fromEnvironment('DEFAULT_LOCALE', defaultValue: 'ar')),
        seedColor: parseColor(const String.fromEnvironment('SEED_COLOR', defaultValue: '#0A5C36')) ??
            const Color(0xFF0A5C36),
      );
}

/// `#RRGGBB` to a color; null for anything else.
Color? parseColor(String? text) {
  if (text == null) return null;
  final match = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch(text.trim());
  if (match == null) return null;
  return Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}
