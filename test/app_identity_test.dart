import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/tokens.dart';

String _hex(int v) =>
    '#${(v & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('ids and name match the PRD', () {
    final gradle = _read('android/app/build.gradle.kts');
    expect(gradle, contains('applicationId = "com.sixthhat.hopalong"'));
    expect(gradle, contains('namespace = "com.sixthhat.hopalong"'));
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android:label="Hop Along"'));
    final plist = _read('ios/Runner/Info.plist');
    expect(
      plist,
      contains('<key>CFBundleDisplayName</key>\n\t<string>Hop Along</string>'),
    );
    final project = _read('ios/Runner.xcodeproj/project.pbxproj');
    expect(
      project,
      contains('PRODUCT_BUNDLE_IDENTIFIER = com.sixthhat.hopalong;'),
    );
  });

  test('icon: Android adaptive and themed, every density has its files', () {
    const res = 'android/app/src/main/res';
    final xml = _read('$res/mipmap-anydpi-v26/ic_launcher.xml');
    expect(xml, contains('<monochrome'));
    expect(xml, contains('@mipmap/ic_launcher_foreground'));
    expect(
      _read('$res/values/ic_launcher_background.xml'),
      contains(_hex(HopTokens.light.accent.toARGB32())),
    );
    for (final d in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      for (final n in [
        'ic_launcher',
        'ic_launcher_foreground',
        'ic_launcher_monochrome',
      ]) {
        final f = File('$res/mipmap-$d/$n.png');
        expect(f.existsSync(), isTrue, reason: f.path);
        expect(f.readAsBytesSync().sublist(1, 4), [80, 78, 71]);
      }
    }
  });

  test('icon: iOS icon set is complete and has no transparency', () {
    const set = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents = _read('$set/Contents.json');
    final names = RegExp(r'"filename"\s*:\s*"([^"]+)"')
        .allMatches(contents)
        .map((m) => m.group(1)!)
        .toSet();
    expect(names, isNotEmpty);
    for (final n in names) {
      final bytes = File('$set/$n').readAsBytesSync();
      expect(bytes.sublist(1, 4), [80, 78, 71], reason: n);
      expect(bytes[25], 2, reason: '$n must be RGB without alpha');
    }
    final big = File('$set/Icon-App-1024x1024@1x.png').readAsBytesSync();
    expect(big.buffer.asByteData().getUint32(16), 1024);
  });

  test('launch screen is plain cream (dark: the dark background)', () {
    const res = 'android/app/src/main/res';
    String color(String dir) => _read('$res/$dir/colors.xml');
    expect(
      color('values'),
      contains(_hex(HopTokens.light.background.toARGB32())),
    );
    expect(
      color('values-night'),
      contains(_hex(HopTokens.dark.background.toARGB32())),
    );
    for (final f in [
      '$res/drawable/launch_background.xml',
      '$res/drawable-v21/launch_background.xml',
    ]) {
      final x = _read(f);
      expect(x, contains('@color/launch_background'), reason: f);
      expect(x, isNot(contains('@android:color/white')), reason: f);
      expect(x, isNot(contains('<bitmap')), reason: f);
    }
    final story = _read('ios/Runner/Base.lproj/LaunchScreen.storyboard');
    expect(story, isNot(contains('<imageView')));
    final c = HopTokens.light.background;
    expect(story, contains('red="${(c.r).toStringAsFixed(3)}"'));
    final dark = _read(
      'ios/Runner/Assets.xcassets/LaunchBackground.colorset/Contents.json',
    );
    final d = HopTokens.dark.background;
    expect(dark, contains('"red" : "${d.r.toStringAsFixed(3)}"'));
    expect(dark, contains('"green" : "${d.g.toStringAsFixed(3)}"'));
    expect(dark, contains('"blue" : "${d.b.toStringAsFixed(3)}"'));
  });
}
