import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';
import 'course_content_screen.dart';
import 'course_students_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String _search = '';

  final List<Map<String, dynamic>> _courses = [
    {
      'id': 'c1',
      'title': 'كورس الكيمياء العضوية - الجزء الأول',
      'description': 'شرح شامل لمنهج الكيمياء العضوية',
      'thumbnailUrl':
          'https://images.unsplash.com/photo-1603126857599-f6e157826815?w=500&q=80',
      'universityId': 'uni_1',
      'universityName': 'جامعة الملك سعود',
      'category': 'كيمياء',
      'lessonCount': 12,
      'enrolledCount': 150,
      'isLocked': false,
      'hasAccess': false,
      'price': '200 ر.س',
      'salePrice': '150 ر.س',
    },
    {
      'id': 'c2',
      'title': 'أساسيات الفيزياء الحديثة',
      'description': 'مقدمة في الفيزياء الحديثة وتطبيقاتها',
      'thumbnailUrl':
          'https://images.unsplash.com/photo-1636466497217-26a8cbeaf0aa?w=500&q=80',
      'universityId': 'uni_2',
      'universityName': 'جامعة الملك عبدالعزيز',
      'category': 'فيزياء',
      'lessonCount': 8,
      'enrolledCount': 85,
      'isLocked': true,
      'hasAccess': false,
      'price': '150 ر.س',
    },
  ];

  void _showCourseForm({Map<String, dynamic>? course}) {
    bool isLocked = course?['isLocked'] ?? false;
    String selectedUniversity = course?['universityId'] ?? 'uni_1';
    final TextEditingController nameController = TextEditingController(
      text: course?['title'] ?? '',
    );
    final TextEditingController categoryController = TextEditingController(
      text: course?['category'] ?? '',
    );
    final TextEditingController priceController = TextEditingController(
      text: course?['price']?.replaceAll(' ر.س', '') ?? '',
    );
    final TextEditingController salePriceController = TextEditingController(
      text: course?['salePrice']?.replaceAll(' ر.س', '') ?? '',
    );

    String getUniversityName(String id) {
      if (id == 'uni_1') return 'جامعة الملك سعود';
      if (id == 'uni_2') return 'جامعة الملك عبدالعزيز';
      return 'جامعة أخرى';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => ModernDialog(
          title: course == null ? 'إضافة كورس جديد' : 'تعديل الكورس',
          onSave: () {
            if (course == null) {
              setState(() {
                _courses.insert(0, {
                  'id': 'c_${DateTime.now().millisecondsSinceEpoch}',
                  'title': nameController.text.isNotEmpty
                      ? nameController.text
                      : 'كورس جديد',
                  'universityId': selectedUniversity,
                  'universityName': getUniversityName(selectedUniversity),
                  'category': categoryController.text.isNotEmpty
                      ? categoryController.text
                      : 'عام',
                  'price':
                      '${priceController.text.isNotEmpty ? priceController.text : "0"} ر.س',
                  'salePrice': salePriceController.text.isNotEmpty
                      ? '${salePriceController.text} ر.س'
                      : null,
                  'enrolledCount': 0,
                  'thumbnailUrl':
                      'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80',
                  'isLocked': isLocked,
                });
              });
            } else {
              setState(() {
                course['title'] = nameController.text.isNotEmpty
                    ? nameController.text
                    : course['title'];
                course['category'] = categoryController.text.isNotEmpty
                    ? categoryController.text
                    : course['category'];
                course['price'] =
                    '${priceController.text.isNotEmpty ? priceController.text : "0"} ر.س';
                course['salePrice'] = salePriceController.text.isNotEmpty
                    ? '${salePriceController.text} ر.س'
                    : null;
                course['isLocked'] = isLocked;
                course['universityId'] = selectedUniversity;
                course['universityName'] = getUniversityName(
                  selectedUniversity,
                );
              });
            }
            Navigator.pop(context);
          },
          children: [
            CustomTextField(
              controller: nameController,
              label: 'اسم الكورس',
              hint: 'مثال: كورس الكيمياء العضوية',
              prefixIcon: Icons.menu_book_rounded,
            ),
            const SizedBox(height: 16),
            const CustomTextField(
              label: 'وصف الكورس',
              hint: 'اكتب وصفاً مختصراً للكورس...',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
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
                    initialValue: selectedUniversity,
                    items: const [
                      DropdownMenuItem(
                        value: 'uni_1',
                        child: Text(
                          'جامعة الملك سعود',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'uni_2',
                        child: Text(
                          'جامعة الملك عبدالعزيز',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => selectedUniversity = v!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: categoryController,
                    label: 'القسم / التصنيف',
                    hint: 'مثال: طب عام',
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
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: salePriceController,
                    label: 'السعر بعد الخصم',
                    hint: 'مثال: 150',
                    prefixIcon: Icons.local_offer_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const FileUploadWidget(
              label: 'صورة مصغرة للكورس (Thumbnail)',
              hint: 'قم برفع صورة تعبر عن الكورس',
              icon: Icons.image_outlined,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _courses
        .where(
          (c) =>
              _search.isEmpty ||
              (c['title'] as String).contains(_search) ||
              (c['universityName'] as String).contains(_search),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Modern Header ───────────────────────────────────────────────────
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
              onPressed: () => _showCourseForm(),
              icon: const Icon(Icons.add_rounded, size: 20),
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

        // ── Toolbar ──────────────────────────────────────────────────────────
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                width: constraints.maxWidth < 500 ? 500 : constraints.maxWidth,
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
                        color: AppColors.primaryLight.withValues(alpha: 0.5),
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
                    Container(
                      width: 1,
                      height: 30,
                      color: AppColors.border,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.filter_list_rounded,
                        color: AppColors.textSecondary,
                      ),
                      label: const Text(
                        'تصفية',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        // ── Grid View ────────────────────────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  padding: const EdgeInsets.only(bottom: 32),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 450,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    mainAxisExtent: 400, // Fixed height to prevent stretching
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _PremiumCourseCard(
                      course: filtered[index],
                      onEdit: () => _showCourseForm(course: filtered[index]),
                      onManageContent: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CourseContentScreen(
                              courseTitle: filtered[index]['title'],
                            ),
                          ),
                        );
                      },
                      onViewStudents: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CourseStudentsScreen(
                              courseId: filtered[index]['id'],
                              courseTitle: filtered[index]['title'],
                              courseThumbnail: filtered[index]['thumbnailUrl'],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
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
  final Map<String, dynamic> course;
  final VoidCallback onEdit;
  final VoidCallback onManageContent;
  final VoidCallback onViewStudents;

  const _PremiumCourseCard({
    required this.course,
    required this.onEdit,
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
            // ── Thumbnail Header ──
            SizedBox(
              height: 160,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    c['thumbnailUrl'],
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.primaryLight.withValues(alpha: 0.5),
                      child: const Icon(
                        Icons.image_rounded,
                        size: 48,
                        color: AppColors.primary,
                      ),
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
                        c['category'],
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
                        color: c['isLocked']
                            ? AppColors.danger
                            : AppColors.statGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            c['isLocked']
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            c['isLocked'] ? 'مقفل' : 'مفتوح',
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
                          c['universityName'],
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

            // ── Content ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c['title'],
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStat(
                          Icons.people_alt_rounded,
                          '${c['enrolledCount']} طالب',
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
                              if (c['salePrice'] != null) ...[
                                Text(
                                  c['price'],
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
                                  c['salePrice'],
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                  textDirection: TextDirection.ltr,
                                ),
                              ] else
                                Text(
                                  c['price'],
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

            // ── Footer Actions ──
            Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
                color: AppColors.background,
              ),
              child: Row(
                children: [
                  // Settings
                  Tooltip(
                    message: 'تعديل بيانات الكورس',
                    child: InkWell(
                      onTap: widget.onEdit,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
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
                  // Students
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
                  // Manage Content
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
