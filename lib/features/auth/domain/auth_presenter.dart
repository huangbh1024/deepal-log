/// 登录表单的纯逻辑：归一化、分组展示、脱敏与校验。
///
/// 放在 domain 便于脱离 Widget 单测；页面只负责把返回的文案弹成提示。
final RegExp _nonDigit = RegExp(r'\D');

/// 手机号只保留数字：设计稿的输入框按 3-4-4 分组显示（`138 0013 8000`）。
String normalizePhone(String raw) => raw.replaceAll(_nonDigit, '');

/// 按 3-4-4 渐进分组：`1380` → `138 0`，满 11 位后即设计稿的 `138 0013 8000`。
String formatPhoneGroups(String raw) {
  final digits = normalizePhone(raw);
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length && i < 11; i++) {
    if (i == 3 || i == 7) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// `138****8000`：发送验证码后的提示不暴露完整手机号。
String maskPhone(String raw) {
  final digits = normalizePhone(raw);
  if (digits.length < 7) {
    return digits;
  }
  return '${digits.substring(0, 3)}****${digits.substring(7)}';
}

/// 手机号校验；返回 null 表示通过。
String? validatePhone(String raw) {
  final digits = normalizePhone(raw);
  if (digits.isEmpty) {
    return '请输入手机号';
  }
  if (digits.length != 11) {
    return '请输入 11 位手机号';
  }
  if (!digits.startsWith('1')) {
    return '手机号格式不正确';
  }
  return null;
}

/// 短信验证码固定 6 位数字。
String? validateOtp(String raw) {
  final digits = raw.replaceAll(_nonDigit, '');
  if (digits.isEmpty) {
    return '请输入短信验证码';
  }
  if (digits.length != 6) {
    return '验证码需为 6 位数字';
  }
  return null;
}

/// 密码登录只校验非空与最短长度，更复杂的规则由服务端定。
String? validatePassword(String raw) {
  if (raw.isEmpty) {
    return '请输入登录密码';
  }
  if (raw.length < 6) {
    return '密码至少 6 位';
  }
  return null;
}
