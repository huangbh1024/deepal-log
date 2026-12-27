import 'record_energy_models.dart';

/// 记账弹窗的纯函数集合：示例票据轮换与输入校验，不依赖 Flutter。

/// 下一张 OCR 示例票据的下标；列表为空时固定返回 0。
int nextOcrSampleIndex(int current, int length) =>
    length <= 0 ? 0 : (current + 1) % length;

/// 校验记账输入；通过时返回 null，否则返回用户可读的提示文案。
///
/// 金额必须为正；充电补能还要求充电量为正，停车 / 保养 / 高速允许为 0。
String? validateRecordInput({
  required RecordType type,
  required double? kwh,
  required int? costCents,
}) {
  if (costCents == null || costCents <= 0) {
    return '请填写有效的实付金额';
  }
  if (type == RecordType.charge && (kwh == null || kwh <= 0)) {
    return '请填写有效的充电量';
  }
  return null;
}
