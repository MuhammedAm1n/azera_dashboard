import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class CourseStudentsScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final String? courseThumbnail;

  const CourseStudentsScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    this.courseThumbnail,
  });

  @override
  State<CourseStudentsScreen> createState() => _CourseStudentsScreenState();
}

class _CourseStudentsScreenState extends State<CourseStudentsScreen> {
  String _search = '';
  String _paymentFilter = 'all'; // 'all', 'paid', 'unpaid'
  final Set<String> _selectedIds = {};

  // Mock enrolled students — each represents an "approved" request
  final List<Map<String, dynamic>> _students = [
    {
      'requestId': 'REQ-10023',
      'userId': 'u1',
      'name': 'أحمد محمود علي',
      'phone': '+966 50 123 4567',
      'email': 'ahmed.m@example.com',
      'avatarUrl': null,
      'universityName': 'جامعة الملك سعود',
      'enrolledAt': '2026-07-10',
      'status': 'approved',
      'isPaid': true,
    },
    {
      'requestId': 'REQ-10025',
      'userId': 'u2',
      'name': 'سارة خالد عمر',
      'phone': '+966 55 987 6543',
      'email': 'sara.khalid@test.com',
      'avatarUrl': null,
      'universityName': 'جامعة الملك عبدالعزيز',
      'enrolledAt': '2026-07-12',
      'status': 'approved',
      'isPaid': false,
    },
    {
      'requestId': 'REQ-10027',
      'userId': 'u3',
      'name': 'محمد عبدالله الزهراني',
      'phone': '+966 54 111 2233',
      'email': null,
      'avatarUrl': null,
      'universityName': 'جامعة الملك سعود',
      'enrolledAt': '2026-07-15',
      'status': 'approved',
      'isPaid': true,
    },
    {
      'requestId': 'REQ-10029',
      'userId': 'u4',
      'name': 'نورة فيصل الغامدي',
      'phone': '+966 56 444 5566',
      'email': 'noura.faisal@mail.com',
      'avatarUrl': null,
      'universityName': 'جامعة الملك فهد للبترول والمعادن',
      'enrolledAt': '2026-07-18',
      'status': 'approved',
      'isPaid': false,
    },
    {
      'requestId': 'REQ-10031',
      'userId': 'u5',
      'name': 'عبدالرحمن إبراهيم',
      'phone': '+966 59 222 3344',
      'email': 'abdo.ibrahim@edu.com',
      'avatarUrl': null,
      'universityName': 'جامعة الملك عبدالعزيز',
      'enrolledAt': '2026-07-20',
      'status': 'approved',
      'isPaid': true,
    },
  ];

  List<Map<String, dynamic>> get _active =>
      _students.where((s) => s['status'] == 'approved').toList();

  List<Map<String, dynamic>> get _revoked =>
      _students.where((s) => s['status'] == 'rejected').toList();

  List<Map<String, dynamic>> get _filtered {
    final source = _activeTab == 0 ? _active : _revoked;
    final paymentFiltered = source.where((s) {
      if (_paymentFilter == 'paid') return s['isPaid'] == true;
      if (_paymentFilter == 'unpaid') return s['isPaid'] == false;
      return true;
    }).toList();

    if (_search.isEmpty) return paymentFiltered;
    return paymentFiltered
        .where(
          (s) =>
              (s['name'] as String).contains(_search) ||
              (s['phone'] as String).contains(_search) ||
              (s['universityName'] as String).contains(_search),
        )
        .toList();
  }

  int _activeTab = 0; // 0 = enrolled, 1 = revoked

  bool get _allFilteredSelected =>
      _filtered.isNotEmpty &&
      _filtered.every((s) => _selectedIds.contains(s['userId']));

  void _toggleSelectAll() {
    setState(() {
      if (_allFilteredSelected) {
        for (final s in _filtered) {
          _selectedIds.remove(s['userId']);
        }
      } else {
        for (final s in _filtered) {
          _selectedIds.add(s['userId']);
        }
      }
    });
  }

  void _toggleSelect(String userId) {
    setState(() {
      if (_selectedIds.contains(userId)) {
        _selectedIds.remove(userId);
      } else {
        _selectedIds.add(userId);
      }
    });
  }

