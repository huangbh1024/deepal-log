import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/mock_auth_repository.dart';
import 'auth_models.dart';

/// 登录仓库：后端鉴权接口定稿前先用本地 Mock。
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

/// 当前登录会话；null 表示未登录，App 根组件据此在登录页与主壳之间切换。
final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthSession?>(
  AuthSessionNotifier.new,
);

class AuthSessionNotifier extends Notifier<AuthSession?> {
  @override
  AuthSession? build() => null;

  void signIn(AuthSession session) {
    state = session;
  }

  void signOut() {
    state = null;
  }
}
