import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_page_background.dart';
import '../../../core/widgets/app_top_header.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_error.dart';
import '../domain/bill_models.dart';
import '../domain/bill_presenter.dart';
import '../domain/providers.dart';
import 'widgets/bill_filter_bar.dart';
import 'widgets/bill_group_section.dart';
import 'widgets/month_bill_summary_card.dart';

/// 智行账单：本月汇总 + 分类筛选 + 按时间分组的明细列表。
///
/// 页面只依赖 provider；加载 / 失败 / 有数据三态与下拉刷新沿用首页约定。
class BillsPage extends ConsumerStatefulWidget {
  const BillsPage({super.key, required this.onOpenRecord});

  /// 「扫小票」入口：打开 AppShell 持有的记能耗弹层。
  final VoidCallback onOpenRecord;

  @override
  ConsumerState<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends ConsumerState<BillsPage> {
  BillCategory? _selectedCategory;

  Future<void> _refresh() async {
    ref.invalidate(billsOverviewProvider);
    try {
      await ref.read(billsOverviewProvider.future);
    } catch (error) {
      debugPrint('刷新账单数据失败：$error');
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
    final overviewAsync = ref.watch(billsOverviewProvider);
    final overview = overviewAsync.asData?.value;
    return AppPageBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopHeader(
              title: '智行能耗',
              statusLabel: overview?.vehicleStatusLabel,
              actionLabel: '扫小票',
              actionIcon: Icons.document_scanner_outlined,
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
                      message: '账单数据加载失败：$error',
                      onRetry: () => ref.invalidate(billsOverviewProvider),
                    ),
                  ],
                ),
                data: (data) => _BillsBody(
                  data: data,
                  selectedCategory: _selectedCategory,
                  onSelectCategory: (category) =>
                      setState(() => _selectedCategory = category),
                  onRefresh: _refresh,
                  onPrevMonth: () => _showMessage('暂无上月账单'),
                  onNextMonth: () => _showMessage('已是最新月份'),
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

class _BillsBody extends StatelessWidget {
  const _BillsBody({
    required this.data,
    required this.selectedCategory,
    required this.onSelectCategory,
    required this.onRefresh,
    required this.onPrevMonth,
    required this.onNextMonth,
  });

  final BillsOverview data;
  final BillCategory? selectedCategory;
  final ValueChanged<BillCategory?> onSelectCategory;
  final Future<void> Function() onRefresh;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final filters = buildBillFilters(data.groups);
    final visibleGroups = filterBillGroups(data.groups, selectedCategory);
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
            MonthBillSummaryCard(
              summary: data.summary,
              onPrevMonth: onPrevMonth,
              onNextMonth: onNextMonth,
            ),
            SizedBox(height: tokens.spaceSection),
            BillFilterBar(
              filters: filters,
              selected: selectedCategory,
              onSelected: onSelectCategory,
            ),
            SizedBox(height: tokens.spaceSection),
            if (visibleGroups.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_rounded,
                title: '暂无该类账单',
              )
            else
              for (var i = 0; i < visibleGroups.length; i++) ...[
                if (i > 0) SizedBox(height: tokens.spaceLg),
                BillGroupSection(group: visibleGroups[i]),
              ],
          ],
        ),
      ),
    );
  }
}
