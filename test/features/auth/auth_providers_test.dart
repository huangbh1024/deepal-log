import 'package:deepal_log/features/auth/data/mock_auth_repository.dart';
import 'package:deepal_log/features/auth/domain/auth_models.dart';
import 'package:deepal_log/features/auth/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('默认未登录：authSessionProvider 为 null', () {
    final container = ProviderContainer.test();

    expect(container.read(authSessionProvider), isNull);
  });

  test('signIn 写入会话，signOut 清空', () {
    final container = ProviderContainer.test();
    const session = AuthSession(method: AuthMethod.otp, phone: '13800138000');

    container.read(authSessionProvider.notifier).signIn(session);
    expect(container.read(authSessionProvider), session);

    container.read(authSessionProvider.notifier).signOut();
    expect(container.read(authSessionProvider), isNull);
  });

  test('MockAuthRepository 各登录渠道返回对应方式的会话', () async {
    final repository = MockAuthRepository(delay: Duration.zero);

    await repository.requestOtp('13800138000');

    final otp = await repository.signInWithOtp(
      phone: '13800138000',
      code: '482910',
    );
    expect(otp.method, AuthMethod.otp);
    expect(otp.phone, '13800138000');

    final password = await repository.signInWithPassword(
      phone: '13800138000',
      password: 'evEnergy2026',
    );
    expect(password.method, AuthMethod.password);
    expect(password.phone, '13800138000');

    final wechat = await repository.signInWithWeChat();
    expect(wechat.method, AuthMethod.wechat);
    expect(wechat.phone, isNull);

    final vehicle = await repository.signInWithVehicleAccount();
    expect(vehicle.method, AuthMethod.vehicleAccount);
  });
}
