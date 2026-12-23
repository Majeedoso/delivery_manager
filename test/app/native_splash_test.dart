import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Android 12+ starts on the still Hanya picture (res/drawable-*/android12splash.png),
/// as `dart run flutter_native_splash:create` writes it in both launch themes.
void main() {
  for (final folder in ['values-v31', 'values-night-v31']) {
    test('the $folder launch theme shows the still Hanya picture', () {
      final styles = File(
        'android/app/src/main/res/$folder/styles.xml',
      ).readAsStringSync();

      expect(
        styles,
        contains(
          '<item name="android:windowSplashScreenAnimatedIcon">'
          '@drawable/android12splash</item>',
        ),
      );
    });
  }
}
