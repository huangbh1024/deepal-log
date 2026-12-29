import '../domain/auth_models.dart';
import 'auth_repository.dart';

/// 本地演示实现：后端鉴权接口尚未定稿（见 docs/api-contract.md），
/// 先在本地换发会话；接口上线后新增 HttpAuthRepository 并在 providers 里替换。
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.delay = const Duration(milliseconds: 300)});

  /// 模拟网络延迟；测试里传 [Duration.zero] 让 `pumpAndSettle` 立即结束。
  final Duration delay;

  Future<void> _wait() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
  }

  @override
  Future<void> requestOtp(String phone) => _wait();

  @override
  Future<AuthSession> signInWithOtp({
    required String phone,
    required String code,
  }) async {
    await _wait();
    return AuthSession(method: AuthMethod.otp, phone: phone);
  }

  @override
  Future<AuthSession> signInWithPassword({
    required String phone,
    required String password,
  }) async {
    await _wait();
    return AuthSession(method: AuthMethod.password, phone: phone);
  }

  @override
  Future<AuthSession> signInWithWeChat() async {
    await _wait();
    return const AuthSession(method: AuthMethod.wechat);
  }

  @override
  Future<AuthSession> signInWithVehicleAccount() async {
    await _wait();
    return const AuthSession(method: AuthMethod.vehicleAccount);
  }
}
