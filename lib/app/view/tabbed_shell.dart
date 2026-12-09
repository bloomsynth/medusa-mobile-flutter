import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medusa_mobile/l10n/l10n.dart';
import 'package:medusa_mobile/theme/app_colors.dart';

/// Home · Categories · Collections · Profile, with the storefront's own
/// 64 px tab bar.
class TabbedShell extends StatelessWidget {
  const TabbedShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    // The ids are stable semantics identifiers for UI tests (Maestro).
    final tabs = [
      ('home', l10n.home, Icons.home_outlined),
      ('categories', l10n.categories, Icons.grid_view_outlined),
      ('collections', l10n.collections, Icons.menu),
      ('profile', l10n.profile, Icons.person_outline),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: shell,
      bottomNavigationBar: Material(
        color: colors.background,
        elevation: 8,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _TabItem(
                      id: tabs[i].$1,
                      label: tabs[i].$2,
                      icon: tabs[i].$3,
                      selected: shell.currentIndex == i,
                      onTap: () => shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primary : colors.content;
    return Semantics(
      container: true,
      identifier: 'tab-$id',
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
