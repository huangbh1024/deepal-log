import 'package:material_ui/material_ui.dart';

/// 登录方式分段切换：验证码登录 / 密码登录。
enum AuthMode {
  otp('验证码登录'),
  password('密码登录');

  const AuthMode(this.label);

  final String label;
}

/// 实际完成登录的渠道：两种表单登录 + 两种快捷登录。
enum AuthMethod { otp, password, wechat, vehicleAccount }

/// 登录会话。后端鉴权接口定稿前只保留页面需要的最少字段。
@immutable
class AuthSession {
  const AuthSession({required this.method, this.phone});

  final AuthMethod method;

  /// 手机号登录时为 11 位手机号；微信 / 车企账号授权没有手机号。
  final String? phone;
}
