import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_providers.dart';
import '../data/widget_host.dart';
import '../data/widget_pack_cache.dart';
import '../data/widget_pack_repository.dart';
import '../data/widget_reading_repository.dart';

/// 小组件适配包仓库（列表 / 下载）。
final widgetPackRepositoryProvider = Provider<WidgetPackRepository>(
  (ref) => HttpWidgetPackRepository(ref.watch(apiClientProvider)),
);

/// 已下载适配包的本地缓存。
final widgetPackCacheProvider = Provider<WidgetPackCache>(
  (ref) => FileWidgetPackCache(),
);

/// 小组件读数上报 / 查询。
final widgetReadingRepositoryProvider = Provider<WidgetReadingRepository>(
  (ref) => HttpWidgetReadingRepository(ref.watch(apiClientProvider)),
);

/// 原生 `AppWidgetHost` 桥。
final widgetHostProvider = Provider<WidgetHost>((ref) => WidgetHost());
