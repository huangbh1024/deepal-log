import 'package:deepal_log/features/stats/data/mock_stats_repository.dart';
import 'package:deepal_log/features/stats/data/stats_repository.dart';
import 'package:deepal_log/features/stats/domain/providers.dart';
import 'package:deepal_log/features/stats/domain/stats_models.dart';
import 'package:deepal_log/features/stats/domain/stats_presenter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 抛出 [StateError]（Error，不是 Exception），Riverpod 不会自动重试。
class _FailingStatsRepository implements StatsRepository {
  @override
  Future<StatsOverview> fetchOverview() async {
    throw StateError('离线');
  }
}

ProviderContainer _mockContainer() => ProviderContainer.test(
  overrides: [
    statsRepositoryProvider.overrideWithValue(
      MockStatsRepository(delay: Duration.zero),
    ),
  ],
);

void main() {
  test('statsOverviewProvider 通过注入的仓库取数', () async {
    final container = _mockContainer();

    final overview = await container.read(statsOverviewProvider.future);

    expect(overview.vehicleStatusLabel, '纯电 · 在线');
    expect(overview.unreadNotifications, 12);
    expect(overview.referenceKwhPer100Km, 14.5);
    expect(overview.defaultPeriod, StatsPeriod.month);
    expect(
      [for (final snapshot in overview.snapshots) snapshot.period],
      [
        StatsPeriod.week,
        StatsPeriod.month,
        StatsPeriod.halfYear,
        StatsPeriod.year,
      ],
    );
  });

  test('默认周期（本月）快照与设计稿一致', () async {
    final container = _mockContainer();

    final overview = await container.read(statsOverviewProvider.future);
    final snapshot = snapshotFor(overview.snapshots, overview.defaultPeriod)!;

    expect(snapshot.score.kwhPer100Km, 13.8);
    expect(snapshot.score.wltpAchievementPercent, 91.4);
    expect(snapshot.score.betterThanPercent, 82);
    expect(snapshot.score.totalKwh, 295.3);
    expect(snapshot.score.totalKm, 2140);
    expect(snapshot.score.regenKwh, 42.6);

    expect(
      [for (final point in snapshot.daily) point.label],
      ['一', '二', '三', '四', '五', '六', '日'],
    );
    expect(
      [for (final point in snapshot.daily) point.kwhPer100Km],
      [13.2, 12.8, 15.4, 12.1, 13.9, 15.1, 14.0],
    );
    expect(minConsumption(snapshot.daily), 12.1);

    expect([for (final item in snapshot.splits) item.percent], [58, 29, 9, 4]);
    expect(
      [for (final item in snapshot.charging.items) item.kwh],
      [148, 105, 42],
    );
    expect(snapshot.charging.savedCents, 11840);
  });

  test('每个周期的拆解占比合计 100、谷电占比为 50%', () async {
    final container = _mockContainer();

    final overview = await container.read(statsOverviewProvider.future);

    for (final snapshot in overview.snapshots) {
      expect(
        snapshot.splits.fold<int>(0, (sum, item) => sum + item.percent),
        100,
        reason: '${snapshot.period.label} 的拆解占比应为 100%',
      );
      expect(
        valleySharePercent(snapshot.charging),
        50,
        reason: '${snapshot.period.label} 的谷电占比应为 50%',
      );
      expect(snapshot.daily, hasLength(7));
      expect(snapshot.charging.items, hasLength(3));
      expect(snapshot.splits, hasLength(4));
    }
  });

  test('每个周期的补能电量合计与总用电量口径一致', () async {
    final container = _mockContainer();

    final overview = await container.read(statsOverviewProvider.future);

    for (final snapshot in overview.snapshots) {
      final charged = snapshot.charging.items.fold<double>(
        0,
        (sum, item) => sum + item.kwh,
      );
      expect(
        charged,
        closeTo(snapshot.score.totalKwh, 1),
        reason: '${snapshot.period.label} 的补能电量应等于总用电量',
      );
    }
  });

  test('仓库异常会进入 error 状态', () async {
    final container = ProviderContainer.test(
      overrides: [
        statsRepositoryProvider.overrideWithValue(_FailingStatsRepository()),
      ],
    );
    // autoDispose 的 provider 需要有监听者，否则结束后会被立即释放。
    final subscription = container.listen(statsOverviewProvider, (_, _) {});

    await expectLater(
      container.read(statsOverviewProvider.future),
      throwsA(anything),
    );
    expect(container.read(statsOverviewProvider).hasError, isTrue);

    subscription.close();
  });
}
