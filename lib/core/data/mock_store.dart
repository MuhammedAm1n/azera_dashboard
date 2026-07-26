/// Shared mock data store for the dashboard.
/// 
/// In production this is replaced by Firestore reads — this class only exists
/// to keep both [QuizzesScreen] and [CourseContentScreen] in sync during the
/// mock/prototype phase so the lesson quiz-dropdown always reflects the
/// current list of quizzes.
library;

import '../theme/app_colors.dart';

class MockStore {
  MockStore._();

  /// Master quiz list — mutated by QuizzesScreen, read by CourseContentScreen.
  static final List<Map<String, dynamic>> quizzes = [
    {
      'id': 'q1',
      'title': 'اختبار: الهيدروكربونات',
      'duration': 15,
      'questionsCount': 5,
      'lessonId': 'l1',
      'lesson': 'الألكانات والألكينات',
      'course': 'الكيمياء العضوية',
      'color': AppColors.statPurple,
    },
    {
      'id': 'q2',
      'title': 'اختبار: مراجعة الفصل الأول',
      'duration': 20,
      'questionsCount': 10,
      'lessonId': 'l2',
      'lesson': 'ملخص الفصل الأول',
      'course': 'الكيمياء العضوية',
      'color': AppColors.statBlue,
    },
    {
      'id': 'q3',
      'title': 'اختبار: الكحولات والأيثيرات',
      'duration': 10,
      'questionsCount': 4,
      'lessonId': 'l3',
      'lesson': 'مقدمة في الكحولات',
      'course': 'الكيمياء العضوية',
      'color': AppColors.statTeal,
    },
  ];

  /// Available lessons — used by QuizzesScreen lesson selector.
  static const List<Map<String, String>> lessons = [
    {'id': 'l1', 'title': 'الألكانات والألكينات', 'course': 'الكيمياء العضوية'},
    {'id': 'l2', 'title': 'ملخص الفصل الأول',    'course': 'الكيمياء العضوية'},
    {'id': 'l3', 'title': 'مقدمة في الكحولات',    'course': 'الكيمياء العضوية'},
  ];
}
