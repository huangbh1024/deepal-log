import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_page_background.dart';
import '../../../core/widgets/app_top_header.dart';
import '../../../core/widgets/section_error.dart';
import '../../widget_reading/domain/providers.dart';
import '../domain/energy_models.dart';
import '../domain/providers.dart';
import 'widgets/expense_breakdown_card.dart';
import 'widgets/quick_data_section.dart';
import 'widgets/quick_tools_section.dart';
import 'widgets/recent_records_section.dart';
import 'widgets/trend_card.dart';
import 'widgets/vehicle_hero_card.dart';

/// 智行能耗总览（融合版）首页。
///
/// 页面只依赖 provider；加载 / 失败 / 有数据三态与下拉刷新沿用模板约定。
class EnergyHomePage extends ConsumerStatefulWidget {
  const EnergyHomePage({super.key, required this.onOpenRecord});

  final VoidCallback onOpenRecord;

  @override
  ConsumerState<EnergyHomePage> createState() => _EnergyHomePageState();
}

class _EnergyHomePageState extends ConsumerState<EnergyHomePage> {
  final _trendKey = GlobalKey();

  Future<void> _refresh() async {
    // 官方小组件的读数会投影到服务端车辆信息，必须先读完并上报，再拉总览；
    // 否则总览拿到的仍是刷新前的旧车况。
    var widgetNotice = '';
    try {
      final result = await ref.read(widgetReadingRefresherProvider).refresh();
      widgetNotice = result.message;
    } catch (error) {
      widgetNotice = '刷新小组件失败：$error';
    }

    ref.invalidate(energyOverviewProvider);
    try {
      await ref.read(energyOverviewProvider.future);
    } catch (error) {
      debugPrint('刷新能耗数据失败：$error');
    }
    if (widgetNotice.isNotEmpty && mounted) {
      _showMessage(widgetNotice);
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _scrollToTrend() {
    final target = _trendKey.currentContext;
    if (target == null) {
      return;
    }
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: 0.05,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final overviewAsync = ref.watch(energyOverviewProvider);
    final overview = overviewAsync.asData?.value;
    return AppPageBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopHeader(
              title: '智行能耗',
              statusLabel: overview?.vehicle.statusLabel,
              actionLabel: '记能耗',
              actionIcon: Icons.add_circle_outline_rounded,
              onAction: widget.onOpenRecord,
              unreadCount: overview?.vehicle.unreadNotifications ?? 0,
              onNotifications: () => _showMessage(
                '${overview?.vehicle.unreadNotifications ?? 0} 条未读提醒',
              ),
            ),
            Expanded(
              child: overviewAsync.when(
                loading: () => const _LoadingState(),
                error: (error, stackTrace) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(tokens.pagePadding),
                  children: [
                    SectionError(
                      message: '能耗数据加载失败：$error',
                      onRetry: () => ref.invalidate(energyOverviewProvider),
                    ),
                  ],
                ),
                data: (data) => _OverviewBody(
                  data: data,
                  trendKey: _trendKey,
                  onRefresh: _refresh,
                  onViewTrend: _scrollToTrend,
                  onSwitchVehicle: () => _showMessage('当前仅有一辆车辆'),
                  onViewAllRecords: () => _showMessage('全部记录功能开发中'),
                  onOpenTimeline: () => _showMessage('行程回顾功能开发中'),
                  onOpenRangeRate: () => _showMessage('续航达成率功能开发中'),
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

class _OverviewBody extends StatelessWidget {
  const _OverviewBody({
    required this.data,
    required this.trendKey,
    required this.onRefresh,
    required this.onViewTrend,
    required this.onSwitchVehicle,
    required this.onViewAllRecords,
    required this.onOpenTimeline,
    required this.onOpenRangeRate,
  });

  final EnergyOverview data;
  final Key trendKey;
  final Future<void> Function() onRefresh;
  final VoidCallback onViewTrend;
  final VoidCallback onSwitchVehicle;
  final VoidCallback onViewAllRecords;
  final VoidCallback onOpenTimeline;
  final VoidCallback onOpenRangeRate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VehicleHeroCard(
              vehicle: data.vehicle,
              cost: data.cost,
              onSwitchVehicle: onSwitchVehicle,
            ),
            SizedBox(height: tokens.spaceSection),
            QuickDataSection(
              metrics: data.quickMetrics,
              onViewTrend: onViewTrend,
            ),
            SizedBox(height: tokens.spaceSection),
            TrendCard(key: trendKey, periods: data.trendPeriods),
            SizedBox(height: tokens.spaceSection),
            ExpenseBreakdownCard(breakdown: data.expenses),
            SizedBox(height: tokens.spaceSection),
            RecentRecordsSection(
              records: data.recentRecords,
              onViewAll: onViewAllRecords,
            ),
            SizedBox(height: tokens.spaceSection),
            QuickToolsSection(
              onOpenTimeline: onOpenTimeline,
              onOpenRangeRate: onOpenRangeRate,
            ),
          ],
        ),
      ),
    );
  }
}
