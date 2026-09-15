import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_dialog.dart';
import '../../../core/widgets/file_upload_widget.dart';
import 'package:file_picker/file_picker.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/content_model.dart';
import '../cubit/course_content_cubit.dart';
import '../cubit/course_content_state.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';

class CourseContentScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  const CourseContentScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CourseContentScreen> createState() => _CourseContentScreenState();
}

class _CourseContentScreenState extends State<CourseContentScreen> {
  // ─── Chapter Form ───────────────────────────────────────────────────────────
  void _showChapterForm({ChapterModel? chapter}) {
    final titleController = TextEditingController(text: chapter?.title ?? '');
    bool isLocked = chapter?.isLocked ?? false;
    bool isHidden = chapter?.isHidden ?? false;
    final cubit = context.read<CourseContentCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (stateContext, setDialogState) => ModernDialog(
          title: chapter == null ? 'إضافة فصل جديد' : 'تعديل الفصل',
          onSave: () {
            final title = titleController.text.trim();
            if (title.isEmpty) return;
            if (chapter == null) {
              cubit.addChapter(
                ChapterModel(
                  id: '',
                  title: title,
                  isLocked: isLocked,
                  isHidden: isHidden,
                ),
              );
            } else {
              cubit.updateChapter(chapter.id, {
                'title': title,
                'isLocked': isLocked,
                'isHidden': isHidden,
              });
            }
            Navigator.pop(context);
          },
          children: [
            CustomTextField(
              controller: titleController,
              label: 'عنوان الفصل',
              hint: 'مثال: الفصل الأول: الهيدروكربونات',
              prefixIcon: Icons.folder_outlined,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'فصل مغلق',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'يحتاج الطالب للاشتراك لفتحه',
                style: TextStyle(fontSize: 12),
              ),
              value: isLocked,
              onChanged: (v) => setDialogState(() => isLocked = v),
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primaryLight,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'مخفي مؤقتاً',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'لن يظهر للطلاب حتى تُفعّله',
                style: TextStyle(fontSize: 12),
              ),
              value: isHidden,
              onChanged: (v) => setDialogState(() => isHidden = v),
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primaryLight,
            ),
          ],
        ),
      ),
    ).then((_) {
      titleController.dispose();
    });
  }

  // ─── Lesson Form ─────────────────────────────────────────────────────────────
  void _showLessonForm({required String chapterId, LessonModel? lesson}) {
    final titleController = TextEditingController(text: lesson?.title ?? '');
    final videoUrlController = TextEditingController(
      text: lesson?.videoUrl ?? '',
    );
    String type = lesson?.type ?? 'video';
    String? selectedQuizId = lesson?.quizId;
    bool isLocked = lesson?.isLocked ?? true;
    final cubit = context.read<CourseContentCubit>();

    List<PlatformFile>? newPdfFiles;
    PlatformFile? newThumbnail;
    bool thumbnailDeleted = false;
    bool pdfsDeleted = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (stateContext, setDialogState) => ModernDialog(
          title: lesson == null ? 'إضافة درس جديد' : 'تعديل الدرس',
          onSave: () {
            final title = titleController.text.trim();
            if (title.isEmpty) return;
            final newLesson = LessonModel(
              id:
                  lesson?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              title: title,
              type: type,
              isLocked: isLocked,
              videoUrl: videoUrlController.text.trim(),
              quizId: selectedQuizId,
              chapterId: chapterId,
              pdfAttachments: pdfsDeleted
                  ? const []
                  : (lesson?.pdfAttachments ?? const []),
              thumbnailUrl: thumbnailDeleted ? null : lesson?.thumbnailUrl,
              order: lesson?.order ?? 0,
            );
            if (lesson == null) {
              cubit.addLesson(
                chapterId,
                newLesson,
                newPdfFiles: newPdfFiles,
                newThumbnail: newThumbnail,
              );
            } else {
              cubit.updateLesson(
                chapterId,
                newLesson,
                newPdfFiles: newPdfFiles,
                newThumbnail: newThumbnail,
              );
            }
            Navigator.pop(context);
          },
          width: 680,
          children: [
            CustomTextField(
              controller: titleController,
              label: 'عنوان الدرس',
              hint: 'مثال: الألكانات — مقدمة وتطبيقات',
              prefixIcon: Icons.play_lesson_outlined,
            ),
            const SizedBox(height: 24),

            // Section: Video
            _sectionLabel('المحتوى والتفاصيل', Icons.videocam_rounded),
            const SizedBox(height: 12),
            CustomTextField(
              controller: videoUrlController,
              label: 'رابط الفيديو',
              hint: 'Vimeo / YouTube — يُستخدم للمشاهدة في التطبيق',
              prefixIcon: Icons.video_library_rounded,
            ),
            const SizedBox(height: 24),

            // Section: Attachments
            _sectionLabel('المرفقات (اختياري)', Icons.attach_file_rounded),
            const SizedBox(height: 12),
            FileUploadWidget(
              label: 'ملفات PDF',
              hint: 'قم برفع ملزمة أو ملخص الدرس',
              icon: Icons.picture_as_pdf_rounded,
              allowMultiple: true,
              initialFiles: lesson?.pdfAttachments,
              onFilesPicked: (files) {
                if (files.isNotEmpty) {
                  newPdfFiles = files;
                  pdfsDeleted = false;
                } else {
                  newPdfFiles = null;
                  pdfsDeleted = true;
                }
              },
            ),
            const SizedBox(height: 16),
            FileUploadWidget(
              label: 'صورة مصغرة (Thumbnail)',
              hint: 'صورة تظهر في قائمة الدروس',
              icon: Icons.image_rounded,
              initialFiles:
                  (lesson?.thumbnailUrl != null &&
                      lesson!.thumbnailUrl!.isNotEmpty)
                  ? [lesson.thumbnailUrl!.split('/').last] // Dummy file name
                  : null,
              onFilesPicked: (files) {
                if (files.isNotEmpty) {
                  newThumbnail = files.first;
                  thumbnailDeleted = false;
                } else {
                  newThumbnail = null;
                  thumbnailDeleted = true;
                }
              },
            ),
            const SizedBox(height: 24),

            // Section: Quiz
            _sectionLabel('الاختبار المرتبط (اختياري)', Icons.quiz_rounded),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              decoration: InputDecoration(
                hintText: 'اختر اختباراً أو اتركه فارغاً',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(
                  Icons.quiz_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
              initialValue: selectedQuizId,
              items: () {
                final List<DropdownMenuItem<String?>> items = [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('بدون اختبار'),
                  ),
                ];

                bool isFound = false;
                final state = context.read<QuizCubit>().state;

                Iterable<dynamic> quizzes = [];
                if (state is QuizLoaded) quizzes = state.quizzes;
                if (state is QuizActionInProgress) quizzes = state.quizzes;

                for (var q in quizzes) {
                  if (q.id == selectedQuizId) isFound = true;
                  items.add(
                    DropdownMenuItem(value: q.id, child: Text(q.title)),
                  );
                }

                if (selectedQuizId != null && !isFound) {
                  items.add(
                    DropdownMenuItem(
                      value: selectedQuizId,
                      child: const Text(
                        'اختبار غير متوفر / محذوف',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                  );
                }

                return items;
              }(),
              onChanged: (v) => setDialogState(() => selectedQuizId = v),
            ),
            const SizedBox(height: 24),

            // Section: Settings
            _sectionLabel('الإعدادات', Icons.settings_rounded),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'درس مغلق',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'لا يُشاهَد بدون وصول مدفوع',
                style: TextStyle(fontSize: 12),
              ),
              value: isLocked,
              onChanged: (v) => setDialogState(() => isLocked = v),
              activeThumbColor: AppColors.primary,
              activeTrackColor: AppColors.primaryLight,
            ),
          ],
        ),
      ),
    ).then((_) {
      titleController.dispose();
      videoUrlController.dispose();
    });
  }

  // ─── Delete confirmation ──────────────────────────────────────────────────────
  void _confirmDelete(
    BuildContext context,
    String title,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تأكيد الحذف',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'هل أنت متأكد من حذف "$title"؟\nلا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  static Widget _sectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.primaryLight.withValues(alpha: 0.3),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مُنشئ المحتوى',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.school_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  widget.courseTitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ElevatedButton.icon(
              onPressed: () => _showChapterForm(),
              icon: const Icon(Icons.create_new_folder_rounded, size: 20),
              label: const Text(
                'فصل جديد',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<CourseContentCubit, CourseContentState>(
        builder: (context, state) {
          final chapters = state is CourseContentLoaded
              ? state.chapters
              : state is CourseContentActionInProgress
              ? state.chapters
              : <ChapterModel>[];

          if (state is CourseContentLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is CourseContentError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: AppColors.danger),
              ),
            );
          }

          final mainContent = chapters.isEmpty
              ? _buildEmptyState()
              : ReorderableListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 24,
                  ),
                  itemCount: chapters.length,
                  buildDefaultDragHandles: false,
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex--;
                    final list = List<ChapterModel>.from(chapters);
                    final item = list.removeAt(oldIndex);
                    list.insert(newIndex, item);
                    context.read<CourseContentCubit>().reorderChapters(list);
                  },
                  itemBuilder: (context, index) {
                    final chapter = chapters[index];
                    return _PremiumChapterCard(
                      key: ValueKey(chapter.id),
                      index: index,
                      chapter: chapter,
                      onEditChapter: () => _showChapterForm(chapter: chapter),
                      onDeleteChapter: () =>
                          _confirmDelete(context, chapter.title, () {
                            context.read<CourseContentCubit>().deleteChapter(
                              chapter.id,
                            );
                          }),
                      onAddLesson: () => _showLessonForm(chapterId: chapter.id),
                      onEditLesson: (lesson) => _showLessonForm(
                        chapterId: chapter.id,
                        lesson: lesson,
                      ),
                      onDeleteLesson: (lessonTitle, lessonId) =>
                          _confirmDelete(context, lessonTitle, () {
                            context.read<CourseContentCubit>().deleteLesson(
                              chapter.id,
                              lessonId,
                            );
                          }),
                    );
                  },
                );

          return Stack(
            children: [
              mainContent,
              if (state is CourseContentActionInProgress)
                Positioned.fill(
                  child: Container(
                    color: AppColors.background.withValues(alpha: 0.6),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.library_books_rounded,
                size: 72,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'لا توجد فصول بعد',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'ابدأ ببناء محتوى الكورس عن طريق إضافة الفصل الأول، ثم قم بإضافة الدروس ومقاطع الفيديو بداخله.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showChapterForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'إضافة الفصل الأول',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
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
      ),
    );
  }
}

