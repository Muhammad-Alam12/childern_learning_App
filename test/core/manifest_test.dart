import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the release manifest: regenerating the native splash rewrites it,
/// so check the two promises it carries are still there.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

  test('portrait only, so rotation can never reset a lesson', () {
    expect(manifest, contains('android:screenOrientation="portrait"'));
  });

  test('no INTERNET permission in the release manifest', () {
    expect(manifest, isNot(contains('android.permission.INTERNET')));
  });
}
