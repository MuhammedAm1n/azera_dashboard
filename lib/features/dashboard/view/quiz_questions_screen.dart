import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/models/quiz_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';
import '../cubit/quiz_questions_cubit.dart';
import '../repository/quiz_repository.dart';

String _optId(int i) => 'opt_${String.fromCharCode(97 + i)}';

List<AnswerOption> _blankOptions() => List.generate(
  4,
  (i) =>
      AnswerOption(id: _optId(i), label: String.fromCharCode(65 + i), text: ''),
);

class QuizQuestionsScreen extends StatelessWidget {
  final String quizId;
  final String quizTitle;

  const QuizQuestionsScreen({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          QuizQuestionsCubit(repository: QuizRepository(), quizId: quizId),
      child: _QuizQuestionsView(quizId: quizId, quizTitle: quizTitle),
    );
  }
}

class _QuizQuestionsView extends StatefulWidget {
  final String quizId;
  final String quizTitle;
  const _QuizQuestionsView({required this.quizId, required this.quizTitle});

  @override
  State<_QuizQuestionsView> createState() => _QuizQuestionsViewState();
}

class _QuizQuestionsViewState extends State<_QuizQuestionsView> {
  void _showQuestionForm({QuestionModel? question}) {
    final List<AnswerOption> workingOptions = _blankOptions();
    String selectedCorrectId = workingOptions.first.id;

    if (question != null) {
      for (int i = 0; i < question.options.length && i < 4; i++) {
        workingOptions[i] = AnswerOption(
          id: workingOptions[i].id,
          label: workingOptions[i].label,
          text: question.options[i].text,
        );
        if (question.correctOptionId == question.options[i].id) {
          selectedCorrectId = workingOptions[i].id;
        }
      }
    }

    final List<TextEditingController> optionControllers = workingOptions
        .map((o) => TextEditingController(text: o.text))
        .toList();

    final TextEditingController textController = TextEditingController(
      text: question?.text ?? '',
    );

    final cubit = context.read<QuizQuestionsCubit>();

    PlatformFile? selectedImage;
    bool isUploading = false;
    String? currentImageUrl = question?.imageUrl;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (stateContext, setDialogState) => ModernDialog(
          title: question == null ? 'إضافة سؤال جديد' : 'تعديل السؤال',
          width: 620,
          isLoading: isUploading,
          onSave: () async {
            final List<AnswerOption> savedOptions = [];
            for (int i = 0; i < 4; i++) {
              final text = optionControllers[i].text.trim();
              if (text.isNotEmpty) {
                savedOptions.add(
                  AnswerOption(
                    id: workingOptions[i].id,
                    label: String.fromCharCode(65 + savedOptions.length),
                    text: text,
                  ),
                );
              }
            }

            if (savedOptions.length < 2) {
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                const SnackBar(content: Text('يجب إضافة خيارين على الأقل')),
              );
              return;
            }

            if (!savedOptions.any((o) => o.id == selectedCorrectId)) {
              selectedCorrectId = savedOptions.first.id;
            }

            final String text = textController.text.trim().isEmpty
                ? 'سؤال جديد'
                : textController.text.trim();

            setDialogState(() => isUploading = true);

            try {
              if (selectedImage != null && selectedImage!.bytes != null) {
                final path =
                    'quizzes/${widget.quizId}/${DateTime.now().millisecondsSinceEpoch}_${selectedImage!.name}';
                currentImageUrl = await FirestoreService.instance.uploadFile(
                  selectedImage!.bytes!,
                  path,
                );
              }

              if (question == null) {
                cubit.addQuestion(
                  QuestionModel(
                    id: '',
                    text: text,
                    options: savedOptions,
                    correctOptionId: selectedCorrectId,
                    imageUrl: currentImageUrl,
                  ),
                );
              } else {
                cubit.updateQuestion(question.id, {
                  'text': text,
                  'options': savedOptions.map((o) => o.toMap()).toList(),
                  'correctOptionId': selectedCorrectId,
                  'imageUrl': currentImageUrl,
                });
              }
              Navigator.pop(context);
            } catch (e) {
              setDialogState(() => isUploading = false);
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                SnackBar(content: Text('حدث خطأ أثناء رفع الصورة: $e')),
              );
            }
          },
          children: [
            CustomTextField(
              controller: textController,
              label: 'نص السؤال',
              hint: 'اكتب السؤال بوضوح...',
              maxLines: 2,
              isRequired: true,
            ),
            const SizedBox(height: 16),
            FileUploadWidget(
              label: 'صورة توضيحية (اختياري)',
              hint: 'أضف صورة مرتبطة بالسؤال',
              icon: Icons.image_outlined,
              initialFiles: currentImageUrl != null ? [currentImageUrl!] : null,
              onFilesPicked: (files) {
                setDialogState(() {
                  selectedImage = files.isNotEmpty ? files.first : null;
                  if (files.isEmpty) currentImageUrl = null;
                });
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(
                  Icons.list_alt_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                const Text(
                  'الخيارات',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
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
              final opt = workingOptions[i];
              final isCorrect = selectedCorrectId == opt.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () =>
                          setDialogState(() => selectedCorrectId = opt.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: isCorrect
                              ? AppColors.statGreen.withValues(alpha: 0.12)
                              : AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCorrect
                                ? AppColors.statGreen
                                : AppColors.border,
                            width: isCorrect ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: isCorrect
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.statGreen,
                                  size: 18,
                                )
                              : Text(
                                  opt.label,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: optionControllers[i],
                        label:
                            'الخيار ${opt.label}${isCorrect ? ' ✓ (الإجابة الصحيحة)' : ''}',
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
    ).then((_) {
      for (final c in optionControllers) {
        c.dispose();
      }
      textController.dispose();
    });
  }

  void _confirmDelete(String id) {
    final cubit = context.read<QuizQuestionsCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'حذف السؤال',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text('هل أنت متأكد من حذف هذا السؤال؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              cubit.deleteQuestion(id);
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
            const Text(
              'أسئلة الاختبار',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            Text(
              widget.quizTitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 8,
              top: 10,
              bottom: 10,
            ),
            child: ElevatedButton.icon(
              onPressed: () => _showQuestionForm(),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'سؤال جديد',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<QuizQuestionsCubit, QuizQuestionsState>(
        builder: (context, state) {
          if (state is QuizQuestionsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is QuizQuestionsError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: AppColors.danger),
              ),
            );
          }

          final questions = state is QuizQuestionsLoaded
              ? state.questions
              : state is QuizQuestionsActionInProgress
              ? state.questions
              : <QuestionModel>[];

          return questions.isEmpty
              ? _buildEmptyState()
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(28),
                      itemCount: questions.length,
                      itemBuilder: (context, i) => _QuestionCard(
                        question: questions[i],
                        number: i + 1,
                        onEdit: () => _showQuestionForm(question: questions[i]),
                        onDelete: () => _confirmDelete(questions[i].id),
                      ),
                    ),
                  ),
                );
        },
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
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.quiz_outlined,
              size: 56,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا توجد أسئلة بعد',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'أضف السؤال الأول لهذا الاختبار',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showQuestionForm(),
            icon: const Icon(Icons.add),
            label: const Text('إضافة سؤال'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final QuestionModel question;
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.text,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                      if (question.imageUrl != null &&
                          question.imageUrl!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            question.imageUrl!,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            alignment: Alignment.centerLeft,
                            errorBuilder: (context, error, stackTrace) =>
                                const Text(
                                  'خطأ في تحميل الصورة',
                                  style: TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 12,
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _iconBtn(
                  Icons.edit_outlined,
                  AppColors.statBlue,
                  onEdit,
                  'تعديل',
                ),
                _iconBtn(
                  Icons.delete_outline_rounded,
                  AppColors.danger,
                  onDelete,
                  'حذف',
                ),
              ],
            ),
          ),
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
              itemCount: question.options.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, i) {
                final opt = question.options[i];
                final isCorrect = opt.id == question.correctOptionId;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? AppColors.statGreen.withValues(alpha: 0.1)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCorrect ? AppColors.statGreen : AppColors.border,
                      width: isCorrect ? 1.5 : 1,
                    ),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? AppColors.statGreen
                                : AppColors.border,
                            shape: BoxShape.circle,
                          ),
                          child: isCorrect
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: Colors.white,
                                )
                              : Text(
                                  opt.label,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            opt.text,
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 14,
                              color: isCorrect
                                  ? AppColors.statGreen
                                  : AppColors.textPrimary,
                              fontWeight: isCorrect
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(
    IconData icon,
    Color color,
    VoidCallback onTap,
    String tooltip,
  ) {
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
