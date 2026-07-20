import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';

class UniversitiesScreen extends StatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  State<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends State<UniversitiesScreen> {
  String _search = '';

  // Adapted to match UniversityModel
  final List<Map<String, dynamic>> _universities = [
    {
      'id': 'uni_1',
      'name': 'جامعة الملك سعود',
      'courseCount': 42,
      'logoUrl':
          'https://images.unsplash.com/photo-1541339907198-e08756dedf3f?w=400&q=80',
    },
    {
      'id': 'uni_2',
      'name': 'جامعة الملك عبدالعزيز',
      'courseCount': 28,
      'logoUrl':
          'https://images.unsplash.com/photo-1562774053-701939374585?w=400&q=80',
    },
    {
      'id': 'uni_3',
      'name': 'جامعة الملك فهد للبترول والمعادن',
      'courseCount': 15,
      'logoUrl':
          'https://images.unsplash.com/photo-1498243691581-b145c3f54a5a?w=400&q=80',
    },
  ];

  void _showUniversityForm({Map<String, dynamic>? university}) {
    final TextEditingController nameController = TextEditingController(
      text: university?['name'] ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => ModernDialog(
        title: university == null ? 'إضافة جامعة جديدة' : 'تعديل الجامعة',
        onSave: () {
          if (university == null) {
            setState(() {
              _universities.insert(0, {
                'id': 'u_${DateTime.now().millisecondsSinceEpoch}',
                'name': nameController.text.isNotEmpty
                    ? nameController.text
                    : 'جامعة جديدة',
                'logoUrl':
                    'https://ui-avatars.com/api/?name=${Uri.encodeComponent(nameController.text.isNotEmpty ? nameController.text : 'U')}&background=random',
                'students': 0,
                'courses': 0,
              });
            });
          } else {
            setState(() {
              university['name'] = nameController.text.isNotEmpty
                  ? nameController.text
                  : university['name'];
            });
          }
          Navigator.pop(context);
        },
        children: [
          CustomTextField(
            controller: nameController,
            label: 'اسم الجامعة',
            hint: 'مثال: جامعة الملك سعود',
            prefixIcon: Icons.account_balance_rounded,
          ),
          const SizedBox(height: 16),
          const FileUploadWidget(
            label: 'شعار الجامعة (Logo)',
            hint: 'قم برفع صورة الشعار',
            icon: Icons.image_rounded,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _universities
        .where(
          (u) => _search.isEmpty || (u['name'] as String).contains(_search),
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
                  'الجامعات',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'إدارة الجامعات والمؤسسات التعليمية الشريكة',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showUniversityForm(),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'إضافة جامعة',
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

        // ── Search Bar ───────────────────────────────────────────────────────
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                width: constraints.maxWidth < 450 ? 450 : constraints.maxWidth,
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
                          hintText: 'ابحث عن جامعة...',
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

        // ── Grid View ────────────────────────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.account_balance_rounded,
                        size: 64,
                        color: AppColors.textMuted.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'لا توجد جامعات مطابقة',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _UniversityPremiumCard extends StatefulWidget {
  final Map<String, dynamic> university;
  final VoidCallback onEdit;

  const _UniversityPremiumCard({
    required this.university,
    required this.onEdit,
  });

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
            // ── Image Header ──
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    u['logoUrl'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.primaryLight.withValues(alpha: 0.5),
                      child: const Icon(
                        Icons.account_balance_rounded,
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
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 16,
                    left: 16,
                    child: Text(
                      u['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_hovered)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: widget.onEdit,
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.edit_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // ── Footer ──
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'إجمالي الكورسات',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${u['courseCount']} كورس',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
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
