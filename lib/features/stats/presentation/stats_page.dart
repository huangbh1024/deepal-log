import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_page_background.dart';
import '../../../core/widgets/app_top_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_error.dart';
import '../domain/providers.dart';
import '../domain/stats_models.dart';
import '../domain/stats_presenter.dart';
import 'widgets/charging_structure_card.dart';
import 'widgets/daily_consumption_card.dart';
import 'widgets/efficiency_score_card.dart';
import 'widgets/energy_split_card.dart';
import 'widgets/stats_period_tabs.dart';

/// 能耗趋势统计：周期切换 + 电耗主卡 + 每日波动 + 能耗拆解 + 补能结构。
///
/// 页面只依赖 provider；加载 / 失败 / 有数据三态与下拉刷新沿用首页约定。
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key, required this.onOpenRecord});

  /// 顶栏「记能耗」入口：打开 AppShell 持有的记能耗弹层。
  final VoidCallback onOpenRecord;

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  /// 用户手动选中的周期；null 表示跟随数据的默认周期。
  StatsPeriod? _selectedPeriod;

  Future<void> _refresh() async {
    ref.invalidate(statsOverviewProvider);
    try {
      await ref.read(statsOverviewProvider.future);
    } catch (error) {
      debugPrint('刷新统计数据失败：$error');
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final overviewAsync = ref.watch(statsOverviewProvider);
    final overview = overviewAsync.asData?.value;
    return AppPageBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopHeader(
              title: '智行能耗',
              statusLabel: overview?.vehicleStatusLabel,
              actionLabel: '记能耗',
              actionIcon: Icons.add_circle_outline_rounded,
              onAction: widget.onOpenRecord,
              unreadCount: overview?.unreadNotifications ?? 0,
              onNotifications: () =>
                  _showMessage('${overview?.unreadNotifications ?? 0} 条未读提醒'),
            ),
            Expanded(
              child: overviewAsync.when(
                loading: () => const _LoadingState(),
                error: (error, stackTrace) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(tokens.pagePadding),
                  children: [
                    SectionError(
                      message: '统计数据加载失败：$error',
                      onRetry: () => ref.invalidate(statsOverviewProvider),
                    ),
                  ],
                ),
                data: (data) => _StatsBody(
                  data: data,
                  selectedPeriod: _selectedPeriod,
                  onSelectPeriod: (period) =>
                      setState(() => _selectedPeriod = period),
                  onRefresh: _refresh,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(color: context.palette.primary),
    );
  }
}

class _StatsBody extends StatelessWidget {
  const _StatsBody({
    required this.data,
    required this.selectedPeriod,
    required this.onSelectPeriod,
    required this.onRefresh,
  });

  final StatsOverview data;
  final StatsPeriod? selectedPeriod;
  final ValueChanged<StatsPeriod> onSelectPeriod;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final snapshot = _resolveSnapshot();
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: palette.primary,
      backgroundColor: palette.surfaceLowest,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          tokens.pagePadding,
          tokens.spaceSm,
          tokens.pagePadding,
          tokens.bottomContentInset + safeBottom,
        ),
        child: snapshot == null
            ? const EmptyState(icon: Icons.pie_chart_rounded, title: '暂无统计数据')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StatsPeriodTabs(
                    periods: [for (final item in data.snapshots) item.period],
                    selected: snapshot.period,
                    onSelected: onSelectPeriod,
                  ),
                  SizedBox(height: tokens.spaceSection),
                  EfficiencyScoreCard(score: snapshot.score),
                  SizedBox(height: tokens.spaceSection),
                  DailyConsumptionCard(
                    points: snapshot.daily,
                    referenceKwhPer100Km: data.referenceKwhPer100Km,
                  ),
                  SizedBox(height: tokens.spaceSection),
                  EnergySplitCard(
                    items: snapshot.splits,
                    totalKwh: snapshot.score.totalKwh,
                  ),
                  SizedBox(height: tokens.spaceSection),
                  ChargingStructureCard(
                    charging: snapshot.charging,
                    period: snapshot.period,
                  ),
                ],
              ),
      ),
    );
  }

  /// 优先用用户选中的周期；数据缺失时退回默认周期，再退回第一条。
  StatsSnapshot? _resolveSnapshot() {
    if (data.snapshots.isEmpty) {
      return null;
    }
    final preferred = selectedPeriod ?? data.defaultPeriod;
    return snapshotFor(data.snapshots, preferred) ?? data.snapshots.first;
  }
}
