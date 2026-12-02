import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  final gradle = _read('android/app/build.gradle.kts');

  test('release config: ids, version and minimum OS match ARCHITECTURE', () {
    expect(gradle, contains('applicationId = "com.sixthhat.hopalong"'));
    expect(gradle, contains('minSdk = 29')); // Android 10
    expect(gradle, contains('versionCode = flutter.versionCode'));
    expect(gradle, contains('versionName = flutter.versionName'));
    expect(
      _read('pubspec.yaml'),
      contains(RegExp(r'version: \d+\.\d+\.\d+\+\d+')),
    );
    expect(
      _read('ios/Runner.xcodeproj/project.pbxproj'),
      isNot(contains(RegExp(r'IPHONEOS_DEPLOYMENT_TARGET = 1[0-6].'))),
    );
  });

  test('release signing reads key.properties, never a committed secret', () {
    expect(gradle, contains('key.properties'));
    expect(gradle, contains('signingConfigs'));
    expect(gradle, contains('create("release")'));
    expect(gradle, contains('signingConfigs.getByName("debug")'));
    expect(gradle, contains('keystoreProperties["storeFile"]'));
    expect(gradle, isNot(contains('storePassword = "')));
    expect(gradle, isNot(contains('keyPassword = "')));
    final release = gradle.substring(gradle.indexOf('buildTypes'));
    expect(release, contains('signingConfigs.getByName("release")'));
    expect(release, isNot(contains('TODO')));
    for (final f in ['.gitignore', 'android/.gitignore']) {
      expect(_read(f), contains('key.properties'), reason: f);
    }
    expect(_read('.gitignore'), contains('*.jks'));
  });

  test('no keystore or key.properties is tracked by git', () {
    final r = Process.runSync('git', ['ls-files']);
    final files = (r.stdout as String).split('\n');
    expect(
      files.where(
        (f) =>
            f.endsWith('key.properties') ||
            f.endsWith('.jks') ||
            f.endsWith('.keystore'),
      ),
      isEmpty,
    );
  });
}
