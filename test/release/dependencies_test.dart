import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The packages the project allows (CLAUDE.md Packages and the ADRs in
/// docs/adr/). A new one needs an ADR and a line here.
const _allowed = {
  'flutter',
  'flutter_test',
  'integration_test',
  'flutter_lints',
  'flutter_riverpod',
  'go_router',
  'flutter_svg',
  'path_provider',
  'flutter_tts',
  'audioplayers',
  'wakelock_plus',
  'flutter_volume_controller',
  'material_ui',
  'cupertino_ui',
  'cupertino_icons',
  'date_logic',
};

/// Names that would mean a network, tracking or ads SDK.
const _banned = [
  'firebase',
  'analytics',
  'crashlytics',
  'sentry',
  'admob',
  'google_mobile_ads',
  'facebook',
  'appsflyer',
  'adjust',
  'mixpanel',
  'amplitude',
  'http',
  'dio',
  'web_socket',
  'supabase',
  'url_launcher',
  'webview',
  'in_app_purchase',
  'permission_handler',
  'device_info',
];

void main() {
  test('only allowed packages', () {
    final lines = File('pubspec.yaml').readAsLinesSync();
    final names = <String>{};
    var inDeps = false;
    for (final l in lines) {
      if (RegExp(r'^(dependencies|dev_dependencies):').hasMatch(l)) {
        inDeps = true;
        continue;
      }
      if (RegExp(r'^\S').hasMatch(l)) inDeps = false;
      final m = RegExp(r'^  ([a-z_0-9]+):').firstMatch(l);
      if (inDeps && m != null) names.add(m.group(1)!);
    }
    expect(names, isNotEmpty);
    expect(names.difference(_allowed), isEmpty);
    for (final n in names) {
      for (final b in _banned) {
        final hit = n.split('_').contains(b) || (b.length > 5 && n.contains(b));
        expect(hit, isFalse, reason: '$n looks like a $b package');
      }
    }
  });
}
