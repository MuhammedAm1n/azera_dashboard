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
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'صورة البانر التي تظهر في أعلى الشاشة الرئيسية للتطبيق',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),

            // ── Error Banner ───────────────────────────────────────────────
            if (errorMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(errorMsg, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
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
                      title: 'معاينة البانر الحالي',
                      child: _BannerPreview(url: currentUrl, isUploading: isUploading),
                    ),
                    const SizedBox(height: 24),

                    // Upload new
                    _SectionCard(
                      title: 'تغيير البانر',
                      child: _UploadSection(isUploading: isUploading),
                    ),
                    const SizedBox(height: 24),

                    // Reset
                    _SectionCard(
                      title: 'إعادة الضبط',
                      child: _ResetSection(
                        hasCustomBanner: currentUrl != null,
                        isUploading: isUploading,
                      ),
                    ),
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
                        Text('جارٍ الرفع...', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )
                else if (url != null && url!.isNotEmpty)
                  Image.network(url!, fit: BoxFit.cover)
                else
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.image_outlined, size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 8),
                      Text(
                        'يُستخدم الصورة الافتراضية من التطبيق',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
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
            url != null ? 'بانر مخصص نشط ✓' : 'لا يوجد بانر مخصص — تُستخدم الصورة الافتراضية',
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
        const Text(
          'يُنصح باستخدام صورة بأبعاد عريضة (مثل 1200×400 بكسل) وبجودة عالية.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 16),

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
            'معاينة محلية — الصورة لم تُرفع بعد',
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
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.image_rounded, size: 28, color: AppColors.primary),
        ),
        const SizedBox(height: 12),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontFamily: 'Cairo'),
            children: [
              const TextSpan(text: 'اسحب وأفلت الصورة هنا أو '),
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
        const SizedBox(height: 6),
        const Text(
          'PNG, JPG, WEBP — يُفضل أبعاد 1200×400',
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
          child: const Icon(Icons.check_circle_rounded, color: AppColors.statGreen, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('$kb KB — جاهزة للرفع', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Reset Section ────────────────────────────────────────────────────────────
class _ResetSection extends StatelessWidget {
  final bool hasCustomBanner;
  final bool isUploading;

  const _ResetSection({required this.hasCustomBanner, required this.isUploading});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'حذف البانر المخصص والعودة إلى الصورة الافتراضية المدمجة في التطبيق.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: (hasCustomBanner && !isUploading)
              ? () => _confirmReset(context)
              : null,
          icon: const Icon(Icons.restore_rounded, size: 18),
          label: const Text('إعادة الضبط للصورة الافتراضية', style: TextStyle(fontWeight: FontWeight.bold)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.danger),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تأكيد إعادة الضبط', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('سيتم حذف البانر المخصص وسيظهر البانر الافتراضي في التطبيق.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<BannerCubit>().resetBanner();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('إعادة الضبط'),
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Container(height: 2, width: 40, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
