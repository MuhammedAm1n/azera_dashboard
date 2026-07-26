import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/stat_card.dart';

// Navigation index constants — must match MainLayout._screens order
const int _idxUniversities = 1;
const int _idxCourses      = 2;
const int _idxStudents     = 3;
const int _idxRequests     = 4;

class DashboardScreen extends StatelessWidget {
  /// Called when a dashboard element wants to switch the sidebar page.
  final void Function(int index) onNavigate;

  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Welcome banner ────────────────────────────────────────
          _WelcomeBanner(onViewRequests: () => onNavigate(_idxRequests)),
          const SizedBox(height: 28),

          // ── Stat cards ────────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 1100
                  ? 4
                  : (constraints.maxWidth > 700 ? 2 : 1);
              return GridView.count(
                crossAxisCount: count,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.0,
                children: [
                  StatCard(
                    title: 'الجامعات',
                    value: '4',
                    icon: Icons.account_balance_rounded,
                    iconColor: AppColors.statPurple,
                    onTap: () => onNavigate(_idxUniversities),
                  ),
                  StatCard(
                    title: 'الكورسات',
                    value: '12',
                    icon: Icons.menu_book_rounded,
                    iconColor: AppColors.statBlue,
                    onTap: () => onNavigate(_idxCourses),
                  ),
                  StatCard(
                    title: 'الطلاب',
                    value: '1,290',
                    icon: Icons.people_alt_rounded,
                    iconColor: AppColors.statGreen,
                    onTap: () => onNavigate(_idxStudents),
                  ),
                  StatCard(
                    title: 'طلبات الانضمام',
                    value: '27',
                    icon: Icons.inbox_rounded,
                    iconColor: AppColors.statOrange,
                    onTap: () => onNavigate(_idxRequests),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // ── Recent requests panel ─────────────────────────────────
          _RecentRequestsPanel(
            onViewAll: () => onNavigate(_idxRequests),
          ),
        ],
      ),
    );
  }
}

// ── Welcome Banner ─────────────────────────────────────────────────────────────
class _WelcomeBanner extends StatelessWidget {
  final VoidCallback onViewRequests;
  const _WelcomeBanner({required this.onViewRequests});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أهلاً، أحمد 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'لديك 27 طلب انضمام جديد بحاجة إلى مراجعة اليوم.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: onViewRequests,   // ← navigates to Requests screen
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  child: const Text(
                    'مراجعة الطلبات',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Opacity(
            opacity: 0.15,
            child: const Icon(
              Icons.school_rounded,
              size: 120,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Recent Requests Panel ──────────────────────────────────────────────────────
class _RecentRequestsPanel extends StatelessWidget {
  final VoidCallback onViewAll;

  // ignore: prefer_const_constructors_in_immutables
  _RecentRequestsPanel({required this.onViewAll});

  static const _requests = [
    {
      'name': 'أحمد محمد علي',
      'course': 'الفيزياء الكلاسيكية 101',
      'time': 'منذ 5 دقائق',
      'status': 'pending',
    },
    {
      'name': 'عبدالله إبراهيم',
      'course': 'الكيمياء التحليلية',
      'time': 'منذ 20 دقيقة',
      'status': 'pending',
    },
    {
      'name': 'سارة خالد عمر',
      'course': 'الكيمياء العضوية المتقدمة',
      'time': 'منذ ساعة',
      'status': 'approved',
    },
    {
      'name': 'نورة فيصل',
      'course': 'الفيزياء الكلاسيكية 101',
      'time': 'منذ 3 ساعات',
      'status': 'rejected',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'أحدث طلبات الاشتراك',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: onViewAll,       // ← navigates to Requests screen
                  child: const Text(
                    'عرض الكل',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ..._requests.map(
            (r) => _RequestRow(
              request: r,
              onTap: onViewAll,              // ← row tap also navigates
            ),
          ),
        ],
      ),
    );
  }
}

// ── Request Row ────────────────────────────────────────────────────────────────
class _RequestRow extends StatefulWidget {
  final Map<String, String> request;
  final VoidCallback onTap;
  const _RequestRow({required this.request, required this.onTap});

  @override
  State<_RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends State<_RequestRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final status = widget.request['status']!;
    final statusColor = status == 'approved'
        ? AppColors.success
        : status == 'rejected'
            ? AppColors.danger
            : AppColors.warning;
    final statusLabel = status == 'approved'
        ? 'مقبول'
        : status == 'rejected'
            ? 'مرفوض'
            : 'قيد الانتظار';

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: _hovered
                ? AppColors.primaryLight.withValues(alpha: 0.2)
                : Colors.transparent,
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  widget.request['name']![0],
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.request['name']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.request['course']!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.request['time']!,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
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
}
