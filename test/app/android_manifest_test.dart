import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/platform.dart';

/// What the app declares to Android. Since Android 11 an app only sees the
/// apps it says it will open: without the declaration, "can anything open
/// this?" (`canLaunchUrl`) answers no, and the button behind it does nothing.
/// No test on a fake phone can see that, so the declarations are checked
/// here, against what the app's pages do.
void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  test('the app asks for the permissions it uses, and no other', () {
    final asked = [
      for (final match in RegExp(
        r'<uses-permission[^>]*android:name="android\.permission\.([A-Z_]+)"',
      ).allMatches(manifest))
        match.group(1),
    ];

    // The server. Not the position: no page reads it (the map picker that
    // did was never opened by any page). POST_NOTIFICATIONS and VIBRATE, for
    // the payments to confirm (2026-12-31), and CAMERA, for the scanner of
    // the shops (2027-01-02), are declared in the APK by the plugins themselves
    expect(asked, ['INTERNET']);
  });

  test('an alert has the logo and its own channel', () {
    for (final (name, value) in [
      ('default_notification_channel_id', 'android:value="payments"'),
      (
        'default_notification_icon',
        'android:resource="@drawable/ic_notification"',
      ),
      (
        'default_notification_color',
        'android:resource="@color/notification_color"',
      ),
    ]) {
      expect(
        RegExp(
          '<meta-data\\s+android:name="com.google.firebase.messaging.$name"'
          '\\s+$value',
        ).hasMatch(manifest),
        isTrue,
        reason: name,
      );
    }
    expect(packsDrawable('@drawable/ic_notification'), isTrue);
  });

  test('links open without asking Android first, so they need no '
      'declaration', () {
    // The email, the phone number, the legal pages and the update open with
    // launchUrl directly. A page that asked canLaunchUrl first would also
    // need a <queries> entry for its scheme, as the driver app's calls did
    final asking = [
      for (final file in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') &&
            file.readAsStringSync().contains('canLaunchUrl('))
          file.path.replaceAll('\\', '/'),
    ];

    expect(asking, isEmpty);
  });

  test('a notification drawn while the app is closed keeps its first line whole', () {
    // Firebase draws it, not the app: Android ran its lines together and cut them
    final receiver = RegExp(
      r'<receiver[^>]*FirstLineReceiver".*?</receiver>',
      dotAll: true,
    ).firstMatch(manifest)?[0];

    expect(receiver, contains('com.google.android.c2dm.intent.RECEIVE'));
    // Google's alone: any other app could wake it otherwise
    expect(
      receiver,
      contains('android:permission="com.google.android.c2dm.permission.SEND"'),
    );
    expect(
      File(
        'android/app/src/main/kotlin/com/jabaxi/manager/FirstLineReceiver.kt',
      ).existsSync(),
      isTrue,
    );
  });
}