// ─── Premium Chapter Card ──────────────────────────────────────────────────────
class _PremiumChapterCard extends StatelessWidget {
  final int index;
  final ChapterModel chapter;
  final VoidCallback onEditChapter;
  final VoidCallback onDeleteChapter;
  final VoidCallback onAddLesson;
  final Function(LessonModel) onEditLesson;
  final Function(String, String) onDeleteLesson;

  const _PremiumChapterCard({
    required super.key,
    required this.index,
    required this.chapter,
    required this.onEditChapter,
    required this.onDeleteChapter,
    required this.onAddLesson,
    required this.onEditLesson,
    required this.onDeleteLesson,
  });

  @override
  Widget build(BuildContext context) {
    final lessons = chapter.lessons;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Chapter Header ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              border: const Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                // CUSTOM DRAG HANDLE: We explicitly wrap ONLY this icon so the whole card isn't draggable by clicking anywhere.
                ReorderableDragStartListener(
                  index: index,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.drag_indicator_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.folder_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _buildBadge(
                            '${lessons.length} ${lessons.length == 1 ? "درس" : "دروس"}',
                            AppColors.textSecondary,
                            AppColors.background,
                          ),
                          if (chapter.isLocked) ...[
                            const SizedBox(width: 8),
                            _buildBadge(
                              'مغلق',
                              AppColors.warning,
                              AppColors.warning.withValues(alpha: 0.1),
                            ),
                          ],
                          if (chapter.isHidden) ...[
                            const SizedBox(width: 8),
                            _buildBadge(
                              'مخفي',
                              AppColors.textSecondary,
                              AppColors.background,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Actions (properly aligned now)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionBtn(
                      Icons.edit_rounded,
                      AppColors.statBlue,
                      onEditChapter,
                      'تعديل الفصل',
                    ),
                    const SizedBox(width: 8),
                    _actionBtn(
                      Icons.delete_rounded,
                      AppColors.danger,
                      onDeleteChapter,
                      'حذف الفصل',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Lessons ──
          if (lessons.isEmpty)
            _buildEmptyLessons()
          else
            ...List.generate(
              lessons.length,
              (i) => _PremiumLessonRow(
                lesson: lessons[i],
                index: i,
                isLast: i == lessons.length - 1,
                onEdit: () => onEditLesson(lessons[i]),
                onDelete: () => onDeleteLesson(lessons[i].title, lessons[i].id),
              ),
            ),

          // ── Add Lesson Button ──
          InkWell(
            onTap: onAddLesson,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.15),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'إضافة درس جديد',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLessons() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      color: AppColors.surface,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.video_library_rounded,
              size: 32,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'لا توجد دروس في هذا الفصل',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _actionBtn(
    IconData icon,
    Color color,
    VoidCallback onTap,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}

// ─── Premium Lesson Row ────────────────────────────────────────────────────────
class _PremiumLessonRow extends StatefulWidget {
  final LessonModel lesson;
  final int index;
  final bool isLast;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PremiumLessonRow({
    required this.lesson,
    required this.index,
    required this.isLast,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<_PremiumLessonRow> createState() => _PremiumLessonRowState();
}

class _PremiumLessonRowState extends State<_PremiumLessonRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hasPdf = widget.lesson.pdfAttachments.isNotEmpty;
    final hasQuiz = widget.lesson.quizId != null;
    final isLocked = widget.lesson.isLocked;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _hovered
              ? AppColors.primaryLight.withValues(alpha: 0.15)
              : AppColors.surface,
          border: Border(
            bottom: widget.isLast
                ? BorderSide.none
                : const BorderSide(color: AppColors.border),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              // Order Number (Replaces the broken drag indicator for lessons)
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${widget.index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Lesson Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.statPurple.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.statPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),

              // Title and Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.lesson.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: _hovered
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (isLocked)
                          _badge('مغلق', Icons.lock_rounded, AppColors.warning)
                        else
                          _badge(
                            'مفتوح',
                            Icons.lock_open_rounded,
                            AppColors.statGreen,
                          ),

                        if (hasPdf)
                          _badge(
                            'PDF',
                            Icons.picture_as_pdf_rounded,
                            AppColors.danger,
                          ),
                        if (hasQuiz)
                          _badge(
                            'اختبار',
                            Icons.quiz_rounded,
                            AppColors.statPurple,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _hovered ? 1.0 : 0.6,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionBtn(
                      Icons.edit_rounded,
                      AppColors.statBlue,
                      widget.onEdit,
                      'تعديل الدرس',
                    ),
                    const SizedBox(width: 8),
                    _actionBtn(
                      Icons.delete_rounded,
                      AppColors.danger,
                      widget.onDelete,
                      'حذف الدرس',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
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
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
    IconData icon,
    Color color,
    VoidCallback onTap,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}
