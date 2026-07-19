import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Welcome banner ────────────────────────────────────────
        _WelcomeBanner(),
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
              children: const [
                StatCard(
                  title: 'الجامعات',
                  value: '4',
                  icon: Icons.account_balance_rounded,
                  iconColor: AppColors.statPurple,
                  trend: '+1',
                  isTrendUp: true,
                  trendText: 'هذا الشهر',
                ),
                StatCard(
                  title: 'الكورسات',
                  value: '12',
                  icon: Icons.menu_book_rounded,
                  iconColor: AppColors.statBlue,
                  trend: '+3',
                  isTrendUp: true,
                  trendText: 'هذا الشهر',
                ),
                StatCard(
                  title: 'الطلاب',
                  value: '1,290',
                  icon: Icons.people_alt_rounded,
                  iconColor: AppColors.statGreen,
                  trend: '+84',
                  isTrendUp: true,
                  trendText: 'هذا الأسبوع',
                ),
                StatCard(
                  title: 'طلبات الانضمام',
                  value: '27',
                  icon: Icons.inbox_rounded,
                  iconColor: AppColors.statOrange,
                  trend: '12',
                  isTrendUp: false,
                  trendText: 'بحاجة للمراجعة',
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 28),

        // ── Bottom row ────────────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recent requests panel
            Expanded(flex: 3, child: _RecentRequestsPanel()),
            const SizedBox(width: 20),
          ],
        ),
      ],
    );
  }
}

// ── Welcome Banner ─────────────────────────────────────────────────────────────
class _WelcomeBanner extends StatelessWidget {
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
                  onPressed: () {},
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
  final _requests = const [
    {
      'name': 'محمد علي',
      'course': 'الكيمياء العضوية المتقدمة',
      'time': 'منذ 5 دقائق',
      'status': 'pending',
    },
    {
      'name': 'سارة أحمد',
      'course': 'الفيزياء الكلاسيكية 101',
      'time': 'منذ 20 دقيقة',
      'status': 'pending',
    },
    {
      'name': 'خالد إبراهيم',
      'course': 'الكيمياء التحليلية',
      'time': 'منذ ساعة',
      'status': 'approved',
    },
    {
      'name': 'نورة محمد',
      'course': 'الكيمياء العضوية المتقدمة',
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
                  onPressed: () {},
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
          ..._requests.map((r) => _RequestRow(request: r)),
        ],
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  final Map<String, String> request;
  const _RequestRow({required this.request});

  @override
  Widget build(BuildContext context) {
    final status = request['status']!;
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              request['name']![0],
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
                  request['name']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  request['course']!,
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
                request['time']!,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final _Action action;
  const _ActionTile({required this.action});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        dense: true,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: action.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(action.icon, color: action.color, size: 18),
        ),
        title: Text(
          action.label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: AppColors.textSecondary,
        ),
        onTap: () {},
      ),
    );
  }
}

class _Action {
  final IconData icon;
  final String label;
  final Color color;
  const _Action({required this.icon, required this.label, required this.color});
}
