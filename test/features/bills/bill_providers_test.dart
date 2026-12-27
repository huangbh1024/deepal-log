import 'package:deepal_log/features/bills/data/bill_repository.dart';
import 'package:deepal_log/features/bills/data/mock_bill_repository.dart';
import 'package:deepal_log/features/bills/domain/bill_models.dart';
import 'package:deepal_log/features/bills/domain/bill_presenter.dart';
import 'package:deepal_log/features/bills/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 抛出 [StateError]（Error，不是 Exception），Riverpod 不会自动重试。
class _FailingBillRepository implements BillRepository {
  @override
  Future<BillsOverview> fetchOverview() async {
    throw StateError('离线');
  }
}

void main() {
  test('billsOverviewProvider 通过注入的仓库取数', () async {
    final container = ProviderContainer.test(
      overrides: [
        billRepositoryProvider.overrideWithValue(
          MockBillRepository(delay: Duration.zero),
        ),
      ],
    );

    final overview = await container.read(billsOverviewProvider.future);

    expect(overview.vehicleStatusLabel, '纯电 · 在线');
    expect(overview.unreadNotifications, 12);
    expect(overview.summary.recordCount, 14);
    expect(overview.summary.categories, hasLength(3));
    expect(overview.groups, hasLength(3));
  });

  test('Mock 分类小计合计与本月总额一致', () async {
    final container = ProviderContainer.test(
      overrides: [
        billRepositoryProvider.overrideWithValue(
          MockBillRepository(delay: Duration.zero),
        ),
      ],
    );

    final overview = await container.read(billsOverviewProvider.future);
    final sum = overview.summary.categories.fold<int>(
      0,
      (total, category) => total + category.amountCents,
    );

    expect(sum, overview.summary.totalCents);
  });

  test('Mock 分组小计与设计稿一致', () async {
    final container = ProviderContainer.test(
      overrides: [
        billRepositoryProvider.overrideWithValue(
          MockBillRepository(delay: Duration.zero),
        ),
      ],
    );

    final overview = await container.read(billsOverviewProvider.future);

    expect(
      [for (final group in overview.groups) billGroupTotalCents(group)],
      [8056, 7510, 38800],
    );
  });

  test('仓库异常会进入 error 状态', () async {
    final container = ProviderContainer.test(
      overrides: [
        billRepositoryProvider.overrideWithValue(_FailingBillRepository()),
      ],
    );
    // autoDispose 的 provider 需要有监听者，否则结束后会被立即释放。
    final subscription = container.listen(billsOverviewProvider, (_, _) {});

    await expectLater(
      container.read(billsOverviewProvider.future),
      throwsA(anything),
    );
    expect(container.read(billsOverviewProvider).hasError, isTrue);

    subscription.close();
  });
}
