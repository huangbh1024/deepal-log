import 'package:deepal_log/features/auth/domain/auth_models.dart';
import 'package:deepal_log/features/auth/domain/providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// 已登录的会话 Notifier：四个 Tab 的页面测试默认跳过登录页直接进主壳。
class SignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession? build() =>
      const AuthSession(method: AuthMethod.otp, phone: '13800138000');
}

/// 让 `App` 直接从主壳开始构建。
Override signedInAuthOverride() =>
    authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new);
