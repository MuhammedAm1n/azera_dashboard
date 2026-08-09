import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_colors.dart';

class FileUploadWidget extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final bool allowMultiple;
  final bool isRequired;
  final FileType type;
  final List<String>? allowedExtensions;
  final List<String>? initialFiles;
  final Function(List<PlatformFile>)? onFilesPicked;

  const FileUploadWidget({
    super.key,
    required this.label,
    required this.hint,
    this.icon = Icons.cloud_upload_outlined,
    this.allowMultiple = false,
    this.isRequired = false,
    this.type = FileType.any,
    this.allowedExtensions,
    this.initialFiles,
    this.onFilesPicked,
  });

  @override
  State<FileUploadWidget> createState() => _FileUploadWidgetState();
}

class _FileUploadWidgetState extends State<FileUploadWidget> {
  List<PlatformFile> _selectedFiles = [];
  List<String>? _currentInitialFiles;
  bool _isHovering = false;

  @override
  void initState() {
    super.initState();
    _currentInitialFiles = widget.initialFiles;
  }

  @override
  void didUpdateWidget(FileUploadWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFiles != oldWidget.initialFiles) {
      _currentInitialFiles = widget.initialFiles;
    }
  }

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        allowMultiple: widget.allowMultiple,
        type: widget.type,
        allowedExtensions: widget.allowedExtensions,
        withData: true, // Needed for web/Firebase upload
      );

      if (result != null) {
        setState(() {
          _selectedFiles = result.files;
        });
        if (widget.onFilesPicked != null) {
          widget.onFilesPicked!(_selectedFiles);
        }
      }
    } catch (e) {
      // Handle error gracefully
      debugPrint('Error picking file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
            if (widget.isRequired) ...[
              const SizedBox(width: 4),
              const Text(
                '*',
                style: TextStyle(
                  color: AppColors.danger,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        MouseRegion(
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: _pickFiles,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: _isHovering
                    ? AppColors.primary.withValues(alpha: 0.02)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isHovering ? AppColors.primary : AppColors.border,
                  style: BorderStyle.solid,
                  width: _isHovering ? 2.0 : 1.5,
                ),
              ),
              child:
                  (_selectedFiles.isEmpty &&
                      (_currentInitialFiles == null ||
                          _currentInitialFiles!.isEmpty))
                  ? _buildEmptyState()
                  : _buildSelectedFilesState(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(widget.icon, size: 24, color: AppColors.primary),
        ),
        const SizedBox(height: 10),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontFamily: 'Cairo',
            ),
            children: [
              TextSpan(text: 'اسحب وأفلت أو '),
              TextSpan(
                text: 'اضغط للاختيار',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.hint,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          textAlign: TextAlign.center,
        ),
        if (widget.allowMultiple) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.statBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'يمكن اختيار أكثر من ملف',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.statBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSelectedFilesState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.allowMultiple ? 'الملفات المحددة:' : 'الملف المحدد:',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _selectedFiles.clear();
                  _currentInitialFiles = []; // Clear initial files as well
                });
                if (widget.onFilesPicked != null) {
                  widget.onFilesPicked!([]);
                }
              },
              icon: const Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.danger,
              ),
              label: const Text(
                'إزالة',
                style: TextStyle(color: AppColors.danger, fontSize: 12),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_currentInitialFiles != null && _selectedFiles.isEmpty)
          ..._currentInitialFiles!.map(
            (url) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  const Icon(
                    Icons.insert_drive_file_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getFriendlyName(url),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'مرفق سابقاً',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ..._selectedFiles.map(
          (file) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                const Icon(
                  Icons.insert_drive_file_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    file.name,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatBytes(file.size, 2),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatBytes(int bytes, int decimals) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    var i = (bytes > 0) ? (bytes.toString().length - 1) ~/ 3 : 0;
    double size = bytes / (1024 * i == 0 ? 1 : 1024 * i);
    return '${size.toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  String _getFriendlyName(String url) {
    if (!url.startsWith('http')) return url;
    try {
      final uri = Uri.parse(url);
      final decoded = Uri.decodeComponent(uri.pathSegments.last);
      final fileName = decoded.split('/').last;
      if (fileName.contains('_')) {
        return fileName.substring(fileName.indexOf('_') + 1);
      }
      return fileName;
    } catch (_) {
      return url.split('/').last;
    }
  }
}
