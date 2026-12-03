import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

List<String> _permissions(String xml) =>
    RegExp(r'<uses-permission[^>]*android:name="([^"]+)"')
        .allMatches(xml)
        .map((m) => m.group(1)!)
        .toList();

void main() {
  test('release manifest asks for nothing but wake lock', () {
    // The release build is the main manifest; debug and profile add their own.
    final main = _read('android/app/src/main/AndroidManifest.xml');
    final asked = _permissions(main).toSet();
    expect(asked, isNot(contains('android.permission.INTERNET')));
    expect(
      asked.difference({'android.permission.WAKE_LOCK'}),
      isEmpty,
      reason: 'no permission beyond WAKE_LOCK may be added',
    );
    expect(main, isNot(contains('usesCleartextTraffic')));
    expect(main, isNot(contains('<uses-feature')));
  });

  test(
    'manifest can see the speech engine (Android 11+ package visibility)',
    () {
      final main = _read('android/app/src/main/AndroidManifest.xml');
      final queries = RegExp(r'<queries>[\s\S]*?</queries>').firstMatch(main);
      expect(queries, isNotNull);
      expect(
        queries!.group(0),
        contains('android.intent.action.TTS_SERVICE'),
        reason: 'flutter_tts cannot bind to a speech engine without it',
      );
    },
  );

  test(
    'system backup stays on and the privacy text says so (PRD decision)',
    () {
      final main = _read('android/app/src/main/AndroidManifest.xml');
      expect(main, isNot(contains('allowBackup="false"')));
      final policy = _read('docs/store/privacy.md')
          .replaceAll(RegExp(r'\s*\n>?\s*'), ' ');
      expect(policy, contains("phone's own system backup"));
      expect(policy, isNot(contains('saved only on this phone')));
    },
  );

  test('only the debug and profile manifests may use the internet', () {
    for (final f in ['debug', 'profile']) {
      final p = _permissions(_read('android/app/src/$f/AndroidManifest.xml'));
      expect(
        p.toSet().difference({'android.permission.INTERNET'}),
        isEmpty,
        reason: f,
      );
    }
    expect(
      Directory('android/app/src').listSync().map((e) => e.path),
      isNot(anyElement(contains('release'))),
    );
  });

  test(
    'iOS Info.plist has no usage descriptions and no network exceptions',
    () {
      final plist = _read('ios/Runner/Info.plist');
      expect(plist, isNot(contains('UsageDescription')));
      expect(plist, isNot(contains('NSAppTransportSecurity')));
    },
  );

  test('Apple privacy manifest: no tracking, no data collected', () {
    final f = File('ios/Runner/PrivacyInfo.xcprivacy');
    expect(f.existsSync(), isTrue);
    final x = f.readAsStringSync();
    expect(x, contains('<key>NSPrivacyTracking</key>\n\t<false/>'));
    expect(x, contains('<key>NSPrivacyTrackingDomains</key>\n\t<array/>'));
    expect(x, contains('<key>NSPrivacyCollectedDataTypes</key>\n\t<array/>'));
    final project = _read('ios/Runner.xcodeproj/project.pbxproj');
    expect(
      RegExp('PrivacyInfo.xcprivacy in Resources').hasMatch(project),
      isTrue,
      reason: 'the manifest must be in the Runner target resources',
    );
  });
}
