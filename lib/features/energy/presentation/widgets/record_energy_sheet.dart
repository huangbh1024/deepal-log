import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../data/ocr_demo_receipts.dart';
import '../../domain/record_energy_models.dart';
import '../../domain/providers.dart';
import '../../domain/record_energy_presenter.dart';

/// 弹出「记一笔能耗 / 账单」底部面板；保存成功时返回输入结果。
Future<RecordEnergyDraft?> showRecordEnergySheet(BuildContext context) {
  final palette = context.palette;
  return showModalBottomSheet<RecordEnergyDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: palette.onSurface.withValues(alpha: 0.45),
    builder: (_) => const RecordEnergySheet(),
  );
}

/// 记一笔能耗 / 账单弹窗：类型分段选择 + OCR 识别区 + 表单 + 主操作。
///
/// 版式对齐 Stitch 设计稿「记能耗弹窗（含 OCR 识别）」。
class RecordEnergySheet extends ConsumerStatefulWidget {
  const RecordEnergySheet({super.key});

  @override
  ConsumerState<RecordEnergySheet> createState() => _RecordEnergySheetState();
}

class _RecordEnergySheetState extends ConsumerState<RecordEnergySheet> {
  final _stationController = TextEditingController();
  final _kwhController = TextEditingController();
  final _costController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _odometerController = TextEditingController(text: '18480');

  RecordType _type = RecordType.charge;
  OcrReceiptSample _sample = OcrReceiptSample.samples.first;

