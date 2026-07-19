import 'package:az_era_dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';
import 'dashboard_screen.dart';
import 'universities_screen.dart';
import 'courses_screen.dart';
import 'students_screen.dart';
import 'requests_screen.dart';
import 'quizzes_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const UniversitiesScreen(),
    const CoursesScreen(),
    const StudentsScreen(),
    const RequestsScreen(),
    const QuizzesScreen(),
  ];

  final List<String> _titles = [
    'لوحة التحكم',
    'الجامعات',
    'الكورسات',
    'الطلاب',
    'طلبات الاشتراك',
    'الاختبارات',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // ── Sidebar ───────────────────────────────────────────
          SizedBox(
            width: 256,
            child: Sidebar(
              selectedIndex: _selectedIndex,
              onItemSelected: (i) => setState(() => _selectedIndex = i),
            ),
          ),

          // ── Main content area ─────────────────────────────────
          Expanded(
            child: Column(
              children: [
                // ── Top Bar ──────────────────────────────────────
                _TopBar(title: _titles[_selectedIndex]),

                // ── Screen Content ───────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: _screens[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          // ── Page title ───────────────────────────────────────
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
