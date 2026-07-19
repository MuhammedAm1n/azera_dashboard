import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';

class QuizQuestionsScreen extends StatefulWidget {
  final String quizTitle;
  const QuizQuestionsScreen({super.key, required this.quizTitle});

  @override
  State<QuizQuestionsScreen> createState() => _QuizQuestionsScreenState();
}

class _QuizQuestionsScreenState extends State<QuizQuestionsScreen> {
  final List<Map<String, dynamic>> _questions = [
    {
      'id': 'q1',
      'text': 'أي من العناصر التالية يعتبر هالوجين؟',
      'options': ['الفلور', 'الصوديوم', 'الحديد', 'النيون'],
      'correctIndex': 0,
      'imageUrl': null,
    },
    {
      'id': 'q2',
      'text': 'ما هي الصيغة الكيميائية للميثان؟',
      'options': ['CH₃', 'C₂H₆', 'CH₄', 'CO₂'],
      'correctIndex': 2,
      'imageUrl': null,
    },
    {
      'id': 'q3',
      'text': 'أيّ من الروابط التالية أقوى؟',
      'options': ['الرابطة الأيونية', 'الرابطة التساهمية', 'رابطة الهيدروجين', 'قوى فان دير فالس'],
      'correctIndex': 1,
      'imageUrl': null,
    },
  ];

  // ─── Question Form ────────────────────────────────────────────────────────────
  void _showQuestionForm({Map<String, dynamic>? question}) {
    int selectedCorrect = question?['correctIndex'] ?? 0;
    final TextEditingController textController = TextEditingController(text: question?['text'] ?? '');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => ModernDialog(
          title: question == null ? 'إضافة سؤال جديد' : 'تعديل السؤال',
          onSave: () {
             if (question == null) {
               setState(() {
                 _questions.add({
                   'id': DateTime.now().millisecondsSinceEpoch.toString(),
                   'text': textController.text.isNotEmpty ? textController.text : 'سؤال جديد',
                   'options': ['خيار 1', 'خيار 2', 'خيار 3', 'خيار 4'],
                   'correctIndex': selectedCorrect,
                   'imageUrl': null,
                 });
               });
             } else {
               setState(() {
                 question['text'] = textController.text.isNotEmpty ? textController.text : question['text'];
                 question['correctIndex'] = selectedCorrect;
               });
             }
             Navigator.pop(context);
          },
          width: 620,
          children: [
            CustomTextField(
              controller: textController,
              label: 'نص السؤال',
              hint: 'اكتب السؤال بوضوح...',
              maxLines: 2,
              isRequired: true,
            ),
            const SizedBox(height: 16),
            const FileUploadWidget(
              label: 'صورة توضيحية (اختياري)',
              hint: 'أضف صورة مرتبطة بالسؤال',
              icon: Icons.image_outlined,
            ),
            const SizedBox(height: 20),
            // Section divider
            Row(
              children: [
                const Icon(Icons.list_alt_rounded, size: 15, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text('الخيارات', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
                const SizedBox(width: 10),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'اضغط على الدائرة لتحديد الإجابة الصحيحة',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            ...List.generate(4, (i) {
              final isCorrect = selectedCorrect == i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Correct answer toggle
                    GestureDetector(
                      onTap: () => setDialogState(() => selectedCorrect = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: isCorrect ? AppColors.statGreen.withValues(alpha: 0.12) : AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCorrect ? AppColors.statGreen : AppColors.border,
                            width: isCorrect ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: isCorrect
                              ? const Icon(Icons.check_rounded, color: AppColors.statGreen, size: 18)
                              : Text(
                                  String.fromCharCode(65 + i),
                                  style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'الخيار ${String.fromCharCode(65 + i)}${isCorrect ? " ✓ (الإجابة الصحيحة)" : ""}',
                        hint: 'نص الخيار...',
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ─── Delete ────────────────────────────────────────────────────────────────
  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('حذف السؤال', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('هل أنت متأكد من حذف هذا السؤال؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _questions.removeWhere((q) => q['id'] == id));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('أسئلة الاختبار', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
            Text(widget.quizTitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 8, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              onPressed: () => _showQuestionForm(),
              icon: const Icon(Icons.add, size: 17),
              label: const Text('سؤال جديد', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: _questions.isEmpty
          ? _buildEmptyState()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ListView.builder(
                  padding: const EdgeInsets.all(28),
                  itemCount: _questions.length,
                  itemBuilder: (context, i) => _QuestionCard(
                    question: _questions[i],
                    number: i + 1,
                    onEdit: () => _showQuestionForm(question: _questions[i]),
                    onDelete: () => _confirmDelete(_questions[i]['id']),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: const Icon(Icons.quiz_outlined, size: 56, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          const Text('لا توجد أسئلة بعد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('أضف السؤال الأول لهذا الاختبار', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showQuestionForm(),
            icon: const Icon(Icons.add),
            label: const Text('إضافة سؤال'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Question Card ──────────────────────────────────────────────────────────────
class _QuestionCard extends StatelessWidget {
  final Map<String, dynamic> question;
  final int number;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _QuestionCard({
    required this.question,
    required this.number,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final options = question['options'] as List<String>;
    final correctIndex = question['correctIndex'] as int;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Number bubble
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('$number', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    question['text'],
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.4),
                  ),
                ),
                // Actions
                _iconBtn(Icons.edit_outlined, AppColors.statBlue, onEdit, 'تعديل'),
                _iconBtn(Icons.delete_outline_rounded, AppColors.danger, onDelete, 'حذف'),
              ],
            ),
          ),

          // Options
          Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 450,
                mainAxisExtent: 48,
                crossAxisSpacing: 16,
                mainAxisSpacing: 12,
              ),
              itemCount: options.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, i) {
                final isCorrect = i == correctIndex;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isCorrect ? AppColors.statGreen.withValues(alpha: 0.1) : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCorrect ? AppColors.statGreen : AppColors.border,
                      width: isCorrect ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isCorrect ? AppColors.statGreen : AppColors.border,
                          shape: BoxShape.circle,
                        ),
                        child: isCorrect
                            ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
                            : Text(
                                String.fromCharCode(65 + i),
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          options[i],
                          style: TextStyle(
                            fontSize: 14,
                            color: isCorrect ? AppColors.statGreen : AppColors.textPrimary,
                            fontWeight: isCorrect ? FontWeight.w700 : FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 17),
        ),
      ),
    );
  }
}
