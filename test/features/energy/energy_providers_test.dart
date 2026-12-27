import 'package:deepal_log/features/energy/data/energy_repository.dart';
import 'package:deepal_log/features/energy/data/mock_energy_repository.dart';
import 'package:deepal_log/features/energy/domain/energy_models.dart';
import 'package:deepal_log/features/energy/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 抛出 [StateError]（Error，不是 Exception），Riverpod 不会自动重试。
class _FailingEnergyRepository implements EnergyRepository {
  @override
  Future<EnergyOverview> fetchOverview() async {
    throw StateError('离线');
  }
}

void main() {
  test('energyOverviewProvider 通过注入的仓库取数', () async {
    final container = ProviderContainer.test(
      overrides: [
        energyRepositoryProvider.overrideWithValue(
          MockEnergyRepository(delay: Duration.zero),
        ),
      ],
    );

    final overview = await container.read(energyOverviewProvider.future);

    expect(overview.vehicle.name, '苍蝇一号');
    expect(overview.vehicle.statusLabel, '纯电 · 在线');
    expect(overview.trendPeriods, hasLength(4));
    expect(overview.expenses.items, hasLength(6));
    expect(overview.recentRecords, hasLength(3));
  });

  test('Mock 开销明细合计与总额一致', () async {
    final container = ProviderContainer.test(
      overrides: [
        energyRepositoryProvider.overrideWithValue(
          MockEnergyRepository(delay: Duration.zero),
        ),
      ],
    );

    final overview = await container.read(energyOverviewProvider.future);
    final sum = overview.expenses.items.fold<int>(
      0,
      (total, item) => total + item.amountCents,
    );

    expect(sum, overview.expenses.totalCents);
  });

  test('仓库异常会进入 error 状态', () async {
    final container = ProviderContainer.test(
      overrides: [
        energyRepositoryProvider.overrideWithValue(_FailingEnergyRepository()),
      ],
    );
    // autoDispose 的 provider 需要有监听者，否则结束后会被立即释放。
    final subscription = container.listen(energyOverviewProvider, (_, _) {});

    await expectLater(
      container.read(energyOverviewProvider.future),
      throwsA(anything),
    );
    expect(container.read(energyOverviewProvider).hasError, isTrue);

    subscription.close();
  });
}
