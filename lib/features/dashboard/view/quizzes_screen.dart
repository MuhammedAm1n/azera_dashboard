import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/quiz_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'quiz_questions_screen.dart';

class QuizzesScreen extends StatefulWidget {
  const QuizzesScreen({super.key});

  @override
  State<QuizzesScreen> createState() => _QuizzesScreenState();
}

class _QuizzesScreenState extends State<QuizzesScreen> {
  void _showQuizForm({bool isEdit = false, QuizModel? quiz}) {
    final titleController = TextEditingController(
      text: isEdit && quiz != null ? quiz.title : '',
    );
    final durationMinutesController = TextEditingController(
      text: isEdit && quiz != null ? '${quiz.durationMinutes}' : '',
    );

    final cubit = context.read<QuizCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (stateContext, setDialogState) => ModernDialog(
          title: isEdit ? 'تعديل الاختبار' : 'إضافة اختبار جديد',
          onSave: () {
            final title = titleController.text.trim();
            final durationMinutes = int.tryParse(durationMinutesController.text.trim()) ?? 15;
            
            if (title.isEmpty) return;

            if (!isEdit) {
              cubit.addQuiz(QuizModel(
                id: '',
                title: title,
                durationMinutes: durationMinutes,
                questionsCount: 0,
              ));
            } else if (quiz != null) {
              cubit.updateQuiz(quiz.id, {
                'title': title,
                'durationMinutes': durationMinutes,
              });
            }
            Navigator.pop(dialogContext);
          },
          children: [
            CustomTextField(
              controller: titleController,
              label: 'عنوان الاختبار',
              hint: 'مثال: اختبار الهيدروكربونات',
              prefixIcon: Icons.quiz_outlined,
              isRequired: true,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: durationMinutesController,
              label: 'مدة الاختبار (بالدقائق)',
              hint: '15',
              prefixIcon: Icons.timer_outlined,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    ).then((_) {
      titleController.dispose();
      durationMinutesController.dispose();
    });
  }

  void _confirmDelete(String id, String title) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text('هل أنت متأكد من حذف "$title"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<QuizCubit>().deleteQuiz(id);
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
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        final quizzes = state is QuizLoaded
            ? state.quizzes
            : state is QuizActionInProgress
                ? state.quizzes
                : <QuizModel>[];

        final isLoading = state is QuizLoading;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                      'إدارة الاختبارات والأسئلة الخاصة بها',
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
            
            if (state is QuizError)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(state.message, style: const TextStyle(color: AppColors.danger)),
              ),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (quizzes.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('لا توجد اختبارات. قم بإضافة اختبار جديد.',
                      style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
                ),
              )
            else
              GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 360,
                  mainAxisExtent: 210,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: quizzes.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final q = quizzes[index];
                  return _QuizCard(
                    quiz: q,
                    onEdit: () => _showQuizForm(isEdit: true, quiz: q),
                    onDelete: () => _confirmDelete(q.id, q.title),
                    onManageQuestions: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizQuestionsScreen(quizId: q.id, quizTitle: q.title),
                      ),
                    ),
                  );
                },
              ),
          ],
        ));
      },
    );
  }
}

class _QuizCard extends StatefulWidget {
  final QuizModel quiz;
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
    const color = AppColors.statTeal;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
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
                    child: const Icon(Icons.quiz_rounded, color: color, size: 22),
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
              Text(
                q.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  _chip(
                    '${q.questionsCount} سؤال',
                    Icons.help_outline_rounded,
                    color,
                  ),
                  const SizedBox(width: 8),
                  _chip(
                    '${q.durationMinutes} دقيقة',
                    Icons.timer_outlined,
                    AppColors.statOrange,
                  ),
                  const Spacer(),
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
                      child: const Row(
                        children: [
                          Icon(Icons.list_alt_rounded, size: 14, color: color),
                          SizedBox(width: 6),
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
