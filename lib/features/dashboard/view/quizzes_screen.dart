import 'package:flutter/material.dart';
import '../../../core/data/mock_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import 'quiz_questions_screen.dart';

class QuizzesScreen extends StatefulWidget {
  const QuizzesScreen({super.key});

  @override
  State<QuizzesScreen> createState() => _QuizzesScreenState();
}

class _QuizzesScreenState extends State<QuizzesScreen> {
  // Delegate to MockStore so CourseContentScreen always sees the latest list.
  List<Map<String, dynamic>> get _quizzes => MockStore.quizzes;
  List<Map<String, String>> get _availableLessons => MockStore.lessons;

  void _showQuizForm({bool isEdit = false, Map<String, dynamic>? quiz}) {
    final titleController = TextEditingController(
      text: isEdit && quiz != null ? quiz['title'] : '',
    );
    final durationController = TextEditingController(
      text: isEdit && quiz != null ? '${quiz['duration']}' : '',
    );

    // Lesson selector state — pre-fill when editing
    String? selectedLessonId = isEdit && quiz != null
        ? quiz['lessonId'] as String?
        : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => ModernDialog(
          title: isEdit ? 'تعديل الاختبار' : 'إضافة اختبار جديد',
          onSave: () {
            final lesson = _availableLessons.firstWhere(
              (l) => l['id'] == selectedLessonId,
              orElse: () => const {'id': '', 'title': '', 'course': ''},
            );

            if (!isEdit) {
              setState(() {
                MockStore.quizzes.insert(0, {
                  'id': DateTime.now().millisecondsSinceEpoch.toString(),
                  'title': titleController.text.trim().isEmpty
                      ? 'اختبار جديد'
                      : titleController.text.trim(),
                  'duration':
                      int.tryParse(durationController.text.trim()) ?? 15,
                  'questionsCount': 0,
                  'lessonId': selectedLessonId ?? '',
                  'lesson': lesson['title'] ?? '',
                  'course': lesson['course'] ?? '',
                  'color': AppColors.statTeal,
                });
              });
            } else if (quiz != null) {
              setState(() {
                quiz['title'] = titleController.text.trim().isEmpty
                    ? quiz['title']
                    : titleController.text.trim();
                quiz['duration'] =
                    int.tryParse(durationController.text.trim()) ??
                    quiz['duration'];
                quiz['lessonId'] = selectedLessonId ?? quiz['lessonId'];
                quiz['lesson'] = lesson['title'] ?? quiz['lesson'];
                quiz['course'] = lesson['course'] ?? quiz['course'];
              });
            }
            Navigator.pop(context);
          },
          children: [
            // Quiz title
            CustomTextField(
              controller: titleController,
              label: 'عنوان الاختبار',
              hint: 'مثال: اختبار الهيدروكربونات',
              prefixIcon: Icons.quiz_outlined,
              isRequired: true,
            ),
            const SizedBox(height: 16),

            // Duration
            CustomTextField(
              controller: durationController,
              label: 'مدة الاختبار (بالدقائق)',
              hint: '15',
              prefixIcon: Icons.timer_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            // Lesson selector — sets lessonId properly so QuizModel.lessonId is valid
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'الدرس المرتبط',
                hintText: 'اختر الدرس الذي ينتمي إليه الاختبار',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(
                  Icons.play_lesson_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
              initialValue: selectedLessonId,
              items: _availableLessons
                  .map(
                    (l) => DropdownMenuItem(
                      value: l['id'],
                      child: Text('${l['title']} — ${l['course']}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setDialogState(() => selectedLessonId = v),
            ),
          ],
        ),
      ),
    ).then((_) {
      titleController.dispose();
      durationController.dispose();
    });
  }

  void _confirmDelete(String id, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('هل أنت متأكد من حذف "$title"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => MockStore.quizzes.removeWhere((q) => q['id'] == id));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ───────────────────────────────────────────────────────────
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الاختبارات',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'إدارة الاختبارات المرتبطة بدروس الكورسات',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showQuizForm(),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text(
                'اختبار جديد',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        // ── Quiz Grid ────────────────────────────────────────────────────────
        GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 360,
            mainAxisExtent: 210,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: _quizzes.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final q = _quizzes[index];
            return _QuizCard(
              quiz: q,
              onEdit: () => _showQuizForm(isEdit: true, quiz: q),
              onDelete: () => _confirmDelete(q['id'], q['title']),
              onManageQuestions: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizQuestionsScreen(quizTitle: q['title']),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ── Quiz Card ─────────────────────────────────────────────────────────────────
class _QuizCard extends StatefulWidget {
  final Map<String, dynamic> quiz;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onManageQuestions;

  const _QuizCard({
    required this.quiz,
    required this.onEdit,
    required this.onDelete,
    required this.onManageQuestions,
  });

  @override
  State<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<_QuizCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.quiz;
    final color = q['color'] as Color;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      // No outer GestureDetector — the "الأسئلة" button is the single clear CTA.
      // This removes the ambiguous "click anywhere on card" vs "click the button" conflict.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered ? color.withValues(alpha: 0.4) : AppColors.border,
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? color.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: _hovered ? 20 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top: icon + edit/delete ──
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.2),
                          color.withValues(alpha: 0.06),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.quiz_rounded, color: color, size: 22),
                  ),
                  const Spacer(),
                  _iconAction(
                    Icons.edit_outlined,
                    AppColors.statBlue,
                    widget.onEdit,
                    'تعديل',
                  ),
                  const SizedBox(width: 4),
                  _iconAction(
                    Icons.delete_outline_rounded,
                    AppColors.danger,
                    widget.onDelete,
                    'حذف',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── Title ──
              Text(
                q['title'],
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),

              // ── Linked lesson ──
              Row(
                children: [
                  const Icon(
                    Icons.play_lesson_outlined,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      q['lesson'] as String? ?? '—',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // ── Meta chips + manage button ──
              Row(
                children: [
                  _chip(
                    '${q['questionsCount']} سؤال',
                    Icons.help_outline_rounded,
                    color,
                  ),
                  const SizedBox(width: 8),
                  _chip(
                    '${q['duration']} دقيقة',
                    Icons.timer_outlined,
                    AppColors.statOrange,
                  ),
                  const Spacer(),
                  // Single clear CTA — no duplicate GestureDetector on parent
                  GestureDetector(
                    onTap: widget.onManageQuestions,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: color.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.list_alt_rounded, size: 14, color: color),
                          const SizedBox(width: 6),
                          Text(
                            'الأسئلة',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconAction(
    IconData icon,
    Color color,
    VoidCallback onTap,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
      ),
    );
  }
}
