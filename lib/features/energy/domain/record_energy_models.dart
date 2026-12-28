// 记一笔能耗 / 账单弹窗的领域模型。
//
// 约定：金额一律用整数「分」保存；充电量保留 double，只在展示层格式化。

/// 记账类型，顺序与设计稿的分段选择器一致。
enum RecordType { charge, parking, maintenance, toll }

extension RecordTypeLabel on RecordType {
  String get label => switch (this) {
    RecordType.charge => '充电补能',
    RecordType.parking => '停车费',
    RecordType.maintenance => '保养',
    RecordType.toll => '高速',
  };
}

/// 一次记账的输入结果。
class RecordEnergyDraft {
  const RecordEnergyDraft({
    required this.type,
    required this.station,
    required this.kwh,
    required this.costCents,
    this.unitPriceCentsPerKwh,
    this.odometerKm,
  });

  final RecordType type;
  final String station;

  /// 充电量；非充电类型为 0。
  final double kwh;
  final int costCents;

  /// 单价，单位：分 / 度；未填写时为 null。
  final int? unitPriceCentsPerKwh;

  /// 当前总里程，单位：km；未填写时为 null。
  final int? odometerKm;
}

/// OCR 识别结果示例：接入真实 OCR 服务前用的演示票据。
class OcrReceiptSample {
  const OcrReceiptSample({
    required this.title,
    required this.summary,
    required this.station,
    required this.kwhText,
    required this.costText,
    required this.unitPriceText,
    required this.confidencePercent,
  });

  /// 识别结果标题，例如「已识别 · 极氪超充订单截图」。
  final String title;

  /// 识别结果摘要，例如「南山科技园超充站 · 54.2 kWh · ¥68.40」。
  final String summary;
  final String station;
  final String kwhText;
  final String costText;
  final String unitPriceText;
  final int confidencePercent;

  /// 与设计稿「换一张测试」一致的三张示例票据。
  static const List<OcrReceiptSample> samples = [
    OcrReceiptSample(
      title: '已识别 · 极氪超充订单截图',
      summary: '南山科技园超充站 · 54.2 kWh · ¥68.40',
      station: '南山科技园超充站',
      kwhText: '54.2',
      costText: '68.40',
      unitPriceText: '1.26',
      confidencePercent: 98,
    ),
    OcrReceiptSample(
      title: '已识别 · 特来电充电账单',
      summary: '特来电科技园站 · 42.6 kWh · ¥51.10',
      station: '特来电科技园站',
      kwhText: '42.6',
      costText: '51.10',
      unitPriceText: '1.20',
      confidencePercent: 96,
    ),
    OcrReceiptSample(
      title: '已识别 · 万象城停车电子发票',
      summary: '万象城 B2 停车场 · 3小时 · ¥24.00',
      station: '万象城 B2 停车场',
      kwhText: '0',
      costText: '24.00',
      unitPriceText: '0.00',
      confidencePercent: 95,
    ),
  ];
}
