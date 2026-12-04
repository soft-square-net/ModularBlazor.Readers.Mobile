// Applies a tenant's identity to the iOS project: `dart run tool/apply_tenant.dart tenants/<tenant>.json`.
// Android needs no step: its Gradle file reads APP_ID and APP_NAME from the build's --dart-define-from-file.
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('usage: dart run tool/apply_tenant.dart tenants/<tenant>.json');
    exit(64);
  }
  final tenant = jsonDecode(File(args.single).readAsStringSync()) as Map<String, dynamic>;
  final id = tenant['APP_ID'];
  final name = tenant['APP_NAME'];
  if (id is! String || !RegExp(r'^[A-Za-z][A-Za-z0-9]*(\.[A-Za-z][A-Za-z0-9_]*)+$').hasMatch(id)) {
    stderr.writeln('APP_ID must be a reverse-DNS id, e.g. net.example.news');
    exit(65);
  }
  if (name is! String || name.trim().isEmpty || name.contains('\n')) {
    stderr.writeln('APP_NAME must be one line of text');
    exit(65);
  }
  File('ios/Flutter/Tenant.xcconfig').writeAsStringSync('// Written by tool/apply_tenant.dart; do not edit.\n'
      'PRODUCT_BUNDLE_IDENTIFIER = ${id.replaceAll('_', '-')}\n'
      'APP_DISPLAY_NAME = ${name.trim()}\n');
  stdout.writeln('iOS: $id "${name.trim()}"');
}