  /// 当前上传的内置示例票据下标；对应服务端三张示例票据的顺序。
  int _receiptIndex = 0;
  bool _recognizing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _applySample(_sample);
  }

  @override
  void dispose() {
    _stationController.dispose();
    _kwhController.dispose();
    _costController.dispose();
    _unitPriceController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  /// 把识别结果写回表单。
  void _applySample(OcrReceiptSample sample) {
    _stationController.text = sample.station;
    _kwhController.text = sample.kwhText;
    _costController.text = sample.costText;
    _unitPriceController.text = sample.unitPriceText;
  }

  /// 「选图识别」/「换一张测试」：把内置示例票据图片发给 `POST /api/ocr/receipt`，
  /// 用服务端返回的识别结果回填表单。
  Future<void> _recognize({required bool next}) async {
    if (_recognizing) {
      return;
    }
    final index = next
        ? nextOcrSampleIndex(_receiptIndex, ocrDemoReceipts.length)
        : _receiptIndex;
    final receipt = ocrDemoReceipts[index];
    setState(() {
      _receiptIndex = index;
      _recognizing = true;
      _error = null;
    });
    try {
      final sample = await ref
          .read(recordRepositoryProvider)
          .recognizeReceipt(
            bytes: base64Decode(receipt.base64Png),
            filename: receipt.filename,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _recognizing = false;
        _sample = sample;
        _applySample(sample);
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _recognizing = false;
        _error = '识别失败：$error';
      });
    }
  }

  void _save() {
    final kwh = double.tryParse(_kwhController.text.trim());
    final costCents = parseYuanToCents(_costController.text);
    final error = validateRecordInput(
      type: _type,
      kwh: kwh,
      costCents: costCents,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final unitPriceCents = parseYuanToCents(_unitPriceController.text);
    final odometerKm = int.tryParse(_odometerController.text.trim());
    Navigator.of(context).pop(
      RecordEnergyDraft(
        type: _type,
        station: _stationController.text.trim(),
        // 服务端要求非充电类型的 kwh 必须为 0，这里统一归零。
        kwh: _type == RecordType.charge ? (kwh ?? 0) : 0,
        costCents: costCents!,
        unitPriceCentsPerKwh:
            _type == RecordType.charge && (unitPriceCents ?? 0) > 0
            ? unitPriceCents
            : null,
        odometerKm: (odometerKm ?? 0) > 0 ? odometerKm : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.gutter,
        0,
        tokens.gutter,
        tokens.gutter + insets + safeBottom,
      ),
      child: Material(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        clipBehavior: Clip.antiAlias,
        elevation: 8,
        shadowColor: palette.shadow.withValues(alpha: 0.35),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHeader(onClose: () => Navigator.of(context).pop()),
              SizedBox(height: tokens.spaceMd),
              _RecordTypeTabs(
                selected: _type,
                onSelected: (type) => setState(() => _type = type),
              ),
              SizedBox(height: tokens.spaceMd),
              _OcrSection(
                sample: _sample,
                recognizing: _recognizing,
                onScan: () => _recognize(next: false),
                onCycleSample: () => _recognize(next: true),
              ),
              SizedBox(height: tokens.spaceMd),
              _SheetFields(
                stationController: _stationController,
                kwhController: _kwhController,
                costController: _costController,
                unitPriceController: _unitPriceController,
                odometerController: _odometerController,
              ),
              if (_error != null) ...[
                SizedBox(height: tokens.spaceSm),
                Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: palette.error),
                ),
              ],
              SizedBox(height: tokens.spaceMd),
              _SaveButton(onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('记一笔能耗 / 账单', style: textTheme.titleLarge),
              Text(
                '支持 OCR 识别小票或手动录入',
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        _CloseButton(onTap: onClose),
      ],
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surfaceContainerLow,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            Icons.close_rounded,
            size: 16,
            color: palette.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _RecordTypeTabs extends StatelessWidget {
  const _RecordTypeTabs({required this.selected, required this.onSelected});

  final RecordType selected;
  final ValueChanged<RecordType> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Container(
      key: const ValueKey('record-type-tabs'),
      padding: EdgeInsets.all(tokens.spaceXs),
      decoration: BoxDecoration(
        color: palette.surfaceContainerLow,
        borderRadius: radius,
      ),
      child: Row(
        children: [
          for (final type in RecordType.values)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 1),
                child: _RecordTypeTab(
                  key: ValueKey('record-type-${type.name}'),
                  label: type.label,
                  selected: type == selected,
                  onTap: () => onSelected(type),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecordTypeTab extends StatelessWidget {
  const _RecordTypeTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        // 与其他分段 tab 一致：切换不做隐式动画，避免阴影在半透明过渡态留下残影。
        child: Container(
          padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? palette.surfaceLowest : Colors.transparent,
            borderRadius: radius,
            boxShadow: selected ? tokens.cardShadow : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? palette.onSurface : palette.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _OcrSection extends StatelessWidget {
  const _OcrSection({
    required this.sample,
    required this.recognizing,
    required this.onScan,
    required this.onCycleSample,
  });

  final OcrReceiptSample sample;
  final bool recognizing;
  final VoidCallback onScan;
  final VoidCallback onCycleSample;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusCard);
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: palette.primary.withValues(alpha: 0.5),
        radius: tokens.radiusCard,
      ),
      child: Container(
        padding: EdgeInsets.all(tokens.spaceMd),
        decoration: BoxDecoration(
          color: palette.primarySoft.withValues(alpha: 0.7),
          borderRadius: radius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: palette.primary,
                          borderRadius: BorderRadius.circular(
                            tokens.radiusMedium,
                          ),
                          boxShadow: tokens.cardShadow,
                        ),
                        child: Icon(
                          Icons.document_scanner_outlined,
                          size: 16,
                          color: palette.onPrimary,
                        ),
                      ),
                      SizedBox(width: tokens.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'OCR 智能识别小票 / 截图',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelLarge,
                            ),
                            Text(
                              '自动提取站点、电量、单价与金额',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                color: palette.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: tokens.spaceSm),
                _OcrScanButton(
                  recognizing: recognizing,
                  onTap: recognizing ? null : onScan,
                ),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
            _OcrResultCard(
              sample: sample,
              onCycleSample: recognizing ? null : onCycleSample,
            ),
          ],
        ),
      ),
    );
  }
}

class _OcrScanButton extends StatelessWidget {
  const _OcrScanButton({required this.recognizing, required this.onTap});

  final bool recognizing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      label: '选图识别',
      child: Material(
        key: const ValueKey('ocr-scan-button'),
        color: palette.primary.withValues(alpha: recognizing ? 0.6 : 1),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.photo_camera_outlined,
                  size: 12,
                  color: palette.onPrimary,
                ),
                SizedBox(width: tokens.spaceXs),
                Text(
                  recognizing ? '识别中…' : '选图识别',
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OcrResultCard extends StatelessWidget {
  const _OcrResultCard({required this.sample, required this.onCycleSample});

  final OcrReceiptSample sample;
  final VoidCallback? onCycleSample;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(tokens.spaceSm),
      decoration: BoxDecoration(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 14,
                color: palette.secondary,
              ),
              SizedBox(width: tokens.spaceXs),
              Expanded(
                child: Text(
                  sample.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium,
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Container(
                padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs),
                decoration: BoxDecoration(
                  color: palette.secondarySoft,
                  borderRadius: BorderRadius.circular(tokens.radiusSmall),
                ),
                child: Text(
                  '置信度 ${sample.confidencePercent}%',
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.secondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Container(
            padding: EdgeInsets.only(top: tokens.spaceXs),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: palette.outlineVariant.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    sample.summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
                SizedBox(width: tokens.spaceSm),
                _CycleSampleButton(onTap: onCycleSample),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleSampleButton extends StatelessWidget {
  const _CycleSampleButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      key: const ValueKey('ocr-cycle-sample'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radiusSmall),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spaceXs,
          vertical: tokens.spaceXs,
        ),
        child: Text(
          '换一张测试',
          style: textTheme.labelMedium?.copyWith(color: palette.primary),
        ),
      ),
    );
  }
}

class _SheetFields extends StatelessWidget {
  const _SheetFields({
    required this.stationController,
    required this.kwhController,
    required this.costController,
    required this.unitPriceController,
    required this.odometerController,
  });

  final TextEditingController stationController;
  final TextEditingController kwhController;
  final TextEditingController costController;
  final TextEditingController unitPriceController;
  final TextEditingController odometerController;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecordField(
          label: '站点 / 商户名称',
          controller: stationController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(height: tokens.spaceSm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _RecordField(
                label: '充电量 (kWh)',
                controller: kwhController,
                keyboardType: decimal,
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: _RecordField(
                label: '实付金额 (元)',
                controller: costController,
                keyboardType: decimal,
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _RecordField(
                label: '单价 (元/度)',
                controller: unitPriceController,
                keyboardType: decimal,
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: _RecordField(
                label: '当前总里程 (km)',
                controller: odometerController,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecordField extends StatelessWidget {
  const _RecordField({
    required this.label,
    required this.controller,
    required this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusMedium);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: palette.outlineVariant),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: textTheme.bodyLarge,
          cursorColor: palette.primary,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: palette.surfaceContainerLow,
            contentPadding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm,
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: palette.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      child: Material(
        key: const ValueKey('record-save-button'),
        color: palette.primary,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_task_rounded,
                  size: 14,
                  color: palette.onPrimary,
                ),
                SizedBox(width: tokens.spaceXs),
                Text(
                  '保存并写入账单',
                  style: textTheme.labelLarge?.copyWith(
                    color: palette.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 虚线圆角描边：Flutter 没有内置 dashed border，这里沿圆角矩形路径裁剪。
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
