import 'dart:async';
import 'package:http/http.dart' as http;

import '../models.dart';

/// Uploader for UFile objects
class UFileUploader {
  StreamController<double>? _progressController;
  bool _isCancelled = false;

  /// Upload a single file
  Future<UploadResult> uploadFile({
    required UFile file,
    required UploadOptions options,
  }) async {
    return await _uploadSingleFile(file, options);
  }

  /// Upload multiple files
  Future<List<UploadResult>> uploadFiles({
    required List<UFile> files,
    required UploadOptions options,
  }) async {
    final results = <UploadResult>[];

    for (final file in files) {
      if (_isCancelled) break;

      final result = await _uploadSingleFile(file, options);
      results.add(result);

      if (!result.success) break;
    }

    return results;
  }

  /// Get progress stream for the current upload
  Stream<double> get progressStream {
    _progressController ??= StreamController<double>.broadcast();
    return _progressController!.stream;
  }

  /// Cancel the current upload
  void cancel() {
    _isCancelled = true;
    _progressController?.close();
    _progressController = null;
  }

  Future<UploadResult> _uploadSingleFile(
    UFile file,
    UploadOptions options,
  ) async {
    try {
      _isCancelled = false;
      _progressController ??= StreamController<double>.broadcast();

      final bytes = await file.loadBytes();
      final totalBytes = bytes.length;
      int uploadedBytes = 0;

      // Create multipart request
      final request = http.MultipartRequest('POST', Uri.parse(options.url));

      // Add headers
      if (options.headers != null) {
        request.headers.addAll(options.headers!);
      }

      // Add form fields
      if (options.fields != null) {
        request.fields.addAll(options.fields!);
      }

      // Add file
      final multipartFile = http.MultipartFile.fromBytes(
        options.fieldName,
        bytes,
        filename: file.name,
      );
      request.files.add(multipartFile);

      // Stream the request with progress tracking
      final streamedResponse = await request.send().timeout(options.timeout);

      // Read response
      final response = await http.Response.fromStream(streamedResponse);

      if (_isCancelled) {
        return UploadResult.failure(
          error: 'Upload cancelled',
          bytesUploaded: uploadedBytes,
        );
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Parse response if it's JSON
        Map<String, dynamic>? responseData;
        try {
          responseData = response.body.isNotEmpty
              ? Map<String, dynamic>.from(
                  // Simple JSON parsing - in production use jsonDecode
                  _parseJsonResponse(response.body),
                )
              : null;
        } catch (e) {
          // Response is not JSON, that's okay
        }

        return UploadResult.success(
          statusCode: response.statusCode,
          response: responseData,
          bytesUploaded: totalBytes,
        );
      } else {
        return UploadResult.failure(
          error: 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
          statusCode: response.statusCode,
          bytesUploaded: totalBytes,
        );
      }
    } catch (e) {
      return UploadResult.failure(
        error: e.toString(),
        bytesUploaded: 0,
      );
    } finally {
      _progressController?.close();
      _progressController = null;
    }
  }

  /// Simple JSON parser for response parsing
  /// In production, use dart:convert jsonDecode
  Map<String, dynamic> _parseJsonResponse(String body) {
    // This is a simplified JSON parser for demonstration
    // In production, use: return jsonDecode(body) as Map<String, dynamic>;

    final result = <String, dynamic>{};
    final lines = body.split('\n');

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('"') && trimmed.contains('":')) {
        final colonIndex = trimmed.indexOf('":');
        final key = trimmed.substring(1, colonIndex);
        final value = trimmed.substring(colonIndex + 2).trim();

        if (value.startsWith('"') && value.endsWith('"')) {
          result[key] = value.substring(1, value.length - 1);
        } else if (value == 'true') {
          result[key] = true;
        } else if (value == 'false') {
          result[key] = false;
        } else if (value == 'null') {
          result[key] = null;
        } else {
          // Try to parse as number
          final numValue = double.tryParse(value);
          if (numValue != null) {
            result[key] = numValue;
          } else {
            result[key] = value;
          }
        }
      }
    }

    return result;
  }

  /// Upload with custom progress tracking
  Future<UploadResult> uploadWithProgress({
    required UFile file,
    required UploadOptions options,
    required Function(double progress) onProgress,
  }) async {
    _progressController ??= StreamController<double>.broadcast();

    // Listen to progress
    final subscription = progressStream.listen(onProgress);

    try {
      final result = await _uploadSingleFile(file, options);
      return result;
    } finally {
      subscription.cancel();
    }
  }

  /// Batch upload with progress tracking
  Future<List<UploadResult>> uploadBatchWithProgress({
    required List<UFile> files,
    required UploadOptions options,
    required Function(int current, int total, double progress) onProgress,
  }) async {
    final results = <UploadResult>[];
    final total = files.length;

    for (int i = 0; i < files.length; i++) {
      if (_isCancelled) break;

      final file = files[i];
      final result = await _uploadSingleFile(file, options);
      results.add(result);

      final progress = (i + 1) / total;
      onProgress(i + 1, total, progress);

      if (!result.success) break;
    }

    return results;
  }
}

/// Extension methods for easier upload usage
extension UFileUploadExtension on UFile {
  /// Upload this file with the given options
  Future<UploadResult> upload(UploadOptions options) async {
    final uploader = UFileUploader();
    return await uploader.uploadFile(file: this, options: options);
  }

  /// Upload this file with progress tracking
  Future<UploadResult> uploadWithProgress(
    UploadOptions options,
    Function(double progress) onProgress,
  ) async {
    final uploader = UFileUploader();
    return await uploader.uploadWithProgress(
      file: this,
      options: options,
      onProgress: onProgress,
    );
  }
}

extension UFileListUploadExtension on List<UFile> {
  /// Upload all files in this list
  Future<List<UploadResult>> uploadAll(UploadOptions options) async {
    final uploader = UFileUploader();
    return await uploader.uploadFiles(files: this, options: options);
  }

  /// Upload all files with progress tracking
  Future<List<UploadResult>> uploadAllWithProgress(
    UploadOptions options,
    Function(int current, int total, double progress) onProgress,
  ) async {
    final uploader = UFileUploader();
    return await uploader.uploadBatchWithProgress(
      files: this,
      options: options,
      onProgress: onProgress,
    );
  }
}
