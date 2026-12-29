import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PWA manifest is installable and references existing icons', () {
    final manifest =
        jsonDecode(File('web/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    final icons = manifest['icons'] as List<dynamic>;

    expect(manifest['name'], 'CSS Swim Timer');
    expect(manifest['display'], 'standalone');
    expect(manifest['start_url'], isNotEmpty);
    expect(manifest['scope'], isNotEmpty);
    expect(icons, isNotEmpty);
    for (final icon in icons) {
      final iconPath = (icon as Map<String, dynamic>)['src'] as String;
      expect(File('web/$iconPath').existsSync(), isTrue, reason: iconPath);
    }

    final html = File('web/index.html').readAsStringSync();
    expect(html, contains('name="apple-mobile-web-app-capable"'));
    expect(html, contains('apple-touch-icon'));
    expect(html, contains('manifest.json'));
  });
}
