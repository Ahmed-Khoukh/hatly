import 'package:flutter_test/flutter_test.dart';
import 'package:hatly/core/services/app_update_service.dart';

void main() {
  group('AppUpdateService Unit Tests', () {
    test('normalizeVersion strips v prefix, build metadata, and suffixes', () {
      expect(AppUpdateService.normalizeVersion('v1.2.1'), '1.2.1');
      expect(AppUpdateService.normalizeVersion('V2.0.0'), '2.0.0');
      expect(AppUpdateService.normalizeVersion('1.2.1-debug'), '1.2.1');
      expect(AppUpdateService.normalizeVersion('1.2.1+4'), '1.2.1');
      expect(AppUpdateService.normalizeVersion(' 1.3.0-beta+9 '), '1.3.0');
    });

    test('isNewerVersion compares semantic versions numerically', () {
      expect(AppUpdateService.isNewerVersion('1.2.1', '1.2.2'), isTrue);
      expect(AppUpdateService.isNewerVersion('1.2.1', '1.3.0'), isTrue);
      expect(AppUpdateService.isNewerVersion('1.2.1', '2.0.0'), isTrue);
      expect(AppUpdateService.isNewerVersion('1.9.0', '1.10.0'), isTrue);
      expect(AppUpdateService.isNewerVersion('1.2.1-debug', 'v1.2.2'), isTrue);

      expect(AppUpdateService.isNewerVersion('1.2.1', '1.2.1'), isFalse);
      expect(AppUpdateService.isNewerVersion('1.2.1-debug', 'v1.2.1'), isFalse);
      expect(AppUpdateService.isNewerVersion('1.2.2', '1.2.1'), isFalse);
      expect(AppUpdateService.isNewerVersion('2.0.0', '1.99.99'), isFalse);
    });

    test('selectApkAsset prefers matching ABI and rejects untrusted URLs', () {
      const prefix = AppUpdateService.allowedDownloadPrefix;
      final assets = [
        {
          'name': 'app-armeabi-v7a-release.apk',
          'browser_download_url': '${prefix}v1.2.2/app-armeabi-v7a-release.apk',
        },
        {
          'name': 'app-arm64-v8a-release.apk',
          'browser_download_url': '${prefix}v1.2.2/app-arm64-v8a-release.apk',
        },
        {
          'name': 'app-x86_64-release.apk',
          'browser_download_url': '${prefix}v1.2.2/app-x86_64-release.apk',
        },
        {
          'name': 'evil-arm64-v8a.apk',
          'browser_download_url': 'https://evil.example.com/evil-arm64-v8a.apk',
        },
      ];

      expect(
        AppUpdateService.selectApkAsset(assets, ['arm64-v8a', 'armeabi-v7a'])?['name'],
        'app-arm64-v8a-release.apk',
      );
      expect(
        AppUpdateService.selectApkAsset(assets, ['armeabi-v7a'])?['name'],
        'app-armeabi-v7a-release.apk',
      );
      expect(
        AppUpdateService.selectApkAsset(assets, ['mips'])?['name'],
        'app-armeabi-v7a-release.apk',
      );
      expect(
        AppUpdateService.selectApkAsset(
          [
            {
              'name': 'evil-arm64-v8a.apk',
              'browser_download_url': 'https://evil.example.com/evil-arm64-v8a.apk',
            },
          ],
          ['arm64-v8a'],
        ),
        isNull,
      );
    });
  });
}
