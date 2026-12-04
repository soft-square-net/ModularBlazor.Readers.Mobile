// Applies a tenant's identity and brand to the native projects before a build:
//
//   dart run tool/apply_tenant.dart tenants/<tenant>.json
//
// - iOS: writes ios/Flutter/Tenant.xcconfig (bundle id, display name, the site host for its `applinks:` domain).
//   Android reads APP_ID, APP_NAME and SITE_HOST from the build's --dart-define-from-file instead.
// - Both: makes the launcher icons and the splash screen from tenants/<tenant>/ (icon.png, icon_foreground.png,
//   splash.png), with SEED_COLOR behind the Android adaptive icon and SPLASH_COLOR / SPLASH_COLOR_DARK behind the splash.
//
// It rewrites generated files under android/ and ios/; commit them only for the demo tenant.
import 'dart:convert';
import 'dart:io';

final _color = RegExp(r'^#[0-9A-Fa-f]{6}$');
final _host = RegExp(r'^(?=.{1,253}$)[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$');

Never _fail(String message) {
  stderr.writeln(message);
  exit(65);
}

Future<void> main(List<String> args) async {
  if (args.length != 1 || !args.single.endsWith('.json')) {
    stderr.writeln('usage: dart run tool/apply_tenant.dart tenants/<tenant>.json');
    exit(64);
  }
  final file = File(args.single);
  final tenant = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final assets = Directory(file.path.substring(0, file.path.length - '.json'.length));

  final id = tenant['APP_ID'];
  final name = tenant['APP_NAME'];
  final host = tenant['SITE_HOST'];
  if (id is! String || !RegExp(r'^[A-Za-z][A-Za-z0-9]*(\.[A-Za-z][A-Za-z0-9_]*)+$').hasMatch(id)) {
    _fail('APP_ID must be a reverse-DNS id, e.g. net.example.news');
  }
  if (name is! String || name.trim().isEmpty || name.contains('\n')) _fail('APP_NAME must be one line of text');
  if (host is! String || !_host.hasMatch(host)) {
    _fail('SITE_HOST must be a lower-case host name, e.g. news.example.com');
  }
  String color(String key, String fallback) {
    final value = tenant[key] ?? fallback;
    if (value is! String || !_color.hasMatch(value)) _fail('$key must be a #RRGGBB color');
    return value.toUpperCase();
  }

  final seed = color('SEED_COLOR', '#0A5C36');
  final splash = color('SPLASH_COLOR', '#FFFFFF');
  final splashDark = color('SPLASH_COLOR_DARK', '#121212');

  final icon = File('${assets.path}/icon.png');
  final foreground = File('${assets.path}/icon_foreground.png');
  final logo = File('${assets.path}/splash.png');
  if (!icon.existsSync()) _fail('${icon.path} is missing: a 1024x1024 PNG without transparency');

  File('ios/Flutter/Tenant.xcconfig').writeAsStringSync(
    '// Written by tool/apply_tenant.dart; do not edit.\n'
    'APP_BUNDLE_ID = ${id.replaceAll('_', '-')}\n'
    'APP_DISPLAY_NAME = ${name.trim()}\n'
    'APP_SITE_HOST = $host\n',
  );
  stdout.writeln('iOS: $id "${name.trim()}" applinks:$host');

  // The generators read YAML; JSON is YAML, so the settings are written as JSON.
  final work = Directory('build/tenant')..createSync(recursive: true);
  final iconConfig = File('${work.path}/launcher_icons.yaml')
    ..writeAsStringSync(
      jsonEncode({
        'flutter_launcher_icons': {
          'image_path': icon.path,
          'android': true,
          'ios': true,
          'remove_alpha_ios': true,
          'min_sdk_android': 21,
          if (foreground.existsSync()) ...{
            'adaptive_icon_background': seed,
            'adaptive_icon_foreground': foreground.path,
          },
        },
      }),
    );
  final splashConfig = File('${work.path}/native_splash.yaml')
    ..writeAsStringSync(
      jsonEncode({
        'flutter_native_splash': {
          'color': splash,
          'color_dark': splashDark,
          if (logo.existsSync()) ...{'image': logo.path, 'image_dark': logo.path},
          'android_12': {
            'color': splash,
            'color_dark': splashDark,
            if (logo.existsSync()) ...{'image': logo.path, 'image_dark': logo.path},
          },
          'web': false,
        },
      }),
    );

  await _run(['run', 'flutter_launcher_icons', '-f', iconConfig.path]);
  await _run(['run', 'flutter_native_splash:create', '--path=${splashConfig.path}']);

  // flutter_launcher_icons 0.14 also sets this Xcode setting to "AppIcon"; it is a YES/NO switch.
  final project = File('ios/Runner.xcodeproj/project.pbxproj');
  project.writeAsStringSync(
    project.readAsStringSync().replaceAll(
      'ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon;',
      'ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;',
    ),
  );
}

Future<void> _run(List<String> args) async {
  final process = await Process.start(Platform.resolvedExecutable, args, mode: ProcessStartMode.inheritStdio);
  final code = await process.exitCode;
  if (code != 0) _fail('dart ${args.join(' ')} failed ($code)');
}
