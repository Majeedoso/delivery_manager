import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:delivery_manager/core/services/connectivity_service.dart';
import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/features/auth/data/datasource/token_local_data_source.dart';
import 'package:flutter/material.dart' show ColoredBox, Colors, Widget;
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_cropper_platform_interface/image_cropper_platform_interface.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// The API the test `.env` points at. FakeBackend matches paths below it.
const testBaseUrl = 'http://test.local/api';
const testHostUrl = 'http://test.local';

/// Loads the test `.env`. Pass [env] to load exactly that instead, and call
/// `loadTestEnv()` again in tearDown to restore the default.
void loadTestEnv({String? env}) {
  dotenv.loadFromString(
    envString:
        env ??
        'BASE_URL=$testBaseUrl\n'
            'HOST_URL=$testHostUrl',
    isOptional: true,
  );
}

/// The fakes installed before the current test (see [installPlatformFakes]).
late FakePermissions permissions;
late FakeUrlLauncher urlLauncher;
late FakeClipboard clipboard;
late FakeImagePicker imagePicker;
late FakeLocalNotifications localNotifications;
late FakeImageCropper imageCropper;
late FakeScanner scanner;

/// The share sheet: one for all the tests of a file, emptied before each,
/// since `SharePlus.instance` keeps the first it finds.
final shareSheet = FakeShareSheet();

/// Where the photos picked during the current test are written; deleted after
/// it.
late Directory testTempFolder;

/// Hosts the fake DNS saw, in order.
final dnsLookups = <String>[];

/// Replaces every plugin the app touches with an in-memory fake, freshly for
/// each test. flutter_test_config.dart runs it in setUp.
Future<void> installPlatformFakes() async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  PackageInfo.setMockInitialValues(
    appName: 'Delivery',
    packageName: 'com.jabaxi.manager',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  PermissionHandlerPlatform.instance = permissions = FakePermissions();
  UrlLauncherPlatform.instance = urlLauncher = FakeUrlLauncher();
  clipboard = FakeClipboard()..install();
  FlutterLocalNotificationsPlatform.instance = localNotifications =
      FakeLocalNotifications();
  ImagePickerPlatform.instance = imagePicker = FakeImagePicker();
  ImageCropperPlatform.instance = imageCropper = FakeImageCropper();
  MobileScannerPlatform.instance = scanner = FakeScanner();
  MobileScannerController.resetPlatformSessionOwner();
  SharePlatform.instance = shareSheet
    ..shared.clear()
    ..error = null;
  final folder = testTempFolder = Directory.systemTemp.createTempSync(
    'manager_test_',
  );
  addTearDown(() {
    try {
      folder.deleteSync(recursive: true);
    } on FileSystemException {
      // A file still open (Windows): the system cleans its temp folder
    }
  });

  dnsLookups.clear();
  ConnectivityService.lookup = online;

  await NotificationService.resetForTest();
  NotificationService.fetchFcmToken = () async => null;
  NotificationService.attachToFirebase = () async {};
  TokenLocalDataSource.resetForTest();
}

/// A DNS that answers every host: the phone is online.
Future<List<InternetAddress>> online(String host) async {
  dnsLookups.add(host);
  return [InternetAddress('142.250.180.14')];
}

/// A DNS that fails every host: the phone is offline.
Future<List<InternetAddress>> offline(String host) async {
  dnsLookups.add(host);
  throw SocketException('Failed host lookup: $host');
}

