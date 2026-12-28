import '../../../core/network/api_client.dart';
import '../../../core/network/json_decode.dart';
import '../domain/bill_models.dart';
import 'bill_repository.dart';

/// deepal-log-api 实现：`GET /api/bills/overview?month=YYYY-MM`。
class HttpBillRepository implements BillRepository {
  HttpBillRepository(this._client);

  final ApiClient _client;

  @override
  Future<BillsOverview> fetchOverview() async {
    final json = await _client.getJson('/api/bills/overview');
    return decodeResponse(() => parseBillsOverview(json));
  }
}

/// 接口 JSON → [BillsOverview]；字段缺失或类型不符时抛 [FormatException]。
BillsOverview parseBillsOverview(Map<String, dynamic> json) {
  final summary = jsonObject(json['summary'], 'summary');
  return BillsOverview(
    vehicleStatusLabel: jsonString(
      json['vehicleStatusLabel'],
      'vehicleStatusLabel',
    ),
    unreadNotifications: jsonInt(
      json['unreadNotifications'],
      'unreadNotifications',
    ),
    summary: BillMonthSummary(
      month: jsonDateTime(summary['month'], 'summary.month'),
      totalCents: jsonInt(summary['totalCents'], 'summary.totalCents'),
      recordCount: jsonInt(summary['recordCount'], 'summary.recordCount'),
      categories: [
        for (final item in jsonArray(
          summary['categories'],
          'summary.categories',
        ))
          _parseCategoryTotal(item),
      ],
    ),
    groups: [
      for (final item in jsonArray(json['groups'], 'groups'))
        _parseBillGroup(item),
    ],
  );
}

BillCategoryTotal _parseCategoryTotal(Object? raw) {
  final json = jsonObject(raw, 'summary.categories[]');
  return BillCategoryTotal(
    label: jsonString(json['label'], 'summary.categories[].label'),
    amountCents: jsonInt(
      json['amountCents'],
      'summary.categories[].amountCents',
    ),
  );
}

BillGroup _parseBillGroup(Object? raw) {
  final json = jsonObject(raw, 'groups[]');
  return BillGroup(
    title: jsonString(json['title'], 'groups[].title'),
    records: [
      for (final item in jsonArray(json['records'], 'groups[].records'))
        _parseBillRecord(item),
    ],
  );
}

BillRecord _parseBillRecord(Object? raw) {
  final json = jsonObject(raw, 'groups[].records[]');
  return BillRecord(
    category: jsonEnum(
      BillCategory.values,
      json['category'],
      'groups[].records[].category',
    ),
    kind: jsonEnum(BillKind.values, json['kind'], 'groups[].records[].kind'),
    title: jsonString(json['title'], 'groups[].records[].title'),
    meta: jsonString(json['meta'], 'groups[].records[].meta'),
    amountCents: jsonInt(json['amountCents'], 'groups[].records[].amountCents'),
    badge: jsonStringOrNull(json['badge'], 'groups[].records[].badge'),
    note: jsonStringOrNull(json['note'], 'groups[].records[].note'),
  );
}
