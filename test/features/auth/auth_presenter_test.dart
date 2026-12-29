import 'package:deepal_log/features/auth/domain/auth_presenter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizePhone', () {
    test('去掉分组空格与非数字字符', () {
      expect(normalizePhone('138 0013 8000'), '13800138000');
      expect(normalizePhone('138-0013-8000'), '13800138000');
    });
  });

  group('formatPhoneGroups', () {
    test('满 11 位按 3-4-4 分组（设计稿的 138 0013 8000）', () {
      expect(formatPhoneGroups('13800138000'), '138 0013 8000');
    });

    test('输入过程中渐进分组', () {
      expect(formatPhoneGroups('138'), '138');
      expect(formatPhoneGroups('1380'), '138 0');
      expect(formatPhoneGroups('1380013'), '138 0013');
      expect(formatPhoneGroups('13800138'), '138 0013 8');
    });

    test('超过 11 位的部分被丢弃', () {
      expect(formatPhoneGroups('138001380001234'), '138 0013 8000');
    });
  });

  group('maskPhone', () {
    test('中间四位打码', () {
      expect(maskPhone('13800138000'), '138****8000');
      expect(maskPhone('138 0013 8000'), '138****8000');
    });
  });

  group('validatePhone', () {
    test('空 / 位数不足 / 不以 1 开头分别给文案', () {
      expect(validatePhone(''), '请输入手机号');
      expect(validatePhone('138 0013'), '请输入 11 位手机号');
      expect(validatePhone('23800138000'), '手机号格式不正确');
    });

    test('11 位手机号（可带分组空格）通过', () {
      expect(validatePhone('13800138000'), isNull);
      expect(validatePhone('138 0013 8000'), isNull);
    });
  });

  group('validateOtp', () {
    test('空 / 位数不对分别给文案', () {
      expect(validateOtp(''), '请输入短信验证码');
      expect(validateOtp('4829'), '验证码需为 6 位数字');
    });

    test('6 位数字通过', () {
      expect(validateOtp('482910'), isNull);
    });
  });

  group('validatePassword', () {
    test('空 / 过短分别给文案', () {
      expect(validatePassword(''), '请输入登录密码');
      expect(validatePassword('12345'), '密码至少 6 位');
    });

    test('6 位及以上通过', () {
      expect(validatePassword('evEnergy2026'), isNull);
    });
  });
}
