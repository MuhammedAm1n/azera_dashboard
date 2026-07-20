import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum _RequestStatus { pending, approved, rejected }

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  _RequestStatus _filter = _RequestStatus.pending;

  final List<Map<String, dynamic>> _requests = [
    {
      'id': 'REQ-10023',
      'name': 'أحمد محمد علي',
      'avatar': 'https://i.pravatar.cc/150?img=3',
      'course': 'الفيزياء الكلاسيكية 101',
      'university': 'جامعة الملك سعود',
      'time': 'منذ 5 دقائق',
      'notes': null,
      'status': _RequestStatus.pending,
    },
    {
      'id': 'REQ-10024',
      'name': 'عبدالله إبراهيم',
      'avatar': 'https://i.pravatar.cc/150?img=7',
      'course': 'الكيمياء التحليلية',
      'university': 'جامعة الملك عبدالعزيز',
      'time': 'منذ ساعتين',
      'notes': 'أرغب في الكورس للتحضير لاختبار التحصيلي',
      'status': _RequestStatus.pending,
    },
    {
      'id': 'REQ-10025',
      'name': 'سارة خالد عمر',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'course': 'الكيمياء العضوية المتقدمة',
      'university': 'جامعة الملك سعود',
      'time': 'منذ يوم',
      'notes': null,
      'status': _RequestStatus.approved,
    },
    {
      'id': 'REQ-10026',
      'name': 'نورة فيصل',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'course': 'الفيزياء الكلاسيكية 101',
      'university': 'جامعة الملك فهد للبترول والمعادن',
      'time': 'منذ 3 أيام',
      'notes': null,
      'status': _RequestStatus.rejected,
    },
  ];

  List<Map<String, dynamic>> get _filtered =>
      _requests.where((r) => r['status'] == _filter).toList();

  int _countOf(_RequestStatus s) =>
      _requests.where((r) => r['status'] == s).length;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ────────────────────────────────────────────────────────────
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'طلبات الاشتراك',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'مراجعة وإدارة طلبات وصول الطلاب إلى الكورسات',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Filter tabs ───────────────────────────────────────────────────────
        Row(
          children: [
            _FilterTab(
              label: 'قيد الانتظار',
              count: _countOf(_RequestStatus.pending),
              isActive: _filter == _RequestStatus.pending,
              color: AppColors.warning,
              onTap: () => setState(() => _filter = _RequestStatus.pending),
            ),
            const SizedBox(width: 10),
            _FilterTab(
              label: 'مقبول',
              count: _countOf(_RequestStatus.approved),
              isActive: _filter == _RequestStatus.approved,
              color: AppColors.statGreen,
              onTap: () => setState(() => _filter = _RequestStatus.approved),
            ),
            const SizedBox(width: 10),
            _FilterTab(
              label: 'مرفوض',
              count: _countOf(_RequestStatus.rejected),
              isActive: _filter == _RequestStatus.rejected,
              color: AppColors.danger,
              onTap: () => setState(() => _filter = _RequestStatus.rejected),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Request cards ─────────────────────────────────────────────────────
        if (_filtered.isEmpty)
          _emptyState()
        else
          ..._filtered.map(
            (r) => _RequestCard(
              request: r,
              onApprove: () =>
                  setState(() => r['status'] = _RequestStatus.approved),
              onReject: () =>
                  setState(() => r['status'] = _RequestStatus.rejected),
            ),
          ),
      ],
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(56),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 56, color: AppColors.textMuted),
          const SizedBox(height: 16),
          const Text(
            'لا توجد طلبات في هذا القسم',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

// ── Filter Tab ─────────────────────────────────────────────────────────────────
class _FilterTab extends StatelessWidget {
  final String label;
  final int count;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.count,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? color.withValues(alpha: 0.12) : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? color : AppColors.border,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? color : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive ? color : AppColors.border,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Request Card ───────────────────────────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _RequestCard({
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final status = request['status'] as _RequestStatus;
    final isPending = status == _RequestStatus.pending;
    final notes = request['notes'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundImage: NetworkImage(request['avatar']),
              backgroundColor: AppColors.primaryLight,
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                request['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 10),
                            _statusBadge(status),
                          ],
                        ),
                      ),
                      if (request['id'] != null)
                        Text(
                          '#${request['id']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        request['course'],
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.account_balance,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        request['university'],
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (notes != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.format_quote_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              notes,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    request['time'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),

            // Actions
            if (isPending) ...[
              const SizedBox(width: 16),
              Column(
                children: [
                  SizedBox(
                    width: 100,
                    child: ElevatedButton(
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.statGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'قبول',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 100,
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'رفض',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(_RequestStatus status) {
    final (label, color) = switch (status) {
      _RequestStatus.pending => ('قيد الانتظار', AppColors.warning),
      _RequestStatus.approved => ('مقبول', AppColors.statGreen),
      _RequestStatus.rejected => ('مرفوض', AppColors.danger),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
