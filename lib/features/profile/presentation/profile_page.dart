import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_page_background.dart';
import '../../../core/widgets/app_top_header.dart';
import '../../../core/widgets/section_error.dart';
import '../domain/profile_models.dart';
import '../domain/profile_presenter.dart';
import '../domain/providers.dart';
import '../../widget_reading/presentation/widget_source_entry.dart';
import 'widgets/app_identity_card.dart';
import 'widgets/budget_rate_card.dart';
import 'widgets/owner_vehicle_card.dart';
import 'widgets/vehicle_management_card.dart';

/// 我的：车主与车辆档案 + 月度预算与电价 + 车辆标定与数据管理 + 关于应用。
///
/// 页面只依赖 provider；加载 / 失败 / 有数据三态与下拉刷新沿用首页约定。
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, required this.onOpenRecord});

  /// 顶栏「记能耗」入口：打开 AppShell 持有的记能耗弹层。
  final VoidCallback onOpenRecord;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  /// 用户切换过的偏好开关；null 表示跟随仓库默认值。
  ProfilePreferences? _preferences;

  Future<void> _refresh() async {
    ref.invalidate(profileOverviewProvider);
    try {
      await ref.read(profileOverviewProvider.future);
    } catch (error) {
      debugPrint('刷新个人中心数据失败：$error');
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  /// 切换偏好开关：先乐观更新界面，再用 `PATCH /api/profile/preferences`
  /// 的返回校正；失败回滚并提示。
  Future<void> _togglePreference(
    ProfileSwitch which,
    ProfilePreferences current,
  ) async {
    final next = togglePreference(current, which);
    setState(() => _preferences = next);
    try {
      final saved = await ref
          .read(profilePreferencesRepositoryProvider)
          .updatePreferences(
            preferencePatch(which, preferenceValue(next, which)),
          );
      if (!mounted || !identical(_preferences, next)) {
        return;
      }
      setState(() => _preferences = saved);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _preferences = current);
      _showMessage('设置保存失败：$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final overviewAsync = ref.watch(profileOverviewProvider);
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
                      message: '个人中心加载失败：$error',
                      onRetry: () => ref.invalidate(profileOverviewProvider),
                    ),
                  ],
                ),
                data: (data) {
                  final preferences = _preferences ?? data.preferences;
                  return _ProfileBody(
                    data: data,
                    preferences: preferences,
                    onToggle: (which) =>
                        unawaited(_togglePreference(which, preferences)),
                    onRefresh: _refresh,
                    onEditProfile: () => _showMessage('车辆档案编辑功能开发中'),
                    onTapItem: (item) {
                      switch (item.kind) {
                        case ManagementItemKind.ocrClassify:
                          unawaited(
                            _togglePreference(
                              ProfileSwitch.ocrAutoClassify,
                              preferences,
                            ),
                          );
                        case ManagementItemKind.calibration:
                          _showMessage('电池容量与 WLTP 标定功能开发中');
                        case ManagementItemKind.backup:
                          _showMessage('能耗与账单明细备份功能开发中');
                      }
                    },
                  );
                },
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

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.data,
    required this.preferences,
    required this.onToggle,
    required this.onRefresh,
    required this.onEditProfile,
    required this.onTapItem,
  });

  final ProfileOverview data;
  final ProfilePreferences preferences;
  final ValueChanged<ProfileSwitch> onToggle;
  final Future<void> Function() onRefresh;
  final VoidCallback onEditProfile;
  final ValueChanged<ManagementItem> onTapItem;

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
            OwnerVehicleCard(owner: data.owner, onEdit: onEditProfile),
            SizedBox(height: tokens.spaceSection),
            BudgetRateCard(
              budget: data.budget,
              rates: data.rates,
              preferences: preferences,
              onToggle: onToggle,
            ),
            SizedBox(height: tokens.spaceSection),
            VehicleManagementCard(
              items: data.managementItems,
              calibration: data.calibration,
              ocrAutoClassify: preferences.ocrAutoClassify,
              onTapItem: onTapItem,
            ),
            SizedBox(height: tokens.spaceSection),
            const WidgetSourceEntryCard(),
            SizedBox(height: tokens.spaceSection),
            AppIdentityCard(identity: data.appIdentity),
          ],
        ),
      ),
    );
  }
}
