import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../utils/mime.dart';

/// Widget for previewing UFile objects
class UFilePreview extends StatefulWidget {
  final UFile file;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool showFileInfo;

  const UFilePreview({
    super.key,
    required this.file,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.placeholder,
    this.errorWidget,
    this.showFileInfo = true,
  });

  @override
  State<UFilePreview> createState() => _UFilePreviewState();
}

class _UFilePreviewState extends State<UFilePreview> {
  Uint8List? _loadedBytes;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  @override
  void didUpdateWidget(UFilePreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file != widget.file) {
      _loadFile();
    }
  }

  Future<void> _loadFile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      if (widget.file.bytes != null) {
        _loadedBytes = widget.file.bytes;
      } else if (widget.file.bytesLoader != null) {
        _loadedBytes = await widget.file.bytesLoader!;
      } else {
        throw Exception('No bytes available for file: ${widget.file.name}');
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildPlaceholder();
    }

    if (_error != null) {
      return _buildError();
    }

    if (_loadedBytes == null) {
      return _buildFallback();
    }

    return _buildPreview();
  }

  Widget _buildPlaceholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: widget.placeholder ??
          const Center(
            child: CircularProgressIndicator(),
          ),
    );
  }

  Widget _buildError() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: widget.errorWidget ??
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.red[400], size: 32),
                const SizedBox(height: 8),
                Text(
                  'Error loading file',
                  style: TextStyle(color: Colors.red[600]),
                ),
                if (widget.showFileInfo) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.file.name,
                    style: TextStyle(
                      color: Colors.red[600],
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
    );
  }

  Widget _buildPreview() {
    if (MimeUtils.isImage(widget.file.mimeType)) {
      return _buildImagePreview();
    } else if (MimeUtils.isText(widget.file.mimeType)) {
      return _buildTextPreview();
    } else if (MimeUtils.isPdf(widget.file.mimeType)) {
      return _buildPdfPreview();
    } else {
      return _buildFallback();
    }
  }

  Widget _buildImagePreview() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          _loadedBytes!,
          fit: widget.fit,
          errorBuilder: (context, error, stackTrace) => _buildError(),
        ),
      ),
    );
  }

  Widget _buildTextPreview() {
    final text = String.fromCharCodes(_loadedBytes!);

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showFileInfo)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.description,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.file.name,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                text,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfPreview() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.picture_as_pdf,
            size: 48,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            'PDF Preview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.file.name,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _openInSystem(),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('Open in System'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[50],
              foregroundColor: Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getFileIcon(),
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            MimeUtils.getFileTypeDescription(widget.file.mimeType),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.file.name,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _openInSystem(),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('Open in System'),
          ),
        ],
      ),
    );
  }

  IconData _getFileIcon() {
    if (MimeUtils.isVideo(widget.file.mimeType)) {
      return Icons.video_file;
    } else if (MimeUtils.isAudio(widget.file.mimeType)) {
      return Icons.audio_file;
    } else {
      return Icons.insert_drive_file;
    }
  }

  void _openInSystem() {
    // In a real implementation, you'd use url_launcher or similar
    // to open the file in the system's default application
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${widget.file.name} in system...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
