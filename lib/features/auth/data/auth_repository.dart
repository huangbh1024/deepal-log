import '../domain/auth_models.dart';

/// 登录相关仓库接口。页面只依赖它，不直接依赖具体实现。
abstract interface class AuthRepository {
  /// 发送短信验证码。
  Future<void> requestOtp(String phone);

  Future<AuthSession> signInWithOtp({
    required String phone,
    required String code,
  });

  Future<AuthSession> signInWithPassword({
    required String phone,
    required String password,
  });

  Future<AuthSession> signInWithWeChat();

  Future<AuthSession> signInWithVehicleAccount();
}
