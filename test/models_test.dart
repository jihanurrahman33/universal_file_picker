import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_file_picker/universal_file_picker.dart';

void main() {
  group('UFile', () {
    test('should create UFile with required fields', () {
      final file = UFile(
        id: 'test-id',
        name: 'test.txt',
        size: 1024,
        mimeType: 'text/plain',
      );

      expect(file.id, 'test-id');
      expect(file.name, 'test.txt');
      expect(file.size, 1024);
      expect(file.mimeType, 'text/plain');
      expect(file.path, isNull);
      expect(file.bytes, isNull);
      expect(file.thumbnailBytes, isNull);
      expect(file.bytesLoader, isNull);
      expect(file.lastModified, isNull);
    });

    test('should create UFile from bytes', () {
      final bytes = [1, 2, 3, 4];
      final file = UFile.fromBytes(
        name: 'test.bin',
        bytes: Uint8List.fromList(bytes),
        mimeType: 'application/octet-stream',
      );

      expect(file.name, 'test.bin');
      expect(file.size, 4);
      expect(file.mimeType, 'application/octet-stream');
      expect(file.bytes, isNotNull);
      expect(file.bytes!.length, 4);
    });

    test('should create UFile from path', () {
      final file = UFile.fromPath(
        path: '/path/to/file.txt',
        name: 'file.txt',
        size: 512,
        mimeType: 'text/plain',
      );

      expect(file.path, '/path/to/file.txt');
      expect(file.name, 'file.txt');
      expect(file.size, 512);
      expect(file.mimeType, 'text/plain');
    });

    test('should load bytes when available', () async {
      final bytes = [1, 2, 3, 4];
      final file = UFile.fromBytes(
        name: 'test.bin',
        bytes: Uint8List.fromList(bytes),
      );

      final loadedBytes = await file.loadBytes();
      expect(loadedBytes, equals(Uint8List.fromList(bytes)));
    });

    test('should throw exception when no bytes available', () async {
      final file = UFile(
        id: 'test-id',
        name: 'test.txt',
        size: 1024,
        mimeType: 'text/plain',
      );

      expect(() => file.loadBytes(), throwsException);
    });

    test('should be equal when IDs are equal', () {
      final file1 = UFile(
        id: 'same-id',
        name: 'file1.txt',
        size: 100,
        mimeType: 'text/plain',
      );

      final file2 = UFile(
        id: 'same-id',
        name: 'file2.txt',
        size: 200,
        mimeType: 'text/html',
      );

      expect(file1, equals(file2));
    });

    test('should have correct hashCode', () {
      final file1 = UFile(
        id: 'test-id',
        name: 'test.txt',
        size: 1024,
        mimeType: 'text/plain',
      );

      final file2 = UFile(
        id: 'test-id',
        name: 'different.txt',
        size: 2048,
        mimeType: 'text/html',
      );

      expect(file1.hashCode, equals(file2.hashCode));
    });
  });

  group('PickOptions', () {
    test('should create PickOptions with default values', () {
      const options = PickOptions();

      expect(options.allowMultiple, false);
      expect(options.allowedExtensions, isNull);
      expect(options.allowedMimeTypes, isNull);
      expect(options.allowCamera, false);
      expect(options.allowDirectory, false);
      expect(options.generateThumbnails, true);
      expect(options.maxThumbnailSize, 100 * 1024);
    });

    test('should create PickOptions for images', () {
      final options = PickOptions.images(
        allowMultiple: true,
        allowCamera: true,
      );

      expect(options.allowMultiple, true);
      expect(options.allowedMimeTypes, ['image/*']);
      expect(options.allowCamera, true);
    });

    test('should create PickOptions for documents', () {
      final options = PickOptions.documents(
        allowMultiple: true,
        extensions: ['pdf', 'doc'],
      );

      expect(options.allowMultiple, true);
      expect(options.allowedExtensions, ['pdf', 'doc']);
    });
  });

  group('UploadOptions', () {
    test('should create UploadOptions with required fields', () {
      const options = UploadOptions(url: 'https://api.example.com/upload');

      expect(options.url, 'https://api.example.com/upload');
      expect(options.headers, isNull);
      expect(options.fields, isNull);
      expect(options.fieldName, 'file');
      expect(options.chunkSizeBytes, 1024 * 1024);
      expect(options.timeout, const Duration(minutes: 5));
    });

    test('should create UploadOptions with custom fields', () {
      const options = UploadOptions(
        url: 'https://api.example.com/upload',
        headers: {'Authorization': 'Bearer token'},
        fields: {'category': 'images'},
        fieldName: 'attachment',
        chunkSizeBytes: 512 * 1024,
        timeout: Duration(minutes: 10),
      );

      expect(options.url, 'https://api.example.com/upload');
      expect(options.headers, {'Authorization': 'Bearer token'});
      expect(options.fields, {'category': 'images'});
      expect(options.fieldName, 'attachment');
      expect(options.chunkSizeBytes, 512 * 1024);
      expect(options.timeout, const Duration(minutes: 10));
    });
  });

  group('UploadResult', () {
    test('should create successful UploadResult', () {
      final result = UploadResult.success(
        statusCode: 200,
        response: {'id': 'file-123'},
        bytesUploaded: 1024,
      );

      expect(result.success, true);
      expect(result.statusCode, 200);
      expect(result.response, {'id': 'file-123'});
      expect(result.bytesUploaded, 1024);
      expect(result.error, isNull);
    });

    test('should create failed UploadResult', () {
      final result = UploadResult.failure(
        error: 'Network error',
        statusCode: 500,
        bytesUploaded: 512,
      );

      expect(result.success, false);
      expect(result.error, 'Network error');
      expect(result.statusCode, 500);
      expect(result.bytesUploaded, 512);
      expect(result.response, isNull);
    });
  });
}
