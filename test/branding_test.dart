import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Identité installée sur Android, iOS et Web', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:label="Menu du jour"'));
    expect(File('ios/Runner/Info.plist').readAsStringSync(),
        contains('<string>Menu du jour</string>'));
    final manifest = jsonDecode(File('web/manifest.json').readAsStringSync())
        as Map<String, dynamic>;
    expect(manifest['name'], 'Menu du jour');
    expect(
        File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
            .existsSync(),
        isTrue);
  });
  test('Icônes réellement générées à plusieurs résolutions', () {
    const icons = <String, int>{
      'assets/branding/menu_du_jour_icon.png': 1024,
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png': 48,
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png': 192,
      'web/icons/Icon-192.png': 192,
      'web/icons/Icon-512.png': 512,
    };
    for (final entry in icons.entries) {
      final bytes = File(entry.key).readAsBytesSync();
      expect(bytes.take(8).toList(), [137, 80, 78, 71, 13, 10, 26, 10]);
      final data = ByteData.sublistView(bytes);
      expect(data.getUint32(16), entry.value, reason: entry.key);
      expect(data.getUint32(20), entry.value, reason: entry.key);
    }
  });
}
