import 'package:material_ui/material_ui.dart';

import '../core/format/formatters.dart';
import '../core/widgets/empty_state.dart';
import '../features/energy/domain/record_energy_models.dart';
import '../features/energy/presentation/energy_home_page.dart';
import '../features/energy/presentation/widgets/record_energy_sheet.dart';
import 'app_bottom_nav.dart';
import 'theme/app_colors.dart';
import 'theme/app_tokens.dart';

/// 应用主壳：IndexedStack 保留各 Tab 状态 + 悬浮底部导航。
///
/// 页面自带头部（见 EnergyHomePage），因此这里不再套 AppBar；
/// 其余 Tab 目前是占位页，后续接入真实页面时替换对应 child 即可。
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _tab = AppTab.home;

  Future<void> _openRecordSheet() async {
    final draft = await showRecordEnergySheet(context);
    if (!mounted || draft == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final detail = draft.type == RecordType.charge
        ? '${draft.kwh.toStringAsFixed(1)} kWh · '
              '${formatYuanDetail(draft.costCents)}'
        : formatYuanDetail(draft.costCents);
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('已记一笔${draft.type.label} · $detail'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _tab.index,
              children: [
                EnergyHomePage(onOpenRecord: _openRecordSheet),
                const _PlaceholderPage(
                  title: '账单',
                  icon: Icons.receipt_long_rounded,
                ),
                const _PlaceholderPage(
                  title: '统计',
                  icon: Icons.pie_chart_rounded,
                ),
                const _PlaceholderPage(title: '我的', icon: Icons.person_rounded),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppBottomNav(
              selected: _tab,
              onSelect: (tab) => setState(() => _tab = tab),
              onAdd: _openRecordSheet,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.primarySoft.withValues(alpha: 0.7),
            palette.surface,
            palette.surfaceContainerLow,
          ],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.pagePadding,
            tokens.spaceLg,
            tokens.pagePadding,
            tokens.bottomContentInset + safeBottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: textTheme.headlineSmall),
              Expanded(
                child: Center(
                  child: EmptyState(icon: icon, title: '$title页建设中'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
