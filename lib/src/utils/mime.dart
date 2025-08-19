import 'dart:io';

/// MIME type utilities for file handling
class MimeUtils {
  static const Map<String, String> _extensionToMime = {
    // Images
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'gif': 'image/gif',
    'webp': 'image/webp',
    'bmp': 'image/bmp',
    'svg': 'image/svg+xml',
    'ico': 'image/x-icon',

    // Documents
    'pdf': 'application/pdf',
    'doc': 'application/msword',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx':
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',

    // Text files
    'txt': 'text/plain',
    'md': 'text/markdown',
    'json': 'application/json',
    'xml': 'application/xml',
    'html': 'text/html',
    'css': 'text/css',
    'js': 'application/javascript',
    'ts': 'application/typescript',
    'dart': 'application/dart',

    // Archives
    'zip': 'application/zip',
    'rar': 'application/vnd.rar',
    '7z': 'application/x-7z-compressed',
    'tar': 'application/x-tar',
    'gz': 'application/gzip',

    // Audio
    'mp3': 'audio/mpeg',
    'wav': 'audio/wav',
    'ogg': 'audio/ogg',
    'm4a': 'audio/mp4',

    // Video
    'mp4': 'video/mp4',
    'avi': 'video/x-msvideo',
    'mov': 'video/quicktime',
    'wmv': 'video/x-ms-wmv',
    'flv': 'video/x-flv',
    'webm': 'video/webm',
  };

  /// Get MIME type from file extension
  static String? getMimeTypeFromExtension(String extension) {
    final ext = extension.toLowerCase().replaceAll('.', '');
    return _extensionToMime[ext];
  }

  /// Get MIME type from file name
  static String? getMimeTypeFromFileName(String fileName) {
    final extension = fileName.split('.').last;
    return getMimeTypeFromExtension(extension);
  }

  /// Get MIME type from file path
  static String? getMimeTypeFromPath(String path) {
    final fileName = path.split(Platform.pathSeparator).last;
    return getMimeTypeFromFileName(fileName);
  }

  /// Check if MIME type is an image
  static bool isImage(String mimeType) {
    return mimeType.startsWith('image/');
  }

  /// Check if MIME type is a PDF
  static bool isPdf(String mimeType) {
    return mimeType == 'application/pdf';
  }

  /// Check if MIME type is text-based
  static bool isText(String mimeType) {
    return mimeType.startsWith('text/') ||
        mimeType == 'application/json' ||
        mimeType == 'application/xml' ||
        mimeType == 'application/javascript' ||
        mimeType == 'application/typescript' ||
        mimeType == 'application/dart';
  }

  /// Check if MIME type is video
  static bool isVideo(String mimeType) {
    return mimeType.startsWith('video/');
  }

  /// Check if MIME type is audio
  static bool isAudio(String mimeType) {
    return mimeType.startsWith('audio/');
  }

  /// Check if MIME type is supported for preview
  static bool isPreviewable(String mimeType) {
    return isImage(mimeType) || isPdf(mimeType) || isText(mimeType);
  }

  /// Sanitize file name for safe usage
  static String sanitizeFileName(String fileName) {
    // Remove or replace unsafe characters
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .trim();
  }

  /// Get file extension from MIME type
  static String? getExtensionFromMimeType(String mimeType) {
    for (final entry in _extensionToMime.entries) {
      if (entry.value == mimeType) {
        return entry.key;
      }
    }
    return null;
  }

  /// Get human-readable file type description
  static String getFileTypeDescription(String mimeType) {
    if (isImage(mimeType)) return 'Image';
    if (isPdf(mimeType)) return 'PDF Document';
    if (isText(mimeType)) return 'Text Document';
    if (isVideo(mimeType)) return 'Video';
    if (isAudio(mimeType)) return 'Audio';
    return 'File';
  }
}