/// Runtime permissions on the fake phone. Everything is granted unless a test
/// says otherwise.
class FakePermissions extends PermissionHandlerPlatform
    with MockPlatformInterfaceMixin {
  final statuses = <Permission, PermissionStatus>{};

  /// What the system dialog answers per permission; unset keeps the status.
  final dialogAnswers = <Permission, PermissionStatus>{};
  final requested = <Permission>[];
  PermissionStatus defaultStatus = PermissionStatus.granted;
  bool openedSettings = false;

  PermissionStatus statusOf(Permission permission) =>
      statuses[permission] ?? defaultStatus;

  @override
  Future<PermissionStatus> checkPermissionStatus(Permission permission) async =>
      statusOf(permission);

  @override
  Future<ServiceStatus> checkServiceStatus(Permission permission) async =>
      ServiceStatus.enabled;

  @override
  Future<bool> openAppSettings() async => openedSettings = true;

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    requested.addAll(permissions);
    return {
      for (final permission in permissions)
        permission: statuses[permission] =
            dialogAnswers[permission] ?? statusOf(permission),
    };
  }

  @override
  Future<bool> shouldShowRequestPermissionRationale(
    Permission permission,
  ) async => false;
}

/// Opens nothing; remembers every URL the app asked to open.
class FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final launched = <String>[];

  /// Whether a handler exists for the URL (false: "no app can open this").
  bool canOpen = true;

  /// Thrown by [launchUrl] when set: the phone refusing the launch.
  Object? error;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => canOpen;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    if (error != null) throw error!;
    return canOpen;
  }

  @override
  Future<bool> launch(
    String url, {
    required bool useSafariVC,
    required bool useWebView,
    required bool enableJavaScript,
    required bool enableDomStorage,
    required bool universalLinksOnly,
    required Map<String, String> headers,
    String? webOnlyWindowName,
  }) async {
    launched.add(url);
    return canOpen;
  }

  @override
  Future<bool> supportsMode(PreferredLaunchMode mode) async => true;

  @override
  Future<bool> supportsCloseForMode(PreferredLaunchMode mode) async => false;
}

/// The sounds packed in the Android app (`res/raw`), by resource name.
Set<String> packedSounds() {
  final raw = Directory('android/app/src/main/res/raw');
  if (!raw.existsSync()) return {};
  return {
    for (final file in raw.listSync().whereType<File>())
      if (!file.path.endsWith('.xml'))
        file.uri.pathSegments.last.split('.').first,
  };
}

/// The system clipboard, answering the platform channel. Set [text] to what
/// the user copied (e.g. an SMS with an OTP code).
class FakeClipboard {
  String? text;

  void install() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          switch (call.method) {
            case 'Clipboard.getData':
              return text == null ? null : {'text': text};
            case 'Clipboard.setData':
              text = (call.arguments as Map)['text'] as String?;
              return null;
            case 'Clipboard.hasStrings':
              return {'value': text?.isNotEmpty ?? false};
          }
          return null;
        });
  }
}

/// Whether the Android app packs this picture (`@drawable/name`) in every
/// density.
bool packsDrawable(String icon) =>
    ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'].every(
      (density) => File(
        'android/app/src/main/res/drawable-$density/'
        '${icon.split('/').last}.png',
      ).existsSync(),
    );

/// The notifications the app shows itself (in the foreground, FCM shows none),
/// remembered instead of shown, with the channel and the sound of each; and
/// the channels the app creates on the phone.
class FakeLocalNotifications extends AndroidFlutterLocalNotificationsPlugin {
  final shown =
      <
        ({
          int id,
          String? title,
          String? body,
          String? payload,
          String? channel,
          String? channelName,
          String? sound,
          String? tag,
          String? bigText,
          List<String> buttons,
        })
      >[];

  /// The rows the app took off the phone.
  final cancelled = <({int id, String? tag})>[];

  /// The channels created, by id.
  final channels = <String, AndroidNotificationChannel>{};

  /// What the app asked to be told of a tap on a notification it showed.
  DidReceiveNotificationResponseCallback? onTap;

  /// The notification the app showed whose tap started it.
  NotificationResponse? startedBy;

  /// An icon the app does not pack: the plugin refuses it ("invalid_icon").
  void _refuseIconNotPacked(String? icon) {
    if (icon != null && !packsDrawable(icon)) {
      throw PlatformException(
        code: 'invalid_icon',
        message: 'The resource $icon could not be found.',
      );
    }
  }

