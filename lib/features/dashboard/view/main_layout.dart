import 'package:az_era_dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../widgets/sidebar.dart';
import 'dashboard_screen.dart';
import 'universities_screen.dart';
import 'courses_screen.dart';
import 'students_screen.dart';
import 'requests_screen.dart';
import 'quizzes_screen.dart';
import 'settings_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  List<Widget> get _screens => [
    DashboardScreen(onNavigate: (i) => setState(() => _selectedIndex = i)),
    const UniversitiesScreen(),
    const CoursesScreen(),
    const StudentsScreen(),
    const RequestsScreen(),
    const QuizzesScreen(),
    const SettingsScreen(),
  ];

  final List<String> _titles = [
    'لوحة التحكم',
    'الجامعات',
    'الكورسات',
    'الطلاب',
    'طلبات الاشتراك',
    'الاختبارات',
    'الإعدادات',
  ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: isDesktop
          ? null
          : Drawer(
              width: 256,
              child: Sidebar(
                selectedIndex: _selectedIndex,
                onItemSelected: (i) {
                  setState(() => _selectedIndex = i);
                  Navigator.pop(context); // Close drawer
                },
              ),
            ),
      body: Row(
        children: [
          // ── Sidebar (Desktop only) ─────────────────────────────
          if (isDesktop)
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
                _TopBar(
                  title: _titles[_selectedIndex],
                  showMenu: !isDesktop,
                  onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),

                // ── Screen Content ───────────────────────────────
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 28.0 : 16.0),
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
  final bool showMenu;
  final VoidCallback? onMenuPressed;

  const _TopBar({
    required this.title,
    this.showMenu = false,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          if (showMenu) ...[
            IconButton(
              icon: const Icon(
                Icons.menu_rounded,
                color: AppColors.textPrimary,
              ),
              onPressed: onMenuPressed,
            ),
            const SizedBox(width: 12),
          ],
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
