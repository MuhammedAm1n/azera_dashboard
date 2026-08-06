import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/banner_cubit.dart';

class BannerSettingsScreen extends StatelessWidget {
  const BannerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannerCubit, BannerState>(
      builder: (context, state) {
        final currentUrl = switch (state) {
          BannerLoaded(:final url) => url,
          BannerUploading(:final previousUrl) => previousUrl,
          _ => null,
        };
        final isUploading = state is BannerUploading;
        final errorMsg = state is BannerError ? state.message : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────────────
            const Text(
              'إعدادات البانر الرئيسي',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'صورة البانر التي تظهر في أعلى الشاشة الرئيسية للتطبيق',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),

            // ── Error Banner ───────────────────────────────────────────────
            if (errorMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        errorMsg,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Main card ─────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current preview
                    _SectionCard(
                      title: 'البانر الحالي',
                      child: _BannerPreview(
                        url: currentUrl,
                        isUploading: isUploading,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Upload new
                    _SectionCard(
                      title: "",
                      child: _UploadSection(isUploading: isUploading),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Banner Preview ────────────────────────────────────────────────────────────
class _BannerPreview extends StatelessWidget {
  final String? url;
  final bool isUploading;

  const _BannerPreview({this.url, required this.isUploading});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Phone-like frame to mimic the app's SliverAppBar
        Center(
          child: Container(
            width: 400,
            height: 150,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 2),
              color: AppColors.background,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isUploading)
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppColors.primary),
                        SizedBox(height: 12),
                        Text(
                          'جارٍ الرفع...',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (url != null && url!.isNotEmpty)
                  Image.network(url!, fit: BoxFit.cover)
                else
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.image_outlined,
                        size: 48,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'يُستخدم الصورة الافتراضية من التطبيق',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                // Gradient overlay exactly matching the app
                if (!isUploading)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.5),
                          Colors.black.withValues(alpha: 0.2),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            url != null
                ? 'بانر مخصص نشط ✓'
                : 'لا يوجد بانر مخصص — تُستخدم الصورة الافتراضية',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: url != null ? AppColors.statGreen : AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Upload Section ───────────────────────────────────────────────────────────
class _UploadSection extends StatefulWidget {
  final bool isUploading;
  const _UploadSection({required this.isUploading});

  @override
  State<_UploadSection> createState() => _UploadSectionState();
}

class _UploadSectionState extends State<_UploadSection> {
  Uint8List? _selectedBytes;
  String? _selectedExtension;
  String? _selectedName;
  bool _isHovering = false;

  Future<void> _pick() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
      allowMultiple: false,
    );
    if (result != null && result.files.first.bytes != null) {
      final file = result.files.first;
      final ext = file.extension ?? 'jpg';
      setState(() {
        _selectedBytes = file.bytes;
        _selectedExtension = ext;
        _selectedName = file.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dropzone
        MouseRegion(
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: widget.isUploading ? null : _pick,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              decoration: BoxDecoration(
                color: _isHovering
                    ? AppColors.primary.withValues(alpha: 0.04)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isHovering ? AppColors.primary : AppColors.border,
                  width: _isHovering ? 2 : 1.5,
                ),
              ),
              child: _selectedBytes != null
                  ? _SelectedFile(name: _selectedName!, bytes: _selectedBytes!)
                  : _DropzoneHint(isHovering: _isHovering),
            ),
          ),
        ),

        // Local preview if image picked
        if (_selectedBytes != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 130,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Image.memory(_selectedBytes!, fit: BoxFit.cover),
          ),
          const SizedBox(height: 8),
          Text(
            'الصورة لم تُرفع بعد',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],

        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_selectedBytes == null || widget.isUploading)
                ? null
                : () {
                    context.read<BannerCubit>().uploadBanner(
                      _selectedBytes!,
                      _selectedExtension ?? 'jpg',
                    );
                    setState(() {
                      _selectedBytes = null;
                      _selectedExtension = null;
                      _selectedName = null;
                    });
                  },
            icon: widget.isUploading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.cloud_upload_rounded, size: 20),
            label: Text(
              widget.isUploading ? 'جارٍ الرفع...' : 'رفع وحفظ البانر',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
              disabledForegroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _DropzoneHint extends StatelessWidget {
  final bool isHovering;
  const _DropzoneHint({required this.isHovering});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.cloud_upload_outlined, size: 40, color: AppColors.primary),
        const SizedBox(height: 12),
        const Text(
          'اضغط لاختيار صورة',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'PNG, JPG, WEBP — يُفضل 1200×400',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

class _SelectedFile extends StatelessWidget {
  final String name;
  final Uint8List bytes;
  const _SelectedFile({required this.name, required this.bytes});

  @override
  Widget build(BuildContext context) {
    final kb = (bytes.lengthInBytes / 1024).toStringAsFixed(1);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.statGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.statGreen,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$kb KB — جاهزة للرفع',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Section Card ─────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
