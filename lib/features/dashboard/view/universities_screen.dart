import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/university_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';
import '../cubit/university_cubit.dart';
import '../cubit/university_state.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  String _search = '';

  void _showUniversityForm({UniversityModel? university}) {
    final nameController = TextEditingController(text: university?.name ?? '');

    Uint8List? selectedImage;

    showDialog(
      context: context,
      builder: (dialogContext) => ModernDialog(
        title: university == null ? 'إضافة جامعة جديدة' : 'تعديل الجامعة',
        onSave: () {
          final name = nameController.text.trim();
          if (name.isEmpty) return;

          final cubit = context.read<UniversityCubit>();
          if (university == null) {
            cubit.add(
              UniversityModel(
                id: '',
                name: name,
                logoUrl: 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=random', // Placeholder if no image provided
                courseCount: 0,
              ),
              imageBytes: selectedImage,
            );
          } else {
            cubit.update(university.id, {'name': name}, imageBytes: selectedImage);
          }
          Navigator.pop(dialogContext);
        },
        children: [
          CustomTextField(
            controller: nameController,
            label: 'اسم الجامعة',
            hint: 'مثال: جامعة الملك سعود',
            prefixIcon: Icons.account_balance_rounded,
            isRequired: true,
          ),
          const SizedBox(height: 16),
          FileUploadWidget(
            label: 'شعار الجامعة (Logo)',
            hint: 'قم برفع صورة الشعار',
            icon: Icons.image_rounded,
            onFilesPicked: (files) {
              if (files.isNotEmpty) {
                selectedImage = files.first.bytes;
              } else {
                selectedImage = null;
              }
            },
          ),
        ],
      ),
    ).then((_) => nameController.dispose());
  }

  void _confirmDelete(UniversityModel u) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف "${u.name}"؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<UniversityCubit>().delete(u.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UniversityCubit, UniversityState>(
      builder: (context, state) {
        final all = state is UniversityLoaded
            ? state.universities
            : state is UniversityActionInProgress
                ? state.universities
                : <UniversityModel>[];

        final filtered = _search.isEmpty
            ? all
            : all.where((u) => u.name.contains(_search)).toList();

        final isLoading = state is UniversityLoading;
        final isWorking = state is UniversityActionInProgress;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────────────────
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الجامعات', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                    const SizedBox(height: 8),
                    Text('إدارة الجامعات والمؤسسات التعليمية الشريكة', style: TextStyle(fontSize: 15, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: isWorking ? null : () => _showUniversityForm(),
                  icon: isWorking
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.add_rounded, size: 20),
                  label: const Text('إضافة جامعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ── Search Bar ──────────────────────────────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    width: constraints.maxWidth < 450 ? 450 : constraints.maxWidth,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 15, offset: const Offset(0, 5))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.primaryLight.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.search_rounded, color: AppColors.primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            decoration: const InputDecoration(hintText: 'ابحث عن جامعة...', border: InputBorder.none, isDense: true),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // ── Error Banner ────────────────────────────────────────────────────
            if (state is UniversityError)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.danger.withValues(alpha: 0.2))),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                      const SizedBox(width: 8),
                      Text(state.message, style: const TextStyle(color: AppColors.danger)),
                    ],
                  ),
                ),
              ),

            // ── Grid ────────────────────────────────────────────────────────────
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.account_balance_rounded, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)),
                              const SizedBox(height: 16),
                              const Text('لا توجد جامعات مطابقة', style: TextStyle(color: AppColors.textSecondary, fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.only(bottom: 32),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 400,
                            crossAxisSpacing: 24,
                            mainAxisSpacing: 24,
                            mainAxisExtent: 280,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final u = filtered[index];
                            return _UniversityPremiumCard(
                              university: u,
                              onEdit: () => _showUniversityForm(university: u),
                              onDelete: () => _confirmDelete(u),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _UniversityPremiumCard extends StatefulWidget {
  final UniversityModel university;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _UniversityPremiumCard({required this.university, required this.onEdit, required this.onDelete});

  @override
  State<_UniversityPremiumCard> createState() => _UniversityPremiumCardState();
}

class _UniversityPremiumCardState extends State<_UniversityPremiumCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.university;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _hovered ? -6.0 : 0.0, 0.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _hovered ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border, width: _hovered ? 2 : 1),
          boxShadow: [
            BoxShadow(
              color: _hovered ? AppColors.primary.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.03),
              blurRadius: _hovered ? 20 : 10,
              offset: Offset(0, _hovered ? 10 : 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Header
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  u.logoUrl != null
                      ? Image.network(u.logoUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(color: AppColors.primaryLight.withValues(alpha: 0.5), child: const Icon(Icons.account_balance_rounded, size: 48, color: AppColors.primary)))
                      : Container(color: AppColors.primaryLight.withValues(alpha: 0.5), child: const Icon(Icons.account_balance_rounded, size: 48, color: AppColors.primary)),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12, right: 16, left: 16,
                    child: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (_hovered)
                    Positioned(
                      top: 12, left: 12,
                      child: Row(
                        children: [
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: widget.onEdit,
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(padding: EdgeInsets.all(8.0), child: Icon(Icons.edit_rounded, size: 18, color: AppColors.primary)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: widget.onDelete,
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(padding: EdgeInsets.all(8.0), child: Icon(Icons.delete_rounded, size: 18, color: AppColors.danger)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Footer
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.primaryLight.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('إجمالي الكورسات', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('${u.courseCount} كورس', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
