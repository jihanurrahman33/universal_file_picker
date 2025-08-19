import 'dart:io';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../models.dart';
import '../utils/mime.dart';

/// Unified file picker that works across all platforms
class UniversalFilePicker {
  static final UniversalFilePicker _instance = UniversalFilePicker._internal();
  factory UniversalFilePicker() => _instance;
  UniversalFilePicker._internal();

  final ImagePicker _imagePicker = ImagePicker();

  /// Pick files using the unified API
  Future<List<UFile>> pickFiles({
    PickOptions options = const PickOptions(),
  }) async {
    try {
      if (options.allowCamera && (Platform.isAndroid || Platform.isIOS)) {
        return await _pickFromCamera(options);
      }

      if (kIsWeb) {
        return await _pickFromWeb(options);
      } else {
        return await _pickFromNative(options);
      }
    } catch (e) {
      throw Exception('Failed to pick files: $e');
    }
  }

  /// Pick a single file
  Future<UFile?> pickFile({
    PickOptions options = const PickOptions(),
  }) async {
    final files = await pickFiles(options: options);
    return files.isNotEmpty ? files.first : null;
  }

  /// Pick images specifically
  Future<List<UFile>> pickImages({
    bool allowMultiple = false,
    bool allowCamera = false,
  }) async {
    return await pickFiles(
      options: PickOptions.images(
        allowMultiple: allowMultiple,
        allowCamera: allowCamera,
      ),
    );
  }

  /// Pick documents specifically
  Future<List<UFile>> pickDocuments({
    bool allowMultiple = false,
    List<String>? extensions,
  }) async {
    return await pickFiles(
      options: PickOptions.documents(
        allowMultiple: allowMultiple,
        extensions: extensions,
      ),
    );
  }

  Future<List<UFile>> _pickFromCamera(PickOptions options) async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (image == null) return [];

    final bytes = await image.readAsBytes();
    final fileName = MimeUtils.sanitizeFileName(image.name);
    final mimeType =
        MimeUtils.getMimeTypeFromFileName(fileName) ?? 'image/jpeg';

    return [
      UFile.fromBytes(
        name: fileName,
        bytes: bytes,
        mimeType: mimeType,
      ),
    ];
  }

  Future<List<UFile>> _pickFromWeb(PickOptions options) async {
    // For web, we'll use a simple file input approach
    // In a real implementation, you'd use dart:html and create a file input
    throw UnsupportedError('Web file picking not implemented in this version');
  }

  Future<List<UFile>> _pickFromNative(PickOptions options) async {
    final typeGroup = _buildTypeGroup(options);

    final List<XFile> files = await openFiles(
      acceptedTypeGroups: [typeGroup],
    );

    return await _convertToUFiles(files, options);
  }

  XTypeGroup _buildTypeGroup(PickOptions options) {
    final extensions = <String>[];
    final mimeTypes = <String>[];

    if (options.allowedExtensions != null) {
      extensions.addAll(options.allowedExtensions!);
    }

    if (options.allowedMimeTypes != null) {
      mimeTypes.addAll(options.allowedMimeTypes!);
    }

    return XTypeGroup(
      label: 'files',
      extensions: extensions.isEmpty ? null : extensions,
      mimeTypes: mimeTypes.isEmpty ? null : mimeTypes,
    );
  }

  Future<List<UFile>> _convertToUFiles(
    List<XFile> files,
    PickOptions options,
  ) async {
    final List<UFile> uFiles = [];

    for (final file in files) {
      try {
        final fileName = MimeUtils.sanitizeFileName(file.name);
        final mimeType = MimeUtils.getMimeTypeFromFileName(fileName) ??
            'application/octet-stream';

        Uint8List? thumbnailBytes;
        if (options.generateThumbnails && MimeUtils.isImage(mimeType)) {
          thumbnailBytes = await _generateThumbnail(file);
        }

        final uFile = UFile(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: fileName,
          size: await file.length(),
          mimeType: mimeType,
          path: file.path,
          thumbnailBytes: thumbnailBytes,
          bytesLoader: file.readAsBytes(),
        );

        uFiles.add(uFile);
      } catch (e) {
        // Skip files that can't be processed
        // In production, you might want to log this error or handle it differently
      }
    }

    return uFiles;
  }

  Future<Uint8List?> _generateThumbnail(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length > 100 * 1024) {
        // Only thumbnail if > 100KB
        // In a real implementation, you'd resize the image here
        // For now, we'll just return null to avoid memory issues
        return null;
      }
      return bytes;
    } catch (e) {
      return null;
    }
  }
}
