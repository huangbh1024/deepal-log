import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/format/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_background.dart';
import '../../../core/widgets/soft_pill_button.dart';
import '../../energy/domain/providers.dart';
import '../data/widget_host.dart';
import '../data/widget_intake.dart';
import '../domain/providers.dart';
import '../domain/widget_pack.dart';
import '../domain/widget_reading.dart';
import '../domain/widget_reading_decoder.dart';
import '../domain/widget_snapshot.dart';

/// 「车况数据源 · 官方小组件」页面：
/// 下载服务端下发的适配包 → 绑定深蓝官方桌面小组件 → 读取并上报车况。
class WidgetSourcePage extends ConsumerStatefulWidget {
  const WidgetSourcePage({super.key});

  @override
  ConsumerState<WidgetSourcePage> createState() => _WidgetSourcePageState();
}

class _WidgetSourcePageState extends ConsumerState<WidgetSourcePage> {
  WidgetPack? _pack;
  List<BoundWidget> _bound = const [];
  WidgetReadOutcome? _outcome;
  WidgetReading? _saved;
  String? _notice;
  bool _busy = false;
  bool _restoring = true;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  Future<void> _restore() async {
    final cache = ref.read(widgetPackCacheProvider);
    final pack = await cache.read(deepalWidgetPackId);
    List<BoundWidget> bound = const [];
    try {
      bound = await ref.read(widgetHostProvider).boundWidgets();
    } on Object {
      // 没有原生桥（如桌面/测试环境）时按「未绑定」处理。
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _pack = pack;
      _bound = bound;
      _restoring = false;
    });
  }

  void _setNotice(String? notice) {
    if (!mounted) {
      return;
    }
    setState(() => _notice = notice);
  }

  Future<void> _downloadPack() async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final pack = await ref
          .read(widgetPackRepositoryProvider)
          .downloadPack(deepalWidgetPackId);
      await ref.read(widgetPackCacheProvider).save(pack);
      if (!mounted) {
        return;
      }
      setState(() {
        _pack = pack;
        _notice = '已下载适配包 v${pack.version}';
      });
    } catch (error) {
      _setNotice('下载配置失败：$error');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _collect({bool refresh = false}) async {
    final pack = _pack;
    if (pack == null) {
      _setNotice('请先下载小组件适配包');
      return;
    }
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final intake = WidgetIntake(
        host: ref.read(widgetHostProvider),
        readings: ref.read(widgetReadingRepositoryProvider),
      );
      final result = await intake.collect(pack, refresh: refresh);
      if (!mounted) {
        return;
      }
      setState(() {
        _bound = result.bindings;
        _outcome = result.outcome;
        _saved = result.saved ?? _saved;
        _notice = result.outcome.isOk ? null : result.outcome.message;
      });
      if (result.outcome.isOk) {
        // 服务端已把电量 / 续航投影到 vehicles，首页重新拉一次就能看到。
        ref.invalidate(energyOverviewProvider);
      }
    } catch (error) {
      _setNotice('读取小组件失败：${describeWidgetHostError(error)}');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final pack = _pack;
    return Scaffold(
      backgroundColor: context.palette.background,
      body: AppPageBackground(
        child: SafeArea(
          child: Column(
            children: [
              _PageHeader(onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    tokens.pagePadding,
                    tokens.spaceSm,
                    tokens.pagePadding,
                    tokens.spaceXl + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    _packCard(pack),
                    SizedBox(height: tokens.spaceMd),
                    _widgetsCard(pack),
                    if (_outcome != null || _saved != null) ...[
                      SizedBox(height: tokens.spaceMd),
                      _resultCard(),
                    ],
                    if (_notice != null) ...[
                      SizedBox(height: tokens.spaceMd),
                      _noticeText(_notice!),
                    ],
                    SizedBox(height: tokens.spaceMd),
                    _howToCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _packCard(WidgetPack? pack) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('小组件适配包', style: textTheme.titleMedium)),
              SoftPillButton(
                label: pack == null ? '下载配置' : '重新下载',
                icon: Icons.download_rounded,
                onPressed: _busy ? () {} : () => unawaited(_downloadPack()),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          if (_restoring)
            Text('读取本地配置…', style: textTheme.bodyMedium)
          else if (pack == null)
            Text(
              '还没有下载配置。配置由服务端下发：告诉 App 去深蓝小组件的哪个 View 读哪个字段，'
              '官方 App 改版时更新服务端即可。',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            )
          else ...[
            Text(
              '${pack.name} · v${pack.version}',
              style: textTheme.bodyLarge?.copyWith(color: palette.onSurface),
            ),
            SizedBox(height: tokens.spaceXs),
            Text(
              '${pack.packageName} · ${pack.providers.length} 个小组件 · schema ${pack.schema}',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _widgetsCard(WidgetPack? pack) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('官方小组件', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          if (pack == null)
            Text(
              '下载适配包后，这里会列出需要绑定的深蓝小组件。',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            )
          else
            for (final provider in pack.providers) ...[
              _providerRow(provider),
              SizedBox(height: tokens.spaceXs),
            ],
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              SoftPillButton(
                label: '读取并上报',
                icon: Icons.refresh_rounded,
                onPressed: _busy ? () {} : () => unawaited(_collect()),
              ),
              SizedBox(width: tokens.spaceSm),
              SoftPillButton(
                label: '刷新小组件',
                icon: Icons.autorenew_rounded,
                onPressed: _busy
                    ? () {}
                    : () => unawaited(_collect(refresh: true)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _providerRow(WidgetPackProvider provider) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final binding = _bound.where((w) => w.provider == provider.provider);
    final bound = binding.isEmpty ? null : binding.first;
    return Row(
      children: [
        Icon(
          bound == null ? Icons.circle_outlined : Icons.check_circle_rounded,
          size: 16,
          color: bound == null ? palette.onSurfaceVariant : palette.primary,
        ),
        SizedBox(width: tokens.spaceSm),
        Expanded(
          child: Text(
            '${_roleLabel(provider.role)} · ${_shortProviderName(provider.provider)}',
            style: textTheme.bodyLarge?.copyWith(color: palette.onSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        Text(
          bound == null ? '未绑定' : '已绑定 #${bound.widgetId}',
          style: textTheme.bodyMedium?.copyWith(
            color: bound == null ? palette.onSurfaceVariant : palette.primary,
          ),
        ),
      ],
    );
  }

  Widget _resultCard() {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final reading = _saved ?? _outcome?.reading;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('最近一次读数', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          if (reading == null)
            Text(
              _outcome?.message ?? '暂无读数',
              style: textTheme.bodyMedium?.copyWith(color: palette.error),
            )
          else ...[
            _metricRow('电量', '${_trim(reading.batteryPercent)}%'),
            _metricRow('续航', '${_trim(reading.rangeKm)} km'),
            if (reading.statusText.isNotEmpty)
              _metricRow('状态', reading.statusText),
            _metricRow('更新时间', formatDateTimeMinute(reading.capturedAt)),
            if (reading.yesterdayKm != null)
              _metricRow('昨日里程', '${_trim(reading.yesterdayKm!)} km'),
            if (reading.yesterdayKwhPer100Km != null)
              _metricRow(
                '昨日电耗',
                '${_trim(reading.yesterdayKwhPer100Km!)} kWh/100km',
              ),
            if (reading.yesterdayFuelLPer100Km != null)
              _metricRow(
                '昨日油耗',
                '${_trim(reading.yesterdayFuelLPer100Km!)} L/100km',
              ),
          ],
          if (_outcome != null && _outcome!.isOk && _saved != null)
            Padding(
              padding: EdgeInsets.only(top: tokens.spaceSm),
              child: Text(
                '已上报服务端，首页车辆信息已同步。',
                style: textTheme.bodyMedium?.copyWith(color: palette.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _metricRow(String label, String value) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spaceXs / 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: textTheme.bodyLarge?.copyWith(color: palette.onSurface),
          ),
        ],
      ),
    );
  }

  Widget _noticeText(String notice) {
    final palette = context.palette;
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
      child: Text(
        notice,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: palette.onSurfaceVariant),
      ),
    );
  }

  Widget _howToCard() {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    const steps = [
      '1. 直接点「读取并上报」：首次会弹系统授权页，点「允许」后 App 会自己绑定深蓝官方小组件，不用在桌面添加。',
      '2. 先在深蓝 App 里登录，小组件能正常显示车况。',
      '3. App 用系统 AppWidgetHost 读出小组件里的数值并上报服务端。',
      '4. 小组件数据不是最新的，就点「刷新小组件」让它自己刷新一次再读。',
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('怎么用', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          for (final step in steps) ...[
            Text(
              step,
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            ),
            SizedBox(height: tokens.spaceXs),
          ],
          Text(
            '不需要 root，也不需要 LSPosed 模块。',
            style: textTheme.bodyMedium?.copyWith(color: palette.primary),
          ),
        ],
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceXs,
        tokens.spaceSm,
        tokens.pagePadding,
        tokens.spaceXs,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: Icon(Icons.arrow_back_rounded, color: palette.onSurface),
            tooltip: '返回',
          ),
          Text('车况数据源', style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

String _roleLabel(String role) => switch (role) {
  'vehicle' => '车况主卡',
  'dailyReport' => '昨日行车',
  _ => role,
};

String _shortProviderName(String provider) {
  final index = provider.lastIndexOf('.');
  return index < 0 ? provider : provider.substring(index + 1);
}

/// 76.0 → `76`；14.8 → `14.8`。
String _trim(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(1);
}
