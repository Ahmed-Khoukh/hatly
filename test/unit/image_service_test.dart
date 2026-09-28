import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatly/core/services/image_service.dart';

void main() {
  group('ImageService Unit Tests', () {
    test('ImageService encodes image file bytes to Base64 data URL', () async {
      final service = ImageService();
      final tempDir = await Directory.systemTemp.createTemp('hatly_test_img');
      final testFile = File('${tempDir.path}/test.jpg');
      await testFile.writeAsBytes([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46]);

      final result = await service.processAndEncodeImage(testFile);
      expect(result, isNotNull);
      expect(result!.startsWith('data:image/jpeg;base64,'), isTrue);

      await tempDir.delete(recursive: true);
    });

    test('ImageService rejects images exceeding maxImageByteSize ceiling', () async {
      final service = ImageService();
      final tempDir = await Directory.systemTemp.createTemp('hatly_test_large');
      final largeFile = File('${tempDir.path}/large.jpg');
      // Create file of 260 KB (> 250 KB limit)
      final oversizedBytes = List<int>.filled(260 * 1024, 0x42);
      await largeFile.writeAsBytes(oversizedBytes);

      final result = await service.processAndEncodeImage(largeFile);
      expect(result, isNull);

      await tempDir.delete(recursive: true);
    });
  });
}