  void _bulkRevoke() {
    final count = _selectedIds.length;
    final names = _students
        .where((s) => _selectedIds.contains(s['userId']))
        .map((s) => s['name'] as String)
        .join('، ');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        actionsPadding: const EdgeInsets.all(16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.block_rounded,
                color: AppColors.danger,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'إلغاء وصول $count طلاب',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() {
                      for (final s in _students) {
                        if (_selectedIds.contains(s['userId'])) {
                          s['status'] = 'rejected';
                        }
                      }
                      _selectedIds.clear();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم إلغاء وصول $count طالب'),
                        backgroundColor: AppColors.danger,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'تأكيد',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _bulkRestore() {
    final count = _selectedIds.length;
    setState(() {
      for (final s in _students) {
        if (_selectedIds.contains(s['userId'])) {
          s['status'] = 'approved';
        }
      }
      _selectedIds.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text('تم إعادة وصول $count طالب بنجاح'),
          ],
        ),
        backgroundColor: AppColors.statGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _revokeAccess(Map<String, dynamic> student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 24,
            ),
            SizedBox(width: 10),
            Text(
              'إلغاء الوصول',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'هل أنت متأكد من إلغاء وصول "${student['name']}" إلى هذا الكورس؟',
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.2),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.danger,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سيفقد الطالب الوصول فوراً ويمكن إعادته لاحقاً من طلبات الاشتراك.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.danger,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'إلغاء',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => student['status'] = 'rejected');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text('تم إلغاء وصول ${student['name']} بنجاح'),
                    ],
                  ),
                  backgroundColor: AppColors.danger,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.block_rounded, size: 18),
            label: const Text(
              'إلغاء الوصول',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _restoreAccess(Map<String, dynamic> student) {
    setState(() => student['status'] = 'approved');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text('تم إعادة وصول ${student['name']} بنجاح'),
          ],
        ),
        backgroundColor: AppColors.statGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildHeroHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchAndTabs(),
                  const SizedBox(height: 20),
                  Expanded(child: _buildTable()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إدارة الطلاب',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.school_rounded,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  widget.courseTitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      child: Row(
        children: [
          _StatCard(
            icon: Icons.people_alt_rounded,
            label: 'إجمالي الطلاب',
            value: '${_active.length}',
            color: AppColors.primary,
          ),
          const SizedBox(width: 16),
          _StatCard(
            icon: Icons.block_rounded,
            label: 'تم إلغاء وصولهم',
            value: '${_revoked.length}',
            color: AppColors.danger,
          ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }

  Widget _buildSearchAndTabs() {
    final hasSelection = _selectedIds.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Tabs
            _TabBtn(
              label: 'مسجّلون',
              count: _active.length,
              active: _activeTab == 0,
              color: AppColors.primary,
              onTap: () => setState(() {
                _activeTab = 0;
                _search = '';
                _selectedIds.clear();
              }),
            ),
            const SizedBox(width: 10),
            _TabBtn(
              label: 'مُلغى وصولهم',
              count: _revoked.length,
              active: _activeTab == 1,
              color: AppColors.danger,
              onTap: () => setState(() {
                _activeTab = 1;
                _search = '';
                _selectedIds.clear();
              }),
            ),
            const Spacer(),
            // ── Payment Filter ──
            Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _paymentFilter,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Tajawal', // Added just in case
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('جميع الحالات')),
                    DropdownMenuItem(value: 'paid', child: Text('مدفوع')),
                    DropdownMenuItem(value: 'unpaid', child: Text('غير مدفوع')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _paymentFilter = v;
                        _selectedIds.clear();
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            // ── Search ──
            SizedBox(
              width: 260,
              height: 42,
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'ابحث عن طالب...',
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                    size: 19,
                  ),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => setState(() => _search = ''),
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        // ── Bulk Action Bar ──────────────────────────────────
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: hasSelection
              ? Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_selectedIds.length} محدد',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_activeTab == 0)
                        ElevatedButton.icon(
                          onPressed: _bulkRevoke,
                          icon: const Icon(Icons.block_rounded, size: 15),
                          label: const Text(
                            'إلغاء الوصول',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.danger,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      if (_activeTab == 1)
                        OutlinedButton.icon(
                          onPressed: _bulkRestore,
                          icon: const Icon(Icons.restore_rounded, size: 15),
                          label: const Text(
                            'إعادة الوصول',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.statGreen,
                            side: const BorderSide(color: AppColors.statGreen),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() => _selectedIds.clear()),
                        child: const Text(
                          'إلغاء التحديد',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildTable() {
    if (_filtered.isEmpty) return _buildEmptyState();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(
                bottom: BorderSide(color: AppColors.border, width: 1.5),
              ),
            ),
            child: Row(
              children: [
                // Select-all checkbox
                SizedBox(
                  width: 40,
                  child: Checkbox(
                    value: _allFilteredSelected,
                    tristate:
                        !_allFilteredSelected &&
                        _filtered.any(
                          (s) => _selectedIds.contains(s['userId']),
                        ),
                    onChanged: (_) => _toggleSelectAll(),
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(flex: 3, child: _HeaderCell('الطالب')),
                const Expanded(flex: 2, child: _HeaderCell('التواصل')),
                const Expanded(flex: 2, child: _HeaderCell('الجامعة')),
                const Expanded(flex: 2, child: _HeaderCell('تاريخ التسجيل')),
                const Expanded(flex: 1, child: _HeaderCell('الدفع')),
                const SizedBox(width: 130, child: _HeaderCell('الإجراء')),
              ],
            ),
          ),
          // Rows
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _filtered.length,
              itemBuilder: (context, i) {
                final s = _filtered[i];
                final isLast = i == _filtered.length - 1;
                return _StudentRow(
                  student: s,
                  isLast: isLast,
                  isRevoked: _activeTab == 1,
                  isSelected: _selectedIds.contains(s['userId']),
                  onToggleSelect: () => _toggleSelect(s['userId']),
                  onRevoke: () => _revokeAccess(s),
                  onRestore: () => _restoreAccess(s),
                  onTogglePayment: () {
                    setState(() {
                      s['isPaid'] = !(s['isPaid'] ?? false);
                    });
                  },
                );
              },
            ),
          ),
        ],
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
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(
              _activeTab == 0
                  ? Icons.person_search_rounded
                  : Icons.block_rounded,
              size: 56,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _activeTab == 0
                ? 'لا يوجد طلاب مسجلون في هذا الكورس'
                : 'لا يوجد طلاب مُلغى وصولهم',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'سيظهر الطلاب هنا بعد قبول طلبات الاشتراك',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Stat Card ──────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: color,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Tab Button ─────────────────────────────────────────────────────────────────
class _TabBtn extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _TabBtn({
    required this.label,
    required this.count,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? color : AppColors.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: active ? color : AppColors.textSecondary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: active ? color : AppColors.border,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: active ? Colors.white : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header Cell ────────────────────────────────────────────────────────────────
class _HeaderCell extends StatelessWidget {
  final String title;
  const _HeaderCell(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
        letterSpacing: 0.2,
      ),
    );
  }
}

// ── Student Row ────────────────────────────────────────────────────────────────
class _StudentRow extends StatefulWidget {
  final Map<String, dynamic> student;
  final bool isLast;
  final bool isRevoked;
  final bool isSelected;
  final VoidCallback onToggleSelect;
  final VoidCallback onRevoke;
  final VoidCallback onRestore;
  final VoidCallback onTogglePayment;

  const _StudentRow({
    required this.student,
    required this.isLast,
    required this.isRevoked,
    required this.isSelected,
    required this.onToggleSelect,
    required this.onRevoke,
    required this.onRestore,
    required this.onTogglePayment,
  });

  @override
  State<_StudentRow> createState() => _StudentRowState();
}

class _StudentRowState extends State<_StudentRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    final initials = (s['name'] as String).isNotEmpty
        ? (s['name'] as String)[0]
        : '?';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: widget.isSelected
              ? AppColors.primary.withValues(alpha: 0.07)
              : _hovered
              ? AppColors.primaryLight.withValues(alpha: 0.4)
              : AppColors.surface,
          border: Border(
            bottom: widget.isLast
                ? BorderSide.none
                : BorderSide(
                    color: widget.isSelected
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : AppColors.border,
                  ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: Row(
            children: [
              // Checkbox / Avatar toggle
              GestureDetector(
                onTap: widget.onToggleSelect,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: (widget.isSelected || _hovered)
                      ? Checkbox(
                          value: widget.isSelected,
                          onChanged: (_) => widget.onToggleSelect(),
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        )
                      : Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primaryLight
                                  .withValues(alpha: 0.6),
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (widget.isRevoked)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: AppColors.danger,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(width: 16),
              // Name
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s['name'],
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: widget.isRevoked
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        decoration: widget.isRevoked
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: AppColors.textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '#${s['requestId']}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Contact
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s['phone'],
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (s['email'] != null)
                      Text(
                        s['email'],
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              // University
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_balance_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s['universityName'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              // Enrolled date
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s['enrolledAt'],
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Payment Status
              Expanded(
                flex: 1,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Tooltip(
                    message: 'تغيير حالة الدفع',
                    child: InkWell(
                      onTap: widget.onTogglePayment,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: s['isPaid'] == true
                              ? AppColors.statGreen.withValues(alpha: 0.1)
                              : AppColors.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          s['isPaid'] == true ? 'مدفوع' : 'غير مدفوع',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: s['isPaid'] == true
                                ? AppColors.statGreen
                                : AppColors.danger,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Action
              SizedBox(
                width: 130,
                child: widget.isRevoked
                    ? OutlinedButton.icon(
                        onPressed: widget.onRestore,
                        icon: const Icon(Icons.restore_rounded, size: 15),
                        label: const Text(
                          'إعادة الوصول',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.statGreen,
                          side: const BorderSide(color: AppColors.statGreen),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: widget.onRevoke,
                        icon: const Icon(Icons.block_rounded, size: 15),
                        label: const Text(
                          'إلغاء الوصول',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger.withValues(
                            alpha: 0.08,
                          ),
                          foregroundColor: AppColors.danger,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: AppColors.danger.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
