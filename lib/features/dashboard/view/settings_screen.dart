import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/banner_cubit.dart';
import '../repository/banner_repository.dart';
import 'banner_settings_screen.dart';
import '../cubit/whatsapp_settings_cubit.dart';
import '../repository/whatsapp_settings_repository.dart';
import 'whatsapp_settings_screen.dart';

// ─── Settings Screen ──────────────────────────────────────────────────────────
/// A split-panel settings hub.
/// Left : navigation list of settings sections.
/// Right: content of the selected section.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _selected = 0;

  static const _sections = <_SettingsSection>[
    _SettingsSection(
      icon: Icons.image_rounded,
      title: 'تعديل البانر',
      description: 'تغيير صورة البانر الرئيسي في التطبيق',
      color: AppColors.statPurple,
    ),
    _SettingsSection(
      icon: Icons.chat_bubble_rounded,
      title: 'إعدادات واتساب',
      description: 'تغيير رقم واتساب الخاص بالدعم الفني',
      color: AppColors.success,
    ),
    // Add more settings sections here in the future.
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 1100;
    return isWide ? _buildWideLayout() : _buildNarrowLayout();
  }

  // ── Wide: side-by-side panels ────────────────────────────────────────────
  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 240,
          child: _SettingsNav(
            sections: _sections,
            selected: _selected,
            onSelected: (i) => setState(() => _selected = i),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(child: _buildContent()),
      ],
    );
  }

  // ── Narrow: stacked ──────────────────────────────────────────────────────
  Widget _buildNarrowLayout() {
    return Column(
      children: [
        _SettingsNav(
          sections: _sections,
          selected: _selected,
          onSelected: (i) => setState(() => _selected = i),
          horizontal: true,
        ),
        const SizedBox(height: 20),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildContent() {
    return switch (_selected) {
      0 => BlocProvider(
          create: (_) => BannerCubit(repository: BannerRepository()),
          child: const BannerSettingsScreen(),
        ),
      1 => BlocProvider(
          create: (_) => WhatsappSettingsCubit(repository: WhatsappSettingsRepository()),
          child: const WhatsappSettingsScreen(),
        ),
      _ => const SizedBox.shrink(),
    };
  }
}

// ─── Settings Nav Panel ───────────────────────────────────────────────────────
class _SettingsNav extends StatelessWidget {
  final List<_SettingsSection> sections;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool horizontal;

  const _SettingsNav({
    required this.sections,
    required this.selected,
    required this.onSelected,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = sections.asMap().entries.map((e) => _SettingsNavTile(
          section: e.value,
          isActive: selected == e.key,
          onTap: () => onSelected(e.key),
          compact: horizontal,
        ));

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: horizontal
          ? Row(children: tiles.toList())
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: tiles.toList()),
    );
  }
}

// ─── Nav Tile ─────────────────────────────────────────────────────────────────
class _SettingsNavTile extends StatefulWidget {
  final _SettingsSection section;
  final bool isActive;
  final VoidCallback onTap;
  final bool compact;

  const _SettingsNavTile({
    required this.section,
    required this.isActive,
    required this.onTap,
    this.compact = false,
  });

  @override
  State<_SettingsNavTile> createState() => _SettingsNavTileState();
}

class _SettingsNavTileState extends State<_SettingsNavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.section;
    final bg = widget.isActive
        ? s.color.withValues(alpha: 0.12)
        : _hovered
            ? AppColors.background
            : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.all(4),
          padding: widget.compact
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: widget.isActive
                ? Border.all(color: s.color.withValues(alpha: 0.3))
                : null,
          ),
          child: widget.compact
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(s.icon, size: 16,
                        color: widget.isActive ? s.color : AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      s.title,
                      style: TextStyle(
                        fontWeight: widget.isActive ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 13,
                        color: widget.isActive ? s.color : AppColors.textSecondary,
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.isActive
                            ? s.color.withValues(alpha: 0.15)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(s.icon, size: 18,
                          color: widget.isActive ? s.color : AppColors.textSecondary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: TextStyle(
                              fontWeight:
                                  widget.isActive ? FontWeight.w800 : FontWeight.w600,
                              fontSize: 14,
                              color: widget.isActive
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.description,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (widget.isActive)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            color: s.color, shape: BoxShape.circle),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─── Section Model ────────────────────────────────────────────────────────────
class _SettingsSection {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}
