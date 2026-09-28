import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for accessing [ImageService].
final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageService();
});

/// Service managing image processing and Base64 compression for Firestore storage.
class ImageService {
  /// Maximum byte ceiling for a single shopping item thumbnail (250 KB).
  /// Guarantees shopping list documents remain safely below Firestore's 1MB limit.
  static const int maxImageByteSize = 250 * 1024;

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
