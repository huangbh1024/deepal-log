import '../domain/record_energy_models.dart';

/// 「记一笔」弹层的写入接口：保存流水与 OCR 识别票据。
abstract interface class RecordRepository {
  /// `POST /api/records`：保存一笔手工记录。
  Future<void> createRecord(RecordEnergyDraft draft);

  /// `POST /api/ocr/receipt`：上传票据图片并返回识别结果。
  Future<OcrReceiptSample> recognizeReceipt({
    required List<int> bytes,
    required String filename,
  });
}
