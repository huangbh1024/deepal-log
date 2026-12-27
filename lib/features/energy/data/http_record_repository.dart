import '../../../core/network/api_client.dart';
import '../../../core/network/json_decode.dart';
import '../domain/record_energy_models.dart';
import 'record_repository.dart';

/// deepal-log-api 实现：`POST /api/records` 与 `POST /api/ocr/receipt`。
class HttpRecordRepository implements RecordRepository {
  HttpRecordRepository(this._client);

  final ApiClient _client;

  @override
  Future<void> createRecord(RecordEnergyDraft draft) async {
    await _client.postJson('/api/records', recordDraftJson(draft));
  }

  @override
  Future<OcrReceiptSample> recognizeReceipt({
    required List<int> bytes,
    required String filename,
  }) async {
    final json = await _client.postFile(
      '/api/ocr/receipt',
      field: 'file',
      bytes: bytes,
      filename: filename,
    );
    return decodeResponse(() => parseOcrReceiptSample(json));
  }
}

/// 「记一笔」请求体：契约里的 4 个必填字段 + 弹层里的单价 / 总里程可选字段。
Map<String, dynamic> recordDraftJson(RecordEnergyDraft draft) => {
  'type': draft.type.name,
  'station': draft.station,
  'kwh': draft.kwh,
  'costCents': draft.costCents,
  if (draft.unitPriceCentsPerKwh != null)
    'unitPriceCentsPerKwh': draft.unitPriceCentsPerKwh,
  if (draft.odometerKm != null) 'odometerKm': draft.odometerKm,
};

/// 接口 JSON → [OcrReceiptSample]。
OcrReceiptSample parseOcrReceiptSample(Map<String, dynamic> json) {
  return OcrReceiptSample(
    title: jsonString(json['title'], 'title'),
    summary: jsonString(json['summary'], 'summary'),
    station: jsonString(json['station'], 'station'),
    kwhText: jsonString(json['kwhText'], 'kwhText'),
    costText: jsonString(json['costText'], 'costText'),
    unitPriceText: jsonString(json['unitPriceText'], 'unitPriceText'),
    confidencePercent: jsonInt(json['confidencePercent'], 'confidencePercent'),
  );
}