  @override
  Future<bool> initialize(
    AndroidInitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    _refuseIconNotPacked(initializationSettings.defaultIcon);
    onTap = onDidReceiveNotificationResponse;
    return true;
  }

  @override
  Future<void> show(
    int id,
    String? title,
    String? body, {
    AndroidNotificationDetails? notificationDetails,
    String? payload,
  }) async {
    // Android's ids are 32-bit; the plugin throws for any other
    if (id < -0x80000000 || id > 0x7FFFFFFF) {
      throw ArgumentError.value(id, 'id', 'must fit in 32 bits');
    }
    // Without a color, the phone paints the circle behind the logo its own way
    if (notificationDetails?.color == null) {
      throw ArgumentError('A notification needs the logo color.');
    }
    _refuseIconNotPacked(notificationDetails?.icon);
    // A sound the app does not pack: the plugin refuses the notification
    // ("invalid_sound"), and nothing is shown
    final sound = notificationDetails?.sound;
    if (sound is RawResourceAndroidNotificationSound &&
        !packedSounds().contains(sound.sound)) {
      throw PlatformException(
        code: 'invalid_sound',
        message: 'The resource $sound could not be found.',
      );
    }
    shown.add((
      id: id,
      title: title,
      body: body,
      payload: payload,
      channel: notificationDetails?.channelId,
      // Android takes a channel's name from each notification shown
      channelName: notificationDetails?.channelName,
      sound: notificationDetails?.sound?.sound,
      tag: notificationDetails?.tag,
      // Every line of the body, when drawn as big text
      bigText: switch (notificationDetails?.styleInformation) {
        BigTextStyleInformation(:final bigText) => bigText,
        _ => null,
      },
      buttons: [
        for (final action
            in notificationDetails?.actions ?? const <AndroidNotificationAction>[])
          action.id,
      ],
    ));
  }

  @override
  Future<void> cancel(int id, {String? tag}) async =>
      cancelled.add((id: id, tag: tag));

  @override
  Future<void> createNotificationChannel(
    AndroidNotificationChannel notificationChannel,
  ) async {
    channels[notificationChannel.id] = notificationChannel;
  }

  @override
  Future<void> deleteNotificationChannel(String channelId) async {
    channels.remove(channelId);
  }

  @override
  Future<List<AndroidNotificationChannel>> getNotificationChannels() async =>
      channels.values.toList();

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async => startedBy == null
      ? null
      : NotificationAppLaunchDetails(true, notificationResponse: startedBy);
}

/// The phone's share sheet: opens nothing, remembers what the app shared.
class FakeShareSheet extends SharePlatform with MockPlatformInterfaceMixin {
  final shared = <ShareParams>[];

  /// Thrown by [share] when set: the phone refusing it.
  Object? error;

  @override
  Future<ShareResult> share(ShareParams params) async {
    if (error != null) throw error!;
    shared.add(params);
    return const ShareResult('', ShareResultStatus.success);
  }
}

/// The bytes of a real (one-pixel) picture, padded to [size]: the app draws
/// the files it is given, so they must decode.
List<int> pictureBytes(int size) {
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB'
    '0C8AAAAASUVORK5CYII=',
  );
  return [...png, ...List.filled(size > png.length ? size - png.length : 0, 0)];
}

/// The phone's camera and gallery. A pick gives a photo in [testTempFolder];
/// set [givesPhoto] to false for a manager who backs out, or [error] for a
/// refusal (e.g. the camera permission).
class FakeImagePicker extends ImagePickerPlatform
    with MockPlatformInterfaceMixin {
  bool givesPhoto = true;
  Object? error;

  /// Where each pick was asked from, in order.
  final sources = <ImageSource>[];

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    sources.add(source);
    if (error != null) throw error!;
    if (!givesPhoto) return null;
    final photo = File('${testTempFolder.path}/picked_${sources.length}.jpg')
      ..writeAsBytesSync(pictureBytes(1024));
    return XFile(photo.path);
  }
}

