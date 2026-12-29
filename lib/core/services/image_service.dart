import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/firebase_providers.dart';
import 'notification_service.dart';

/// Provider for accessing [ImageService].
final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageService(
    auth: ref.watch(firebaseAuthProvider),
  );
});

/// Service managing image processing, R2 upload via Cloudflare Worker, and legacy Base64 encoding.
class ImageService {
  /// Maximum byte ceiling for legacy Base64 shopping item thumbnails (250 KB).
  /// Guarantees Firestore list documents remain safely below 1 MB.
  static const int maxImageByteSize = 250 * 1024;

  /// Maximum byte ceiling for Cloudflare R2 uploads (1 MB).
  static const int maxUploadByteSize = 1024 * 1024;

  final FirebaseAuth? auth;
  final String workerBaseUrl;

  ImageService({
    this.auth,
    String? workerBaseUrl,
  }) : workerBaseUrl =
            (workerBaseUrl ?? NotificationService.defaultWorkerUrl)
                .replaceAll(RegExp(r'/+$'), '');

  /// Detects the image MIME type from magic bytes (defaults to image/jpeg).
  static String detectContentType(List<int> bytes) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return 'image/png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    return 'image/jpeg';
  }

  /// Extracts a validated HTTPS image URL from the Worker `/upload` JSON response.
  static String? parseUploadResponseUrl(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map) {
        final rawUrl = decoded['url'];
        if (rawUrl is String && rawUrl.startsWith('https://')) {
          return rawUrl;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Uploads an image file to Cloudflare R2 via the authenticated Cloudflare Worker.
  /// Returns the immutable HTTPS image URL on success, or null on failure.
  Future<String?> uploadImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      if (bytes.isEmpty || bytes.lengthInBytes > maxUploadByteSize) {
        debugPrint(
          'ImageService Warning: Upload rejected (size ${bytes.lengthInBytes} bytes).',
        );
        return null;
      }

      final idToken = await auth?.currentUser?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        debugPrint('ImageService Upload skipped: user not signed in.');
        return null;
      }

      final endpoint = Uri.parse('$workerBaseUrl/upload');
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 20);
      try {
        final request = await client
            .postUrl(endpoint)
            .timeout(const Duration(seconds: 20));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $idToken');
        request.headers.set(
          HttpHeaders.contentTypeHeader,
          detectContentType(bytes),
        );
        request.contentLength = bytes.lengthInBytes;
        request.add(bytes);

        final response =
            await request.close().timeout(const Duration(seconds: 20));
        final responseBody = await response.transform(utf8.decoder).join();
        if (response.statusCode == 200 || response.statusCode == 201) {
          return parseUploadResponseUrl(responseBody);
        }
        debugPrint(
          'ImageService Upload failed (${response.statusCode}): $responseBody',
        );
        return null;
      } finally {
        client.close(force: true);
      }
    } catch (e, stack) {
      debugPrint('ImageService Error uploading image: $e\n$stack');
      return null;
    }
  }

  /// Extracts the R2 object key from a managed Worker image URL, or null otherwise.
  static String? extractManagedImageKey(String imageUrl, String workerBaseUrl) {
    final base = workerBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final prefix = '$base/images/';
    if (!imageUrl.startsWith(prefix)) return null;
    final key = imageUrl.substring(prefix.length);
    return key.isEmpty ? null : key;
  }

  /// Deletes a managed R2 image via the authenticated Cloudflare Worker.
  /// Returns true on 2xx, or false if unmanaged, unauthenticated, or failed.
  Future<bool> deleteImage(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return false;
    final key = extractManagedImageKey(imageUrl, workerBaseUrl);
    if (key == null) return false;

    try {
      final idToken = await auth?.currentUser?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        debugPrint('ImageService Delete skipped: user not signed in.');
        return false;
      }

      final endpoint = Uri.parse('$workerBaseUrl/images/$key');
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 15);
      try {
        final request = await client
            .deleteUrl(endpoint)
            .timeout(const Duration(seconds: 15));
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $idToken');
        final response =
            await request.close().timeout(const Duration(seconds: 15));
        await response.drain<void>();
        return response.statusCode >= 200 && response.statusCode < 300;
      } finally {
        client.close(force: true);
      }
    } catch (e) {
      debugPrint('ImageService Error deleting image: $e');
      return false;
    }
  }

  /// Deletes multiple managed R2 images in bounded parallel chunks.
  Future<void> deleteImages(
    Iterable<String?> imageUrls, {
    int concurrency = 4,
  }) async {
    final uniqueUrls = imageUrls
        .whereType<String>()
        .where((u) => extractManagedImageKey(u, workerBaseUrl) != null)
        .toSet()
        .toList();
    if (uniqueUrls.isEmpty) return;

    final chunkSize = concurrency < 1 ? 1 : concurrency;
    for (var i = 0; i < uniqueUrls.length; i += chunkSize) {
      final end = (i + chunkSize < uniqueUrls.length)
          ? i + chunkSize
          : uniqueUrls.length;
      await Future.wait(
        List.generate(end - i, (offset) => deleteImage(uniqueUrls[i + offset])),
      );
    }
  }

  /// Uploads multiple image files in bounded parallel chunks to protect mobile sockets.
  Future<List<String?>> uploadImagesBatch(
    List<File> files, {
    int concurrency = 4,
  }) async {
    final results = List<String?>.filled(files.length, null);
    final chunkSize = concurrency < 1 ? 1 : concurrency;
    for (var i = 0; i < files.length; i += chunkSize) {
      final end = (i + chunkSize < files.length) ? i + chunkSize : files.length;
      final chunk = await Future.wait(
        List.generate(end - i, (offset) => uploadImage(files[i + offset])),
      );
      for (var j = 0; j < chunk.length; j++) {
        results[i + j] = chunk[j];
      }
    }
    return results;
  }

  /// Converts an image file into a compact Base64 Data URL string suitable for Firestore storage.
  /// Returns null if file is empty or exceeds the safe byte limit.
  Future<String?> processAndEncodeImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      if (bytes.isEmpty) return null;

      if (bytes.lengthInBytes > maxImageByteSize) {
        debugPrint(
          'ImageService Warning: Image size (${bytes.lengthInBytes} bytes) exceeds limit ($maxImageByteSize bytes). Discarding to protect Firestore document size.',
        );
        return null;
      }

      // Base64 encode the compressed JPEG bytes
      final base64String = base64Encode(bytes);
      return 'data:image/jpeg;base64,$base64String';
    } catch (e, stack) {
      debugPrint('ImageService Error encoding image: $e\n$stack');
      return null;
    }
  }
}
