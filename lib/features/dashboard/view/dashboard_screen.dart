import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/request_model.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/stat_card.dart';
import 'package:shimmer/shimmer.dart';

class DashboardScreen extends StatelessWidget {
  final void Function(int index) onNavigate;

  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Welcome Banner ──────────────────────────────────────────
              _WelcomeBanner(
                isLoading: state is DashboardLoading,
                pendingCount: state is DashboardLoaded ? state.pendingRequests : 0,
                onViewRequests: () => onNavigate(4),
              ),
              const SizedBox(height: 28),

              // ── Stat Cards ──────────────────────────────────────────────
              _StatsGrid(state: state, onNavigate: onNavigate),

              const SizedBox(height: 28),

              // ── Recent Requests ─────────────────────────────────────────
              _RecentRequestsPanel(
                requests: state is DashboardLoaded ? state.recentRequests : [],
                isLoading: state is DashboardLoading,
                onViewAll: () => onNavigate(4),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Stats Grid ─────────────────────────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final DashboardState state;
  final void Function(int) onNavigate;

  const _StatsGrid({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final isLoading = state is DashboardLoading || state is DashboardInitial;
    final loaded = state is DashboardLoaded ? state as DashboardLoaded : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 1100
            ? 4
            : (constraints.maxWidth > 700 ? 2 : 1);

        if (state is DashboardError) {
          return Center(
            child: Text(
              (state as DashboardError).message,
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        return GridView.count(
          crossAxisCount: count,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.0,
          children: isLoading || loaded == null
              ? List.generate(4, (index) => const _StatCardSkeleton())
              : [
                  StatCard(
                    title: 'الجامعات',
                    value: '${loaded.universities}',
                    icon: Icons.account_balance_rounded,
                    iconColor: AppColors.statPurple,
                    onTap: () => onNavigate(1),
                  ),
                  StatCard(
                    title: 'الكورسات',
                    value: '${loaded.courses}',
                    icon: Icons.menu_book_rounded,
                    iconColor: AppColors.statBlue,
                    onTap: () => onNavigate(2),
                  ),
                  StatCard(
                    title: 'الطلاب',
                    value: '${loaded.students}',
                    icon: Icons.people_alt_rounded,
                    iconColor: AppColors.statGreen,
                    onTap: () => onNavigate(3),
                  ),
                  StatCard(
                    title: 'طلبات الانضمام',
                    value: '${loaded.pendingRequests}',
                    icon: Icons.inbox_rounded,
                    iconColor: AppColors.statOrange,
                    onTap: () => onNavigate(4),
                  ),
                ],
        );
      },
    );
  }
}

// ── Welcome Banner ─────────────────────────────────────────────────────────────
class _WelcomeBanner extends StatelessWidget {
  final int pendingCount;
  final bool isLoading;
  final VoidCallback onViewRequests;

  const _WelcomeBanner({required this.pendingCount, required this.isLoading, required this.onViewRequests});

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[200]!,
        highlightColor: Colors.grey[50]!,
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
    }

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
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'أهلاً، مشرف المنصة 👋',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  pendingCount > 0
                      ? 'لديك $pendingCount طلب انضمام جديد بحاجة إلى مراجعة.'
                      : 'لا توجد طلبات انضمام معلقة حالياً.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: onViewRequests,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  child: const Text('مراجعة الطلبات', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Opacity(
            opacity: 0.15,
            child: const Icon(Icons.school_rounded, size: 120, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

// ── Recent Requests Panel ──────────────────────────────────────────────────────
class _RecentRequestsPanel extends StatelessWidget {
  final List<RequestModel> requests;
  final bool isLoading;
  final VoidCallback onViewAll;

  const _RecentRequestsPanel({required this.requests, required this.isLoading, required this.onViewAll});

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
                const Text('أحدث طلبات الاشتراك', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                TextButton(
                  onPressed: onViewAll,
                  child: const Text('عرض الكل', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (isLoading)
            ...List.generate(3, (_) => const _RequestRowSkeleton())
          else if (requests.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('لا توجد طلبات حتى الآن', style: TextStyle(color: AppColors.textSecondary))),
            )
          else
            ...requests.map((r) => _RequestRow(request: r, onTap: onViewAll)),
        ],
      ),
    );
  }
}

// ── Request Row ────────────────────────────────────────────────────────────────
class _RequestRow extends StatefulWidget {
  final RequestModel request;
  final VoidCallback onTap;

  const _RequestRow({required this.request, required this.onTap});

  @override
  State<_RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends State<_RequestRow> {
  bool _hovered = false;

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} يوم';
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    final statusColor = r.status == RequestStatus.approved
        ? AppColors.success
        : r.status == RequestStatus.rejected
            ? AppColors.danger
            : AppColors.warning;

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
            color: _hovered ? AppColors.primaryLight.withValues(alpha: 0.2) : Colors.transparent,
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primaryLight,
                backgroundImage: r.studentAvatarUrl != null ? NetworkImage(r.studentAvatarUrl!) : null,
                child: r.studentAvatarUrl == null
                    ? Text(r.studentName.isNotEmpty ? r.studentName[0] : '?', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.studentName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    Text(r.courseTitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(r.status.label, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 4),
                  Text(_timeAgo(r.submittedAt), style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Skeletons ──────────────────────────────────────────────────────────────────
class _StatCardSkeleton extends StatelessWidget {
  const _StatCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[50]!,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class _RequestRowSkeleton extends StatelessWidget {
  const _RequestRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[50]!,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            const CircleAvatar(radius: 18, backgroundColor: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, width: 120, color: Colors.white),
                  const SizedBox(height: 6),
                  Container(height: 12, width: 80, color: Colors.white),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  height: 18,
                  width: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 6),
                Container(height: 10, width: 40, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
