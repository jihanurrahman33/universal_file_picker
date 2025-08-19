import 'package:flutter/material.dart';

import '../models.dart';
import '../preview/preview.dart';
import '../upload/upload.dart';

/// Debug inspector widget for visualizing picked files and uploads
class UFileInspector extends StatefulWidget {
  final List<UFile> files;
  final List<UploadResult> uploadResults;
  final bool showUploadSection;
  final bool showPreviewSection;

  const UFileInspector({
    super.key,
    required this.files,
    this.uploadResults = const [],
    this.showUploadSection = true,
    this.showPreviewSection = true,
  });

  @override
  State<UFileInspector> createState() => _UFileInspectorState();
}

class _UFileInspectorState extends State<UFileInspector>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedFileIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.showUploadSection ? 2 : 1,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          if (widget.files.isNotEmpty) ...[
            _buildFileList(),
            if (widget.showPreviewSection) _buildPreviewSection(),
          ],
          if (widget.showUploadSection) _buildUploadSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.bug_report, color: Colors.blue[700]),
          const SizedBox(width: 8),
          Text(
            'UFile Inspector',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
            ),
          ),
          const Spacer(),
          Text(
            '${widget.files.length} files',
            style: TextStyle(
              fontSize: 14,
              color: Colors.blue[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileList() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Picked Files',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          if (widget.files.isEmpty)
            const Text('No files picked yet')
          else
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.files.length,
                itemBuilder: (context, index) {
                  final file = widget.files[index];
                  final isSelected = index == _selectedFileIndex;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFileIndex = index;
                      });
                    },
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _getFileIcon(file.mimeType),
                            size: 32,
                            color: isSelected ? Colors.blue : Colors.grey[600],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            file.name,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _formatFileSize(file.size),
                            style: TextStyle(
                              fontSize: 8,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection() {
    if (widget.files.isEmpty) return const SizedBox.shrink();

    final selectedFile = widget.files[_selectedFileIndex];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview: ${selectedFile.name}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: UFilePreview(
              file: selectedFile,
              showFileInfo: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upload Results',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          if (widget.uploadResults.isEmpty)
            const Text('No uploads yet')
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.uploadResults.length,
              itemBuilder: (context, index) {
                final result = widget.uploadResults[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      result.success ? Icons.check_circle : Icons.error,
                      color: result.success ? Colors.green : Colors.red,
                    ),
                    title: Text(
                      result.success ? 'Upload Successful' : 'Upload Failed',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: result.success
                            ? Colors.green[700]
                            : Colors.red[700],
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (result.error != null)
                          Text(
                            'Error: ${result.error}',
                            style: const TextStyle(color: Colors.red),
                          ),
                        Text('Bytes uploaded: ${result.bytesUploaded}'),
                        if (result.statusCode != null)
                          Text('Status: ${result.statusCode}'),
                      ],
                    ),
                    trailing: result.success
                        ? Icon(Icons.check_circle, color: Colors.green)
                        : Icon(Icons.upload_file, color: Colors.red),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  IconData _getFileIcon(String mimeType) {
    if (mimeType.startsWith('image/')) {
      return Icons.image;
    } else if (mimeType == 'application/pdf') {
      return Icons.picture_as_pdf;
    } else if (mimeType.startsWith('text/') || mimeType == 'application/json') {
      return Icons.description;
    } else if (mimeType.startsWith('video/')) {
      return Icons.video_file;
    } else if (mimeType.startsWith('audio/')) {
      return Icons.audio_file;
    } else {
      return Icons.insert_drive_file;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// Convenience widget for testing upload functionality
class UFileUploadTester extends StatefulWidget {
  final List<UFile> files;
  final String uploadUrl;
  final Map<String, String>? headers;
  final Map<String, String>? fields;

  const UFileUploadTester({
    super.key,
    required this.files,
    required this.uploadUrl,
    this.headers,
    this.fields,
  });

  @override
  State<UFileUploadTester> createState() => _UFileUploadTesterState();
}

class _UFileUploadTesterState extends State<UFileUploadTester> {
  final List<UploadResult> _uploadResults = [];
  bool _isUploading = false;
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        UFileInspector(
          files: widget.files,
          uploadResults: _uploadResults,
        ),
        if (widget.files.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Upload Test',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (_isUploading) ...[
                    LinearProgressIndicator(value: _progress),
                    const SizedBox(height: 8),
                    Text(
                        'Uploading... ${(_progress * 100).toStringAsFixed(1)}%'),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isUploading ? null : _startUpload,
                          icon: const Icon(Icons.upload),
                          label: const Text('Upload All Files'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _isUploading ? _cancelUpload : null,
                        icon: const Icon(Icons.cancel),
                        label: const Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          foregroundColor: Colors.red[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _startUpload() async {
    setState(() {
      _isUploading = true;
      _progress = 0.0;
      _uploadResults.clear();
    });

    try {
      final uploader = UFileUploader();

      final results = await uploader.uploadBatchWithProgress(
        files: widget.files,
        options: UploadOptions(
          url: widget.uploadUrl,
          headers: widget.headers,
          fields: widget.fields,
        ),
        onProgress: (current, total, progress) {
          setState(() {
            _progress = progress;
          });
        },
      );

      setState(() {
        _uploadResults.addAll(results);
        _isUploading = false;
        _progress = 1.0;
      });
    } catch (e) {
      setState(() {
        _uploadResults.add(
          UploadResult.failure(
            error: e.toString(),
            bytesUploaded: 0,
          ),
        );
        _isUploading = false;
      });
    }
  }

  void _cancelUpload() {
    // In a real implementation, you'd cancel the upload here
    setState(() {
      _isUploading = false;
    });
  }
}
