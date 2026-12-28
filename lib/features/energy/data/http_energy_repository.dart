import '../../../core/network/api_client.dart';
import '../../../core/network/json_decode.dart';
import '../domain/energy_models.dart';
import 'energy_repository.dart';

/// deepal-log-api 实现：`GET /api/energy/overview`。
class HttpEnergyRepository implements EnergyRepository {
  HttpEnergyRepository(this._client);

  final ApiClient _client;

  @override
  Future<EnergyOverview> fetchOverview() async {
    final json = await _client.getJson('/api/energy/overview');
    return decodeResponse(() => parseEnergyOverview(json));
  }
}

/// 接口 JSON → [EnergyOverview]；字段缺失或类型不符时抛 [FormatException]。
EnergyOverview parseEnergyOverview(Map<String, dynamic> json) {
  final vehicle = jsonObject(json['vehicle'], 'vehicle');
  final cost = jsonObject(json['cost'], 'cost');
  final quick = jsonObject(json['quickMetrics'], 'quickMetrics');
  final expenses = jsonObject(json['expenses'], 'expenses');
  return EnergyOverview(
    vehicle: VehicleStatus(
      name: jsonString(vehicle['name'], 'vehicle.name'),
      powertrain: jsonString(vehicle['powertrain'], 'vehicle.powertrain'),
      online: jsonBool(vehicle['online'], 'vehicle.online'),
      rangeKm: jsonInt(vehicle['rangeKm'], 'vehicle.rangeKm'),
      batteryPercent: jsonInt(
        vehicle['batteryPercent'],
        'vehicle.batteryPercent',
      ),
      updatedAt: jsonDateTime(vehicle['updatedAt'], 'vehicle.updatedAt'),
      modeLabel: jsonString(vehicle['modeLabel'], 'vehicle.modeLabel'),
      location: jsonString(vehicle['location'], 'vehicle.location'),
      maintenanceDaysLeft: jsonInt(
        vehicle['maintenanceDaysLeft'],
        'vehicle.maintenanceDaysLeft',
      ),
      maintenanceKmLeft: jsonInt(
        vehicle['maintenanceKmLeft'],
        'vehicle.maintenanceKmLeft',
      ),
      unreadNotifications: jsonInt(
        vehicle['unreadNotifications'],
        'vehicle.unreadNotifications',
      ),
    ),
    cost: CostSummary(
      costPerKmCents: jsonInt(cost['costPerKmCents'], 'cost.costPerKmCents'),
      monthOverMonthPercent: jsonDouble(
        cost['monthOverMonthPercent'],
        'cost.monthOverMonthPercent',
      ),
      monthCostCents: jsonInt(cost['monthCostCents'], 'cost.monthCostCents'),
      monthKm: jsonInt(cost['monthKm'], 'cost.monthKm'),
      electricityCostPerKmCents: jsonInt(
        cost['electricityCostPerKmCents'],
        'cost.electricityCostPerKmCents',
      ),
    ),
    quickMetrics: QuickMetrics(
      todayDistanceKm: jsonDouble(
        quick['todayDistanceKm'],
        'quickMetrics.todayDistanceKm',
      ),
      todayConsumptionKwhPer100Km: jsonDouble(
        quick['todayConsumptionKwhPer100Km'],
        'quickMetrics.todayConsumptionKwhPer100Km',
      ),
      averageConsumptionKwhPer100Km: jsonDouble(
        quick['averageConsumptionKwhPer100Km'],
        'quickMetrics.averageConsumptionKwhPer100Km',
      ),
      chargesThisMonth: jsonInt(
        quick['chargesThisMonth'],
        'quickMetrics.chargesThisMonth',
      ),
      tirePressureBar: jsonDouble(
        quick['tirePressureBar'],
        'quickMetrics.tirePressureBar',
      ),
      nextMaintenanceKm: jsonInt(
        quick['nextMaintenanceKm'],
        'quickMetrics.nextMaintenanceKm',
      ),
    ),
    trendPeriods: [
      for (final item in jsonArray(json['trendPeriods'], 'trendPeriods'))
        _parseTrendPeriod(item),
    ],
    expenses: ExpenseBreakdown(
      totalCents: jsonInt(expenses['totalCents'], 'expenses.totalCents'),
      items: [
        for (final item in jsonArray(expenses['items'], 'expenses.items'))
          _parseExpenseItem(item),
      ],
    ),
    recentRecords: [
      for (final item in jsonArray(json['recentRecords'], 'recentRecords'))
        _parseRecentRecord(item),
    ],
  );
}

TrendPeriod _parseTrendPeriod(Object? raw) {
  final json = jsonObject(raw, 'trendPeriods[]');
  return TrendPeriod(
    range: jsonEnum(TrendRange.values, json['range'], 'trendPeriods[].range'),
    totalCents: jsonInt(json['totalCents'], 'trendPeriods[].totalCents'),
    savedVsPreviousCents: jsonInt(
      json['savedVsPreviousCents'],
      'trendPeriods[].savedVsPreviousCents',
    ),
  );
}

ExpenseItem _parseExpenseItem(Object? raw) {
  final json = jsonObject(raw, 'expenses.items[]');
  return ExpenseItem(
    category: jsonEnum(
      ExpenseCategory.values,
      json['category'],
      'expenses.items[].category',
    ),
    amountCents: jsonInt(json['amountCents'], 'expenses.items[].amountCents'),
  );
}

RecentRecord _parseRecentRecord(Object? raw) {
  final json = jsonObject(raw, 'recentRecords[]');
  return RecentRecord(
    kind: jsonEnum(
      EnergyRecordKind.values,
      json['kind'],
      'recentRecords[].kind',
    ),
    title: jsonString(json['title'], 'recentRecords[].title'),
    occurredLabel: jsonString(
      json['occurredLabel'],
      'recentRecords[].occurredLabel',
    ),
    detail: jsonString(json['detail'], 'recentRecords[].detail'),
    amountCents: jsonInt(json['amountCents'], 'recentRecords[].amountCents'),
    unitPriceLabel: jsonStringOrNull(
      json['unitPriceLabel'],
      'recentRecords[].unitPriceLabel',
    ),
  );
}
