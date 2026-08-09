import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/university_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';
import '../cubit/course_cubit.dart';
import '../cubit/course_state.dart';
import '../cubit/university_cubit.dart';
import '../cubit/university_state.dart';
import '../cubit/course_content_cubit.dart';
import '../repository/course_content_repository.dart';
import 'course_content_screen.dart';
import 'course_students_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String _search = '';

  List<UniversityModel> _getUniversities(BuildContext context) {
    final uState = context.read<UniversityCubit>().state;
    if (uState is UniversityLoaded) return uState.universities;
    if (uState is UniversityActionInProgress) return uState.universities;
    return [];
  }

  void _showCourseForm({CourseModel? course}) {
    final universities = _getUniversities(context);

    bool isLocked = course?.isLocked ?? false;
    String selectedUniversityId =
        course?.universityId ??
        (universities.isNotEmpty ? universities.first.id : '');

    final nameController = TextEditingController(text: course?.title ?? '');
    final descController = TextEditingController(
      text: course?.description ?? '',
    );
    final categoryController = TextEditingController(
      text: course?.category ?? '',
    );
    final priceController = TextEditingController(
      text: course?.price.replaceAll(' ر.س', '') ?? '',
    );
    final salePriceController = TextEditingController(
      text: course?.salePrice?.replaceAll(' ر.س', '') ?? '',
    );

    Uint8List? selectedImage;
    Uint8List? selectedLogo;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => ModernDialog(
          title: course == null ? 'إضافة كورس جديد' : 'تعديل الكورس',
          onSave: () {
            final selectedUni = universities.firstWhere(
              (u) => u.id == selectedUniversityId,
              orElse: () => UniversityModel(id: '', name: '', courseCount: 0),
            );
            final price = priceController.text.trim().isNotEmpty
                ? '${priceController.text.trim()} ر.س'
                : '0 ر.س';
            final salePrice = salePriceController.text.trim().isNotEmpty
                ? '${salePriceController.text.trim()} ر.س'
                : null;
            final title = nameController.text.trim().isNotEmpty
                ? nameController.text.trim()
                : (course?.title ?? 'كورس جديد');
            final category = categoryController.text.trim().isNotEmpty
                ? categoryController.text.trim()
                : (course?.category ?? 'عام');

            final cubit = context.read<CourseCubit>();
            if (course == null) {
              cubit.add(
                CourseModel(
                  id: '',
                  title: title,
                  description: descController.text.trim(),
                  universityId: selectedUniversityId,
                  universityName: selectedUni.name,
                  category: category,
                  lessonCount: 0,
                  enrolledCount: 0,
                  isLocked: isLocked,
                  price: price,
                  salePrice: salePrice,
                  thumbnailUrl:
                      'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?w=800&q=80',
                ),
                imageBytes: selectedImage,
                logoBytes: selectedLogo,
              );
            } else {
              cubit.update(
                course.id,
                {
                  'title': title,
                  'description': descController.text.trim(),
                  'universityId': selectedUniversityId,
                  'universityName': selectedUni.name,
                  'category': category,
                  'price': price,
                  'salePrice': salePrice,
                  'isLocked': isLocked,
                },
                imageBytes: selectedImage,
                logoBytes: selectedLogo,
              );
            }
            Navigator.pop(dialogContext);
          },
          children: [
            CustomTextField(
              controller: nameController,
              label: 'اسم الكورس',
              hint: 'مثال: كورس الكيمياء العضوية',
              prefixIcon: Icons.menu_book_rounded,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: descController,
              label: 'وصف الكورس',
              hint: 'اكتب وصفاً مختصراً للكورس...',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: universities.isEmpty
                      ? const CustomTextField(
                          label: 'الجامعة',
                          hint: 'جارٍ التحميل...',
                        )
                      : DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: 'الجامعة',
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: const Icon(
                              Icons.account_balance_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          isExpanded: true,
                          initialValue: selectedUniversityId.isNotEmpty
                              ? selectedUniversityId
                              : null,
                          items: universities
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u.id,
                                  child: Text(
                                    u.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setDialogState(
                            () => selectedUniversityId =
                                v ?? selectedUniversityId,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: categoryController,
                    label: 'القسم / التصنيف',
                    hint: 'مثال: كيمياء',
                    prefixIcon: Icons.category_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: priceController,
                    label: 'السعر الأساسي',
                    hint: 'مثال: 200',
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: salePriceController,
                    label: 'السعر بعد الخصم',
                    hint: 'مثال: 150',
                    prefixIcon: Icons.local_offer_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FileUploadWidget(
              label: 'شعار الكورس  (Logo)',
              hint: '',
              icon: Icons.store_rounded,
              onFilesPicked: (files) {
                if (files.isNotEmpty) {
                  selectedLogo = files.first.bytes;
                } else {
                  selectedLogo = null;
                }
              },
            ),
            const SizedBox(height: 16),
            FileUploadWidget(
              label: 'صورة مصغرة للكورس (Thumbnail)',
              hint: '',
              icon: Icons.image_outlined,
              onFilesPicked: (files) {
                if (files.isNotEmpty) {
                  selectedImage = files.first.bytes;
                } else {
                  selectedImage = null;
                }
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'كورس مقفل',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'يجب على الطالب دفع الاشتراك للوصول للمحتوى',
              ),
              value: isLocked,
              onChanged: (v) => setDialogState(() => isLocked = v),
              activeThumbColor: AppColors.primary,
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      descController.dispose();
      categoryController.dispose();
      priceController.dispose();
      salePriceController.dispose();
    });
  }

  void _confirmDelete(CourseModel course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('هل أنت متأكد من حذف "${course.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<CourseCubit>().delete(course.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CourseCubit, CourseState>(
      builder: (context, state) {
        final all = state is CourseLoaded
            ? state.courses
            : state is CourseActionInProgress
            ? state.courses
            : <CourseModel>[];

        final filtered = _search.isEmpty
            ? all
            : all
                  .where(
                    (c) =>
                        c.title.contains(_search) ||
                        c.universityName.contains(_search),
                  )
                  .toList();

        final isLoading = state is CourseLoading;
        final isWorking = state is CourseActionInProgress;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الكورسات',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'إدارة المحتوى التعليمي، الفصول، والدروس',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: isWorking ? null : () => _showCourseForm(),
                  icon: isWorking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add_rounded, size: 20),
                  label: const Text(
                    'إضافة كورس',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Search bar
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    width: constraints.maxWidth < 500
                        ? 500
                        : constraints.maxWidth,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withValues(
                              alpha: 0.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            decoration: const InputDecoration(
                              hintText: 'ابحث عن كورس بالاسم أو الجامعة...',
                              border: InputBorder.none,
                              isDense: true,
                            ),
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

            // Error
            if (state is CourseError)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    state.message,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              ),

            // Grid
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                      padding: const EdgeInsets.only(bottom: 32),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 450,
                            crossAxisSpacing: 24,
                            mainAxisSpacing: 24,
                            mainAxisExtent: 400,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final c = filtered[index];
                        return _PremiumCourseCard(
                          course: c,
                          onEdit: () => _showCourseForm(course: c),
                          onDelete: () => _confirmDelete(c),
                          onManageContent: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider(
                                create: (_) => CourseContentCubit(
                                  repository: CourseContentRepository(),
                                  courseId: c.id,
                                ),
                                child: CourseContentScreen(
                                  courseId: c.id,
                                  courseTitle: c.title,
                                ),
                              ),
                            ),
                          ),
                          onViewStudents: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CourseStudentsScreen(
                                courseId: c.id,
                                courseTitle: c.title,
                                courseThumbnail: c.thumbnailUrl,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.play_lesson_rounded,
              size: 64,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا توجد كورسات مطابقة',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumCourseCard extends StatefulWidget {
  final CourseModel course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onManageContent;
  final VoidCallback onViewStudents;

  const _PremiumCourseCard({
    required this.course,
    required this.onEdit,
    required this.onDelete,
    required this.onManageContent,
    required this.onViewStudents,
  });

  @override
  State<_PremiumCourseCard> createState() => _PremiumCourseCardState();
}

class _PremiumCourseCardState extends State<_PremiumCourseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.course;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _hovered ? -8.0 : 0.0, 0.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovered
                ? AppColors.primary.withValues(alpha: 0.3)
                : AppColors.border,
            width: _hovered ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: _hovered ? 20 : 10,
              offset: Offset(0, _hovered ? 10 : 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thumbnail
            SizedBox(
              height: 160,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  c.thumbnailUrl != null
                      ? Image.network(
                          c.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: AppColors.primaryLight.withValues(
                              alpha: 0.5,
                            ),
                            child: const Icon(
                              Icons.image_rounded,
                              size: 48,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.primaryLight.withValues(alpha: 0.5),
                          child: const Icon(
                            Icons.image_rounded,
                            size: 48,
                            color: AppColors.primary,
                          ),
                        ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        c.category,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: c.isLocked
                            ? AppColors.danger
                            : AppColors.statGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            c.isLocked
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            c.isLocked ? 'مقفل' : 'مفتوح',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance_rounded,
                          size: 14,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          c.universityName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildStat(
                          Icons.people_alt_rounded,
                          '${c.enrolledCount} طالب',
                          AppColors.statBlue,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'السعر:',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          Row(
                            children: [
                              if (c.salePrice != null) ...[
                                Text(
                                  c.price,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                  textDirection: TextDirection.ltr,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  c.salePrice!,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                  textDirection: TextDirection.ltr,
                                ),
                              ] else
                                Text(
                                  c.price,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                  textDirection: TextDirection.ltr,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Footer Actions
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
                color: AppColors.background,
              ),
              child: Row(
                children: [
                  Tooltip(
                    message: 'تعديل بيانات الكورس',
                    child: InkWell(
                      onTap: widget.onEdit,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        child: Icon(
                          Icons.settings_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: AppColors.border),
                  Tooltip(
                    message: 'حذف الكورس',
                    child: InkWell(
                      onTap: widget.onDelete,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        child: Icon(
                          Icons.delete_rounded,
                          color: AppColors.danger,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: AppColors.border),
                  Expanded(
                    flex: 2,
                    child: InkWell(
                      onTap: widget.onViewStudents,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_alt_rounded,
                              size: 16,
                              color: AppColors.statGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'الطلاب',
                              style: TextStyle(
                                color: AppColors.statGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: AppColors.border),
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      onTap: widget.onManageContent,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.edit_document,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'إدارة المحتوى',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: _hovered
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
