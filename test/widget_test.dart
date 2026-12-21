import 'package:background_downloader/background_downloader.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:recon/clients/settings_client.dart';
import 'package:recon/main.dart';
import 'package:recon/models/authentication_data.dart';
import 'package:recon/widgets/login_screen.dart';

void main() {
  testWidgets('ReCon opens to the sign-in screen when signed out', (tester) async {
    PackageInfo.setMockInitialValues(appName: 'ReCon', packageName: 'ch.isota.recon', version: '1.1.4', buildNumber: '1', buildSignature: '');
    final packageInfo = await PackageInfo.fromPlatform();

    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(const MethodChannel('dexterous.com/flutter/local_notifications'), (_) async => true)
      ..setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/connectivity'), (_) async => ['none'])
      ..setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/connectivity_status'), (_) async => null);
    FileDownloader(persistentStorage: _SmokeTestDownloadStorage());

    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en')],
            startLocale: const Locale('en'),
            saveLocale: false,
            path: 'assets/translations',
            child: ReCon(settingsClient: SettingsClient(), cachedAuthentication: AuthenticationData.unauthenticated(), packageInfo: packageInfo),
          ),
        );
        await tester.pumpAndSettle();
      },
      () => MockClient((request) async {
        expect(request.url.host, 'api.github.com');
        return http.Response('[]', 200);
      }),
    );

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Username'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));
}

// Startup initializes the downloader, but the sign-in screen never uses its database.
class _SmokeTestDownloadStorage extends Fake implements PersistentStorage {
  @override
  Future<void> initialize() async {}
}
