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

    test('parseUploadResponseUrl accepts HTTPS url and rejects invalid payloads', () {
      expect(
        ImageService.parseUploadResponseUrl(
          '{"url":"https://hatly-fcm-worker.ahmedkhoukh.workers.dev/images/u/1.jpg"}',
        ),
        equals('https://hatly-fcm-worker.ahmedkhoukh.workers.dev/images/u/1.jpg'),
      );
      expect(
        ImageService.parseUploadResponseUrl('{"url":"http://insecure/1.jpg"}'),
        isNull,
      );
      expect(ImageService.parseUploadResponseUrl('{"url":""}'), isNull);
      expect(ImageService.parseUploadResponseUrl('not json'), isNull);
      expect(ImageService.maxUploadByteSize, equals(1024 * 1024));
    });

    test('detectContentType detects JPEG, PNG, and WebP from magic bytes', () {
      expect(
        ImageService.detectContentType([0xFF, 0xD8, 0xFF, 0xE0]),
        equals('image/jpeg'),
      );
      expect(
        ImageService.detectContentType(
          [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
        ),
        equals('image/png'),
      );
      expect(
        ImageService.detectContentType(
          [0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50],
        ),
        equals('image/webp'),
      );
    });

    test('extractManagedImageKey matches Worker URLs and ignores others', () {
      const base = 'https://hatly-fcm-worker.ahmedkhoukh.workers.dev';
      expect(
        ImageService.extractManagedImageKey(
          '$base/images/uid123/1234_abc.jpg',
          base,
        ),
        equals('uid123/1234_abc.jpg'),
      );
      expect(
        ImageService.extractManagedImageKey('data:image/jpeg;base64,AAAA', base),
        isNull,
      );
      expect(
        ImageService.extractManagedImageKey('https://other.example/images/a.jpg', base),
        isNull,
      );
    });
  });
}