/// image_cropper: the manager frames the picked photo and keeps it as it is
/// (the same file comes back); [cancels] plays one who leaves the cropper.
/// Remembers each photo given to it, the ratio it was held to and the largest
/// side it may have.
class FakeImageCropper extends ImageCropperPlatform
    with MockPlatformInterfaceMixin {
  bool cancels = false;
  final cropped = <String>[];
  CropAspectRatio? aspectRatio;
  (int?, int?)? maxSize;
  ImageCompressFormat? format;

  @override
  Future<CroppedFile?> cropImage({
    required String sourcePath,
    int? maxWidth,
    int? maxHeight,
    CropAspectRatio? aspectRatio,
    ImageCompressFormat compressFormat = ImageCompressFormat.jpg,
    int compressQuality = 90,
    List<PlatformUiSettings>? uiSettings,
  }) async {
    cropped.add(sourcePath);
    this.aspectRatio = aspectRatio;
    maxSize = (maxWidth, maxHeight);
    format = compressFormat;
    return cancels ? null : CroppedFile(sourcePath);
  }
}

/// The camera that reads barcodes (Scan mode): [sees] is what is put in front
/// of it.
class FakeScanner extends MobileScannerPlatform {
  final _pictures = StreamController<BarcodeCapture?>.broadcast();
  final _torch = StreamController<TorchState>.broadcast();

  bool isRunning = false;
  int starts = 0;
  bool hasTorch = true;
  bool isTorchOn = false;

  /// The part of the picture it reads, each side from 0 to 1.
  Rect? window;

  /// What opening it fails with.
  MobileScannerErrorCode? error;

  /// A picture of 720 by 1280 that shows each barcode, with its format and
  /// how far down it is.
  void sees(List<(String, BarcodeFormat, double)> codes) => _pictures.add(
    BarcodeCapture(
      size: const Size(720, 1280),
      barcodes: [
        for (final (digits, format, y) in codes)
          Barcode(
            rawValue: digits,
            format: format,
            corners: [
              Offset(260, y - 50),
              Offset(460, y - 50),
              Offset(460, y + 50),
              Offset(260, y + 50),
            ],
          ),
      ],
    ),
  );

  @override
  Stream<BarcodeCapture?> get barcodesStream =>
      _pictures.stream.where((_) => isRunning);

  @override
  Stream<TorchState> get torchStateStream => _torch.stream;

  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();

  @override
  Widget buildCameraView() => const ColoredBox(color: Colors.black);

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    starts++;
    if (error case final error?) throw MobileScannerException(errorCode: error);
    isRunning = true;
    isTorchOn = startOptions.torchEnabled;
    return MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: !hasTorch
          ? TorchState.unavailable
          : isTorchOn
          ? TorchState.on
          : TorchState.off,
      size: const Size(720, 1280),
    );
  }

  @override
  Future<void> stop() async => isRunning = isTorchOn = false;

  @override
  Future<void> dispose() => stop();

  @override
  Future<void> toggleTorch() async {
    isTorchOn = !isTorchOn;
    _torch.add(isTorchOn ? TorchState.on : TorchState.off);
  }

  @override
  Future<void> updateScanWindow(Rect? window) async => this.window = window;
}

/// Secure storage on a phone whose Android keystore is corrupted: every read,
/// write and delete throws. Counts the wipes (deleteAll) the app attempts.
class BrokenSecureStorage extends FlutterSecureStoragePlatform
    with MockPlatformInterfaceMixin {
  int wipes = 0;

  Never _fail() => throw PlatformException(
    code: 'Exception encountered',
    message: 'javax.crypto.BadPaddingException',
  );

  /// Puts this broken storage in place for the current test.
  void install() => FlutterSecureStoragePlatform.instance = this;

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async => _fail();

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => _fail();

  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async => _fail();

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async => _fail();

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async => _fail();

  @override
  Future<void> deleteAll({required Map<String, String> options}) async {
    wipes++;
  }
}
