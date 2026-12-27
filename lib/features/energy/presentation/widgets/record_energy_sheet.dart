import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';

/// 一次补能记录的输入结果。
class RecordEnergyDraft {
  const RecordEnergyDraft({required this.kwh, required this.costCents});

  final double kwh;
  final int costCents;
}

/// 弹出「记录本次补能」底部面板；保存成功时返回输入结果。
Future<RecordEnergyDraft?> showRecordEnergySheet(BuildContext context) {
  final palette = context.palette;
  return showModalBottomSheet<RecordEnergyDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: palette.onSurface.withValues(alpha: 0.4),
    builder: (_) => const RecordEnergySheet(),
  );
}

class RecordEnergySheet extends StatefulWidget {
  const RecordEnergySheet({super.key});

  @override
  State<RecordEnergySheet> createState() => _RecordEnergySheetState();
}

class _RecordEnergySheetState extends State<RecordEnergySheet> {
  final _kwhController = TextEditingController(text: '32.4');
  final _costController = TextEditingController(text: '38.9');
  String? _error;

  @override
  void dispose() {
    _kwhController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _save() {
    final kwh = double.tryParse(_kwhController.text.trim());
    final costCents = parseYuanToCents(_costController.text);
    if (kwh == null || kwh <= 0 || costCents == null || costCents <= 0) {
      setState(() => _error = '请填写有效的充电量与费用');
      return;
    }
    Navigator.of(context)
        .pop(RecordEnergyDraft(kwh: kwh, costCents: costCents));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.pagePadding,
        0,
        tokens.pagePadding,
        tokens.pagePadding + insets + safeBottom,
      ),
      child: Material(
        color: palette.surfaceLowest,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        clipBehavior: Clip.antiAlias,
        elevation: 8,
        shadowColor: palette.shadow.withValues(alpha: 0.35),
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('记录本次补能', style: textTheme.titleLarge)),
                  _CloseButton(onTap: () => Navigator.of(context).pop()),
                ],
              ),
              SizedBox(height: tokens.spaceMd),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _NumberField(
                      label: '充电量 (kWh)',
                      controller: _kwhController,
                    ),
                  ),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: _NumberField(
                      label: '费用 (元)',
                      controller: _costController,
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                SizedBox(height: tokens.spaceSm),
                Text(
                  _error!,
                  style: textTheme.bodyMedium?.copyWith(color: palette.error),
                ),
              ],
              SizedBox(height: tokens.spaceMd),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: palette.onPrimary,
                  minimumSize: const Size.fromHeight(44),
                  shape: const StadiumBorder(),
                  textStyle: textTheme.labelLarge,
                ),
                child: const Text('保存本次能耗记录'),
              ),
            ],
          ),
        ),
      ),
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

class _NumberField extends StatelessWidget {
  const _NumberField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusMedium);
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
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: palette.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: palette.outlineVariant),
            ),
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
