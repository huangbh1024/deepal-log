import 'package:material_ui/material_ui.dart';

import '../core/format/formatters.dart';
import '../features/bills/presentation/bills_page.dart';
import '../features/energy/domain/record_energy_models.dart';
import '../features/energy/presentation/energy_home_page.dart';
import '../features/energy/presentation/widgets/record_energy_sheet.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/stats/presentation/stats_page.dart';
import 'app_bottom_nav.dart';
import 'theme/app_colors.dart';

/// 应用主壳：IndexedStack 保留各 Tab 状态 + 悬浮底部导航。
///
/// 页面自带头部（见 EnergyHomePage），因此这里不再套 AppBar；
/// 四个 Tab 依次是首页、账单、统计、我的。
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
                BillsPage(onOpenRecord: _openRecordSheet),
                StatsPage(onOpenRecord: _openRecordSheet),
                ProfilePage(onOpenRecord: _openRecordSheet),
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
