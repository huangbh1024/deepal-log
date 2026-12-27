import 'package:deepal_log/features/energy/domain/record_energy_models.dart';
import 'package:deepal_log/features/energy/domain/record_energy_presenter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nextOcrSampleIndex', () {
    test('示例票据循环轮换', () {
      expect(nextOcrSampleIndex(0, 3), 1);
      expect(nextOcrSampleIndex(1, 3), 2);
      expect(nextOcrSampleIndex(2, 3), 0);
    });

    test('空列表固定返回 0', () {
      expect(nextOcrSampleIndex(0, 0), 0);
    });
  });

  group('validateRecordInput', () {
    test('充电补能要求充电量与金额都为正', () {
      expect(
        validateRecordInput(
          type: RecordType.charge,
          kwh: 54.2,
          costCents: 6840,
        ),
        isNull,
      );
      expect(
        validateRecordInput(type: RecordType.charge, kwh: 0, costCents: 2400),
        '请填写有效的充电量',
      );
      expect(
        validateRecordInput(type: RecordType.charge, kwh: 54.2, costCents: 0),
        '请填写有效的实付金额',
      );
      expect(
        validateRecordInput(
          type: RecordType.charge,
          kwh: null,
          costCents: null,
        ),
        '请填写有效的实付金额',
      );
    });

    test('停车 / 保养 / 高速不要求充电量', () {
      expect(
        validateRecordInput(type: RecordType.parking, kwh: 0, costCents: 2400),
        isNull,
      );
      expect(
        validateRecordInput(
          type: RecordType.maintenance,
          kwh: null,
          costCents: 28000,
        ),
        isNull,
      );
      expect(
        validateRecordInput(type: RecordType.toll, kwh: null, costCents: 3800),
        isNull,
      );
    });
  });

  group('记录类型文案', () {
    test('与设计稿分段选择器一致', () {
      expect(
        [for (final type in RecordType.values) type.label],
        ['充电补能', '停车费', '保养', '高速'],
      );
    });
  });

  group('OCR 示例票据', () {
    test('第一张与设计稿默认展示一致', () {
      final sample = OcrReceiptSample.samples.first;
      expect(sample.title, '已识别 · 极氪超充订单截图');
      expect(sample.summary, '南山科技园超充站 · 54.2 kWh · ¥68.40');
      expect(sample.station, '南山科技园超充站');
      expect(sample.kwhText, '54.2');
      expect(sample.costText, '68.40');
      expect(sample.unitPriceText, '1.26');
      expect(sample.confidencePercent, 98);
    });

    test('三张示例票据摘要与设计稿一致', () {
      expect(
        [for (final sample in OcrReceiptSample.samples) sample.summary],
        [
          '南山科技园超充站 · 54.2 kWh · ¥68.40',
          '特来电科技园站 · 42.6 kWh · ¥51.10',
          '万象城 B2 停车场 · 3小时 · ¥24.00',
        ],
      );
    });
  });
}
