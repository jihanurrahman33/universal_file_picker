import 'dart:typed_data';

/// Unified file model that works across all platforms
class UFile {
  final String id;
  final String name;
  final int size;
  final String mimeType;
  final String? path;
  final Uint8List? thumbnailBytes;
  final Uint8List? bytes;
  final Future<Uint8List>? bytesLoader;
  final DateTime? lastModified;

  const UFile({
    required this.id,
    required this.name,
    required this.size,
    required this.mimeType,
    this.path,
    this.thumbnailBytes,
    this.bytes,
    this.bytesLoader,
    this.lastModified,
  });

  /// Creates a UFile from bytes
  factory UFile.fromBytes({
    required String name,
    required Uint8List bytes,
    String? mimeType,
    DateTime? lastModified,
  }) {
    return UFile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      size: bytes.length,
      mimeType: mimeType ?? 'application/octet-stream',
      bytes: bytes,
      lastModified: lastModified,
    );
  }

  /// Creates a UFile from a file path
  factory UFile.fromPath({
    required String path,
    required String name,
    required int size,
    String? mimeType,
    DateTime? lastModified,
  }) {
    return UFile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      size: size,
      mimeType: mimeType ?? 'application/octet-stream',
      path: path,
      lastModified: lastModified,
    );
  }

  /// Loads bytes if not already loaded
  Future<Uint8List> loadBytes() async {
    if (bytes != null) return bytes!;
    if (bytesLoader != null) return await bytesLoader!;
    throw Exception('No bytes available for file: $name');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UFile && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'UFile(id: $id, name: $name, size: $size, mimeType: $mimeType)';
}

/// Options for file picking
class PickOptions {
  final bool allowMultiple;
  final List<String>? allowedExtensions;
  final List<String>? allowedMimeTypes;
  final bool allowCamera;
  final bool allowDirectory;
  final bool generateThumbnails;
  final int maxThumbnailSize;

  const PickOptions({
    this.allowMultiple = false,
    this.allowedExtensions,
    this.allowedMimeTypes,
    this.allowCamera = false,
    this.allowDirectory = false,
    this.generateThumbnails = true,
    this.maxThumbnailSize = 100 * 1024, // 100KB
  });

  /// Creates options for image picking
  factory PickOptions.images({
    bool allowMultiple = false,
    bool allowCamera = false,
  }) {
    return PickOptions(
      allowMultiple: allowMultiple,
      allowedMimeTypes: ['image/*'],
      allowCamera: allowCamera,
    );
  }

  /// Creates options for document picking
  factory PickOptions.documents({
    bool allowMultiple = false,
    List<String>? extensions,
  }) {
    return PickOptions(
      allowMultiple: allowMultiple,
      allowedExtensions: extensions,
    );
  }
}

/// Options for file upload
class UploadOptions {
  final String url;
  final Map<String, String>? headers;
  final Map<String, String>? fields;
  final String fieldName;
  final int chunkSizeBytes;
  final Duration timeout;

  const UploadOptions({
    required this.url,
    this.headers,
    this.fields,
    this.fieldName = 'file',
    this.chunkSizeBytes = 1024 * 1024, // 1MB
    this.timeout = const Duration(minutes: 5),
  });
}

/// Result of an upload operation
class UploadResult {
  final bool success;
  final String? error;
  final int? statusCode;
  final Map<String, dynamic>? response;
  final int bytesUploaded;

  const UploadResult({
    required this.success,
    this.error,
    this.statusCode,
    this.response,
    required this.bytesUploaded,
  });

  /// Creates a successful upload result
  factory UploadResult.success({
    int? statusCode,
    Map<String, dynamic>? response,
    required int bytesUploaded,
  }) {
    return UploadResult(
      success: true,
      statusCode: statusCode,
      response: response,
      bytesUploaded: bytesUploaded,
    );
  }

  /// Creates a failed upload result
  factory UploadResult.failure({
    required String error,
    int? statusCode,
    required int bytesUploaded,
  }) {
    return UploadResult(
      success: false,
      error: error,
      statusCode: statusCode,
      bytesUploaded: bytesUploaded,
    );
  }
}
