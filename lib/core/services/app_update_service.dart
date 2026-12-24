import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Metadata for a newer Hatly release available on GitHub Releases.
class AppUpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String downloadUrl;
  final String apkFileName;
  final int apkSizeBytes;

  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.apkFileName,
    required this.apkSizeBytes,
  });
}

/// Checks GitHub Releases for newer APKs, downloads the ABI-matched binary,
/// and hands it off to Android's native package installer.
class AppUpdateService {
  static const String repoOwner = 'Ahmed-Khoukh';
  static const String repoName = 'hatly';
  static const String latestReleaseApiUrl =
      'https://api.github.com/repos/$repoOwner/$repoName/releases/latest';
  static const String allowedDownloadPrefix =
      'https://github.com/$repoOwner/$repoName/releases/download/';

  static const MethodChannel _channel =
      MethodChannel('com.ahmedkhoukh.hatly/updater');

  String? _cachedVersion;

  /// Normalizes strings like `v1.2.1`, `1.2.1-debug`, or `1.2.1+4` to `1.2.1`.
  static String normalizeVersion(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1);
    }
    cleaned = cleaned.split('+').first.split('-').first.trim();
    return cleaned;
  }

  /// Returns `true` when [latest] is strictly greater than [current] numerically.
  static bool isNewerVersion(String current, String latest) {
    final currentParts = normalizeVersion(current)
        .split('.')
        .map((p) => int.tryParse(p) ?? 0)
        .toList();
    final latestParts = normalizeVersion(latest)
        .split('.')
        .map((p) => int.tryParse(p) ?? 0)
        .toList();

    final maxLen = currentParts.length > latestParts.length
        ? currentParts.length
        : latestParts.length;

    for (var i = 0; i < maxLen; i++) {
      final c = i < currentParts.length ? currentParts[i] : 0;
      final l = i < latestParts.length ? latestParts[i] : 0;
      if (l != c) return l > c;
    }
    return false;
  }

  /// Picks the first trusted `.apk` release asset matching [supportedAbis],
  /// falling back to the first valid `.apk` asset (universal APK).
  static Map<String, dynamic>? selectApkAsset(
    List<Map<String, dynamic>> assets,
    List<String> supportedAbis,
  ) {
    final validApks = assets.where((asset) {
      final name = (asset['name'] as String? ?? '').toLowerCase();
      final url = asset['browser_download_url'] as String? ?? '';
      return name.endsWith('.apk') && url.startsWith(allowedDownloadPrefix);
    }).toList();

    if (validApks.isEmpty) return null;

    for (final abi in supportedAbis) {
      final abiLower = abi.toLowerCase();
      for (final asset in validApks) {
        final name = (asset['name'] as String? ?? '').toLowerCase();
        if (name.contains(abiLower)) return asset;
      }
    }

    return validApks.first;
  }

  Future<Map<String, dynamic>?> _getAppInfo() async {
    if (!Platform.isAndroid) return null;
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getAppInfo');
      if (raw == null) return null;
      _cachedVersion = normalizeVersion(raw['versionName'] as String? ?? '0.0.0');
      return raw;
    } catch (e) {
      debugPrint('AppUpdateService.getAppInfo error: $e');
      return null;
    }
  }

  /// Returns the normalized installed version name (cached after first lookup).
  Future<String> getCurrentVersion() async {
    if (_cachedVersion != null) return _cachedVersion!;
    final info = await _getAppInfo();
    return info != null
        ? normalizeVersion(info['versionName'] as String? ?? '0.0.0')
        : '0.0.0';
  }

  /// Checks GitHub Releases for a newer version.
  /// Returns `null` when up to date, non-Android, or on failure if [silent] is true.
  Future<AppUpdateInfo?> checkForUpdate({bool silent = true}) async {
    if (!Platform.isAndroid) return null;

    final appInfo = await _getAppInfo();
    if (appInfo == null) {
      if (silent) return null;
      throw Exception('Unable to read app version.');
    }

    final currentVersion =
        normalizeVersion(appInfo['versionName'] as String? ?? '0.0.0');
    final supportedAbis =
        (appInfo['supportedAbis'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client
          .getUrl(Uri.parse(latestReleaseApiUrl))
          .timeout(const Duration(seconds: 8));
      request.headers.set('Accept', 'application/vnd.github+json');
      request.headers.set('User-Agent', 'Hatly-Android');

      final response =
          await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode != HttpStatus.ok) {
        if (silent) return null;
        throw Exception('GitHub API returned ${response.statusCode}');
      }

      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) {
        if (silent) return null;
        throw Exception('Invalid release payload');
      }

      final tagName = json['tag_name'] as String? ?? '';
      final latestVersion = normalizeVersion(tagName);
      if (latestVersion.isEmpty ||
          !isNewerVersion(currentVersion, latestVersion)) {
        return null;
      }

      final rawAssets = json['assets'] as List<dynamic>? ?? const [];
      final assets = rawAssets.whereType<Map<String, dynamic>>().toList();
      final selected = selectApkAsset(assets, supportedAbis);
      if (selected == null) return null;

      return AppUpdateInfo(
        currentVersion: currentVersion,
        latestVersion: latestVersion,
        releaseNotes: (json['body'] as String? ?? '').trim(),
        downloadUrl: selected['browser_download_url'] as String,
        apkFileName: selected['name'] as String,
        apkSizeBytes: (selected['size'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      debugPrint('AppUpdateService.checkForUpdate error: $e');
      if (silent) return null;
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Downloads [info] APK into `<cacheDir>/updates/` and returns the saved path.
  Future<String> downloadApk(
    AppUpdateInfo info, {
    void Function(double? progress)? onProgress,
  }) async {
    if (!info.downloadUrl.startsWith(allowedDownloadPrefix)) {
      throw Exception('Untrusted update download URL.');
    }

    final appInfo = await _getAppInfo();
    final cacheDirPath = appInfo?['cacheDir'] as String?;
    if (cacheDirPath == null || cacheDirPath.isEmpty) {
      throw Exception('Cache directory unavailable.');
    }

    final updatesDir = Directory('$cacheDirPath/updates');
    if (!updatesDir.existsSync()) {
      updatesDir.createSync(recursive: true);
    } else {
      for (final entity in updatesDir.listSync()) {
        if (entity is File && entity.path.contains('hatly-update-')) {
          try {
            entity.deleteSync();
          } catch (_) {}
        }
      }
    }

    final safeVersion =
        normalizeVersion(info.latestVersion).replaceAll(RegExp(r'[^0-9.]'), '');
    final targetFile = File('${updatesDir.path}/hatly-update-$safeVersion.apk');

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    IOSink? sink;
    try {
      final request = await client
          .getUrl(Uri.parse(info.downloadUrl))
          .timeout(const Duration(seconds: 15));
      request.headers.set('User-Agent', 'Hatly-Android');

      final response =
          await request.close().timeout(const Duration(seconds: 30));
      if (response.statusCode != HttpStatus.ok) {
        throw Exception('Download failed with HTTP ${response.statusCode}');
      }

      final totalBytes =
          response.contentLength > 0 ? response.contentLength : info.apkSizeBytes;
      var receivedBytes = 0;

      sink = targetFile.openWrite();
      await for (final chunk in response) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          onProgress?.call((receivedBytes / totalBytes).clamp(0.0, 1.0));
        } else {
          onProgress?.call(null);
        }
      }
      await sink.flush();
      await sink.close();
      sink = null;
      return targetFile.path;
    } catch (_) {
      await sink?.close();
      if (targetFile.existsSync()) {
        try {
          targetFile.deleteSync();
        } catch (_) {}
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Launches Android's package installer for [filePath].
  /// Returns `'launched'` or `'needs_permission'`.
  Future<String> installApk(String filePath) async {
    final result = await _channel.invokeMethod<String>(
      'installApk',
      {'filePath': filePath},
    );
    return result ?? 'launched';
  }
}

final appUpdateServiceProvider = Provider<AppUpdateService>((_) {
  return AppUpdateService();
});
